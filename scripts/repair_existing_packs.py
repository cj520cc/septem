#!/usr/bin/env python3
"""
One-shot repair script for existing modular content packs:
1. Fixes 21 misaligned answer keys in chinese_g8_hongyan.json so every item's
   answer matches its correct option and explanation.
2. Rewrites option-letter (A/B/C/D) references in explanations to quote option
   content directly, making them invariant under deterministic option shuffling.
3. Cleans stray LaTeX artifacts (\\frac, \\pi, ≤ft, ^℃, _{...}, \\bar) and cross-question refs.
"""
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PACKS_DIR = os.path.join(ROOT, "scripts", "content_packs")

HONGYAN_FIXES = {
    "q.chi.hy.bg.5": 2,
    "q.chi.hy.bg.6": 0,
    "q.chi.hy.bg.7": 0,
    "q.chi.hy.bg.8": 1,
    "q.chi.hy.pl.1": 0,
    "q.chi.hy.pl.2": 1,
    "q.chi.hy.pl.3": 0,
    "q.chi.hy.pl.4": 1,
    "q.chi.hy.pl.6": 0,
    "q.chi.hy.pl.8": 3,
    "q.chi.hy.ch.2": 2,
    "q.chi.hy.ch.4": 0,
    "q.chi.hy.ch.5": 0,
    "q.chi.hy.ch.8": 2,
    "q.chi.hy.th.1": 0,
    "q.chi.hy.th.2": 2,
    "q.chi.hy.th.4": 1,
    "q.chi.hy.th.5": 0,
    "q.chi.hy.th.6": 2,
    "q.chi.hy.th.7": 0,
    "q.chi.hy.th.8": 0,
}

EXPLANATION_REPLACEMENTS = {
    "q.chi.hy.pl.8": (
        "“革命者已完全脱离监禁、公开庆祝”明显违背文本：两处情节均发生在戒备森严的秘密监狱之内，"
        "是在镣铐与高压统治下秘密或公开争得的特殊斗争，恰恰反衬出监狱之黑暗与革命者之乐观坚定。"
    ),
    "q.phy.mot.md.5": (
        "题目条件是“以乙车为参照物，甲车位置向东变化”。若甲车相对地面静止而乙车向东开动，"
        "则乙车位置向东远离甲车，反过来以乙车为参照物（假定乙不动）应是甲车“向西”运动，"
        "与题干“向东”矛盾，故“甲车静止在原地，乙车向东开动”不可能。"
        "其余三种情况（甲动乙静、甲乙同向但甲更快、甲东乙西）中，甲车相对乙车均向东运动。"
    ),
    "q.phy.snd.pp.1": (
        "声音是由物体振动产生的，一切发声体都在振动，振动停止，发声停止。"
        "“一定听到”是错误的——若频率在 20 Hz～20000 Hz 之外、振幅过小或缺少传声介质，振动发声后人耳也听不到；"
        "“立刻消失”也是错误的——发声停止只是不再产生新的声波，已发出的声波仍会在介质中继续传播（例如回声）。"
    ),
    "q.phy.de.5": (
        "水和冰是同种物质但状态不同，密度不同（故“冰和水密度相同”错）；"
        "冰和蜡密度都是 0.9×10³ kg/m³，说明不同物质密度也可能相同（故“不同物质密度一定不同”错）；"
        "质量相等时由 V=m/ρ 知密度小的冰体积更大（故“冰的体积比水小”错）。"
    ),
    "q.phy.mot.sp.4": (
        "先把时间统一为小时（或把速度换成 m/s）：t=10 min=10/60 h=1/6 h，"
        "由 s=vt=72 km/h×(1/6 h)=12 km。另一算法：v=72 km/h=20 m/s，t=10 min=600 s，"
        "s=20 m/s×600 s=12000 m=12 km。"
    ),
    "q.phy.mot.sp.6": (
        "必须分别算出两段时间再用总路程除以总时间：前半段时间 t₁=1200 m/4 m/s=300 s，"
        "后半段时间 t₂=1200 m/6 m/s=200 s，总时间 t=500 s。全程平均速度 v=s总/t总=2400 m/500 s=4.8 m/s。"
        "注意两段路程相等但用时不等（300 s ≠ 200 s），不能直接把 4 和 6 取算术平均得 5.0 m/s。"
    ),
    "q.phy.mot.sp.7": (
        "第一段路程 s₁=v₁t₁=4×15=60 m，第二段路程 s₂=v₂t₂=6×20=120 m，总路程 s总=180 m。"
        "全程总时间要包含中途休息的 10 s：t总=15+10+20=45 s。故全程平均速度 v=180 m/45 s=4 m/s。"
        "若漏掉休息的 10 s（按 35 s 算）或直接把速度取平均（5 m/s）都是错误的。"
    ),
    "q.phy.mot.sp.8": (
        "火车完全通过大桥，车头从桥头走到桥尾只走了 1600 m，但此时车尾还在桥上距桥尾 200 m 处；"
        "要让车尾也离开桥尾，火车还需再走一个车身长 200 m。故火车走的路程 s=s桥+s车=1600+200=1800 m。"
        "速度 v=72 km/h=72÷3.6=20 m/s，所需时间 t=s/v=1800 m/20 m/s=90 s。"
    ),
    "q.phy.mot.av.8": (
        "区间测速原理就是平均速度 v=s/t。已知 s=36 km，t=20 min=20/60 h=1/3 h，"
        "故区间平均速度 v=36 km/(1/3 h)=108 km/h>100 km/h，属于区间平均速度超速。"
        "起点与终点的瞬时速度（表显速度）不能直接取平均作为区间平均速度（102.5 是典型错法），"
        "终点速度 95 km/h 也不能抵消全程偏快的平均快慢。"
    ),
    "q.phy.da.4": (
        "体积 V=π(d/2)²·l=3.14×(0.05 m)²×2.5 m=0.019625 m³（若取 π 精确值为 0.01963 m³）。"
        "质量 m=ρV=2.7×10³×0.019625=52.99 kg≈53 kg。（注：若中间步骤先把 V 四舍五入成 0.02 m³ 会得到 54 kg，"
        "属于过早取近似造成的偏差，故计算时应保留精确中间值。）"
    ),
    "q.phy.da.6": (
        "设每种液体质量均为 m，则总体积 V总=m/2+m/4=3m/4（单位：cm³，m 取 g）。"
        "平均密度 ρ平均=2m/(3m/4)=8/3≈2.67 g/cm³。（注意：若是“等体积”混合，平均密度才是算术平均值 3 g/cm³。）"
    ),
}


