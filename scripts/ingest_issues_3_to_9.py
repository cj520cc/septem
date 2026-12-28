#!/usr/bin/env python3
"""
Extracts and sanitizes GitHub Issues #3–#9 (plus #8 follow-up comment)
into modular JSON content packs under scripts/content_packs/.
"""
import json
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "scripts", "content_packs")
os.makedirs(OUT_DIR, exist_ok=True)

CACHE_PATH = "/Users/chenjie/.gemini/antigravity/brain/83477c3f-a7b3-44b1-ab0d-c1339bf38803/.system_generated/steps/351/output.txt"

SUB_MAP = str.maketrans("0123456789+-", "₀₁₂₃₄₅₆₇₈₉₊₋")
SUP_MAP = str.maketrans("0123456789+-", "⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻")


def sanitize_latex(s: str) -> str:
    if not s:
        return s
    # Strip inline/block math delimiters
    s = s.replace("$$", "")

    def convert_math(txt: str) -> str:
        # Handle \frac{a}{b}
        while r"\frac{" in txt:
            m = re.search(r"\\frac\{([^{}]*)\}\{([^{}]*)\}", txt)
            if not m:
                break
            a, b = m.group(1), m.group(2)
            txt = txt[:m.start()] + f"{a}/{b}" + txt[m.end():]
        # Handle \text{...}, \mathrm{...}
        txt = re.sub(r"\\(?:text|mathrm|textbf)\{([^{}]*)\}", r"\1", txt)
        # Common commands
        replacements = [
            (r"\times", "×"),
            (r"\cdot", "·"),
            (r"\div", "÷"),
            (r"\approx", "≈"),
            (r"\neq", "≠"),
            (r"\le", "≤"),
            (r"\ge", "≥"),
            (r"\leq", "≤"),
            (r"\geq", "≥"),
            (r"\pm", "±"),
            (r"\mu", "μ"),
            (r"\rho", "ρ"),
            (r"\Delta", "Δ"),
            (r"\circ", "°"),
            (r"\rightarrow", "→"),
            (r"\to", "→"),
            (r"\Rightarrow", "⇒"),
            (r"\propto", "∝"),
            (r"\infty", "∞"),
            (r"\left", ""),
            (r"\right", ""),
            (r"\,", " "),
            (r"\;", " "),
            (r"\ ", " "),
            (r"\%", "%"),
        ]
        for old, new in replacements:
            txt = txt.replace(old, new)
        # Superscripts: ^{...} or ^x
        txt = re.sub(r"\^\{([0-9+-]+)\}", lambda m: m.group(1).translate(SUP_MAP), txt)
        txt = re.sub(r"\^([0-9])", lambda m: m.group(1).translate(SUP_MAP), txt)
        # Subscripts: _{...} or _x
        txt = re.sub(r"_\{([0-9+-]+)\}", lambda m: m.group(1).translate(SUB_MAP), txt)
        txt = re.sub(r"_([0-9])", lambda m: m.group(1).translate(SUB_MAP), txt)
        return txt

    # Convert $...$ blocks
    s = re.sub(r"\$([^$]+)\$", lambda m: convert_math(m.group(1)), s)
    # Also run convert_math on any leftover bare LaTeX commands
    if "\\" in s:
        s = convert_math(s)
    # Clean stray braces/whitespace
    s = s.replace("°C", "℃").replace("° C", "℃")
    s = re.sub(r"\s{2,}", " ", s).strip()
    return s


def clean_pitfall(s: str) -> str:
    s = sanitize_latex(s or "")
    for prefix in ("最易错：", "易错点：", "易错：", "注意："):
        if s.startswith(prefix):
            s = s[len(prefix):].strip()
    return s or "注意审清题干条件与单位换算。"


def load_issues():
    if os.path.exists(CACHE_PATH):
        raw = open(CACHE_PATH, encoding="utf-8").read()
        arr = json.loads(raw[raw.index("["):raw.index("\n=== PRS ===")])
        return {x["number"]: x for x in arr}
    out = subprocess.check_output(
        ["gh", "issue", "list", "-R", "cj520cc/septem", "--state", "all",
         "--json", "number,title,state,body,comments"],
        text=True,
    )
    return {x["number"]: x for x in json.loads(out)}


Q_RE = re.compile(
    r"\*\*`(?P<id>q\.(?:phy|chi)\.[a-z0-9_.]+)`\*\*（(?P<meta>[^\n]+)）\s*\n"
    r"\s*-\s*题干：(?P<stem>[^\n]+)\n"
    r"\s*-\s*(?:选项|`?options_json`?)：`(?P<opts>\[[^\n]+\])`\n"
    r"\s*-\s*(?:答案|`?answer_json`?)：`(?P<ans>\"[^\n]+\")`\n"
    r"\s*-\s*解析：(?P<exp>[^\n]+)\n"
    r"(?:\s*-\s*易错点：(?P<pit>[^\n]+))?",
    re.M,
)


def parse_questions(body: str, prefix_to_kp: dict, default_source: str, year: int = 2026):
    items = []
    seen = set()
    for m in Q_RE.finditer(body):
        qid = m.group("id").strip()
        if qid in seen:
            continue
        meta = m.group("meta")
        dm = re.search(r"(?:difficulty:\s*)?([123])", meta)
        diff = int(dm.group(1)) if dm else 2
        qtype = "single"
        if "judge" in meta:
            qtype = "judge"
        elif "fill" in meta:
            qtype = "fill"
        elif "calc" in meta:
            qtype = "calc"

        src_m = re.search(r"source:\s*`([^`]+)`", meta)
        src = sanitize_latex(src_m.group(1)) if src_m else default_source

        # Map prefix to KP
        prefix = ".".join(qid.split(".")[:-1])
        kp_id = prefix_to_kp.get(prefix)
        if not kp_id:
            continue

        opts_raw = json.loads(m.group("opts"))
        ans_raw = json.loads(m.group("ans"))
        opts = [sanitize_latex(o) for o in opts_raw]
        ans = sanitize_latex(ans_raw)

        # Ensure exact match if sanitizer touched whitespace differently
        if ans not in opts:
            for orig_o, clean_o in zip(opts_raw, opts):
                if orig_o == ans_raw:
                    ans = clean_o
                    break
        assert ans in opts, f"{qid}: ans {ans!r} not in {opts!r}"
        assert len(set(opts)) == len(opts), f"{qid}: duplicate options {opts!r}"

        items.append({
            "id": qid,
            "kp_id": kp_id,
            "type": qtype,
            "difficulty": diff,
            "stem": sanitize_latex(m.group("stem")),
            "options": opts,
            "answer": ans,
            "explanation": sanitize_latex(m.group("exp")),
            "pitfall": clean_pitfall(m.group("pit") or ""),
            "source": src,
            "year": year,
        })
        seen.add(qid)
    return items


def make_guide(rid, kp_id, title, summary, formula, key_points, sections, example, pitfall, memory_tip, table=None):
    payload = {
        "summary": sanitize_latex(summary),
        "formula": sanitize_latex(formula),
        "keyPoints": [sanitize_latex(k) for k in key_points],
        "sections": [{"heading": sanitize_latex(h), "body": sanitize_latex(b)} for h, b in sections],
        "example": sanitize_latex(example),
        "pitfall": clean_pitfall(pitfall),
        "memoryTip": sanitize_latex(memory_tip),
    }
    if table:
        payload["table"] = {
            "headers": [sanitize_latex(h) for h in table[0]],
            "rows": [[sanitize_latex(c) for c in r] for r in table[1]],
        }
    return {"id": rid, "kp_id": kp_id, "type": "guide", "title": title, "payload": payload}


def write_pack(filename: str, data: dict):
    path = os.path.join(OUT_DIR, filename)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    q_cnt = len(data.get("items", []))
    kp_cnt = len(data.get("knowledge_points", []))
    print(f"WROTE {filename}: {kp_cnt} KPs, {q_cnt} items, {len(data.get('resources', []))} guides, {len(data.get('unit_exams', []))} exams")