def clean_stray(s: str) -> str:
    s = s.replace("\\pi", "π").replace("≤ft(", "(").replace(" ^℃", " ℃").replace("^℃", "℃")
    s = s.replace("s_{总}", "s总").replace("t_{总}", "t总").replace("s_{桥}", "s桥").replace("s_{车}", "s车")
    s = s.replace("\\barρ", "ρ平均")
    s = s.replace("第 5 题中的空心铁球", "一个空心铁球")
    return s


def main():
    fixed_answers = 0
    fixed_exps = 0
    fixed_latex = 0

    for fname in sorted(os.listdir(PACKS_DIR)):
        if not fname.endswith(".json") or fname == "visual_learning_pilots.json":
            continue
        path = os.path.join(PACKS_DIR, fname)
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
        items = data.get("items")
        if not items:
            continue
        changed = False
        for q in items:
            qid = q["id"]
            if fname == "chinese_g8_hongyan.json" and qid in HONGYAN_FIXES:
                target_idx = HONGYAN_FIXES[qid]
                new_ans = q["options"][target_idx]
                if q["answer"] != new_ans:
                    q["answer"] = new_ans
                    fixed_answers += 1
                    changed = True
            if qid in EXPLANATION_REPLACEMENTS:
                if q["explanation"] != EXPLANATION_REPLACEMENTS[qid]:
                    q["explanation"] = EXPLANATION_REPLACEMENTS[qid]
                    fixed_exps += 1
                    changed = True
            for field in ("stem", "explanation", "pitfall"):
                cleaned = clean_stray(q[field])
                if cleaned != q[field]:
                    q[field] = cleaned
                    fixed_latex += 1
                    changed = True
            new_opts = [clean_stray(o) for o in q["options"]]
            if new_opts != q["options"]:
                q["options"] = new_opts
                fixed_latex += 1
                changed = True
            new_ans = clean_stray(q["answer"])
            if new_ans != q["answer"]:
                q["answer"] = new_ans
                fixed_latex += 1
                changed = True
            assert q["answer"] in q["options"], f"{qid}: answer not in options after repair"

        if changed:
            with open(path, "w", encoding="utf-8") as f:
                json.dump(data, f, ensure_ascii=False, indent=2)
            print(f"PATCHED {fname}")

    print(f"REPAIR DONE: fixed_answers={fixed_answers}, fixed_exps={fixed_exps}, fixed_latex_fields={fixed_latex}")

    # Verify zero stray artifacts remain across all content pack JSONs
    bad = []
    for fname in sorted(os.listdir(PACKS_DIR)):
        if not fname.endswith(".json") or fname == "visual_learning_pilots.json":
            continue
        with open(os.path.join(PACKS_DIR, fname), encoding="utf-8") as f:
            data = json.load(f)
        for q in data.get("items", []):
            blob = " | ".join([q["stem"], " ".join(q["options"]), q["answer"], q["explanation"], q["pitfall"]])
            if "\\" in blob or "≤ft" in blob or "^℃" in blob or "_{" in blob or "^{" in blob:
                bad.append((fname, q["id"], blob[:120]))
    assert not bad, f"Stray LaTeX artifacts still remain: {bad}"
    print("VERIFIED: 0 stray LaTeX artifacts in content packs.")


if __name__ == "__main__":
    main()