def main():
    issues = load_issues()

    # ============================================================
    # 1. Physics G8U1 《机械运动》 (Issue #5)
    # ============================================================
    u1_items = parse_questions(
        issues[5]["body"],
        {
            "q.phy.mot.lt": "phy.kp.length_time",
            "q.phy.mot.md": "phy.kp.motion_desc",
            "q.phy.mot.sp": "phy.kp.speed",
            "q.phy.mot.av": "phy.kp.avg_speed_exp",
        },
        "八上·第一章 机械运动",
    )
    assert len(u1_items) >= 32, f"Expected >=32 U1 items, got {len(u1_items)}"
    u1_pack = {
        "units": [
            {"id": "phy.u.mech_motion", "subject_id": "physics", "domain_id": "phy.mech", "title": "机械运动", "grade": "八年级", "semester": "上学期", "sort": 1}
        ],
        "knowledge_points": [
            {"id": "phy.kp.length_time", "subject_id": "physics", "domain_id": "phy.mech", "unit_id": "phy.u.mech_motion", "code": "WL-0.1", "title": "长度和时间的测量", "standard_ref": "2022课标·测量基本技能", "literacy_tags": "物理观念,科学探究", "content_requirement": "会用刻度尺与停表正确测量长度与时间，了解误差与错误的区别", "academic_requirement": "能进行 km/m/cm/mm/μm 换算并估读到分度值下一位", "difficulty": 1, "grade_band": "八上", "sort": 1},
            {"id": "phy.kp.motion_desc", "subject_id": "physics", "domain_id": "phy.mech", "unit_id": "phy.u.mech_motion", "code": "WL-0.2", "title": "运动的描述与参照物", "standard_ref": "2022课标·机械运动", "literacy_tags": "物理观念,科学思维", "content_requirement": "理解机械运动、参照物与运动和静止的相对性", "academic_requirement": "能根据所选参照物判断物体运动状态", "difficulty": 2, "grade_band": "八上", "sort": 2},
            {"id": "phy.kp.speed", "subject_id": "physics", "domain_id": "phy.mech", "unit_id": "phy.u.mech_motion", "code": "WL-0.3", "title": "运动的快慢（速度）", "standard_ref": "2022课标·速度公式", "literacy_tags": "物理观念,科学思维", "content_requirement": "掌握 v = s/t、m/s 与 km/h 换算及 s–t、v–t 图像", "academic_requirement": "能规范运用公式进行速度计算与匀速直线运动判断", "difficulty": 2, "grade_band": "八上", "sort": 3},
            {"id": "phy.kp.avg_speed_exp", "subject_id": "physics", "domain_id": "phy.mech", "unit_id": "phy.u.mech_motion", "code": "WL-0.4", "title": "测量平均速度（必做实验）", "standard_ref": "2022课标·学生必做实验", "literacy_tags": "科学探究,物理观念", "content_requirement": "掌握斜面小车平均速度实验方案、坡度选择与数据处理", "academic_requirement": "明确平均速度等于总路程除以总时间，不能求算术平均", "difficulty": 3, "grade_band": "八上", "sort": 4},
        ],
        "kp_edges": [
            {"from_kp": "phy.kp.length_time", "to_kp": "phy.kp.speed", "type": "prerequisite"},
            {"from_kp": "phy.kp.motion_desc", "to_kp": "phy.kp.speed", "type": "prerequisite"},
            {"from_kp": "phy.kp.speed", "to_kp": "phy.kp.avg_speed_exp", "type": "prerequisite"},
        ],
        "textbook_chapters": [
            {"id": "phy.pep.g8u1", "edition_id": "phy.pep", "grade": "八年级", "semester": "上学期", "chapter_no": "第一章", "title": "机械运动", "sort": 1, "kp_ids": ["phy.kp.length_time", "phy.kp.motion_desc", "phy.kp.speed", "phy.kp.avg_speed_exp"]},
            {"id": "phy.bnu.g8u3", "edition_id": "phy.bnu", "grade": "八年级", "semester": "上学期", "chapter_no": "第三章", "title": "物质的简单运动", "sort": 3, "kp_ids": ["phy.kp.motion_desc", "phy.kp.speed", "phy.kp.avg_speed_exp"]},
        ],
        "resources": [
            make_guide("res.phy.lt", "phy.kp.length_time", "长度和时间的测量精讲",
                       "测量是一切物理实验的起点：从百米赛跑到纳米芯片，科学家都在用刻度尺、停表把世界变成精确的数字。",
                       "1 km = 1000 m  |  1 m = 100 cm = 1000 mm  |  1 mm = 1000 μm",
                       ["刻度尺读数必须估读到分度值的下一位。", "测量记录 = 数值 + 单位，缺一不可。", "多次测量求平均值前先剔除明显错误的异常值。", "误差不可避免但可减小；错误可以而且必须避免。"],
                       [("一、刻度尺五看", "量程、分度值、零刻度线是否磨损、刻度线紧贴被测物、视线正对尺面。读数时写到分度值下一位，如 1 mm 分度值的尺应读成 2.50 cm。"), ("二、误差 vs 错误", "误差源于仪器精度和估读限制，可通过选用精密仪器、多次测量求平均减小；错误源于操作不规范或读数看错。")],
                       "用分度值 1 mm 的刻度尺测出 4 次结果：12.31 cm、12.32 cm、12.88 cm、12.30 cm。先剔除错误数据 12.88 cm，再求平均 = (12.31+12.32+12.30)/3 = 12.31 cm。",
                       "忽略小数点后的估读位（如把 2.50 cm 写成 2.5 cm），或忘记剔除错误数据就直接求平均。",
                       "放正紧贴看正视，估读分度下一位；误差能减不能消，求均先剔错误值。"),
            make_guide("res.phy.md", "phy.kp.motion_desc", "运动的描述与参照物精讲",
                       "坐高铁时看窗外的树飞速后退，看身边水杯却纹丝不动。同一个物体“动还是不动”，完全取决于你选的参照物。",
                       "物体相对参照物位置改变 → 运动  |  位置不变 → 静止",
                       ["参照物可以任意选取（除被研究物体本身外），一般选地面。", "运动和静止是相对的：参照物不同，结论可能不同。", "空中加油、同步卫星、接力棒交接都要求两物体保持相对静止。"],
                       [("一、为什么说运动是相对的", "宇宙中绝对静止的物体不存在。判断运动状态只有一步：盯紧物体和参照物之间的距离或方位有没有发生变化。"), ("二、由现象反推参照物", "“小小竹排江中游，巍巍青山两岸走”：竹排游以青山为参照物，青山走以竹排为参照物。")],
                       "两列火车并排停在站台，小明看到旁边列车向南开，感觉自己车在向北开。如果以站台为参照物，他的判断可能是错觉。",
                       "把被研究物体本身选作参照物，或混淆“相对静止”与“速度大小相同”（还需方向相同）。",
                       "先定参照看位置，位置变了就是动；方向速度全相同，才算相对静止中。"),
            make_guide("res.phy.sp", "phy.kp.speed", "运动的快慢（速度）精讲",
                       "同样从北京到上海，高铁 4 小时，自行车要骑 8 天。比较快慢有两种办法：相同时间比路程，或相同路程比时间——物理学用单位时间通过的路程“速度”来统一标准。",
                       "v = s / t  |  1 m/s = 3.6 km/h",
                       ["匀速直线运动的速度大小和方向都保持不变。", "s–t 图像中倾斜直线表示匀速，水平直线表示静止。", "v–t 图像中水平直线表示匀速，斜线表示变速。"],
                       [("一、1 m/s = 3.6 km/h 的来历", "1 m/s 表示 1 秒走 1 米，1 小时（3600 秒）走 3600 米 = 3.6 千米，所以换算时 m/s → km/h 乘 3.6，反过来除以 3.6。"), ("二、规范解题三步法", "统一单位 → 写原始公式及变形 → 代入带单位的数值计算。")],
                       "一列火车长 200 m，以 20 m/s 速度完全通过长 800 m 的大桥。总路程 s = 800 + 200 = 1000 m，时间 t = 1000 / 20 = 50 s。",
                       "火车过桥问题漏加车身长度，或把 m/s 和 km/h 的 3.6 乘除方向记反。",
                       "速度路程除以时，单位统一再代入；m/s 乘三点六，化作 km/h 最清楚。"),
            make_guide("res.phy.av", "phy.kp.avg_speed_exp", "测量平均速度精讲",
                       "下坡滑行的小车越走越快，每段的速度都在变。要描述全程的快慢，只能用总路程除以总时间。",
                       "v平均 = s总 / t总  ≠  (v₁ + v₂) / 2",
                       ["实验器材：斜面、小车、刻度尺、停表、金属片。", "斜面坡度应保持较小，方便减小小车运动太快带来的计时误差。", "金属片的作用是固定终点位置并通过撞击声精确停表。"],
                       [("一、常见误区：为什么不能求平均值？", "平均速度不是速度的算术平均！如果前半段路程慢、后半段路程快，慢的那段花的时间更长，因此必须严格用 s总 / t总 计算。"), ("二、小车在斜面上的规律", "越往下滑越快：下半程平均速度 v下 > 全程平均速度 v全 > 上半程平均速度 v上。")],
                       "小明爬山时前一半路程 600 m 用了 300 s，后一半路程 600 m 用了 100 s。全程平均速度 = 1200 / (300+100) = 3 m/s（而非 (2+6)/2 = 4 m/s）。",
                       "误用 (v₁ + v₂) / 2 求全程平均速度，或测量路程时未坚持“头对头、尾对尾”原则。",
                       "平均速度看全程，总路总时相除成；斜坡缓些好计时，下半速度最大声。"),
        ],
        "items": u1_items,
        "flashcards": [
            {"id": "fc.phy.kp.length_time", "kp_id": "phy.kp.length_time", "front": "刻度尺读数应估读到哪一位？误差和错误有什么区别？", "back": "估读到分度值的下一位；误差不可避免但可多次求平均减小，错误可以避免。", "hint": "求平均值前先剔除错误数据。"},
            {"id": "fc.phy.kp.motion_desc", "kp_id": "phy.kp.motion_desc", "front": "两个物体保持“相对静止”需要满足什么条件？", "back": "速度大小相同且运动方向相同（位置不发生改变）。", "hint": "想想空中加油机。"},
            {"id": "fc.phy.kp.speed", "kp_id": "phy.kp.speed", "front": "1 m/s 等于多少 km/h？", "back": "3.6 km/h（m/s → km/h 乘 3.6）。", "hint": "1 小时 = 3600 秒。"},
            {"id": "fc.phy.kp.avg_speed_exp", "kp_id": "phy.kp.avg_speed_exp", "front": "求全程平均速度的唯一正确公式是什么？", "back": "v平均 = s总 / t总（不能用 (v₁+v₂)/2）。", "hint": "总路程 ÷ 总时间。"},
        ],
        "unit_exams": [
            {"id": "exam.phy.g8u1_motion", "subject_id": "physics", "unit_id": "phy.u.mech_motion", "title": "物理八上 · 第一章 机械运动 单元测", "duration_min": 30,
             "item_ids": ["q.phy.mot.lt.1", "q.phy.mot.lt.4", "q.phy.mot.lt.7", "q.phy.mot.md.1", "q.phy.mot.md.4", "q.phy.mot.md.7", "q.phy.mot.sp.1", "q.phy.mot.sp.4", "q.phy.mot.sp.7", "q.phy.mot.av.1", "q.phy.mot.av.4", "q.phy.mot.av.7"]},
        ],
    }
    write_pack("physics_g8u1_motion.json", u1_pack)

    # ============================================================
    # 2. Physics G8U2 《声现象》 (Issue #6)
    # ============================================================
    u2_items = parse_questions(
        issues[6]["body"],
        {
            "q.phy.snd.pp": "phy.kp.sound_prod_prop",
            "q.phy.snd.tr": "phy.kp.sound_traits",
            "q.phy.snd.use": "phy.kp.sound_use",
            "q.phy.snd.nc": "phy.kp.noise_ctrl",
            "q.phy.snd.sp": "phy.kp.soundproof_practice",
        },
        "八上·第二章 声现象",
    )
    assert len(u2_items) >= 40, f"Expected >=40 U2 items, got {len(u2_items)}"
    proj_raw = json.loads(re.findall(r"```json\s*([\s\S]*?)```", issues[6]["body"])[1])
    u2_pack = {
        "units": [
            {"id": "phy.u.sound", "subject_id": "physics", "domain_id": "phy.mech", "title": "声现象", "grade": "八年级", "semester": "上学期", "sort": 2}
        ],
        "knowledge_points": [
            {"id": "phy.kp.sound_prod_prop", "subject_id": "physics", "domain_id": "phy.mech", "unit_id": "phy.u.sound", "code": "WL-0.5", "title": "声音的产生与传播", "standard_ref": "2022课标·声的产生传播", "literacy_tags": "物理观念,科学探究", "content_requirement": "理解声音由物体振动产生、需要介质传播，真空不能传声及声速规律", "academic_requirement": "能解释真空罩实验、转化法与回声测距原理", "difficulty": 1, "grade_band": "八上", "sort": 1},
            {"id": "phy.kp.sound_traits", "subject_id": "physics", "domain_id": "phy.mech", "unit_id": "phy.u.sound", "code": "WL-0.6", "title": "声音的特性", "standard_ref": "2022课标·音调响度音色", "literacy_tags": "物理观念,科学思维", "content_requirement": "区分音调（频率）、响度（振幅/距离）与音色（材料/结构）", "academic_requirement": "能结合波形图与乐器实例辨析三大特性", "difficulty": 2, "grade_band": "八上", "sort": 2},
            {"id": "phy.kp.sound_use", "subject_id": "physics", "domain_id": "phy.mech", "unit_id": "phy.u.sound", "code": "WL-0.7", "title": "声的利用", "standard_ref": "2022课标·信息与能量", "literacy_tags": "科学态度与责任,物理观念", "content_requirement": "区分声传递信息（B超/声呐/回声）与传递能量（超声波清洗/碎石）", "academic_requirement": "了解超声波与次声波及其应用", "difficulty": 2, "grade_band": "八上", "sort": 3},
            {"id": "phy.kp.noise_ctrl", "subject_id": "physics", "domain_id": "phy.mech", "unit_id": "phy.u.sound", "code": "WL-0.8", "title": "噪声的危害和控制", "standard_ref": "2022课标·噪声防治", "literacy_tags": "科学态度与责任,物理观念", "content_requirement": "掌握控制噪声的三条途径（声源处、传播过程中、人耳处）及分贝单位", "academic_requirement": "能判断具体措施属于哪一途径", "difficulty": 1, "grade_band": "八上", "sort": 4},
            {"id": "phy.kp.soundproof_practice", "subject_id": "physics", "domain_id": "phy.mech", "unit_id": "phy.u.sound", "code": "WL-0.9", "title": "制作隔音房间模型", "standard_ref": "2022课标·跨学科实践", "literacy_tags": "科学探究,科学态度与责任", "content_requirement": "综合吸声、隔声、空气层与控制变量完成模型设计与测评", "academic_requirement": "能对比实验数据并提出改进方案", "difficulty": 3, "grade_band": "八上", "sort": 5},
        ],
        "kp_edges": [
            {"from_kp": "phy.kp.sound_prod_prop", "to_kp": "phy.kp.sound_traits", "type": "prerequisite"},
            {"from_kp": "phy.kp.sound_traits", "to_kp": "phy.kp.sound_use", "type": "prerequisite"},
            {"from_kp": "phy.kp.sound_traits", "to_kp": "phy.kp.noise_ctrl", "type": "prerequisite"},
            {"from_kp": "phy.kp.noise_ctrl", "to_kp": "phy.kp.soundproof_practice", "type": "prerequisite"},
        ],
        "textbook_chapters": [
            {"id": "phy.pep.g8u2", "edition_id": "phy.pep", "grade": "八年级", "semester": "上学期", "chapter_no": "第二章", "title": "声现象", "sort": 2, "kp_ids": ["phy.kp.sound_prod_prop", "phy.kp.sound_traits", "phy.kp.sound_use", "phy.kp.noise_ctrl", "phy.kp.soundproof_practice"]},
            {"id": "phy.bnu.g8u4", "edition_id": "phy.bnu", "grade": "八年级", "semester": "上学期", "chapter_no": "第四章", "title": "声现象", "sort": 4, "kp_ids": ["phy.kp.sound_prod_prop", "phy.kp.sound_traits", "phy.kp.sound_use", "phy.kp.noise_ctrl", "phy.kp.soundproof_practice"]},
        ],
        "resources": [
            make_guide("res.phy.snd.pp", "phy.kp.sound_prod_prop", "声音的产生与传播精讲",
                       "从音叉振动溅起水花到宇航员太空靠无线电对话，声音的本质始终是“振动+介质”。",
                       "15℃ 空气声速 v ≈ 340 m/s  |  一般 v固 > v液 > v气",
                       ["声音由物体振动产生，振动停止发声停止（已发出的声波继续传播）。", "声传播需要介质，真空不能传声。", "回声测距公式：s = v·t / 2。"],
                       [("一、转化法放大微小振动", "把正在发声的音叉轻触悬挂的乒乓球，球被反复弹开，把肉眼看不见的音叉振动转化为球的明显运动。"), ("二、真空罩实验", "抽气越多铃声越小，科学推理得出“真空不能传声”（实验无法抽成绝对真空，用了实验+推理法）。")],
                       "对着山崖喊一声 2 s 后听到回声，人与山崖的距离 s = 340 × 2 / 2 = 340 m。",
                       "把“振动停止发声停止”误以为已经传播出去的声音也立刻消失。",
                       "发声必定靠振动，传播需要媒介质；真空绝对不传声，回声测距要除二。"),
            make_guide("res.phy.snd.tr", "phy.kp.sound_traits", "声音的特性精讲",
                       "闭着眼睛也能听出是吉他还是钢琴、是高声喊叫还是低声呢喃——音调、响度、音色就是声音的三张名片。",
                       "音调 ↔ 频率(Hz)  |  响度 ↔ 振幅  |  音色 ↔ 材料与结构",
                       ["人耳听觉范围约 20 Hz ～ 20000 Hz。", "波形图：疏密看音调（越密越高），高低看响度（越高越大），形状看音色。", "音调高不一定响度大（蚊子音调高但响度小，牛叫响度大但音调低）。"],
                       [("一、三特性对照辨析", "“尖锐刺耳”说音调，“震耳欲聋”说响度，“闻其声知其人”说音色。"), ("二、乐器改变音调", "弦乐器短、细、紧音调高；管乐器空气柱越短音调越高。")],
                       "用力敲和轻敲同一面鼓，改变的是振幅（响度），音调和音色基本不变。",
                       "把日常生活里的“声音大小/高低”直接等同于音调与响度，忽略具体物理量。",
                       "音调高频看疏密，响度振幅看高低；闻声辨人靠音色，波形形状别弄混。"),
            make_guide("res.phy.snd.use", "phy.kp.sound_use", "声的利用精讲",
                       "蝙蝠靠回声定位抓飞虫，医生靠超声波碎石治病——声音既能传递信息，也能传递能量。",
                       "信息（知道什么）  |  能量（改变了什么）",
                       ["传递信息：B超、声呐、倒车雷达、听诊器、敲西瓜听生熟。", "传递能量：超声波清洗眼镜、超声碎石、震碎玻璃杯。"],
                       [("一、超声波与次声波", "高于 20000 Hz 叫超声波，低于 20 Hz 叫次声波；二者人耳都听不见，但仍是声波，同样不能在真空中传播。"), ("二、一句话区分信息与能量", "如果结果是“得到了判断或消息”就是信息；如果结果是“物体被震动、清洗、击碎了”就是能量。")],
                       "用声呐探测海底深度属于声传递信息，而用超声波加湿器打散水雾属于声传递能量。",
                       "误以为超声波或次声波可以在真空中传播。",
                       "消息雷达传信息，清洗碎石传能量；超次两声人难听，真空一样不传播。"),
            make_guide("res.phy.snd.nc", "phy.kp.noise_ctrl", "噪声的危害和控制精讲",
                       "悦耳的音乐在深夜也可能变成噪声。从环保角度看，凡是妨碍学习、工作和休息的声音都属于噪声。",
                       "声源处（消声）  |  传播过程中（隔声/吸声）  |  人耳处（防声）",
                       ["声音强弱等级单位：分贝（dB）。", "0 dB 是人耳刚能听到的最微弱声音，不是“没有声音”。", "声源处：禁鸣喇叭、加消声器；传播过程：隔音墙、植树；人耳处：戴耳塞。"],
                       [("一、区分三条控制途径", "顺着“发出 → 传出 → 听到”三个环节排查：改发声体本身在声源处，挡在半路上在传播过程中，捂耳朵在人耳处。"), ("二、双层玻璃的秘密", "中间抽成真空或空气层，能大幅减弱声音传播。")],
                       "在高速路旁安装隔音屏障是在传播过程中减弱噪声；考场外禁止鸣笛是在声源处减弱噪声。",
                       "误以为 0 dB 就是绝对没有任何声音。",
                       "声源消声管源头，隔墙植树挡半途；耳塞耳罩护人耳，零分贝非无声处。"),
            make_guide("res.phy.snd.sp", "phy.kp.soundproof_practice", "跨学科实践：制作隔音房间模型",
                       "用有限的废旧纸盒和海绵，怎样既隔住闹钟声又尽量不挤占房间内部空间？这就是物理与工程设计的结合。",
                       "ΔL = L₀ − L₁（空盒声级 − 加内衬后声级）",
                       ["硬质外壳负责“隔声”（反射声音），多孔海绵/棉絮负责“吸声”（损耗声能）。", "双层外壳+空气层+严密封缝能显著提升隔音效果。", "实验必须控制变量：同一声源、同一音量、同一测点距离。"],
                       [("一、为什么接缝最容易漏声", "哪怕只留一条细缝，声音也会通过空气绕射泄漏出来，因此软条密封接缝至关重要。"), ("二、多目标权衡", "评价方案不能只看分贝下降多少，还要兼顾内部剩余空间占比、环保性与成本。")],
                       "在相同距离下先测空盒 L₀ = 75 dB，再测装入吸声层与空气层后的 L₁ = 52 dB，隔声量为 23 dB。",
                       "只比较不同材料时没有固定声源距离和音量，导致对比无效。",
                       "硬壳反射软材吸，空气夹层更安静；接缝密封控制量，多次平均最可信。"),
        ],
        "items": u2_items,
        "flashcards": [
            {"id": "fc.phy.kp.sound_prod_prop", "kp_id": "phy.kp.sound_prod_prop", "front": "声音在真空中能传播吗？15℃ 空气中声速约多少？", "back": "不能（真空不能传声）；约 340 m/s。", "hint": "回声测距记得 ÷ 2。"},
            {"id": "fc.phy.kp.sound_traits", "kp_id": "phy.kp.sound_traits", "front": "音调、响度、音色分别由什么决定？", "back": "音调→频率；响度→振幅与距离；音色→发声体材料与结构。", "hint": "“闻声知人”靠音色。"},
            {"id": "fc.phy.kp.sound_use", "kp_id": "phy.kp.sound_use", "front": "B超与超声波清洗眼镜分别利用声传递什么？", "back": "B超传递信息；超声波清洗传递能量。", "hint": "看结果是得到消息还是改变物体。"},
            {"id": "fc.phy.kp.noise_ctrl", "kp_id": "phy.kp.noise_ctrl", "front": "控制噪声的三条途径是什么？", "back": "在声源处减弱、在传播过程中减弱、在人耳处减弱。", "hint": "禁鸣→声源，隔音墙→传播，耳塞→人耳。"},
            {"id": "fc.phy.kp.soundproof_practice", "kp_id": "phy.kp.soundproof_practice", "front": "隔音模型中硬质外壳与多孔海绵各自作用？", "back": "硬质外壳反射隔声，多孔海绵吸收声能。", "hint": "还要密封接缝防止漏声。"},
        ],
        "unit_exams": [
            {"id": "exam.phy.g8u2_sound", "subject_id": "physics", "unit_id": "phy.u.sound", "title": "物理八上 · 第二章 声现象 单元测", "duration_min": 30,
             "item_ids": ["q.phy.snd.pp.1", "q.phy.snd.pp.4", "q.phy.snd.pp.7", "q.phy.snd.tr.1", "q.phy.snd.tr.4", "q.phy.snd.tr.7", "q.phy.snd.use.1", "q.phy.snd.use.4", "q.phy.snd.nc.1", "q.phy.snd.nc.4", "q.phy.snd.sp.1", "q.phy.snd.sp.5"]},
        ],
        "projects": [
            {
                "id": proj_raw["id"],
                "title": proj_raw["title"],
                "subject_ids": proj_raw["subject_ids"],
                "grade": proj_raw["grade"],
                "semester": proj_raw["semester"],
                "driving_question": proj_raw["driving_question"],
                "tasks": proj_raw["tasks_json"],
                "rubric": proj_raw["rubric_json"],
            }
        ],
    }
    write_pack("physics_g8u2_sound.json", u2_pack)

    # ============================================================
    # 3. Physics G8U3 《物态变化》 (Issue #7)
    # ============================================================
    u3_items = parse_questions(
        issues[7]["body"],
        {
            "q.phy.tc.tp": "phy.kp.temperature",
            "q.phy.tc.mf": "phy.kp.melting",
            "q.phy.tc.vl": "phy.kp.vaporization",
            "q.phy.tc.sd": "phy.kp.sublimation",
            "q.phy.tc.pr": "phy.kp.phase_practice",
        },
        "八上·第三章 物态变化",
    )
    assert len(u3_items) >= 40, f"Expected >=40 U3 items, got {len(u3_items)}"
    u3_pack = {
        "domains": [{"id": "phy.thermal", "subject_id": "physics", "name": "热学与物态变化", "sort": 4}],
        "units": [
            {"id": "phy.u.phase_change", "subject_id": "physics", "domain_id": "phy.thermal", "title": "物态变化", "grade": "八年级", "semester": "上学期", "sort": 3}
        ],
        "knowledge_points": [
            {"id": "phy.kp.temperature", "subject_id": "physics", "domain_id": "phy.thermal", "unit_id": "phy.u.phase_change", "code": "WL-0.10", "title": "温度与温度计", "standard_ref": "2022课标·温度测量", "literacy_tags": "物理观念,科学探究", "content_requirement": "理解摄氏温度规定及液体温度计与体温计的区别", "academic_requirement": "能正确使用温度计并读数", "difficulty": 1, "grade_band": "八上", "sort": 1},
            {"id": "phy.kp.melting", "subject_id": "physics", "domain_id": "phy.thermal", "unit_id": "phy.u.phase_change", "code": "WL-0.11", "title": "熔化和凝固", "standard_ref": "2022课标·晶体与非晶体", "literacy_tags": "科学探究,物理观念", "content_requirement": "对比晶体与非晶体的熔化/凝固曲线与特点", "academic_requirement": "明确晶体熔化吸热温度不变、凝固放热温度不变", "difficulty": 2, "grade_band": "八上", "sort": 2},
            {"id": "phy.kp.vaporization", "subject_id": "physics", "domain_id": "phy.thermal", "unit_id": "phy.u.phase_change", "code": "WL-0.12", "title": "汽化和液化", "standard_ref": "2022课标·蒸发与沸腾", "literacy_tags": "科学探究,物理观念", "content_requirement": "掌握蒸发与沸腾异同、水沸腾实验及“白气”本质（液化）", "academic_requirement": "能解释加快蒸发的方法与沸点受气压影响", "difficulty": 2, "grade_band": "八上", "sort": 3},
            {"id": "phy.kp.sublimation", "subject_id": "physics", "domain_id": "phy.thermal", "unit_id": "phy.u.phase_change", "code": "WL-0.13", "title": "升华和凝华", "standard_ref": "2022课标·固气互变", "literacy_tags": "物理观念,科学思维", "content_requirement": "辨识干冰、霜、雾凇、碘升华等固气直接变化及吸放热", "academic_requirement": "能准确区分凝华与凝固、升华与汽化", "difficulty": 2, "grade_band": "八上", "sort": 4},
            {"id": "phy.kp.phase_practice", "subject_id": "physics", "domain_id": "phy.thermal", "unit_id": "phy.u.phase_change", "code": "WL-0.14", "title": "自然界水循环与实践", "standard_ref": "2022课标·跨学科实践", "literacy_tags": "科学态度与责任,物理观念", "content_requirement": "综合六种物态变化解释云、雨、雾、露、霜、雪、冰雹形成", "academic_requirement": "能画出三态吸放热转化环图", "difficulty": 3, "grade_band": "八上", "sort": 5},
        ],
        "kp_edges": [
            {"from_kp": "phy.kp.temperature", "to_kp": "phy.kp.melting", "type": "prerequisite"},
            {"from_kp": "phy.kp.melting", "to_kp": "phy.kp.vaporization", "type": "prerequisite"},
            {"from_kp": "phy.kp.vaporization", "to_kp": "phy.kp.sublimation", "type": "prerequisite"},
            {"from_kp": "phy.kp.sublimation", "to_kp": "phy.kp.phase_practice", "type": "prerequisite"},
        ],
        "textbook_chapters": [
            {"id": "phy.pep.g8u3", "edition_id": "phy.pep", "grade": "八年级", "semester": "上学期", "chapter_no": "第三章", "title": "物态变化", "sort": 3, "kp_ids": ["phy.kp.temperature", "phy.kp.melting", "phy.kp.vaporization", "phy.kp.sublimation", "phy.kp.phase_practice"]},
            {"id": "phy.bnu.g8u1", "edition_id": "phy.bnu", "grade": "八年级", "semester": "上学期", "chapter_no": "第一章", "title": "物态及其变化", "sort": 1, "kp_ids": ["phy.kp.temperature", "phy.kp.melting", "phy.kp.vaporization", "phy.kp.sublimation", "phy.kp.phase_practice"]},
        ],
        "resources": [
            make_guide("res.phy.tc.tp", "phy.kp.temperature", "温度与温度计精讲", "手摸感觉不可靠，温度计利用液体热胀冷缩把冷热变成可读刻度。", "1标准大气压：冰水混合物 0 ℃  |  沸水 100 ℃", ["玻璃泡必须全部浸入被测液体且不碰杯底杯壁。", "视线要与液柱液面相平。", "体温计有缩口，可离开人体读数，使用前需甩回 35 ℃ 以下。"], [("一、实验温度计 vs 体温计", "体温计量程 35–42 ℃、分度值 0.1 ℃，有缩口；实验温度计无缩口，不能离开液体读数。")], "读取零下温度计刻度时应自上往下看数字越来越大，读作 −6 ℃ 而非 14 ℃。", "忘记把体温计甩下去就直接测下一个人的体温。", "泡全浸不碰壁，稳定相平再读数；体温缩口先甩下，零下刻度往下读。"),
            make_guide("res.phy.tc.mf", "phy.kp.melting", "熔化和凝固精讲", "冰融化成水时只要冰还没化完，温度始终停在 0 ℃——这是晶体独有的“水平平台”。", "晶体熔化条件：达到熔点 + 继续吸热", ["晶体（冰、海波、金属）有固定熔点；非晶体（蜡、玻璃、松香）没有。", "熔化吸热，凝固放热。", "0 ℃ 的冰比 0 ℃ 的水更适合降温，因为冰熔化还要吸热。"], [("一、图像辨析", "有水平线段的一定是晶体：整体上升是熔化，整体下降是凝固。")], "菜窖里放几桶水防止菜冻坏，正是利用水凝固放热。", "误以为温度达到熔点就一定熔化（忘了还需继续吸热）。", "熔化吸热凝固放，晶体平台温度恒；达到熔点再吸热，冰水共存零度稳。"),
            make_guide("res.phy.tc.vl", "phy.kp.vaporization", "汽化和液化精讲", "水壶口冒出的“白气”其实不是水蒸气！真正的水蒸气看不见，白气是它遇冷液化而成的小水珠。", "加快蒸发：提高温度 · 增大表面积 · 加快空气流速", ["汽化包括蒸发（任何温度、表面）和沸腾（沸点、内部和表面）。", "沸腾特点：继续吸热，温度保持在沸点不变。", "液化两种方式：降低温度、压缩体积（如打火机丁烷）。"], [("一、看清“白气”来源", "冬天嘴里呼白气、夏天冰棍冒白气，都是水蒸气遇冷液化的小液滴。")], "在高山上水不到 100 ℃ 就沸腾，因为海拔高气压低、沸点降低。", "把肉眼可见的“白气”误说成气态的水蒸气。", "白气雾露全液化，蒸气无色看不见；蒸发沸腾都吸热，气压越高沸点高。"),
            make_guide("res.phy.tc.sd", "phy.kp.sublimation", "升华和凝华精讲", "衣柜里的樟脑丸慢慢变小不见、寒冬窗玻璃上的美丽冰花——物质跳过液态直接固气互变。", "固 → 气：升华（吸热）  |  气 → 固：凝华（放热）", ["升华吸热：干冰保鲜、衣柜樟脑丸变小、冬天冻衣服变干。", "凝华放热：霜、雾凇、窗花、灯泡壁变黑。"], [("一、干冰制造舞台烟雾", "干冰升华吸热使周围空气骤冷，空气中的水蒸气遇冷液化成白雾——涉及升华和液化两步！")], "冬天早晨草叶上的“霜”是空气中水蒸气直接凝华成的小冰晶。", "把干冰舞台白雾误以为是二氧化碳气体本身。", "固变气升吸热去，气变固凝放热来；冰花霜露分仔细，凝华才是小冰晶。"),
            make_guide("res.phy.tc.pr", "phy.kp.phase_practice", "自然界水循环与物态变化综合", "一滴水从海洋蒸发成云，遇冷变雨变雪回到大地，走完了一整圈物态变化之旅。", "吸热：熔化、汽化、升华  |  放热：凝固、液化、凝华", ["雾、露、云（水滴）：水蒸气液化（放热）。", "霜、雾凇、雪：水蒸气凝华（放热）。", "冰雹：小水滴凝固（放热）。"], [("一、吸放热三态三角", "固→液→气一路吸热，气→液→固一路放热。")], "用塑料膜和碗做简易海水淡化器：阳光下海水汽化，膜顶液化成淡水。", "混淆“雾露”（液化）与“霜雪”（凝华）。", "固液气路吸热行，逆向放热要记清；水滴雾露属液化，冰晶霜雪属凝华。"),
        ],
        "items": u3_items,
        "flashcards": [
            {"id": "fc.phy.kp.temperature", "kp_id": "phy.kp.temperature", "front": "体温计为什么可以离开人体读数？", "back": "玻璃泡上方有细小缩口，水银不会自动回流。", "hint": "用前需要甩一甩。"},
            {"id": "fc.phy.kp.melting", "kp_id": "phy.kp.melting", "front": "晶体熔化必须同时满足哪两个条件？", "back": "温度达到熔点，且继续吸热。", "hint": "缺一不可。"},
            {"id": "fc.phy.kp.vaporization", "kp_id": "phy.kp.vaporization", "front": "壶嘴冒出的“白气”是什么物态变化？", "back": "液化（高温水蒸气遇冷变成的小水珠）。", "hint": "水蒸气无色看不见。"},
            {"id": "fc.phy.kp.sublimation", "kp_id": "phy.kp.sublimation", "front": "窗花、霜、雾凇属于什么物态变化？吸热还是放热？", "back": "凝华，放热。", "hint": "气态直接变固态。"},
            {"id": "fc.phy.kp.phase_practice", "kp_id": "phy.kp.phase_practice", "front": "六种物态变化中哪些吸热，哪些放热？", "back": "吸热：熔化、汽化、升华；放热：凝固、液化、凝华。", "hint": "从有序到无序要吸热。"},
        ],
        "unit_exams": [
            {"id": "exam.phy.g8u3_phase_change", "subject_id": "physics", "unit_id": "phy.u.phase_change", "title": "物理八上 · 第三章 物态变化 单元测", "duration_min": 30,
             "item_ids": ["q.phy.tc.tp.1", "q.phy.tc.tp.4", "q.phy.tc.mf.1", "q.phy.tc.mf.4", "q.phy.tc.mf.7", "q.phy.tc.vl.1", "q.phy.tc.vl.4", "q.phy.tc.vl.7", "q.phy.tc.sd.1", "q.phy.tc.sd.4", "q.phy.tc.pr.1", "q.phy.tc.pr.5"]},
        ],
    }
    write_pack("physics_g8u3_phase.json", u3_pack)

    # ============================================================
    # 4. Physics G8U4+U5 光学全模块 (Issue #4)
    # ============================================================
    u45_items = parse_questions(
        issues[4]["body"],
        {
            "q.phy.opt.sl": "phy.kp.light_straight",
            "q.phy.opt.rf": "phy.kp.reflection",
            "q.phy.opt.pm": "phy.kp.plane_mirror",
            "q.phy.opt.rx": "phy.kp.refraction",
            "q.phy.opt.dc": "phy.kp.dispersion",
            "q.phy.opt.ln": "phy.kp.lens_basics",
            "q.phy.opt.la": "phy.kp.lens_life",
            "q.phy.opt.li": "phy.kp.lens",
            "q.phy.opt.eg": "phy.kp.eye_glasses",
            "q.phy.opt.tt": "phy.kp.telescope",
        },
        "八上·光学模块",
    )
    assert len(u45_items) >= 80, f"Expected >=80 U4/U5 items, got {len(u45_items)}"
    u45_pack = {
        "units": [
            {"id": "phy.u.lens_app", "subject_id": "physics", "domain_id": "phy.optics", "title": "透镜及其应用", "grade": "八年级", "semester": "上学期", "sort": 5}
        ],
        "knowledge_points": [
            {"id": "phy.kp.plane_mirror", "subject_id": "physics", "domain_id": "phy.optics", "unit_id": "phy.u.optics", "code": "WL-1.2b", "title": "平面镜成像", "standard_ref": "2022课标·必做实验", "literacy_tags": "科学探究,物理观念", "content_requirement": "掌握平面镜成像等大、等距、垂直、正立虚像特点及玻璃板实验", "academic_requirement": "能根据对称性作出平面镜中的虚像", "difficulty": 2, "grade_band": "八上", "sort": 3},
            {"id": "phy.kp.dispersion", "subject_id": "physics", "domain_id": "phy.optics", "unit_id": "phy.u.optics", "code": "WL-1.3b", "title": "光的色散与不可见光", "standard_ref": "2022课标·光现象", "literacy_tags": "物理观念,科学态度与责任", "content_requirement": "认识色散七色光、色光三原色、红外线与紫外线应用", "academic_requirement": "能判断物体颜色及红外/紫外应用", "difficulty": 1, "grade_band": "八上", "sort": 5},
            {"id": "phy.kp.lens_basics", "subject_id": "physics", "domain_id": "phy.optics", "unit_id": "phy.u.lens_app", "code": "WL-1.4a", "title": "透镜与三条特殊光线", "standard_ref": "2022课标·透镜", "literacy_tags": "物理观念,科学思维", "content_requirement": "区分凸透镜会聚作用与凹透镜发散作用，认识焦点与焦距", "academic_requirement": "会画凸透镜与凹透镜三条特殊光线", "difficulty": 2, "grade_band": "八上", "sort": 1},
            {"id": "phy.kp.lens_life", "subject_id": "physics", "domain_id": "phy.optics", "unit_id": "phy.u.lens_app", "code": "WL-1.4b", "title": "生活中的透镜", "standard_ref": "2022课标·光学仪器", "literacy_tags": "物理观念,应用意识", "content_requirement": "辨析照相机、投影仪、放大镜所成像的性质及调整方法", "academic_requirement": "能判断三类光学仪器的像距与物距调节", "difficulty": 2, "grade_band": "八上", "sort": 2},
            {"id": "phy.kp.eye_glasses", "subject_id": "physics", "domain_id": "phy.optics", "unit_id": "phy.u.lens_app", "code": "WL-1.5", "title": "眼睛和眼镜", "standard_ref": "2022课标·视力矫正", "literacy_tags": "科学态度与责任,物理观念", "content_requirement": "理解眼睛成像原理及近视（凹透镜）、远视（凸透镜）矫正", "academic_requirement": "能分析成像落点在视网膜前还是后并选用镜片", "difficulty": 2, "grade_band": "八上", "sort": 4},
            {"id": "phy.kp.telescope", "subject_id": "physics", "domain_id": "phy.optics", "unit_id": "phy.u.lens_app", "code": "WL-1.6", "title": "显微镜和望远镜（含实践）", "standard_ref": "2022课标·跨学科实践", "literacy_tags": "科学探究,科学态度与责任", "content_requirement": "了解物镜与目镜的组合作用，探究自制望远镜原理", "academic_requirement": "区分望远镜物镜成缩小实像、显微镜物镜成放大实像", "difficulty": 3, "grade_band": "八上", "sort": 5},
        ],
        "kp_edges": [
            {"from_kp": "phy.kp.reflection", "to_kp": "phy.kp.plane_mirror", "type": "prerequisite"},
            {"from_kp": "phy.kp.refraction", "to_kp": "phy.kp.dispersion", "type": "prerequisite"},
            {"from_kp": "phy.kp.refraction", "to_kp": "phy.kp.lens_basics", "type": "prerequisite"},
            {"from_kp": "phy.kp.lens_basics", "to_kp": "phy.kp.lens_life", "type": "prerequisite"},
            {"from_kp": "phy.kp.lens_basics", "to_kp": "phy.kp.lens", "type": "prerequisite"},
            {"from_kp": "phy.kp.lens", "to_kp": "phy.kp.eye_glasses", "type": "prerequisite"},
            {"from_kp": "phy.kp.lens_life", "to_kp": "phy.kp.telescope", "type": "prerequisite"},
        ],
        "textbook_chapters": [
            {"id": "phy.pep.g8u5", "edition_id": "phy.pep", "grade": "八年级", "semester": "上学期", "chapter_no": "第五章", "title": "透镜及其应用", "sort": 5, "kp_ids": ["phy.kp.lens_basics", "phy.kp.lens_life", "phy.kp.lens", "phy.kp.eye_glasses", "phy.kp.telescope"]},
            {"id": "phy.bnu.g8u5_lens", "edition_id": "phy.bnu", "grade": "八年级", "semester": "上学期", "chapter_no": "第五章下", "title": "生活中的透镜", "sort": 6, "kp_ids": ["phy.kp.lens_basics", "phy.kp.lens_life", "phy.kp.lens", "phy.kp.eye_glasses", "phy.kp.telescope"]},
        ],
        "item_kp_remaps": {
            "q.phy.rf.2": "phy.kp.plane_mirror",
            "q.phy.rf.5": "phy.kp.plane_mirror",
            "q.phy.rf.6": "phy.kp.plane_mirror",
            "q.phy.rr.2": "phy.kp.dispersion",
            "q.phy.rr.3": "phy.kp.dispersion",
            "q.phy.rr.6": "phy.kp.dispersion",
            "q.phy.ln.3": "phy.kp.lens_life",
            "q.phy.ln.4": "phy.kp.lens_life",
            "q.phy.4": "phy.kp.lens_life",
        },
        "resources": [
            make_guide("res.phy.pm", "phy.kp.plane_mirror", "平面镜成像精讲", "镜子里的像与你左右对称、大小始终相等，并不是“越靠近越大”。", "像高 = 物高  |  像距 = 物距  |  连线 ⊥ 镜面", ["平面镜成正立、等大、虚像。", "实验用薄透明玻璃板是为了便于确定像的位置并减少重影。", "玻璃板必须垂直桌面放置。"], [("一、对称作图法", "过物点向镜面作垂线并延长等长距离，即可找到虚像点。")], "人站在镜前 2 m 处后退 1 m，像距变为 3 m，像的大小不变。", "走近镜子时视角变大，不是像本身变大。", "等大等距垂直面，正立虚像光屏无；透明薄板定位置，竖直放置不重影。"),
            make_guide("res.phy.dc", "phy.kp.dispersion", "光的色散与不可见光精讲", "阳光看似无色，通过三棱镜却铺开七彩光谱；两端以外还有红外线与紫外线。", "色光三原色：红 · 绿 · 蓝", ["白光通过三棱镜分解为红橙黄绿蓝靛紫，红光偏折最小、紫光最大。", "红外线热效应强（遥控器、热成像）；紫外线荧光与杀菌（验钞、消毒）。"], [("一、物体颜色", "不透明物体看反射光，透明物体看透过光。")], "红花在蓝光灯下几乎不反射蓝光，因此呈黑色。", "把色光三原色（红绿蓝）与颜料三原色（红黄蓝）混淆。", "白光色散七色现，红偏最小紫最大；红外测温紫外验，红绿蓝光三原色。"),
            make_guide("res.phy.ln", "phy.kp.lens_basics", "透镜与三条特殊光线精讲", "判断凸透镜还是凹透镜，一看形状（中厚凸/中薄凹），二看作用（会聚/发散）。", "过光心不变  |  平行过焦点  |  过焦变平行", ["凸透镜对光有会聚作用，凹透镜对光有发散作用。", "会聚不是“必相交”，而是比原方向更靠近主光轴。"], [("一、测焦距", "正对太阳光，白纸上出现最小最亮光斑处到光心的距离即为焦距 f。")], "冰块削成凸透镜也能聚光取火。", "把“会聚”误理解为光线必须聚成一点。", "中厚凸透会聚光，中薄凹散发散光；三条特殊光路稳，过心平行又过焦。"),
            make_guide("res.phy.la", "phy.kp.lens_life", "生活中的透镜精讲", "照相机把景物缩小，投影仪把文字放大，放大镜让你看清邮票纹路。", "照相机(u>2f)  |  投影仪(f<u<2f)  |  放大镜(u<f)", ["照相机：倒立缩小实像；投影仪：倒立放大实像；放大镜：正立放大虚像。", "水珠、装水玻璃杯也能充当放大镜。"], [("一、实像动态", "成实像时，物近像远像变大；成虚像时，物近像近像变小。")], "投影仪画面太小时，应将镜头靠近胶片同时让银幕远离镜头。", "忽略投影仪胶片必须倒插才能看到正立画面。", "相机远物倒缩小，投影近物倒放大；放大镜在焦距内，正立放大是虚像。"),
            make_guide("res.phy.eg", "phy.kp.eye_glasses", "眼睛和眼镜精讲", "眼睛就是一台精密的照相机：晶状体相当凸透镜，视网膜相当光屏。", "近视：像成视网膜前 → 凹透镜  |  远视：像成视网膜后 → 凸透镜", ["近视眼晶状体过厚、折光太强，需配凹透镜先发散。", "远视眼晶状体过薄、折光太弱，需配凸透镜先会聚。"], [("一、爱护眼睛", "避免长时间近距离用眼、躺着看书和昏暗光线下学习。")], "看清黑板需戴凹透镜，说明该同学是近视眼，成像原本落在视网膜前。", "把近视与远视的矫正镜片写反。", "近视晶厚像在前，凹透发散推后边；远视晶薄像在后，凸透会聚往前拉。"),
            make_guide("res.phy.tt", "phy.kp.telescope", "显微镜和望远镜精讲", "两块凸透镜排成一线，组合起来既能看清微生物，也能望见月球环形山。", "目镜均作放大镜（成虚像）", ["望远镜物镜成倒立缩小实像，目镜再放大成虚像。", "显微镜物镜成倒立放大实像，目镜再放大成虚像。"], [("一、自制望远镜", "焦距较长的作物镜，焦距较短的作目镜，两焦点基本重合。")], "望远镜不是把远物搬近，而是增大了眼睛的视角。", "误以为望远镜的物镜也像显微镜一样成放大实像。", "望远物镜缩实像，显微物镜放实像；两镜目镜都一样，再次放大虚像看。"),
        ],
        "items": u45_items,
        "flashcards": [
            {"id": "fc.phy.kp.plane_mirror", "kp_id": "phy.kp.plane_mirror", "front": "平面镜成像实验为何用薄玻璃板代替平面镜？", "back": "透明玻璃板既能成像又能透光，便于确定像的位置并避免重影。", "hint": "必须垂直桌面放置。"},
            {"id": "fc.phy.kp.dispersion", "kp_id": "phy.kp.dispersion", "front": "红外线和紫外线分别有什么典型应用？", "back": "红外线：遥控器、热成像仪；紫外线：验钞、杀菌消毒。", "hint": "都属于不可见光。"},
            {"id": "fc.phy.kp.lens_basics", "kp_id": "phy.kp.lens_basics", "front": "画凸透镜光路图常用哪三条特殊光线？", "back": "过光心不变；平行主轴过焦点；过焦点出射变平行。", "hint": "至少两条即可定像。"},
            {"id": "fc.phy.kp.lens_life", "kp_id": "phy.kp.lens_life", "front": "照相机、投影仪、放大镜所成像的性质分别是什么？", "back": "照相机：倒立缩小实像；投影仪：倒立放大实像；放大镜：正立放大虚像。", "hint": "虚像正立，实像倒立。"},
            {"id": "fc.phy.kp.eye_glasses", "kp_id": "phy.kp.eye_glasses", "front": "近视眼成因与矫正镜片？", "back": "晶状体折光过强像落在视网膜前，配戴凹透镜矫正。", "hint": "凹发散、凸会聚。"},
            {"id": "fc.phy.kp.telescope", "kp_id": "phy.kp.telescope", "front": "开普勒望远镜与显微镜物镜成像有什么区别？", "back": "望远镜物镜成倒立缩小实像；显微镜物镜成倒立放大实像。", "hint": "目镜都当放大镜用。"},
        ],
        "unit_exams": [
            {"id": "exam.phy.g8u4_light", "subject_id": "physics", "unit_id": "phy.u.optics", "title": "物理八上 · 第四章 光现象 单元测", "duration_min": 30,
             "item_ids": ["q.phy.opt.sl.1", "q.phy.opt.sl.4", "q.phy.opt.rf.1", "q.phy.opt.rf.4", "q.phy.opt.pm.1", "q.phy.opt.pm.4", "q.phy.opt.rx.1", "q.phy.opt.rx.4", "q.phy.opt.dc.1", "q.phy.opt.dc.4"]},
            {"id": "exam.phy.g8u5_lens", "subject_id": "physics", "unit_id": "phy.u.lens_app", "title": "物理八上 · 第五章 透镜及其应用 单元测", "duration_min": 30,
             "item_ids": ["q.phy.opt.ln.1", "q.phy.opt.ln.4", "q.phy.opt.la.1", "q.phy.opt.la.4", "q.phy.opt.li.1", "q.phy.opt.li.4", "q.phy.opt.eg.1", "q.phy.opt.eg.4", "q.phy.opt.tt.1", "q.phy.opt.tt.4"]},
        ],
    }
    write_pack("physics_g8u4_u5_optics.json", u45_pack)

    # ============================================================
    # 5. Physics G8U6 《质量与密度》 (Issue #3)
    # ============================================================
    u6_items = parse_questions(
        issues[3]["body"],
        {
            "q.phy.ms": "phy.kp.mass",
            "q.phy.de": "phy.kp.density",
            "q.phy.dm": "phy.kp.density_measure",
            "q.phy.da": "phy.kp.density_app",
        },
        "八上·第六章 质量与密度",
    )
    assert len(u6_items) >= 32, f"Expected >=32 U6 items, got {len(u6_items)}"
    u6_pack = {
        "domains": [{"id": "phy.matter", "subject_id": "physics", "name": "物质与属性", "sort": 5}],
        "units": [
            {"id": "phy.u.mass_density", "subject_id": "physics", "domain_id": "phy.matter", "title": "质量与密度", "grade": "八年级", "semester": "上学期", "sort": 6}
        ],
        "knowledge_points": [
            {"id": "phy.kp.mass", "subject_id": "physics", "domain_id": "phy.matter", "unit_id": "phy.u.mass_density", "code": "WL-1.7", "title": "质量与托盘天平", "standard_ref": "2022课标·质量测量", "literacy_tags": "物理观念,科学探究", "content_requirement": "理解质量是物体的基本属性，掌握托盘天平调平、称量与读数", "academic_requirement": "能进行 t/kg/g/mg 换算及天平异常判断", "difficulty": 1, "grade_band": "八上", "sort": 1},
            {"id": "phy.kp.density", "subject_id": "physics", "domain_id": "phy.matter", "unit_id": "phy.u.mass_density", "code": "WL-1.8", "title": "密度及其特性", "standard_ref": "2022课标·密度概念", "literacy_tags": "物理观念,科学思维", "content_requirement": "掌握 ρ = m / V 及单位换算 1 g/cm³ = 1.0×10³ kg/m³", "academic_requirement": "理解同种物质密度不变，会读 m–V 图像", "difficulty": 2, "grade_band": "八上", "sort": 2},
            {"id": "phy.kp.density_measure", "subject_id": "physics", "domain_id": "phy.matter", "unit_id": "phy.u.mass_density", "code": "WL-1.9", "title": "测量液体和固体的密度", "standard_ref": "2022课标·学生必做实验", "literacy_tags": "科学探究,物理观念", "content_requirement": "掌握量筒读数与排水法、差量法测密度并分析偏大偏小误差", "academic_requirement": "能规范设计实验顺序减少残液误差", "difficulty": 3, "grade_band": "八上", "sort": 3},
            {"id": "phy.kp.density_app", "subject_id": "physics", "domain_id": "phy.matter", "unit_id": "phy.u.mass_density", "code": "WL-1.10", "title": "密度与社会生活", "standard_ref": "2022课标·密度应用", "literacy_tags": "科学思维,应用意识", "content_requirement": "运用密度鉴别物质、判断空心/实心及解释水的反常膨胀", "academic_requirement": "能用比较法完成空心体、混合液体计算", "difficulty": 3, "grade_band": "八上", "sort": 4},
        ],
        "kp_edges": [
            {"from_kp": "phy.kp.mass", "to_kp": "phy.kp.density", "type": "prerequisite"},
            {"from_kp": "phy.kp.density", "to_kp": "phy.kp.density_measure", "type": "prerequisite"},
            {"from_kp": "phy.kp.density_measure", "to_kp": "phy.kp.density_app", "type": "prerequisite"},
        ],
        "textbook_chapters": [
            {"id": "phy.pep.g8u6", "edition_id": "phy.pep", "grade": "八年级", "semester": "上学期", "chapter_no": "第六章", "title": "质量与密度", "sort": 6, "kp_ids": ["phy.kp.mass", "phy.kp.density", "phy.kp.density_measure", "phy.kp.density_app"]},
            {"id": "phy.bnu.g8u2", "edition_id": "phy.bnu", "grade": "八年级", "semester": "上学期", "chapter_no": "第二章", "title": "物质的性质与密度", "sort": 2, "kp_ids": ["phy.kp.mass", "phy.kp.density", "phy.kp.density_measure", "phy.kp.density_app"]},
        ],
        "resources": [
            make_guide("res.phy.ms", "phy.kp.mass", "质量与托盘天平精讲", "把一块橡皮泥捏成小船、带到太空，它的形状和位置变了，但所含物质的多少——质量，一点没变。", "1 t = 1000 kg  |  1 kg = 1000 g  |  m物 = m砝码 + m游码", ["质量是物体本身的属性，不随形状、物态、位置变化。", "天平调平前游码归零，左偏右调、右偏左调。", "左物右码，读数看游码左端刻度。"], [("一、天平使用五字诀", "放（水平）、移（归零）、调（平衡）、测（左物右码）、读（砝码+游码）。")], "右盘放 50 g、10 g 砝码，游码左端对齐 2.4 g，物体质量为 62.4 g。", "称量过程中误动平衡螺母，或忘记把游码归零。", "质量属性不随变，放移调测左物右；游码左端看刻度，砝码游码相加走。"),
            make_guide("res.phy.de", "phy.kp.density", "密度及其特性精讲", "常听人问“一斤铁重还是一斤棉花重”？质量一样重，但铁的体积小得多，因为铁的密度大！", "ρ = m / V  |  1 g/cm³ = 1.0×10³ kg/m³", ["密度是物质的特性，同种物质在同态同温下密度一定。", "ρ = m/V 只是计算式，不能说“密度与质量成正比”。", "水的密度为 1.0×10³ kg/m³，冰为 0.9×10³ kg/m³。"], [("一、m–V 图像判读", "过原点倾斜直线斜率越大，代表密度越大。")], "一块铝切掉一半，质量减半、体积减半，密度依然保持 2.7 g/cm³。", "误以为物体被切去一半后密度也跟着减半。", "密度质量除体积，物质特性不随切；一克每方等于千，记住水冰最关键。"),
            make_guide("res.phy.dm", "phy.kp.density_measure", "测量液体和固体密度精讲", "直接测烧杯里全部牛奶的密度总有残液挂壁误差——先测“烧杯+总液体”，倒出一部分后再测“烧杯+剩余液体”，挂壁误差瞬间抵消！", "ρ液 = (m₁ − m₂) / V", ["测固体：先测质量 m，再用排水法测体积 V = V₂ − V₁。", "测液体：先测总质量 m₁，倒部分入量筒测 V，再测剩余质量 m₂。", "量筒读数视线与凹液面底部相平（俯大仰小）。"], [("一、误差方向速判", "如果先测体积后测质量，固体沾水使 m 偏大 → ρ 偏大。")], "若空杯测完倒出液体测 V 时杯壁挂液，V 偏小 → 计算出的 ρ 偏大。", "测固体密度时先排水后称质量，忘记擦水导致质量偏大。", "固体先称后排水，液体倒出用差值；量筒平视凹液底，俯读偏大仰偏小。"),
            make_guide("res.phy.da", "phy.kp.density_app", "密度与社会生活精讲", "冬天湖面先结冰而底层水保持 4 ℃，鱼儿得以过冬——这就是水在 0–4 ℃ 时的“反常膨胀”。", "实心体积 V实 = m / ρ  |  若 V实际 > V实 则为空心", ["密度可用于鉴别物质（如辨别金属纯度）。", "判断空心三种方法：比体积、比质量、比密度。", "水在 4 ℃ 时密度最大。"], [("一、同质换瓶问题", "同一容器装满不同液体时体积相等，可利用 V = m₁/ρ₁ = m₂/ρ₂ 求解。")], "铜球质量 89 g、体积 15 cm³（ρ铜=8.9 g/cm³），V实 = 10 cm³ < 15 cm³，故为空心且空心体积 5 cm³。", "判断空心时只看质量或密度大小而不统一比较标准。", "物质鉴别看密度，空心比较体积明；四度水密达到顶，冰面之下鱼能生。"),
        ],
        "items": u6_items,
        "flashcards": [
            {"id": "fc.phy.kp.mass", "kp_id": "phy.kp.mass", "front": "物体的质量会随形状、物态或位置改变吗？", "back": "不会，质量是物体的基本属性。", "hint": "但重力会随位置变化。"},
            {"id": "fc.phy.kp.density", "kp_id": "phy.kp.density", "front": "1 g/cm³ 等于多少 kg/m³？", "back": "1.0×10³ kg/m³。", "hint": "g/cm³ → kg/m³ 乘 1000。"},
            {"id": "fc.phy.kp.density_measure", "kp_id": "phy.kp.density_measure", "front": "测液体密度如何避免烧杯壁挂液误差？", "back": "先测总质量 m₁，倒部分入量筒测 V，再测剩余质量 m₂。", "hint": "用差值 m₁ − m₂ 算倒出的质量。"},
            {"id": "fc.phy.kp.density_app", "kp_id": "phy.kp.density_app", "front": "水在什么温度下密度最大？", "back": "4 ℃（0–4 ℃ 存在反常膨胀）。", "hint": "因此冬天湖底温度约 4 ℃。"},
        ],
        "unit_exams": [
            {"id": "exam.phy.g8u6", "subject_id": "physics", "unit_id": "phy.u.mass_density", "title": "物理八上 · 第六章 质量与密度 单元测", "duration_min": 30,
             "item_ids": ["q.phy.ms.1", "q.phy.ms.4", "q.phy.ms.7", "q.phy.de.1", "q.phy.de.4", "q.phy.de.7", "q.phy.dm.1", "q.phy.dm.4", "q.phy.dm.7", "q.phy.da.1", "q.phy.da.4", "q.phy.da.7"]},
        ],
    }
    write_pack("physics_g8u6_mass_density.json", u6_pack)

    # ============================================================
    # 6. Chinese G8 《红星照耀中国》 (Issue #8 + Follow-up Corrections!)
    # ============================================================
    rs_items = parse_questions(
        issues[8]["body"],
        {
            "q.chi.rs.lit": "chi.kp.redstar_lit",
            "q.chi.rs.fig": "chi.kp.redstar_figures",
            "q.chi.rs.evt": "chi.kp.redstar_events",
            "q.chi.rs.art": "chi.kp.redstar_art",
        },
        "八上·整本书阅读 红星照耀中国",
    )
    assert len(rs_items) >= 32, f"Expected >=32 Red Star items, got {len(rs_items)}"
    rs_pack = {
        "units": [
            {"id": "chi.u.redstar", "subject_id": "chinese", "domain_id": "chi.reading", "title": "整本书阅读：《红星照耀中国》", "grade": "八年级", "semester": "上学期", "sort": 4}
        ],
        "knowledge_points": [
            {"id": "chi.kp.redstar_lit", "subject_id": "chinese", "domain_id": "chi.reading", "unit_id": "chi.u.redstar", "code": "YW-2.2", "title": "《红星照耀中国》文学常识", "standard_ref": "整本书阅读·八上名著《红星照耀中国》（新版第二单元“怎样读红色经典作品”/旧版第三单元名著导读）", "literacy_tags": "文化自信,语言运用", "content_requirement": "掌握作者、曾用名、体裁、书名含义与两个层面的事实", "academic_requirement": "能准确作答出版背景与书名象征含义", "difficulty": 1, "grade_band": "八上", "sort": 1},
            {"id": "chi.kp.redstar_figures", "subject_id": "chinese", "domain_id": "chi.reading", "unit_id": "chi.u.redstar", "code": "YW-2.3", "title": "《红星照耀中国》人物形象", "standard_ref": "整本书阅读·八上名著《红星照耀中国》", "literacy_tags": "审美创造,文化自信", "content_requirement": "掌握毛泽东、周恩来、彭德怀、徐海东、贺龙、朱德及“红小鬼”典型事例与形象", "academic_requirement": "准确对应人物与事例，避免混淆“棉衣”与“上衣”", "difficulty": 2, "grade_band": "八上", "sort": 2},
            {"id": "chi.kp.redstar_events", "subject_id": "chinese", "domain_id": "chi.reading", "unit_id": "chi.u.redstar", "code": "YW-2.4", "title": "《红星照耀中国》重大事件与结构", "standard_ref": "整本书阅读·八上名著《红星照耀中国》", "literacy_tags": "思维能力,文化自信", "content_requirement": "梳理环状采访路线、红军长征重大节点与四步读书法", "academic_requirement": "能概括事件前后联系与精神内核", "difficulty": 2, "grade_band": "八上", "sort": 3},
            {"id": "chi.kp.redstar_art", "subject_id": "chinese", "domain_id": "chi.reading", "unit_id": "chi.u.redstar", "code": "YW-2.5", "title": "《红星照耀中国》艺术特色", "standard_ref": "整本书阅读·八上名著《红星照耀中国》", "literacy_tags": "审美创造,思维能力", "content_requirement": "理解纪实作品“用事实说话”、对话实录、正侧面描写结合与既写伟大也写平凡", "academic_requirement": "能结合选段分析纪实文学艺术手法", "difficulty": 3, "grade_band": "八上", "sort": 4},
        ],
        "kp_edges": [
            {"from_kp": "chi.kp.redstar_lit", "to_kp": "chi.kp.redstar_figures", "type": "prerequisite"},
            {"from_kp": "chi.kp.redstar_figures", "to_kp": "chi.kp.redstar_events", "type": "prerequisite"},
            {"from_kp": "chi.kp.redstar_events", "to_kp": "chi.kp.redstar_art", "type": "prerequisite"},
        ],
        "textbook_chapters": [
            {"id": "chi.tongbian.g8u2_redstar", "edition_id": "chi.tongbian", "grade": "八年级", "semester": "上学期", "chapter_no": "第二单元（整本书阅读）", "title": "《红星照耀中国》——怎样读红色经典作品", "sort": 3, "kp_ids": ["chi.kp.redstar_lit", "chi.kp.redstar_figures", "chi.kp.redstar_events", "chi.kp.redstar_art"]},
        ],
        "resources": [
            make_guide("res.chi.rs.lit", "chi.kp.redstar_lit", "《红星照耀中国》文学常识精讲",
                       "1936 年夏天，美国记者埃德加·斯诺冲破封锁进入陕北苏区实地采访四个月，向世界第一次真实展现了中国共产党和红军的风貌。",
                       "曾用名：《西行漫记》（1938 年上海复社中文版）  |  体裁：纪实作品（报告文学）",
                       ["书名含义：“红星”象征中国共产党及其领导的红色革命，“照耀中国”指必将照耀全中国。", "全书共 12 篇，写两个层面的事实：一是 1936.6–10 采访过程，二是“红色中国”的历史、现状和未来。", "教材位置：2025 新版统编语文八上第二单元整本书阅读（旧版第三单元名著导读）。"],
                       [("一、为什么叫《西行漫记》？", "1937 年 10 月英文版在伦敦首次出版；1938 年 2 月胡愈之组织上海“复社”译出中文全译本，为避开国民党查禁改名《西行漫记》。"), ("二、事实如何核实？", "斯诺与周恩来谈话后念记录核正；采访毛泽东的记录译回中文后交毛泽东本人审阅修改，体现了高度新闻真实性。")],
                       "问：《红星照耀中国》写了哪两个层面的事实？答：①1936年6月至10月采访“红色中国”的过程；②“红色中国”的历史、现状和未来。",
                       "不要把《红星照耀中国》和《西行漫记》误认为是两本不同的书。",
                       "斯诺西行纪实作，红星象征党领导；十二篇章双层实，中文译本复社印。"),
            make_guide("res.chi.rs.fig", "chi.kp.redstar_figures", "《红星照耀中国》人物形象精讲（已核验纠偏）",
                       "斯诺笔下的人物既有雄才大略，也有质朴、幽默、像普通人一样真实的一面。尤其要注意两处高频易混事例的纠偏！",
                       "毛泽东：上衣（短衫）脱给战士  |  彭德怀：棉衣披给小号手",
                       ["毛泽东：住在简陋窑洞、将自己的上衣（短衫）脱给战士穿、谈及饥荒和牺牲同志眼睛湿润。", "彭德怀：把棉衣披在坐在身旁的小号手身上；坦率直爽、爱护部下。", "周恩来：第一次见面用英语打招呼，为斯诺拟定为期 92 天的采访计划；头脑冷静、平易近人。", "徐海东：“红色窑工”，骑马失事撞树磕掉两颗门牙，阶级意识最强。", "红小鬼：查路条“即使你是朱德司令，我们也不管”体现忠于职守；嫌喊“喂”要求称“同志”，以及小通讯员向季邦请斯诺勿写错名字，体现自尊心。"],
                       [("一、关键纠偏：棉衣 vs 上衣", "原著《彭德怀印象》明确写道：彭德怀已脱下棉衣披在身边的小号手身上！毛泽东对应的是把自己的上衣（短衫）脱给战士穿，答题务必不要张冠李戴。"), ("二、贺龙“菜刀”表述", "董乐山译本原文侧重“用一把菜刀在湖南建立苏区”（由李长林转述），民间通称“两把菜刀闹革命”。")],
                       "中考题：“他为我开列了为时共需九十二天的旅程中的各个项目”，对应人物是周恩来，斯诺评价他为“书生出身的造反者”。",
                       "不要把“把棉衣披给小号手”误写到毛泽东名下（那是彭德怀的事例）。",
                       "毛脱短衫彭披棉，周定九十二天程；窑工徐海东掉牙，路条小鬼忠职守。",
                       table=(["人物", "核验后典型事例", "核心性格/标签"],
                              [["毛泽东", "简陋窑洞、脱上衣（短衫）给战士穿、彻夜长谈", "质朴无华、精力过人、关爱战士"],
                               ["彭德怀", "把棉衣披在小号手身上、直爽乐观", "率直活泼、爱护部下、善于作战"],
                               ["周恩来", "用英语打招呼、拟定 92 天采访计划、揽着红小鬼散步", "平易近人、头脑冷静、书生造反者"],
                               ["徐海东", "窑工出身、磕掉两颗门牙、负伤八次仍坚定", "红色窑工、阶级意识最强"],
                               ["红小鬼", "查路条一视同仁；向季邦请勿写错名字", "忠于职守、有自尊心、朝气蓬勃"]])),
            make_guide("res.chi.rs.evt", "chi.kp.redstar_events", "《红星照耀中国》重大事件与读书法",
                       "全书按第一人称、时间顺序记录见闻，形成“白区（西安）→ 红区（保安）→ 红军前线 → 回到保安 → 回到西安”的环状结构。",
                       "四步读书法：读序言目录 → 梳线索 → 辨立场 → 获启迪",
                       ["核心历史节点：长征（飞夺泸定桥、过雪山草地）、西安事变背景。", "阅读纪实作品先抓“真实发生的时间、地点、人物、因果”。", "飞夺泸定桥选段：正面动作描写与汹涌江水、敌方火力侧面烘托结合。"],
                       [("一、教材“四步读书法”", "①利用序言、目录获整体印象；②梳理事实前因后果与发展线索；③分辨筛选的事实与作者评论，体会立场倾向；④获得启迪指导学习生活。")],
                       "用“飞夺泸定桥”说明红军精神：绝境中大无畏的牺牲精神和钢铁意志。",
                       "分析纪实作品时不能用虚构小说的“纯想象情节”去套用。",
                       "白区保安前线环，四步读书抓事实；前因后果立场清，汲取精神启今生。"),
            make_guide("res.chi.rs.art", "chi.kp.redstar_art", "《红星照耀中国》艺术特色精讲",
                       "为什么一本外国人写的新闻采访能感动几代中国读者？秘诀在于“用事实说话”的克制与温度。",
                       "用事实说话  |  对话实录  |  正侧面结合  |  立体真实",
                       ["大量引用人物原话与独白实录，增强现场感与可信度。", "既写伟人崇高信仰，也写质朴幽默的平凡一面（拒绝脸谱化）。", "严谨标明“据他们说”“他告诉我”，区分直接采访与间接转述（如朱德未直接见面、贺龙由李长林讲述）。"],
                       [("一、客观与倾向统一", "斯诺以西方记者视角保持客观，但对真实看见的廉洁、团结与信念自然流露出敬佩。")],
                       "赏析选段时紧扣：真实细节 + 动作/神态/环境烘托 + 标明信息来源的新闻操守。",
                       "忽视间接转述与亲历采访的区别。",
                       "事实说话对话真，伟人平凡两相映；正侧烘托有温度，来源标清见操守。"),
        ],
        "items": rs_items,
        "flashcards": [
            {"id": "fc.chi.kp.redstar_lit", "kp_id": "chi.kp.redstar_lit", "front": "《红星照耀中国》曾用名及两个层面的事实？", "back": "《西行漫记》；①1936.6–10采访过程；②“红色中国”的历史、现状和未来。", "hint": "1938年上海复社出版中文版。"},
            {"id": "fc.chi.kp.redstar_figures", "kp_id": "chi.kp.redstar_figures", "front": "把棉衣披在小号手身上的是哪位领导人？", "back": "彭德怀（毛泽东对应把上衣/短衫脱给战士穿）。", "hint": "原著《彭德怀印象》明确记载。"},
            {"id": "fc.chi.kp.redstar_events", "kp_id": "chi.kp.redstar_events", "front": "周恩来为斯诺拟定的采访计划持续多少天？", "back": "92 天。", "hint": "2022齐齐哈尔中考真题考过。"},
            {"id": "fc.chi.kp.redstar_art", "kp_id": "chi.kp.redstar_art", "front": "纪实作品最核心的写作原则是什么？", "back": "用事实说话，区分直接采访与间接转述，既写伟大也写平凡。", "hint": "杜绝脸谱化。"},
        ],
        "unit_exams": [
            {"id": "exam.chi.g8_redstar", "subject_id": "chinese", "unit_id": "chi.u.redstar", "title": "八上语文 · 《红星照耀中国》核心考点测评", "duration_min": 20,
             "item_ids": ["q.chi.rs.lit.1", "q.chi.rs.lit.2", "q.chi.rs.lit.5", "q.chi.rs.fig.1", "q.chi.rs.fig.4", "q.chi.rs.fig.7", "q.chi.rs.evt.1", "q.chi.rs.evt.4", "q.chi.rs.art.1", "q.chi.rs.art.5"]},
        ],
    }
    write_pack("chinese_g8_redstar.json", rs_pack)

    # ============================================================
    # 7. Chinese G8 《红岩》 (Issue #9 — 2025新版八上第四单元)
    # ============================================================
    hy_body = issues[9]["body"]
    hy_items = parse_questions(
        hy_body,
        {
            "q.chi.hy.bg": "chi.kp.hy_author_bg",
            "q.chi.hy.pl": "chi.kp.hy_plots",
            "q.chi.hy.ch": "chi.kp.hy_characters",
            "q.chi.hy.th": "chi.kp.hy_theme_skills",
        },
        "八上·第四单元整本书阅读 红岩",
    )
    assert len(hy_items) >= 32, f"Expected >=32 Hongyan items, got {len(hy_items)}"
    hy_json_blocks = re.findall(r"```json\s*([\s\S]*?)```", hy_body)
    hy_exam = json.loads(hy_json_blocks[0])
    hy_res_payloads = [json.loads(b) for b in hy_json_blocks[1:5]]
    for p in hy_res_payloads:
        p["pitfall"] = clean_pitfall(p.get("pitfall", ""))
        p["memoryTip"] = p.get("memoryTip") or "坚定信仰如磐石，坚贞不屈铸红岩。"

    hy_pack = {
        "units": [
            {"id": "chi.u.hongyan", "subject_id": "chinese", "domain_id": "chi.reading", "title": "整本书阅读：《红岩》", "grade": "八年级", "semester": "上学期", "sort": 5}
        ],
        "knowledge_points": [
            {"id": "chi.kp.hy_author_bg", "subject_id": "chinese", "domain_id": "chi.reading", "unit_id": "chi.u.hongyan", "code": "YW-2.6", "title": "《红岩》文学常识与背景", "standard_ref": "2025新版统编语文八上·第四单元整本书阅读《红岩》", "literacy_tags": "文化自信,语言运用", "content_requirement": "掌握作者罗广斌与杨益言、1961年出版、1948–1949重庆解放前夕背景及体裁", "academic_requirement": "能准确区分《红岩》长篇小说与《红星照耀中国》纪实作品", "difficulty": 1, "grade_band": "八上", "sort": 1},
            {"id": "chi.kp.hy_plots", "subject_id": "chinese", "domain_id": "chi.reading", "unit_id": "chi.u.hongyan", "code": "YW-2.7", "title": "《红岩》高频经典情节", "standard_ref": "2025新版统编语文八上·第四单元整本书阅读《红岩》", "literacy_tags": "思维能力,文化自信", "content_requirement": "掌握绣红旗、许云峰智斗徐鹏飞与挖通道、成岗办《挺进报》、华子良送情报等", "academic_requirement": "能概括经典情节并说明其对表现主题的作用", "difficulty": 2, "grade_band": "八上", "sort": 2},
            {"id": "chi.kp.hy_characters", "subject_id": "chinese", "domain_id": "chi.reading", "unit_id": "chi.u.hongyan", "code": "YW-2.8", "title": "《红岩》人物—事件—品质", "standard_ref": "2025新版统编语文八上·第四单元整本书阅读《红岩》", "literacy_tags": "审美创造,文化自信", "content_requirement": "准确对应江姐、许云峰、成岗、华子良、小萝卜头、双枪老太婆与叛徒甫志高", "academic_requirement": "能结合具体事件分析英雄群像与反面对比", "difficulty": 2, "grade_band": "八上", "sort": 3},
            {"id": "chi.kp.hy_theme_skills", "subject_id": "chinese", "domain_id": "chi.reading", "unit_id": "chi.u.hongyan", "code": "YW-2.9", "title": "红岩精神与主观题公式", "standard_ref": "2025新版统编语文八上·第四单元整本书阅读《红岩》", "literacy_tags": "思维能力,审美创造", "content_requirement": "理解红岩精神内涵、标题象征、对比衬托与“情节+品质+精神+联系现实”答题模板", "academic_requirement": "能规范完成名著阅读主观赏析题", "difficulty": 3, "grade_band": "八上", "sort": 4},
        ],
        "kp_edges": [
            {"from_kp": "chi.kp.hy_author_bg", "to_kp": "chi.kp.hy_plots", "type": "prerequisite"},
            {"from_kp": "chi.kp.hy_plots", "to_kp": "chi.kp.hy_characters", "type": "prerequisite"},
            {"from_kp": "chi.kp.hy_characters", "to_kp": "chi.kp.hy_theme_skills", "type": "prerequisite"},
        ],
        "textbook_chapters": [
            {"id": "chi.tongbian.g8u4_hongyan", "edition_id": "chi.tongbian", "grade": "八年级", "semester": "上学期", "chapter_no": "第四单元（整本书阅读）", "title": "《红岩》", "sort": 5, "kp_ids": ["chi.kp.hy_author_bg", "chi.kp.hy_plots", "chi.kp.hy_characters", "chi.kp.hy_theme_skills"]},
        ],
        "resources": [
            {"id": "res.chi.hy.bg", "kp_id": "chi.kp.hy_author_bg", "type": "guide", "title": "《红岩》文学常识与创作背景", "payload": hy_res_payloads[0]},
            {"id": "res.chi.hy.pl", "kp_id": "chi.kp.hy_plots", "type": "guide", "title": "《红岩》高频经典情节", "payload": hy_res_payloads[1]},
            {"id": "res.chi.hy.ch", "kp_id": "chi.kp.hy_characters", "type": "guide", "title": "《红岩》人物—事件—品质对照", "payload": hy_res_payloads[2]},
            {"id": "res.chi.hy.th", "kp_id": "chi.kp.hy_theme_skills", "type": "guide", "title": "红岩精神与主观题公式", "payload": hy_res_payloads[3]},
        ],
        "items": hy_items,
        "flashcards": [
            {"id": "fc.chi.hy.1", "kp_id": "chi.kp.hy_author_bg", "front": "《红岩》的作者与首版年份？", "back": "罗广斌、杨益言合著，1961 年出版。", "hint": "二人均为白公馆/渣滓洞幸存者。"},
            {"id": "fc.chi.hy.2", "kp_id": "chi.kp.hy_author_bg", "front": "《红岩》与《红星照耀中国》体裁有何不同？", "back": "《红岩》是长篇小说（文学创作）；《红星照耀中国》是纪实作品。", "hint": "切忌把二者体裁混写。"},
            {"id": "fc.chi.hy.3", "kp_id": "chi.kp.hy_author_bg", "front": "《红岩》主要历史背景与核心集中营？", "back": "1948–1949 年重庆解放前夕；渣滓洞、白公馆。", "hint": "红岩村是中共南方局所在地。"},
            {"id": "fc.chi.hy.4", "kp_id": "chi.kp.hy_plots", "front": "江姐在渣滓洞最震撼人心的群体情节是什么？", "back": "狱中绣红旗（迎接新中国解放）。", "hint": "体现革命乐观主义精神。"},
            {"id": "fc.chi.hy.5", "kp_id": "chi.kp.hy_plots", "front": "许云峰在地牢中留下了什么重要贡献？", "back": "用双手和铁镣抠出秘密通道，为战友越狱留下希望。", "hint": "最后从容赴死。"},
            {"id": "fc.chi.hy.6", "kp_id": "chi.kp.hy_plots", "front": "成岗被捕前负责哪份地下刊物？", "back": "《挺进报》（被捕后写出《我的“自白”书》）。", "hint": "宣传党的主张、瓦解敌人。"},
            {"id": "fc.chi.hy.7", "kp_id": "chi.kp.hy_characters", "front": "“竹签子是竹做的，共产党员的意志是钢铁”出自谁？", "back": "江姐（江雪琴）。", "hint": "面对酷刑坚贞不屈。"},
            {"id": "fc.chi.hy.8", "kp_id": "chi.kp.hy_characters", "front": "忍辱负重“装疯”十余年传递情报的地下党员是谁？", "back": "华子良。", "hint": "深谋远虑、甘于奉献。"},
            {"id": "fc.chi.hy.9", "kp_id": "chi.kp.hy_characters", "front": "被称作“小萝卜头”的最小烈士本名叫什么？", "back": "宋振中（渴望自由与上学，机智传递消息）。", "hint": "8 个月大随父母入狱。"},
            {"id": "fc.chi.hy.10", "kp_id": "chi.kp.hy_characters", "front": "小说中出卖同志、与江姐等人形成鲜明对比的叛徒是谁？", "back": "甫志高。", "hint": "贪生怕死、背叛信仰。"},
            {"id": "fc.chi.hy.11", "kp_id": "chi.kp.hy_theme_skills", "front": "书名《红岩》有什么象征含义？", "back": "“红”象征革命与鲜血，“岩”象征坚不可摧的信仰与意志。", "hint": "源自重庆红岩村。"},
            {"id": "fc.chi.hy.12", "kp_id": "chi.kp.hy_theme_skills", "front": "名著阅读主观题推荐哪四步作答？", "back": "复述关键情节 + 概括人物品质 + 点明红岩精神 + 联系自身/现实。", "hint": "有据可依、扣紧文本。"},
        ],
        "unit_exams": [
            {
                "id": hy_exam["id"],
                "subject_id": hy_exam["subject_id"],
                "unit_id": hy_exam["unit_id"],
                "title": hy_exam["title"],
                "duration_min": hy_exam["duration_min"],
                "item_ids": json.loads(hy_exam["item_ids_json"]),
            }
        ],
        "extra_masterpieces": [
            {
                "title": "《红岩》",
                "author": "罗广斌、杨益言",
                "grade": "八上",
                "summary": "长篇小说：1948—1949年重庆解放前夕，地下党人与狱中志士在渣滓洞、白公馆与国民党反动派殊死搏斗。",
                "characters": ["江姐", "许云峰", "成岗", "华子良", "小萝卜头", "双枪老太婆"],
                "theme": "红岩精神：坚定信仰、坚贞不屈、舍生取义、革命乐观",
            }
        ],
    }
    write_pack("chinese_g8_hongyan.json", hy_pack)


if __name__ == "__main__":
    main()
