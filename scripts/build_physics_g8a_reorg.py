#!/usr/bin/env python3
"""Generate scripts/content_packs/zz_physics_g8a_reorg.json for Issue #11.

Reorders Physics strictly to PEP Grade 8 Vol.1 (绪言 + Ch.1–Ch.6),
reversibly archives G8B/G9 physics & out-of-syllabus items/experiments,
adds 绪言 (phy.kp.science_intro) + guide + flashcard + 5 items (incl. Lv.4),
and attaches 31 visual lessons covering all 29 active G8A physics KPs.
"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_PATH = os.path.join(ROOT, "scripts", "content_packs", "zz_physics_g8a_reorg.json")

pack = {
    "domains": [
        {"id": "phy.intro", "subject_id": "physics", "name": "科学探索与方法", "sort": 0}
    ],
    "units": [
        {
            "id": "phy.u.intro",
            "subject_id": "physics",
            "domain_id": "phy.intro",
            "title": "绪言 开启科学探索之旅",
            "grade": "八年级",
            "semester": "上学期",
            "sort": 0,
        }
    ],
    "unit_overrides": [
        {"id": "phy.u.intro", "subject_id": "physics", "domain_id": "phy.intro", "title": "绪言 开启科学探索之旅", "grade": "八年级", "semester": "上学期", "sort": 0, "is_archived": 0},
        {"id": "phy.u.mech_motion", "subject_id": "physics", "domain_id": "phy.mech", "title": "机械运动", "grade": "八年级", "semester": "上学期", "sort": 1, "is_archived": 0},
        {"id": "phy.u.sound", "subject_id": "physics", "domain_id": "phy.mech", "title": "声现象", "grade": "八年级", "semester": "上学期", "sort": 2, "is_archived": 0},
        {"id": "phy.u.phase_change", "subject_id": "physics", "domain_id": "phy.thermal", "title": "物态变化", "grade": "八年级", "semester": "上学期", "sort": 3, "is_archived": 0},
        {"id": "phy.u.optics", "subject_id": "physics", "domain_id": "phy.optics", "title": "光现象", "grade": "八年级", "semester": "上学期", "sort": 4, "is_archived": 0},
        {"id": "phy.u.lens_app", "subject_id": "physics", "domain_id": "phy.optics", "title": "透镜及其应用", "grade": "八年级", "semester": "上学期", "sort": 5, "is_archived": 0},
        {"id": "phy.u.mass_density", "subject_id": "physics", "domain_id": "phy.matter", "title": "质量与密度", "grade": "八年级", "semester": "上学期", "sort": 6, "is_archived": 0},
        {"id": "phy.u.pressure", "subject_id": "physics", "domain_id": "phy.mech", "title": "压强与浮力", "grade": "八年级", "semester": "下学期", "sort": 91, "is_archived": 1},
        {"id": "phy.u.machines", "subject_id": "physics", "domain_id": "phy.mech", "title": "简单机械与效率", "grade": "八年级", "semester": "下学期", "sort": 92, "is_archived": 1},
        {"id": "phy.u.elec", "subject_id": "physics", "domain_id": "phy.elec", "title": "欧姆定律与电功率", "grade": "九年级", "semester": "全一册", "sort": 93, "is_archived": 1},
    ],
    "knowledge_points": [
        {
            "id": "phy.kp.science_intro",
            "subject_id": "physics",
            "domain_id": "phy.intro",
            "unit_id": "phy.u.intro",
            "code": "WL-0.1",
            "title": "开启科学探索之旅",
            "standard_ref": "2022课标·科学探究与科学态度",
            "literacy_tags": "科学探究,科学态度与责任",
            "content_requirement": "通过有趣演示感受声、光、热、力、电现象，了解观察、实验与科学探究的基本环节",
            "academic_requirement": "能区分观察、猜想、实验检验与得出结论，初步体会控制变量法与物理学习方法",
            "difficulty": 1,
            "grade_band": "八上",
            "sort": 1,
        }
    ],
    "kp_overrides": [
        # 绪言
        {"id": "phy.kp.science_intro", "unit_id": "phy.u.intro", "code": "WL-0.1", "title": "开启科学探索之旅", "sort": 1, "is_archived": 0},
        # Ch.1 机械运动
        {"id": "phy.kp.length_time", "unit_id": "phy.u.mech_motion", "code": "WL-1.1", "title": "长度和时间的测量", "sort": 1, "is_archived": 0},
        {"id": "phy.kp.motion_desc", "unit_id": "phy.u.mech_motion", "code": "WL-1.2", "title": "运动的描述", "sort": 2, "is_archived": 0},
        {"id": "phy.kp.speed", "unit_id": "phy.u.mech_motion", "code": "WL-1.3", "title": "运动的快慢", "sort": 3, "is_archived": 0},
        {"id": "phy.kp.avg_speed_exp", "unit_id": "phy.u.mech_motion", "code": "WL-1.4", "title": "速度的测量（测量平均速度）", "sort": 4, "is_archived": 0},
        # Ch.2 声现象
        {"id": "phy.kp.sound_prod_prop", "unit_id": "phy.u.sound", "code": "WL-2.1", "title": "声音的产生与传播", "sort": 1, "is_archived": 0},
        {"id": "phy.kp.sound_traits", "unit_id": "phy.u.sound", "code": "WL-2.2", "title": "声音的特性", "sort": 2, "is_archived": 0},
        {"id": "phy.kp.sound_use", "unit_id": "phy.u.sound", "code": "WL-2.3", "title": "声的利用", "sort": 3, "is_archived": 0},
        {"id": "phy.kp.noise_ctrl", "unit_id": "phy.u.sound", "code": "WL-2.4", "title": "噪声的危害和控制", "sort": 4, "is_archived": 0},
        {"id": "phy.kp.soundproof_practice", "unit_id": "phy.u.sound", "code": "WL-2.5", "title": "跨学科实践：制作隔音房间模型", "sort": 5, "is_archived": 0},
        # Ch.3 物态变化
        {"id": "phy.kp.temperature", "unit_id": "phy.u.phase_change", "code": "WL-3.1", "title": "温度与温度计", "sort": 1, "is_archived": 0},
        {"id": "phy.kp.melting", "unit_id": "phy.u.phase_change", "code": "WL-3.2", "title": "熔化和凝固", "sort": 2, "is_archived": 0},
        {"id": "phy.kp.vaporization", "unit_id": "phy.u.phase_change", "code": "WL-3.3", "title": "汽化和液化", "sort": 3, "is_archived": 0},
        {"id": "phy.kp.sublimation", "unit_id": "phy.u.phase_change", "code": "WL-3.4", "title": "升华和凝华", "sort": 4, "is_archived": 0},
        {"id": "phy.kp.phase_practice", "unit_id": "phy.u.phase_change", "code": "WL-3.5", "title": "跨学科实践：厨房中的物态变化与水循环", "sort": 5, "is_archived": 0},
        # Ch.4 光现象
        {"id": "phy.kp.light_straight", "unit_id": "phy.u.optics", "code": "WL-4.1", "title": "光的直线传播", "sort": 1, "is_archived": 0},
        {"id": "phy.kp.reflection", "unit_id": "phy.u.optics", "code": "WL-4.2", "title": "光的反射", "sort": 2, "is_archived": 0},
        {"id": "phy.kp.plane_mirror", "unit_id": "phy.u.optics", "code": "WL-4.3", "title": "平面镜成像", "sort": 3, "is_archived": 0},
        {"id": "phy.kp.refraction", "unit_id": "phy.u.optics", "code": "WL-4.4", "title": "光的折射", "sort": 4, "is_archived": 0},
        {"id": "phy.kp.dispersion", "unit_id": "phy.u.optics", "code": "WL-4.5", "title": "光的色散", "sort": 5, "is_archived": 0},
        # Ch.5 透镜及其应用 (关键修复：phy.kp.lens 迁入 phy.u.lens_app, sort=3)
        {"id": "phy.kp.lens_basics", "unit_id": "phy.u.lens_app", "code": "WL-5.1", "title": "透镜", "sort": 1, "is_archived": 0},
        {"id": "phy.kp.lens_life", "unit_id": "phy.u.lens_app", "code": "WL-5.2", "title": "生活中的透镜", "sort": 2, "is_archived": 0},
        {"id": "phy.kp.lens", "unit_id": "phy.u.lens_app", "code": "WL-5.3", "title": "凸透镜成像的规律", "sort": 3, "is_archived": 0},
        {"id": "phy.kp.eye_glasses", "unit_id": "phy.u.lens_app", "code": "WL-5.4", "title": "眼睛和眼镜", "sort": 4, "is_archived": 0},
        {"id": "phy.kp.telescope", "unit_id": "phy.u.lens_app", "code": "WL-5.5", "title": "显微镜和望远镜（跨学科实践：制作望远镜）", "sort": 5, "is_archived": 0},
        # Ch.6 质量与密度
        {"id": "phy.kp.mass", "unit_id": "phy.u.mass_density", "code": "WL-6.1", "title": "质量与托盘天平", "sort": 1, "is_archived": 0},
        {"id": "phy.kp.density", "unit_id": "phy.u.mass_density", "code": "WL-6.2", "title": "密度及其特性", "sort": 2, "is_archived": 0},
        {"id": "phy.kp.density_measure", "unit_id": "phy.u.mass_density", "code": "WL-6.3", "title": "测量液体和固体的密度", "sort": 3, "is_archived": 0},
        {"id": "phy.kp.density_app", "unit_id": "phy.u.mass_density", "code": "WL-6.4", "title": "密度的应用（密度与社会生活）", "sort": 4, "is_archived": 0},
        # Archived G8B/G9
        {"id": "phy.kp.pressure", "unit_id": "phy.u.pressure", "code": "WL-9.1", "title": "压强", "sort": 91, "is_archived": 1},
        {"id": "phy.kp.buoyancy", "unit_id": "phy.u.pressure", "code": "WL-10.1", "title": "浮力与阿基米德原理", "sort": 92, "is_archived": 1},
        {"id": "phy.kp.lever_pulley", "unit_id": "phy.u.machines", "code": "WL-12.1", "title": "杠杆与滑轮组", "sort": 93, "is_archived": 1},
        {"id": "phy.kp.ohm_power", "unit_id": "phy.u.elec", "code": "WL-17.1", "title": "欧姆定律与电功率", "sort": 94, "is_archived": 1},
    ],
    "kp_edges": [
        {"from_kp": "phy.kp.science_intro", "to_kp": "phy.kp.length_time", "type": "prerequisite"},
        {"from_kp": "phy.kp.science_intro", "to_kp": "phy.kp.motion_desc", "type": "prerequisite"},
    ],
    "chapter_overrides": [
        # 人教版八上 (sort 0..6 严格对齐教材)
        {
            "id": "phy.pep.g8u0", "edition_id": "phy.pep", "grade": "八年级", "semester": "上学期",
            "chapter_no": "绪言", "title": "开启科学探索之旅", "sort": 0, "is_archived": 0,
            "kp_ids": ["phy.kp.science_intro"],
        },
        {
            "id": "phy.pep.g8u1", "edition_id": "phy.pep", "grade": "八年级", "semester": "上学期",
            "chapter_no": "第一章", "title": "机械运动", "sort": 1, "is_archived": 0,
            "kp_ids": ["phy.kp.length_time", "phy.kp.motion_desc", "phy.kp.speed", "phy.kp.avg_speed_exp"],
        },
        {
            "id": "phy.pep.g8u2", "edition_id": "phy.pep", "grade": "八年级", "semester": "上学期",
            "chapter_no": "第二章", "title": "声现象", "sort": 2, "is_archived": 0,
            "kp_ids": ["phy.kp.sound_prod_prop", "phy.kp.sound_traits", "phy.kp.sound_use", "phy.kp.noise_ctrl", "phy.kp.soundproof_practice"],
        },
        {
            "id": "phy.pep.g8u3", "edition_id": "phy.pep", "grade": "八年级", "semester": "上学期",
            "chapter_no": "第三章", "title": "物态变化", "sort": 3, "is_archived": 0,
            "kp_ids": ["phy.kp.temperature", "phy.kp.melting", "phy.kp.vaporization", "phy.kp.sublimation", "phy.kp.phase_practice"],
        },
        {
            "id": "phy.pep.g8u4", "edition_id": "phy.pep", "grade": "八年级", "semester": "上学期",
            "chapter_no": "第四章", "title": "光现象", "sort": 4, "is_archived": 0,
            "kp_ids": ["phy.kp.light_straight", "phy.kp.reflection", "phy.kp.plane_mirror", "phy.kp.refraction", "phy.kp.dispersion"],
        },
        {
            "id": "phy.pep.g8u5", "edition_id": "phy.pep", "grade": "八年级", "semester": "上学期",
            "chapter_no": "第五章", "title": "透镜及其应用", "sort": 5, "is_archived": 0,
            "kp_ids": ["phy.kp.lens_basics", "phy.kp.lens_life", "phy.kp.lens", "phy.kp.eye_glasses", "phy.kp.telescope"],
        },
        {
            "id": "phy.pep.g8u6", "edition_id": "phy.pep", "grade": "八年级", "semester": "上学期",
            "chapter_no": "第六章", "title": "质量与密度", "sort": 6, "is_archived": 0,
            "kp_ids": ["phy.kp.mass", "phy.kp.density", "phy.kp.density_measure", "phy.kp.density_app"],
        },
        # 北师大版八上 (sort 0..6 干净拆分光学与透镜)
        {
            "id": "phy.bnu.g8u0", "edition_id": "phy.bnu", "grade": "八年级", "semester": "上学期",
            "chapter_no": "绪言", "title": "开启科学探索之旅", "sort": 0, "is_archived": 0,
            "kp_ids": ["phy.kp.science_intro"],
        },
        {
            "id": "phy.bnu.g8u1", "edition_id": "phy.bnu", "grade": "八年级", "semester": "上学期",
            "chapter_no": "第一章", "title": "物态及其变化", "sort": 1, "is_archived": 0,
            "kp_ids": ["phy.kp.temperature", "phy.kp.melting", "phy.kp.vaporization", "phy.kp.sublimation", "phy.kp.phase_practice"],
        },
        {
            "id": "phy.bnu.g8u2", "edition_id": "phy.bnu", "grade": "八年级", "semester": "上学期",
            "chapter_no": "第二章", "title": "物质的性质与密度", "sort": 2, "is_archived": 0,
            "kp_ids": ["phy.kp.mass", "phy.kp.density", "phy.kp.density_measure", "phy.kp.density_app"],
        },
        {
            "id": "phy.bnu.g8u3", "edition_id": "phy.bnu", "grade": "八年级", "semester": "上学期",
            "chapter_no": "第三章", "title": "物质的简单运动", "sort": 3, "is_archived": 0,
            "kp_ids": ["phy.kp.length_time", "phy.kp.motion_desc", "phy.kp.speed", "phy.kp.avg_speed_exp"],
        },
        {
            "id": "phy.bnu.g8u4", "edition_id": "phy.bnu", "grade": "八年级", "semester": "上学期",
            "chapter_no": "第四章", "title": "声现象", "sort": 4, "is_archived": 0,
            "kp_ids": ["phy.kp.sound_prod_prop", "phy.kp.sound_traits", "phy.kp.sound_use", "phy.kp.noise_ctrl", "phy.kp.soundproof_practice"],
        },
        {
            "id": "phy.bnu.g8u5_light", "edition_id": "phy.bnu", "grade": "八年级", "semester": "上学期",
            "chapter_no": "第五章上", "title": "光现象", "sort": 5, "is_archived": 0,
            "kp_ids": ["phy.kp.light_straight", "phy.kp.reflection", "phy.kp.plane_mirror", "phy.kp.refraction", "phy.kp.dispersion"],
        },
        {
            "id": "phy.bnu.g8u5_lens", "edition_id": "phy.bnu", "grade": "八年级", "semester": "上学期",
            "chapter_no": "第五章下", "title": "生活中的透镜", "sort": 6, "is_archived": 0,
            "kp_ids": ["phy.kp.lens_basics", "phy.kp.lens_life", "phy.kp.lens", "phy.kp.eye_glasses", "phy.kp.telescope"],
        },
    ],
    "exam_overrides": [
        {
            "id": "exam.phy.g8u4_light",
            "subject_id": "physics",
            "unit_id": "phy.u.optics",
            "title": "物理八上 · 第四章 光现象 单元测",
            "duration_min": 30,
            "is_archived": 0,
            "item_ids": [
                "q.phy.opt.sl.1", "q.phy.opt.sl.4",
                "q.phy.opt.rf.1", "q.phy.opt.rf.4", "q.phy.opt.rf.7",
                "q.phy.opt.pm.1", "q.phy.opt.pm.4", "q.phy.opt.pm.7",
                "q.phy.opt.rx.1", "q.phy.opt.rx.4",
                "q.phy.opt.dc.1", "q.phy.opt.dc.4",
            ],
        },
        {
            "id": "exam.phy.g8u5_lens",
            "subject_id": "physics",
            "unit_id": "phy.u.lens_app",
            "title": "物理八上 · 第五章 透镜及其应用 单元测",
            "duration_min": 30,
            "is_archived": 0,
            "item_ids": [
                "q.phy.opt.ln.1", "q.phy.opt.ln.4",
                "q.phy.opt.la.1", "q.phy.opt.la.4",
                "q.phy.3", "q.phy.ln.5", "q.zk.phy.24gd.lens", "q.phy.opt.li.4",
                "q.phy.opt.eg.1", "q.phy.opt.eg.4",
                "q.phy.opt.tt.1", "q.phy.opt.tt.4",
            ],
        },
    ],
    "experiment_overrides": [
        {"id": "exp.phy.avg_speed_slope", "kp_id": "phy.kp.avg_speed_exp", "engine": "physics", "title": "斜面小车测量平均速度", "config": {"kind": "slope_speed"}, "is_archived": 0},
        {"id": "exp.phy.sound_wave", "kp_id": "phy.kp.sound_traits", "engine": "physics", "title": "双通道声波示波器", "config": {"kind": "sound_wave"}, "is_archived": 0},
        {"id": "exp.phy.ray_optics", "kp_id": "phy.kp.refraction", "engine": "physics", "title": "光路探究实验台（反射·对称·折射）", "config": {"kind": "ray_optics"}, "is_archived": 0},
        {"id": "exp.phy.lens", "kp_id": "phy.kp.lens", "engine": "physics", "title": "凸透镜成像光具座", "config": {"kind": "convex_lens", "u": 20.0, "f": 10.0}, "is_archived": 0},
        {"id": "exp.phy.density", "kp_id": "phy.kp.density_measure", "engine": "physics", "title": "天平·量筒·密度实验台", "config": {"kind": "density_lab"}, "is_archived": 0},
    ],
    "archive": {
        "units": ["phy.u.pressure", "phy.u.machines", "phy.u.elec"],
        "knowledge_points": ["phy.kp.pressure", "phy.kp.buoyancy", "phy.kp.lever_pulley", "phy.kp.ohm_power"],
        "textbook_chapters": ["phy.pep.45", "phy.pep.46", "phy.pep.47", "phy.bnu.48", "phy.bnu.49", "phy.bnu.50"],
        "unit_exams": ["exam.phy.g8u4"],
        "experiments": ["exp.phy.snell", "exp.phy.mech", "exp.phy.elec"],
    },
    "resources": [
        {
            "id": "res.phy.intro",
            "kp_id": "phy.kp.science_intro",
            "type": "guide",
            "title": "开启科学探索之旅精讲",
            "payload": {
                "summary": "物理是研究声、光、热、力、电等自然现象规律，以及它们在技术与社会中应用的科学。进入八年级物理的第一课，先放下死记硬背的焦虑：从“浇冷水让沸水重新沸腾”“漏斗口吹乒乓球”到伽利略观察吊灯摆动，物理学真正的起点是好奇心、仔细观察、动手实验与严谨思考。",
                "formula": "观察现象 → 提出问题 → 猜想假设 → 设计并动手实验（控制变量） → 得出结论",
                "keyPoints": [
                    "物理学涵盖声、光、热、力、电五大核心领域，现象往往相互联系。",
                    "观察和实验是物理学的基石：只看表面现象容易误判，需要用实验检验猜想。",
                    "伽利略研究摆的等时性时，保持摆锤质量、摆角不变只改摆长，体现了最早的控制变量思想。",
                    "学好物理的四句诀：善于观察、乐于动手、勤于思考、重在理解并联系生活实际。"
                ],
                "sections": [
                    {
                        "heading": "一、有趣又反直觉的开场演示",
                        "body": "在教材《科学之旅》的开场里，老师把刚停止沸腾的烧瓶倒置后向瓶底浇冷水，瓶内的水居然又重新沸腾了！原因在于瓶内水蒸气遇冷液化，气压降低，水的沸点跟着降低。而在漏斗下方用嘴向上猛吹气，乒乓球非但不会掉下去，反而被“托”在漏斗口——这正是流体压强与流速关系的奇妙体现。透过放大镜看手指纹会变大，而看远处的窗外景物却可能是倒立缩小的。这些看似“魔术”的现象，背后都有严密而简洁的物理规律。"
                    },
                    {
                        "heading": "二、从伽利略摆钟看科学探究步骤",
                        "body": "意大利物理学家伽利略在教堂里观察吊灯随风摆动，发现无论摆动幅度大小，来回摆动一次的时间似乎几乎一样。他没有停留在“好像差不多”，而是用脉搏计时，又亲手用绳子系住不同质量的铁块做实验：保持摆长不变换质量，周期几乎不变；保持摆锤不变改变摆长，摆长越短摆动越快。这就是科学探究的完整闭环：敏锐观察→提出可检验的问题→作出合理猜想→设计实验（每次只改变一个因素）→收集证据并得出结论。"
                    },
                    {
                        "heading": "三、八上物理全书地图：先直观后定量",
                        "body": "本学期我们将依次走过六座风景各异的车站：第一章《机械运动》教你用刻度尺和停表测量时间与空间，学会描述运动和测量平均速度；第二章《声现象》从振动的波形里听懂音调、响度与音色；第三章《物态变化》带你破解熔化、沸腾、白气和冰花的秘密；第四章《光现象》追踪直线传播、反射、平面镜对称与折射色散；第五章《透镜及其应用》探究凸透镜成像并守护眼睛健康；第六章《质量与密度》用天平和量筒称出物质的“指纹”。"
                    },
                    {
                        "heading": "四、常见误区：生活经验不等于科学结论",
                        "body": "很多同学凭直觉以为“越重的物体下落越快”“漏斗吹气会把乒乓球吹跑”“浇冷水会让热水变凉不会沸腾”。物理学习最珍贵的习惯，就是每次遇到反常现象时先问一句“证据在哪里？我能设计一个小实验检验它吗？”。记录单位、画好示意图、区分现象与原因，会让你从一开始就走在正确的轨道上。"
                    }
                ],
                "table": {
                    "headers": ["物理分支", "开篇典型现象", "对应八上章节"],
                    "rows": [
                        ["热现象", "浇冷水使停止沸腾的水再次沸腾", "第三章 物态变化"],
                        ["声现象", "真空罩内闹钟声逐渐变弱至消失", "第二章 声现象"],
                        ["光现象", "放大镜看近处放大、看远处倒立缩小", "第四章 光现象 / 第五章 透镜"],
                        ["力与运动", "伽利略摆的等时性探究、漏斗吹球", "第一章 机械运动 / 八下力学"],
                        ["物质属性", "用天平和量筒鉴别不同金属块", "第六章 质量与密度"]
                    ]
                },
                "example": "小明猜想“单摆来回摆动一次的时间可能和摆锤质量有关”。为了用实验检验这个猜想，他应该选择摆长相同、摆角相同，但质量不同的两个金属球分别计时比较。这种只改变一个待测因素、其余条件保持不变的做法叫控制变量法。",
                "pitfall": "把生活直觉或未经检验的猜想直接当作结论；做对比实验时同时改变多个条件（例如既换摆长又换质量），导致无法判断是谁影响了结果。",
                "memoryTip": "先观察再提问，猜想必须靠实验验；一次只改一个量，生活处处皆物理。"
            }
        }
    ],
    "flashcards": [
        {
            "id": "fc.phy.kp.science_intro",
            "kp_id": "phy.kp.science_intro",
            "front": "【WL-0.1】物理科学探究的基本环节是什么？",
            "back": "提出问题 → 猜想与假设 → 设计实验与制订计划 → 进行实验与收集证据 → 分析与论证 → 评估与交流（探究多因素时常采用控制变量法）。",
            "hint": "回忆伽利略研究摆的等时性的过程"
        }
    ],
    "items": [
        {
            "id": "q.phy.intro.1",
            "kp_id": "phy.kp.science_intro",
            "type": "single",
            "difficulty": 1,
            "stem": "物理学是一门以什么为基础的自然科学？（ ）",
            "options": ["观察和实验", "想象和猜测", "死记硬背公式", "神话与传说"],
            "answer": "观察和实验",
            "explanation": "教材绪言指出，物理学是一门以观察、实验为基础的科学，许多物理规律都是在认真观察和反复实验后总结出来的。",
            "pitfall": "猜想只是探究的起点，必须经过实验检验才能成为科学结论。",
            "source": "八上·绪言 开启科学探索之旅",
            "year": 2025,
            "region": "全国课标",
            "exam_type": "课标同步原创",
            "source_exam": "课标同步原创 · 绪言 科学之旅",
        },
        {
            "id": "q.phy.intro.2",
            "kp_id": "phy.kp.science_intro",
            "type": "single",
            "difficulty": 1,
            "stem": "在教材开篇的“浇冷水让沸水重新沸腾”演示中，刚停止沸腾的烧瓶倒置并向瓶底浇冷水后，水又重新沸腾了。这主要说明（ ）",
            "options": ["观察与实验能揭示看似反直觉的自然规律", "冷水能直接把烧瓶加热到 100℃", "声音能让热水重新沸腾", "磁铁能吸引水分子"],
            "answer": "观察与实验能揭示看似反直觉的自然规律",
            "explanation": "向瓶底浇冷水使瓶内水蒸气液化、气压减小，水的沸点降低，所以水重新沸腾。这是用实验打破直觉误判的经典案例。",
            "pitfall": "浇冷水并非加热烧瓶，而是通过降低瓶内气压使水的沸点下降。",
            "source": "八上·绪言 开启科学探索之旅",
            "year": 2025,
            "region": "全国课标",
            "exam_type": "课标同步原创",
            "source_exam": "课标同步原创 · 绪言 科学之旅",
        },
        {
            "id": "q.phy.intro.3",
            "kp_id": "phy.kp.science_intro",
            "type": "single",
            "difficulty": 2,
            "stem": "用放大镜先后观察自己的手指（很近）和窗外远处的楼房（很远），小明看到手指被放大，而远处的楼房却倒立缩小了。这一现象属于物理研究的哪一领域？（ ）",
            "options": ["光现象与透镜", "声现象", "磁现象", "电现象"],
            "answer": "光现象与透镜",
            "explanation": "放大镜是一块凸透镜，物体在焦距以内成正立放大虚像，在二倍焦距以外成倒立缩小实像，将在八上第五章深入探究。",
            "pitfall": "不要误以为放大镜无论离多远都只能看到放大的像。",
            "source": "八上·绪言 开启科学探索之旅",
            "year": 2025,
            "region": "全国课标",
            "exam_type": "课标同步原创",
            "source_exam": "课标同步原创 · 绪言 科学之旅",
        },
        {
            "id": "q.phy.intro.4",
            "kp_id": "phy.kp.science_intro",
            "type": "single",
            "difficulty": 2,
            "stem": "伽利略发现摆动幅度不同时摆动周期几乎不变后，为了检验“周期是否与摆长有关”，最合理的实验做法是（ ）",
            "options": ["保持摆锤质量不变，只改变摆绳长度并比较周期", "同时改变摆锤质量和摆绳长度", "只用眼睛看一次就下结论", "换用不同颜色的绳子但保持长度和质量不变"],
            "answer": "保持摆锤质量不变，只改变摆绳长度并比较周期",
            "explanation": "探究摆长对周期的影响时，需控制摆锤质量等其他条件相同，只改变摆长，这就是控制变量法。",
            "pitfall": "同时改变多个变量会导致无法确定周期变化究竟由哪一个因素引起。",
            "source": "八上·绪言 开启科学探索之旅",
            "year": 2025,
            "region": "全国课标",
            "exam_type": "课标同步原创",
            "source_exam": "课标同步原创 · 绪言 科学之旅",
        },
        {
            "id": "q.phy.intro.5",
            "kp_id": "phy.kp.science_intro",
            "type": "single",
            "difficulty": 4,
            "stem": "某小组探究“小纸杯下落快慢与哪些因素有关”，做了以下三组对照：①同质量、同形状的纸杯在无风处从不同高度落下测平均速度；②同形状、不同质量的纸杯从同一高度同时释放；③同质量但一个展开、一个捏成团的纸杯从同一高度同时释放。若想检验“纸杯迎风面积是否影响下落快慢”，应选哪一组实验，且该探究体现了什么科学方法？（ ）",
            "options": ["第③组，控制变量法", "第②组，控制变量法", "第①组，等效替代法", "第②组和第③组合并比较，理想模型法"],
            "answer": "第③组，控制变量法",
            "explanation": "检验迎风面积（形状）的影响时，必须保持纸杯质量和释放高度相同、只改变迎风面积，因此选第③组，运用的是控制变量法。",
            "pitfall": "第②组改变的是质量而非迎风面积；第①组只改变了下落高度。",
            "source": "八上·绪言 开启科学探索之旅（拔高综合）",
            "year": 2024,
            "region": "全国课标",
            "exam_type": "课标同步原创",
            "source_exam": "课标同步原创 · 科学探究方法拔高",
        },
    ],
    "visual_lessons": [
        # 绪言
        {
            "id": "vl.phy.intro.scene", "kp_id": "phy.kp.science_intro", "subject_id": "physics",
            "kind": "annotatedIllustration",
            "title": "开篇五大趣味实验导览图",
            "subtitle": "点开编号认识声、光、热、力、磁五个世界的门面实验",
            "summary": "依据人教版《科学之旅 / 开启科学探索之旅》绘制：观察现象 → 提出问题 → 实验检验。",
            "sort": 1,
            "source_note": "依据人教版八上物理绪言（PDF p.8–9）演示与想想做做绘制",
            "payload": {
                "sceneId": "phy_intro_experiments",
                "sceneCaption": "点击 4 个实验编号，预览八上即将解锁的物理奇妙现象。",
                "pins": [
                    {"id": "i1", "index": 1, "x": 0.16, "y": 0.48, "title": "冷水重沸实验", "detail": "倒置刚停沸的烧瓶并浇冷水，瓶内水蒸气液化、气压骤降导致沸点降低，水重新沸腾。", "tip": "热学 · 第三章"},
                    {"id": "i2", "index": 2, "x": 0.39, "y": 0.42, "title": "漏斗吹乒乓球", "detail": "在倒置漏斗口向上吹气，球上方空气流速快、压强小，下方大气压托住乒乓球不掉落。", "tip": "力学 · 八下拓展"},
                    {"id": "i3", "index": 3, "x": 0.62, "y": 0.50, "title": "放大镜看远近", "detail": "同一个凸透镜，看近处手指正立放大，看远处楼房却倒立缩小——成像取决于物距与焦距！", "tip": "光学 · 第五章"},
                    {"id": "i4", "index": 4, "x": 0.85, "y": 0.46, "title": "伽利略摆的探究", "detail": "保持摆锤质量不变只改变摆长，用计时验证摆长越短摆动越快，奠定实验与控制变量传统。", "tip": "方法 · 第一章起点"},
                ]
            },
            "check": {
                "prompt": "用同一个凸透镜看近处字变大、看远处景物倒立缩小，最能说明科学探究要做到？",
                "options": ["靠第一印象直接下结论", "多改变条件仔细观察并检验规律", "只信课本不亲自动手", "跳过实验直接背诵公式"],
                "answer": "多改变条件仔细观察并检验规律",
                "explanation": "同一器材在不同条件下呈现不同现象，正是观察和实验揭示规律的关键。"
            }
        },
        # 第1章 机械运动
        {
            "id": "vl.phy.lt.proc", "kp_id": "phy.kp.length_time", "subject_id": "physics",
            "kind": "processDiagram",
            "title": "刻度尺规范测长度四步法",
            "subtitle": "估读到分度值下一位，是八上物理第一道高频得分题",
            "summary": "记住“选、放、看、读记”四步流程，避开零刻线磨损与视线斜视扣分。",
            "sort": 1,
            "source_note": "依据人教版八上物理 1.1 长度和时间的测量绘制",
            "payload": {
                "direction": "horizontal",
                "steps": [
                    {"stepNo": 1, "title": "选对尺", "summary": "看量程与分度值", "detail": "先确认刻度尺的量程、分度值（如 1 mm）和零刻度线是否磨损。", "tag": "准备"},
                    {"stepNo": 2, "title": "放整齐", "summary": "紧贴且对齐", "detail": "刻度线紧贴被测物体，零刻线磨损时可从整数刻线起测，最后相减。", "tag": "对齐"},
                    {"stepNo": 3, "title": "垂直看", "summary": "视线正对刻线", "detail": "读数时视线必须与尺面垂直，俯视或仰视都会产生额外误差。", "tag": "读数"},
                    {"stepNo": 4, "title": "估并记", "summary": "准确值+估读+单位", "detail": "必须估读到分度值的下一位（如 2.34 cm），不写单位等于白测。", "tag": "记录"},
                ]
            },
            "check": {
                "prompt": "使用分度值为 1 mm 的刻度尺测某木块长度，下列记录结果规范的是？",
                "options": ["2.5 cm", "2.53 cm", "2.534 cm", "25 mm"],
                "answer": "2.53 cm",
                "explanation": "分度值 1 mm = 0.1 cm，须估读到下一位 0.01 cm，故 2.53 cm 规范。"
            }
        },
        {
            "id": "vl.phy.md.cmp", "kp_id": "phy.kp.motion_desc", "subject_id": "physics",
            "kind": "comparison",
            "title": "参照物选择与运动/静止对比",
            "subtitle": "判断物体动不动，只看它相对参照物的位置变不变",
            "summary": "同一物体选不同参照物，运动状态可能完全相反——这就是运动和静止的相对性。",
            "sort": 1,
            "source_note": "依据人教版八上物理 1.2 运动的描述整理",
            "payload": {
                "columns": ["对比情景", "所选参照物", "相对位置变化", "运动状态"],
                "comparisonRows": [
                    {"aspect": "乘匀速电梯的你", "values": ["电梯厢地板", "位置不变", "静止"], "highlight": "相对静止"},
                    {"aspect": "乘匀速电梯的你", "values": ["商场地面", "位置不断上升", "运动"], "highlight": "相对运动"},
                    {"aspect": "空中加油机加油", "values": ["受油机", "相对位置不变", "静止"], "highlight": "同期同速"},
                    {"aspect": "月亮穿云而行", "values": ["流动的云朵", "相对位置变化", "运动"], "highlight": "易错"},
                ],
                "takeaway": "选定参照物后假定它不动；研究物体本身不能作为自己的参照物。"
            },
            "check": {
                "prompt": "“小小竹排江中游，巍巍青山两岸走”中，“青山走”选取的参照物是？",
                "options": ["河岸", "青山自己", "竹排", "大树"],
                "answer": "竹排",
                "explanation": "相对竹排，青山的位置在不断后退，所以感觉青山在“走”。"
            }
        },
        {
            "id": "vl.phy.sp.scene", "kp_id": "phy.kp.speed", "subject_id": "physics",
            "kind": "annotatedIllustration",
            "title": "运动图像四联图：s–t、v–t、陷阱与频闪",
            "subtitle": "一眼分辨匀速直线运动、静止和最常考的假直线陷阱",
            "summary": "把路程—时间图、速度—时间图、非规范 v–s 陷阱及频闪照片摆在一起对比。",
            "sort": 1,
            "source_note": "依据人教版八上物理 1.3 运动的快慢与中考常见图题绘制",
            "payload": {
                "sceneId": "phy_uniform_motion_graphs",
                "sceneCaption": "点击 4 个编号，逐一读懂运动图像与频闪照片的斜率/间距含义。",
                "pins": [
                    {"id": "sp1", "index": 1, "x": 0.14, "y": 0.34, "title": "s–t 图像（斜线=匀速）", "detail": "过原点的倾斜直线表示匀速直线运动，斜率越大速度越快；水平线表示静止！", "tip": "看纵轴是 s"},
                    {"id": "sp2", "index": 2, "x": 0.38, "y": 0.34, "title": "v–t 图像（水平=匀速）", "detail": "平行于时间轴的水平线表示速度恒定（匀速直线运动）；曲线/斜向上表示加速。", "tip": "看纵轴是 v"},
                    {"id": "sp3", "index": 3, "x": 0.62, "y": 0.34, "title": "v–s 陷阱图（勿混淆！）", "detail": "有些题故意把横纵轴改成 v 和 s，千万别套用 s–t 的水平/斜线结论！先读坐标轴名称与单位。", "tip": "高频避坑"},
                    {"id": "sp4", "index": 4, "x": 0.86, "y": 0.34, "title": "频闪照片（等间距=匀速）", "detail": "相同时间间隔拍一次：相邻点距相等是匀速，间距越来越大是加速，越来越小是减速。", "tip": "点距看快慢"},
                ]
            },
            "check": {
                "prompt": "在 v–t 图像中，一条平行于时间轴且不与 t 轴重合的水平直线表示？",
                "options": ["物体静止", "物体做匀速直线运动", "物体做加速运动", "物体在往返运动"],
                "answer": "物体做匀速直线运动",
                "explanation": "v–t 图中纵轴是速度 v，水平线说明速度始终不变且不为零，即匀速直线运动。"
            }
        },
        {
            "id": "vl.phy.sp.anim", "kp_id": "phy.kp.speed", "subject_id": "physics",
            "kind": "animatedLearning",
            "title": "小车运动与 s–t / v–t 实时联动动画",
            "subtitle": "拖动时间进度，同时看小车位移、s–t 斜线与 v–t 面积",
            "summary": "用动态小车将抽象函数图像具象化：匀速阶段 s 均匀增大、v 保持不变；静止阶段 s 水平、v 为 0。",
            "sort": 2,
            "source_note": "本地实时运动学图像联动演示（八上 1.3 运动的快慢）",
            "payload": {
                "animationSceneId": "phy_speed_graph",
                "sliderLabel": "时间 t 推进",
                "sliderUnit": "s",
                "frames": [
                    {"index": 1, "label": "0–2s 匀速", "t": 0.0, "caption": "小车以 4 m/s 匀速出发，s–t 呈倾斜直线上升。", "metric": "v = 4 m/s"},
                    {"index": 2, "label": "2–4s 继续匀速", "t": 0.35, "caption": "相同时间内通过的路程相等，频闪点距均匀。", "metric": "s = 12 m"},
                    {"index": 3, "label": "4–6s 静止等待", "t": 0.65, "caption": "s–t 变为水平线（路程不再增加），v–t 跌至 0。", "metric": "v = 0 m/s"},
                    {"index": 4, "label": "6–8s 加速冲刺", "t": 1.0, "caption": "速度增大时 s–t 变得越来越陡，点间距拉宽。", "metric": "s = 28 m"},
                ]
            },
            "check": {
                "prompt": "s–t 图像中出现一段水平线段，对应的真实运动情况是？",
                "options": ["匀速直线运动", "加速运动", "静止不动", "减速运动"],
                "answer": "静止不动",
                "explanation": "s–t 图中水平线表示时间增加但位置 s 没变化，即物体静止。"
            }
        },
        {
            "id": "vl.phy.av.inter", "kp_id": "phy.kp.avg_speed_exp", "subject_id": "physics",
            "kind": "interactiveDiagram",
            "title": "斜面小车测量平均速度互动台",
            "subtitle": "调节坡度、切换挡板位置 A/B/C，体验手动停表并验证 v上 < v全 < v下",
            "summary": "必做实验核心：斜面坡度要小以延长计时、减小误差；严禁把下半程终点当成从起点静止释放的计时方式。",
            "sort": 1,
            "source_note": "依据人教版八上物理 1.4 测量平均速度（PDF p.28–29）构建",
            "payload": {
                "interactive": {
                    "sceneId": "phy_speed_slope",
                    "instructions": "调节斜面坡度，点击「放车计时」并用「停表」抓准挡板时刻，比较全程与前后半程平均速度。",
                    "defaultA": 12.0,
                    "defaultB": 1.0,
                }
            },
            "check": {
                "prompt": "小车从斜面顶端由静止自由滑下，前半程平均速度 v上、全程 v全、后半程 v下 的大小关系是？",
                "options": ["v上 = v全 = v下", "v上 > v全 > v下", "v上 < v全 < v下", "无法比较"],
                "answer": "v上 < v全 < v下",
                "explanation": "小车沿斜面下滑做加速运动，越往下越快，因此下半程平均速度最大，上半程最小。"
            }
        },
        # 第2章 声现象
        {
            "id": "vl.phy.snd.world", "kp_id": "phy.kp.sound_prod_prop", "subject_id": "physics",
            "kind": "annotatedIllustration",
            "title": "声音的产生、传播与回声测距图解",
            "subtitle": "从真空罩、钢尺、回声公式到隔音房间材料一次看懂",
            "summary": "声音由物体振动产生，需要介质传播；真空不能传声，固体传声通常快于液体和气体。",
            "sort": 1,
            "source_note": "依据人教版八上物理 2.1/2.3/2.4 演示与实验绘制",
            "payload": {
                "sceneId": "phy_sound_world",
                "sceneCaption": "点击 4 个编号查看真空传声、振动发声、回声测距与隔音吸声材料对比。",
                "pins": [
                    {"id": "sw1", "index": 1, "x": 0.16, "y": 0.45, "title": "真空罩闹钟（实验+推理）", "detail": "抽气越彻底铃声越小，进一步推理得出“真空不能传声”。这是科学推理法（理想实验）！", "tip": "不能直接抽到绝对真空"},
                    {"id": "sw2", "index": 2, "x": 0.40, "y": 0.46, "title": "钢尺与音叉振动", "detail": "拨动钢尺或敲击音叉产生声音，用乒乓球弹开幅度把微小振动“放大”——转换法。", "tip": "转换法"},
                    {"id": "sw3", "index": 3, "x": 0.64, "y": 0.45, "title": "回声测距 s = vt/2", "detail": "声波去程+回程走了 2 倍距离，计算人与山崖/海底距离一定要除以 2！", "tip": "别忘 ÷2"},
                    {"id": "sw4", "index": 4, "x": 0.86, "y": 0.48, "title": "隔音房间材料", "detail": "多孔疏松材料（海绵、毛毡、泡沫）吸声降噪效果远优于光滑硬板。", "tip": "2.5 跨学科实践"},
                ]
            },
            "check": {
                "prompt": "轮船用声呐向海底竖直发射超声波，经过 4 s 收到回声（海水声速 1500 m/s），海底深度约为？",
                "options": ["6000 m", "3000 m", "1500 m", "750 m"],
                "answer": "3000 m",
                "explanation": "s = v × t / 2 = 1500 m/s × 4 s / 2 = 3000 m。"
            }
        },
        {
            "id": "vl.phy.snd.wave", "kp_id": "phy.kp.sound_traits", "subject_id": "physics",
            "kind": "interactiveDiagram",
            "title": "双通道声波示波器互动台",
            "subtitle": "实时调整频率、振幅与音色，观察波形密度、高低与形状变化",
            "summary": "音调看频率（波形疏密），响度看振幅（波形上下高度），音色看波形形状（发声体材料与结构）。",
            "sort": 1,
            "source_note": "依据人教版八上物理 2.2 声音的特性示波器演示构建（默认静音）",
            "payload": {
                "interactive": {
                    "sceneId": "phy_sound_wave_lab",
                    "instructions": "拖动频率和振幅滑块，或切换预设对比音调/响度/音色。音频默认关闭，可按需手动开启试听。",
                    "defaultA": 440.0,
                    "defaultB": 0.65,
                }
            },
            "check": {
                "prompt": "两位同学分别用小提琴和钢琴演奏同一个音符（相同音调和响度），示波器上最明显的区别是？",
                "options": ["波形疏密不同", "波峰高度不同", "波形整体形状不同", "波速完全不同"],
                "answer": "波形整体形状不同",
                "explanation": "音色由发声体的材料和结构决定，在示波器上表现为波形的形状细节不同。"
            }
        },
        {
            "id": "vl.phy.snd.use.cmp", "kp_id": "phy.kp.sound_use", "subject_id": "physics",
            "kind": "comparison",
            "title": "声的利用：传递信息 vs 传递能量",
            "subtitle": "抓住“有没有让物体发生明显变化”一秒区分两大类应用",
            "summary": "声呐、B超、回声定位重在获取信息；超声波清洗、碎石、加湿器重在传递能量。",
            "sort": 1,
            "source_note": "依据人教版八上物理 2.3 声的利用整理",
            "payload": {
                "columns": ["对比维度", "声传递信息", "声传递能量"],
                "comparisonRows": [
                    {"aspect": "核心特征", "values": ["带回状态、距离、故障等信号", "使物体振动、清洗、破碎或雾化"], "highlight": "判别金钥匙"},
                    {"aspect": "超声波实例", "values": ["B 超检查、声呐探测、倒车雷达", "超声波清洗眼镜、超声碎结石"], "highlight": "常考对比"},
                    {"aspect": "次声波实例", "values": ["地震/台风预警监测", "强次声波破坏建筑物/人体不适"], "highlight": "不可听声"},
                ],
                "takeaway": "听到“查、探、听、测、报”多为信息；听到“洗、碎、震、抖、切”多为能量。"
            },
            "check": {
                "prompt": "下列实例中属于利用声传递能量的是？",
                "options": ["蝙蝠回声定位", "医生用 B 超诊断", "超声波清洗精密零件", "铁路工人敲击铁轨听声查故障"],
                "answer": "超声波清洗精密零件",
                "explanation": "清洗利用的是声波引起液体微粒剧烈振动并带走污垢，属于传递能量。"
            }
        },
        {
            "id": "vl.phy.snd.noise.info", "kp_id": "phy.kp.noise_ctrl", "subject_id": "physics",
            "kind": "infographic",
            "title": "噪声分贝标尺与三条控制途径海报",
            "subtitle": "声源处 · 传播过程中 · 人耳处",
            "summary": "环境保护视角下妨碍休息、学习、工作的声音都是噪声，控制噪声必须找准作用环节。",
            "sort": 1,
            "source_note": "依据人教版八上物理 2.4 噪声的危害和控制整理",
            "payload": {
                "headline": "控制噪声三道防线：阻断声源 → 拦截传播 → 保护人耳",
                "blocks": [
                    {"title": "声源处减弱", "metric": "消声", "detail": "禁鸣喇叭、手机静音、给机器装消声器。", "tag": "源头"},
                    {"title": "传播过程减弱", "metric": "吸声/隔声", "detail": "高速隔音屏障、双层真空玻璃、路边植树。", "tag": "途中"},
                    {"title": "人耳处减弱", "metric": "护耳", "detail": "戴耳塞、耳罩、用手捂住耳朵。", "tag": "接收"},
                    {"title": "分贝警戒线", "metric": "50 / 70 / 90 dB", "detail": "保证休息≤50 dB，工作学习≤70 dB，长期保护听力≤90 dB。", "tag": "数值"},
                ],
                "footerNote": "波形区别：乐音波形规则有序，噪声波形杂乱无章。"
            },
            "check": {
                "prompt": "在城市高架路两侧安装透明隔音板，属于在哪个环节减弱噪声？",
                "options": ["声源处", "传播过程中", "人耳处", "提高频率"],
                "answer": "传播过程中",
                "explanation": "隔音板位于声源和居民之间，属于在传播过程中减弱噪声。"
            }
        },
        {
            "id": "vl.phy.snd.proof.proc", "kp_id": "phy.kp.soundproof_practice", "subject_id": "physics",
            "kind": "processDiagram",
            "title": "制作隔音房间模型五步工程流程",
            "subtitle": "2024 新课标 2.5 跨学科实践任务拆解",
            "summary": "把噪声控制知识转化为可测量的鞋盒隔音模型，用控制变量法对比不同材料分贝衰减量。",
            "sort": 1,
            "source_note": "依据 2024 版人教八上 2.5 跨学科实践与 proj.soundproof_room 整理",
            "payload": {
                "direction": "horizontal",
                "steps": [
                    {"stepNo": 1, "title": "明确指标", "summary": "定声源与测点", "detail": "选择稳定闹钟或手机固定音量作为声源，约定 1 m 处分贝读数。", "tag": "设计"},
                    {"stepNo": 2, "title": "选对比材料", "summary": "棉布/海绵/纸板", "detail": "准备厚度相近的软多孔材料与硬质光滑材料形成对照。", "tag": "选材"},
                    {"stepNo": 3, "title": "控制变量", "summary": "盒体积与缝隙一致", "detail": "保持鞋盒尺寸、接缝密封方式与声源位置不变，每次只换衬里。", "tag": "实验"},
                    {"stepNo": 4, "title": "记录衰减", "summary": "算 ΔdB", "detail": "测出裸盒与加隔音层后的分贝值，比较差值 ΔdB 越大隔音越好。", "tag": "评估"},
                ]
            },
            "check": {
                "prompt": "比较海绵和硬纸板的隔音效果时，必须保持不变的条件不包括？",
                "options": ["声源音量", "测距位置", "材料表面软硬", "鞋盒大小"],
                "answer": "材料表面软硬",
                "explanation": "材料特性正是我们要探究的变量，其余条件应保持一致。"
            }
        },
        # 第3章 物态变化
        {
            "id": "vl.phy.temp.info", "kp_id": "phy.kp.temperature", "subject_id": "physics",
            "kind": "infographic",
            "title": "三种温度计对比与使用要点卡",
            "subtitle": "实验室温度计 · 体温计 · 寒暑表",
            "summary": "体温计有细小缩口，可以离开人体读数，但下次使用前必须用力甩下。",
            "sort": 1,
            "source_note": "依据人教版八上物理 3.1 温度（PDF p.53–54）整理",
            "payload": {
                "headline": "液体热胀冷缩原理 · 测温必看“量程、分度值、缩口”",
                "blocks": [
                    {"title": "实验室温度计", "metric": "−20~110 ℃", "detail": "分度值 1℃，无缩口；读数时玻璃泡不能离开液体，不碰壁不碰底。", "tag": "实验"},
                    {"title": "体温计", "metric": "35~42 ℃", "detail": "分度值 0.1℃，有细缩口；可离开人体读数，用前必须甩回 35℃ 以下。", "tag": "医用"},
                    {"title": "寒暑表", "metric": "−30~50 ℃", "detail": "分度值 1℃，挂于阴凉通风处测室温，不可测沸水。", "tag": "生活"},
                    {"title": "读数视线", "metric": "平视液柱", "detail": "视线要与温度计内液柱的液面相平；斜视会偏高或偏低。", "tag": "必考"},
                ],
                "footerNote": "未甩的体温计测低于上次读数的体温时，示数保持不变（只升不降）。"
            },
            "check": {
                "prompt": "一支示数停在 38.2℃ 的体温计未经甩动，直接用来测体温 36.8℃ 的同学，其最终示数是？",
                "options": ["36.8℃", "37.5℃", "38.2℃", "35.0℃"],
                "answer": "38.2℃",
                "explanation": "因细小缩口阻挡，水银遇冷不能自动缩回，体温计未甩时示数只升不降。"
            }
        },
        {
            "id": "vl.phy.melt.anim", "kp_id": "phy.kp.melting", "subject_id": "physics",
            "kind": "animatedLearning",
            "title": "海波熔化 vs 石蜡 vs 水沸腾温度曲线",
            "subtitle": "拖动加热时间，看懂“吸热但温度不变”的水平平台",
            "summary": "晶体熔化（如海波、冰）和液体沸腾时都有水平恒温段：持续吸热，温度不变！",
            "sort": 1,
            "source_note": "依据人教版八上物理 3.2/3.3 必做实验数据规律绘制",
            "payload": {
                "animationSceneId": "phy_melting_boiling_curves",
                "sliderLabel": "加热时间",
                "sliderUnit": "min",
                "frames": [
                    {"index": 1, "label": "升温（固/液）", "t": 0.0, "caption": "持续吸热，温度随时间升高；海波处于固态。", "metric": "温度升高"},
                    {"index": 2, "label": "熔化平台（48℃）", "t": 0.35, "caption": "晶体海波进入固液共存态：继续吸热，但温度保持 48℃ 不变！", "metric": "固液共存"},
                    {"index": 3, "label": "石蜡全程无平台", "t": 0.65, "caption": "非晶体石蜡没有固定熔点，边吸热边变软、温度持续上升。", "metric": "无固定熔点"},
                    {"index": 4, "label": "沸腾平台（100℃）", "t": 1.0, "caption": "水在标准大气压下沸腾，大量气泡上升变大，吸热但温度保持 100℃。", "metric": "沸腾恒温"},
                ]
            },
            "check": {
                "prompt": "0℃ 的冰和 0℃ 的水混合在一起放入 0℃ 的房间里，充分平衡后冰和水的质量会？",
                "options": ["冰全部熔化", "水全部结冰", "冰和水的质量都不变", "无法确定"],
                "answer": "冰和水的质量都不变",
                "explanation": "晶体熔化需要吸热、凝固需要放热，温度相同时无法发生热传递，状态保持不变。"
            }
        },
        {
            "id": "vl.phy.vap.cmp", "kp_id": "phy.kp.vaporization", "subject_id": "physics",
            "kind": "comparison",
            "title": "蒸发 vs 沸腾 & 液化两种方法",
            "subtitle": "都是汽化（吸热），但发生部位、剧烈程度与温度条件截然不同",
            "summary": "蒸发在任何温度、只在液体表面缓慢发生；沸腾在一定温度（沸点）、表面与内部同时剧烈发生。",
            "sort": 1,
            "source_note": "依据人教版八上物理 3.3 汽化和液化整理",
            "payload": {
                "columns": ["对比项目", "蒸发", "沸腾"],
                "comparisonRows": [
                    {"aspect": "发生部位", "values": ["只在液体表面", "表面和内部同时进行"], "highlight": "常考"},
                    {"aspect": "温度条件", "values": ["任何温度下", "必须达到沸点并继续吸热"], "highlight": "关键"},
                    {"aspect": "剧烈程度", "values": ["缓慢", "剧烈（气泡上升变大）"], "highlight": "现象"},
                    {"aspect": "吸放热", "values": ["吸热（有制冷作用）", "吸热（沸腾时温度不变）"], "highlight": "共同点"},
                ],
                "takeaway": "加快蒸发的“三板斧”：提高温度、增大表面积、加快表面空气流动；液化两种方法：降低温度、压缩体积。"
            },
            "check": {
                "prompt": "水沸腾前与沸腾时，水中上升气泡的大小变化分别是？",
                "options": ["沸腾前变大，沸腾时变小", "沸腾前变小，沸腾时变大", "都变大", "都变小"],
                "answer": "沸腾前变小，沸腾时变大",
                "explanation": "沸腾前上层水温低，气泡上升时水蒸气遇冷液化变小；沸腾时上下水温相同，压强减小气泡变大。"
            }
        },
        {
            "id": "vl.phy.sub.inter", "kp_id": "phy.kp.sublimation", "subject_id": "physics",
            "kind": "interactiveDiagram",
            "title": "物态变化六矢三角循环图（含隐藏自测）",
            "subtitle": "6 条不重叠弧形箭头清晰标注吸热/放热与高频陷阱",
            "summary": "固、液、气三态之间共有六种互变：吸热向上升能（熔、汽、升），放热向下降能（凝、液、凝华）。",
            "sort": 1,
            "source_note": "依据人教版八上物理第三章全章总结绘制",
            "payload": {
                "interactive": {
                    "sceneId": "phy_phase_cycle",
                    "instructions": "点击任意箭头或开启「隐藏名称自测」，辨清“白气”是液化小水滴，“冰花/霜”是凝华小冰晶！",
                    "defaultA": 0.0,
                    "defaultB": 0.0,
                }
            },
            "check": {
                "prompt": "冬天窗户玻璃上出现的“冰花”和烧水时壶嘴冒出的“白气”分别属于？",
                "options": ["凝固、汽化", "凝华、液化", "升华、液化", "凝华、汽化"],
                "answer": "凝华、液化",
                "explanation": "“冰花”是水蒸气直接遇冷在室内玻璃内表面凝华成冰晶；“白气”是水蒸气液化形成的小水滴。"
            }
        },
        {
            "id": "vl.phy.phase.mind", "kp_id": "phy.kp.phase_practice", "subject_id": "physics",
            "kind": "mindMap",
            "title": "厨房里的物态变化思维导图",
            "subtitle": "2024 新课标 3.5 跨学科实践：做饭时藏着 6 种物态变化",
            "summary": "把教材 3.5 厨房探索与自然水循环串联成一张全景导图。",
            "sort": 1,
            "source_note": "依据 2024 版人教八上 3.5 跨学科实践整理",
            "payload": {
                "rootNode": {
                    "id": "kp_root", "title": "厨房物态变化", "badge": "3.5 实践",
                    "children": [
                        {"id": "k1", "title": "吸热变化", "note": "从低温向高温", "children": [
                            {"id": "k1a", "title": "熔化", "note": "冰块/黄油受热化水"},
                            {"id": "k1b", "title": "汽化", "note": "烧水沸腾、汤汁变少"},
                            {"id": "k1c", "title": "升华", "note": "冻肉/樟脑丸慢慢变小"}
                        ]},
                        {"id": "k2", "title": "放热变化", "note": "遇冷放热", "children": [
                            {"id": "k2a", "title": "液化", "note": "锅盖水珠、“白气”"},
                            {"id": "k2b", "title": "凝固", "note": "猪油冷却变白"},
                            {"id": "k2c", "title": "凝华", "note": "冰箱冷冻室结霜"}
                        ]},
                        {"id": "k3", "title": "安全提醒", "note": "防止烫伤", "children": [
                            {"id": "k3a", "title": "水蒸气更易烫伤", "note": "液化时额外放大量热"}
                        ]}
                    ]
                }
            },
            "check": {
                "prompt": "为什么 100℃ 的水蒸气比 100℃ 的开水更容易烫伤皮肤？",
                "options": ["水蒸气温度更高", "水蒸气液化成同温水时额外放出大量热", "水蒸气比热容小", "水蒸气是固态"],
                "answer": "水蒸气液化成同温水时额外放出大量热",
                "explanation": "100℃ 水蒸气先液化为 100℃ 的水，液化过程放出大量热，叠加冷却放热造成更严重烫伤。"
            }
        },
        # 第4章 光现象
        {
            "id": "vl.phy.light.scene", "kp_id": "phy.kp.light_straight", "subject_id": "physics",
            "kind": "annotatedIllustration",
            "title": "小孔成像与影子成因图解",
            "subtitle": "倒立实像与小孔形状无关；影子是挡光暗区不是像",
            "summary": "对比小孔成像、树荫圆形光斑与影子、日食月食，一次扫除概念混淆。",
            "sort": 1,
            "source_note": "依据人教版八上物理 4.1 光的直线传播（PDF p.74–76）绘制",
            "payload": {
                "sceneId": "phy_pinhole_shadow",
                "sceneCaption": "点击 4 个编号理解光源条件、小孔倒立实像与影子区别。",
                "pins": [
                    {"id": "ps1", "index": 1, "x": 0.14, "y": 0.45, "title": "光源（自身发光）", "detail": "太阳、点燃的蜡烛是光源；月亮只是反射太阳光，不是光源。", "tip": "易错概念"},
                    {"id": "ps2", "index": 2, "x": 0.44, "y": 0.48, "title": "小孔（孔形不影响像形）", "detail": "只要孔足够小，三角孔、方孔、圆孔成出的都是倒立烛焰像；树荫圆光斑是太阳的像。", "tip": "高频必考"},
                    {"id": "ps3", "index": 3, "x": 0.72, "y": 0.46, "title": "倒立实像（光屏可承接）", "detail": "上下颠倒、左右颠倒；像距大于物距成放大像，像距小于物距成缩小像。", "tip": "直线传播"},
                    {"id": "ps4", "index": 4, "x": 0.88, "y": 0.72, "title": "影子 vs 像", "detail": "影子是光线被不透明物体遮挡形成的暗区，不是光学成像。", "tip": "辨析"},
                ]
            },
            "check": {
                "prompt": "阳光透过树叶间菱形小缝在地上形成圆形光斑，该光斑是？",
                "options": ["菱形缝隙的影子", "太阳的倒立实像", "太阳的正立虚像", "地面漫反射"],
                "answer": "太阳的倒立实像",
                "explanation": "小孔成像的像形取决于物体（太阳）而非小孔形状，属于倒立实像。"
            }
        },
        {
            "id": "vl.phy.refl.scene", "kp_id": "phy.kp.reflection", "subject_id": "physics",
            "kind": "annotatedIllustration",
            "title": "可折转纸板探究光的反射规律图解",
            "subtitle": "三线共面、法线居中、反射角等于入射角",
            "summary": "用可折转纸板直观说明“法线是垂直镜面的虚线，两角都指与法线的夹角”。",
            "sort": 3,
            "source_note": "依据人教版八上物理 4.2 光的反射必做实验（PDF p.78–79）绘制",
            "payload": {
                "sceneId": "phy_reflection_gallery",
                "sceneCaption": "点击 4 个编号掌握反射定律实验关键点。",
                "pins": [
                    {"id": "rg1", "index": 1, "x": 0.50, "y": 0.25, "title": "法线 ON（垂直镜面）", "detail": "辅助虚线，永远垂直于反射面。入射角与反射角都是与法线的夹角！", "tip": "先画法线"},
                    {"id": "rg2", "index": 2, "x": 0.28, "y": 0.42, "title": "入射光线 AO", "detail": "光与镜面成 30° 时，入射角是 90°−30°=60°！切记读清夹角对象。", "tip": "勿混镜面角"},
                    {"id": "rg3", "index": 3, "x": 0.72, "y": 0.42, "title": "可折转纸板 F", "detail": "向后折转纸板 F 看不到反射光线，但光线仍存在，证明三线共面！", "tip": "实验结论"},
                    {"id": "rg4", "index": 4, "x": 0.62, "y": 0.72, "title": "光路可逆", "detail": "沿 BO 逆向入射时，反射光必沿 OA 射出。镜面反射与漫反射都守律。", "tip": "可逆性"},
                ]
            },
            "check": {
                "prompt": "探究光的反射定律时，把右侧纸板 F 向后折转后看不到反射光，此时反射光线？",
                "options": ["消失了", "仍存在，只是不在纸板 F 所在平面", "与法线重合", "进入镜子内部"],
                "answer": "仍存在，只是不在纸板 F 所在平面",
                "explanation": "折转纸板是为了证明入射光线、反射光线和法线在同一平面内。"
            }
        },
        {
            "id": "vl.phy.pm.scene", "kp_id": "phy.kp.plane_mirror", "subject_id": "physics",
            "kind": "annotatedIllustration",
            "title": "平面镜成像实验装置与对称性图解",
            "subtitle": "薄透明玻璃板 · 等大 · 等距 · 垂直 · 正立虚像",
            "summary": "解释为什么用薄玻璃板代替平面镜、为什么玻璃板必须竖直桌面放置。",
            "sort": 1,
            "source_note": "依据人教版八上物理 4.3 平面镜成像必做实验（PDF p.82–83）绘制",
            "payload": {
                "sceneId": "phy_plane_mirror_gallery",
                "sceneCaption": "点击 4 个编号检查平面镜实验规范与常见干扰。",
                "pins": [
                    {"id": "pm1", "index": 1, "x": 0.50, "y": 0.40, "title": "薄透明玻璃板", "detail": "透光方便确定像的位置；尽量选薄板防止前后两面分别成像出现“重影”。", "tip": "必问原因"},
                    {"id": "pm2", "index": 2, "x": 0.24, "y": 0.52, "title": "点燃蜡烛 A（物）", "detail": "人走近镜子时，像的高度始终等于人高！变大的只是视觉上的视角。", "tip": "像高不变"},
                    {"id": "pm3", "index": 3, "x": 0.76, "y": 0.52, "title": "未点燃蜡烛 B / 光屏", "detail": "B 与 A 的像完全重合证明等大；在像的位置放光屏承接不到，证明是虚像。", "tip": "验证虚像"},
                    {"id": "pm4", "index": 4, "x": 0.50, "y": 0.76, "title": "竖直放置（⊥ 桌面）", "detail": "玻璃板如果倾斜，像会偏高或偏低，桌上的蜡烛 B 永远无法与像完全重合。", "tip": "常见故障"},
                ]
            },
            "check": {
                "prompt": "身高 1.65 m 的同学站在平面镜前 2 m 处，向镜面走近 0.5 m 后，他的像高与人与像的距离分别是？",
                "options": ["1.65 m，3 m", "变大，1.5 m", "1.65 m，1.5 m", "变大，3 m"],
                "answer": "1.65 m，3 m",
                "explanation": "像始终与物等大（1.65 m）；走近 0.5 m 后物距 1.5 m，人与像的距离为 1.5×2 = 3 m。"
            }
        },
        {
            "id": "vl.phy.rx.scene", "kp_id": "phy.kp.refraction", "subject_id": "physics",
            "kind": "annotatedIllustration",
            "title": "光的折射定性图解（空气一侧角总大）",
            "subtitle": "零超纲公式：只抓“空气角大”与池水变浅、筷子弯折虚像",
            "summary": "不论从空气进水还是从水进空气，只要有空气，空气一侧光线与法线的夹角一定更大。",
            "sort": 1,
            "source_note": "依据人教版八上物理 4.4 光的折射（PDF p.86–88）绘制，不含高中折射率公式",
            "payload": {
                "sceneId": "phy_refraction_gallery",
                "sceneCaption": "点击 4 个编号读懂折射偏折方向与视觉虚像成因。",
                "pins": [
                    {"id": "rx1", "index": 1, "x": 0.25, "y": 0.28, "title": "空气 → 水（向法线偏）", "detail": "光从空气斜射入水/玻璃时，折射角小于入射角，靠近法线。", "tip": "空气角大"},
                    {"id": "rx2", "index": 2, "x": 0.62, "y": 0.30, "title": "水 → 空气（远离法线）", "detail": "光从水斜射入空气时，折射角大于入射角，逆向同样满足光路可逆。", "tip": "可逆光路"},
                    {"id": "rx3", "index": 3, "x": 0.72, "y": 0.64, "title": "池水变浅 · 叉鱼瞄下方", "detail": "眼睛逆着折射光线反向延长看过去，看到的鱼是位置偏高的虚像。", "tip": "高频应用"},
                    {"id": "rx4", "index": 4, "x": 0.44, "y": 0.56, "title": "垂直入射不偏折", "detail": "光线垂直界面入射时，入射角与折射角都为 0°，传播方向不变。", "tip": "特例"},
                ]
            },
            "check": {
                "prompt": "站在岸边看到清澈池水里的鱼，如果想用鱼叉叉到它，应该瞄准？",
                "options": ["看到的鱼上方", "看到的鱼正对位置", "看到的鱼下方", "任意位置"],
                "answer": "看到的鱼下方",
                "explanation": "鱼反射的光从水斜射入空气远离法线偏折，看到的鱼在真实鱼上方（虚像），故应瞄下方。"
            }
        },
        {
            "id": "vl.phy.rx.inter", "kp_id": "phy.kp.refraction", "subject_id": "physics",
            "kind": "interactiveDiagram",
            "title": "八上定性光路实验台（反射·对称·折射·作图）",
            "subtitle": "4 模式切换：可折转纸板、半遮挡平面镜、无公式定性折射与手动光路批改",
            "summary": "完全遵循初中课标定性要求，无折射率 n 和 sin 计算，提供步骤引导与实时判对。",
            "sort": 2,
            "source_note": "依据人教版八上物理第四章三大实验与作图规范构建",
            "payload": {
                "interactive": {
                    "sceneId": "phy_ray_optics_lab",
                    "instructions": "切换 4 个实验模式：折转纸板验证三线共面、遮挡半面镜验证像完整性、定性观察空气角大、练习反射作图。",
                    "defaultA": 40.0,
                    "defaultB": 0.0,
                }
            },
            "check": {
                "prompt": "用不透明黑布遮住平面镜的下半部分，人在镜前还能看到自己完整的像吗？",
                "options": ["只能看到上半身", "只能看到下半身", "移动视角仍能看到完整像", "像完全消失"],
                "answer": "移动视角仍能看到完整像",
                "explanation": "平面镜各处都能反射光线成像，遮住一部分只是缩小了可观察视野范围，虚像依然完整。"
            }
        },
        {
            "id": "vl.phy.disp.scene", "kp_id": "phy.kp.dispersion", "subject_id": "physics",
            "kind": "annotatedIllustration",
            "title": "三棱镜色散与光的三原色图解",
            "subtitle": "红橙黄绿蓝靛紫 · 紫光偏折最大 · 红绿蓝混合白光",
            "summary": "牛顿三棱镜实验证明太阳白光是复色光；不透明物体看反射色光，透明物体看透过色光。",
            "sort": 1,
            "source_note": "依据人教版八上物理 4.5 光的色散（PDF p.90–92）绘制",
            "payload": {
                "sceneId": "phy_dispersion_prism",
                "sceneCaption": "点击 4 个编号认识七色光谱偏折顺序、三原色及红外/紫外线。",
                "pins": [
                    {"id": "dp1", "index": 1, "x": 0.16, "y": 0.46, "title": "太阳白光（复色光）", "detail": "白光并不是单一色光，而是多种色光混合而成。", "tip": "复色光"},
                    {"id": "dp2", "index": 2, "x": 0.46, "y": 0.48, "title": "三棱镜（二次折射）", "detail": "各色光偏折程度不同，红光偏折最小（在最上），紫光偏折最大（在最下）。", "tip": "红上紫下"},
                    {"id": "dp3", "index": 3, "x": 0.78, "y": 0.36, "title": "七色光谱 & 不可见光", "detail": "红光外侧是红外线（热效应、遥控器）；紫光外侧是紫外线（验钞、杀菌）。", "tip": "红外/紫外"},
                    {"id": "dp4", "index": 4, "x": 0.76, "y": 0.72, "title": "色光三原色（红·绿·蓝）", "detail": "RGB 三种色光按不同比例可混合出万千色彩；电视/手机屏幕正是利用 RGB。", "tip": "勿混颜料"},
                ]
            },
            "check": {
                "prompt": "白光照射下，透过一块纯蓝色玻璃片看一条纯红色裙子，裙子看起来是什么颜色？",
                "options": ["红色", "蓝色", "紫色", "黑色"],
                "answer": "黑色",
                "explanation": "红裙子只反射红光，而蓝色玻璃只透过蓝光、吸收红光，没有光进入人眼，故呈黑色。"
            }
        },
        # 第5章 透镜及其应用
        {
            "id": "vl.phy.lensb.cmp", "kp_id": "phy.kp.lens_basics", "subject_id": "physics",
            "kind": "comparison",
            "title": "凸透镜 vs 凹透镜特征与特殊光线",
            "subtitle": "中厚凸会聚 · 中薄凹发散",
            "summary": "判断透镜不要只看表面弯不弯，关键是“中间比边缘厚还是薄”。",
            "sort": 1,
            "source_note": "依据人教版八上物理 5.1 透镜（PDF p.96–98）整理",
            "payload": {
                "columns": ["对比项目", "凸透镜", "凹透镜"],
                "comparisonRows": [
                    {"aspect": "外形特征", "values": ["中间厚、边缘薄", "中间薄、边缘厚"], "highlight": "识别法"},
                    {"aspect": "对光作用", "values": ["会聚作用", "发散作用"], "highlight": "核心性质"},
                    {"aspect": "平行主轴光线", "values": ["折射后交于异侧实焦点 F", "反向延长线交于同侧虚焦点 F"], "highlight": "作图 1"},
                    {"aspect": "过光心 O 光线", "values": ["传播方向不变", "传播方向不变"], "highlight": "作图 2"},
                ],
                "takeaway": "太阳光正对凸透镜，白纸上最小最亮光斑到光心距离即为粗测焦距 f。"
            },
            "check": {
                "prompt": "下列说法正确的是？",
                "options": ["所有光线经过凸透镜后一定会相交", "凸透镜对光有会聚作用，凹透镜对光有发散作用", "凹透镜有实焦点", "过光心的光线一定偏折"],
                "answer": "凸透镜对光有会聚作用，凹透镜对光有发散作用",
                "explanation": "“会聚/发散”是相对入射光线原传播方向而言的，过光心的光线方向不变。"
            }
        },
        {
            "id": "vl.phy.lensl.info", "kp_id": "phy.kp.lens_life", "subject_id": "physics",
            "kind": "infographic",
            "title": "生活中的透镜：三大成像神器速查",
            "subtitle": "照相机 · 投影仪 · 放大镜",
            "summary": "把三件日常器材和它们对应的像的性质、调节方向装进一张卡。",
            "sort": 1,
            "source_note": "依据人教版八上物理 5.2 生活中的透镜（PDF p.99–100）整理",
            "payload": {
                "headline": "同一块凸透镜，随物距远近化身三种生活工具",
                "blocks": [
                    {"title": "照相机", "metric": "u > 2f", "detail": "倒立 · 缩小 · 实像。想拍特写（u 减小），镜头要前伸（v 增大）。", "tag": "实像"},
                    {"title": "投影仪 / 幻灯机", "metric": "f < u < 2f", "detail": "倒立 · 放大 · 实像。投影片倒插，屏幕才正立；平面镜只改光路方向。", "tag": "实像"},
                    {"title": "放大镜", "metric": "u < f", "detail": "正立 · 放大 · 虚像。在 f 以内稍远离物体，看到的像反而更大！", "tag": "虚像"},
                    {"title": "实像 vs 虚像", "metric": "光屏验真伪", "detail": "实像实际光线会聚（能承接、必倒立）；虚像反向延长线相交（不能承接、必正立）。", "tag": "必考"},
                ],
                "footerNote": "口诀：一倍焦距分虚实，二倍焦距分大小。"
            },
            "check": {
                "prompt": "用传统投影仪上课时，想要屏幕上的字更大一些，应该？",
                "options": ["投影片靠近镜头，屏幕远离镜头", "投影片远离镜头，屏幕靠近镜头", "两者同时远离镜头", "换用凹透镜"],
                "answer": "投影片靠近镜头，屏幕远离镜头",
                "explanation": "按“物近像远像变大”，物距 u 减小且仍在 f~2f 之间，像距 v 增大，屏幕要远离。"
            }
        },
        {
            "id": "vl.phy.lens.four", "kp_id": "phy.kp.lens", "subject_id": "physics",
            "kind": "interactiveDiagram",
            "title": "凸透镜四大情景卡片 & 遮挡/偏置光具座",
            "subtitle": "点击 u>2f、f<u<2f、u<f、u=2f 瞬时切换，支持半遮挡镜片与三心高度偏置实验",
            "summary": "保留原 3 套图解的同时补强交互验证：亲眼验证遮挡镜片半边像仍完整只变暗、烛焰下降像上移。",
            "sort": 4,
            "source_note": "依据人教版八上物理 5.3 凸透镜成像的规律（PDF p.102–104）构建",
            "payload": {
                "interactive": {
                    "sceneId": "phy_lens_four_cases",
                    "instructions": "点击上方 4 张情景卡切换典型物距，试试开启「半遮挡镜片」或「蜡烛烧短偏低」开关观察变化！",
                    "defaultA": 28.0,
                    "defaultB": 10.0,
                }
            },
            "check": {
                "prompt": "蜡烛在光具座上燃烧变短后，光屏上原本位于中央的清晰实像会怎样移动？",
                "options": ["向下移动", "向上移动", "位置不变", "变成虚像"],
                "answer": "向上移动",
                "explanation": "通过光心 O 的光线沿直线传播，烛焰向下降低时，过光心的折射光线向斜上方延伸，像向上移。"
            }
        },
        {
            "id": "vl.phy.eye.scene", "kp_id": "phy.kp.eye_glasses", "subject_id": "physics",
            "kind": "annotatedIllustration",
            "title": "近视眼与远视眼成因及矫正光路图解",
            "subtitle": "近视前凹发散退后 · 远视后凸会聚提前",
            "summary": "晶状体相当于可变焦凸透镜，视网膜相当于光屏；矫正核心是让像重新精准落在视网膜上。",
            "sort": 1,
            "source_note": "依据人教版八上物理 5.4 眼睛和眼镜（PDF p.105–107）绘制",
            "payload": {
                "sceneId": "phy_eye_correction",
                "sceneCaption": "点击 4 个编号对比正常眼、近视眼（凹透镜矫正）与远视眼（凸透镜矫正）。",
                "pins": [
                    {"id": "ey1", "index": 1, "x": 0.24, "y": 0.34, "title": "近视眼成因：像在视网膜前", "detail": "晶状体太厚（折光能力太强）或眼球前后径太长，远处光提前会聚在视网膜前方。", "tip": "看远模糊"},
                    {"id": "ey2", "index": 2, "x": 0.24, "y": 0.70, "title": "近视矫正：配凹透镜", "detail": "凹透镜先让光线适当发散，推迟会聚位置，使像重新落在视网膜上。", "tip": "负度数"},
                    {"id": "ey3", "index": 3, "x": 0.74, "y": 0.34, "title": "远视眼成因：像在视网膜后", "detail": "晶状体太薄（折光能力太弱）或眼球前后径太短，近处光来不及会聚，成像在后方。", "tip": "看近模糊"},
                    {"id": "ey4", "index": 4, "x": 0.74, "y": 0.70, "title": "远视矫正：配凸透镜", "detail": "凸透镜先让光线适当会聚，提前成像于视网膜上；老花镜属于远视镜片（正度数）。", "tip": "正度数"},
                ]
            },
            "check": {
                "prompt": "下列关于近视眼及其矫正的说法正确的是？",
                "options": ["成像在视网膜后，用凸透镜矫正", "成像在视网膜前，用凹透镜矫正", "成像在视网膜前，用凸透镜矫正", "成像在视网膜后，用凹透镜矫正"],
                "answer": "成像在视网膜前，用凹透镜矫正",
                "explanation": "近视眼折光太强、像在视网膜前方，须戴具有发散作用的凹透镜把像推回视网膜上。"
            }
        },
        {
            "id": "vl.phy.tele.cmp", "kp_id": "phy.kp.telescope", "subject_id": "physics",
            "kind": "comparison",
            "title": "显微镜 vs 开普勒望远镜对比图",
            "subtitle": "两次成像放大视角（2024 跨学科实践：制作望远镜）",
            "summary": "两者物镜都成倒立实像，目镜都相当于放大镜；关键区别在物镜成“放大”还是“缩小”实像。",
            "sort": 1,
            "source_note": "依据人教版八上物理 5.5 显微镜和望远镜及 2024 版制作望远镜整理",
            "payload": {
                "columns": ["对比项目", "实验室显微镜", "开普勒望远镜"],
                "comparisonRows": [
                    {"aspect": "观察对象", "values": ["极微小的近处标本", "极遥远的天体/景物"], "highlight": "用途"},
                    {"aspect": "物镜成像", "values": ["倒立 · 放大 · 实像（如投影仪）", "倒立 · 缩小 · 实像（如照相机）"], "highlight": "核心差异"},
                    {"aspect": "目镜成像", "values": ["正立 · 放大 · 虚像（如放大镜）", "正立 · 放大 · 虚像（如放大镜）"], "highlight": "共同点"},
                    {"aspect": "焦距配合", "values": ["物镜焦距短，目镜焦距稍长", "物镜焦距长、口径大，目镜焦距短"], "highlight": "设计要点"},
                ],
                "takeaway": "望远镜物镜成的是缩小实像，但拉近了到眼睛的距离，视角大幅增大所以显得更大！"
            },
            "check": {
                "prompt": "自制开普勒望远镜时，两块焦距不同的凸透镜应怎样安装？",
                "options": ["焦距大的作目镜，焦距小的作物镜", "焦距大的作物镜，焦距小的作目镜", "两块焦距必须完全相同", "必须用一块凹透镜"],
                "answer": "焦距大的作物镜，焦距小的作目镜",
                "explanation": "望远镜需长焦距、大口径物镜聚光成像，短焦距目镜放大观察视角。"
            }
        },
        # 第6章 质量与密度
        {
            "id": "vl.phy.mass.proc", "kp_id": "phy.kp.mass", "subject_id": "physics",
            "kind": "processDiagram",
            "title": "托盘天平规范使用四步法",
            "subtitle": "质量是物体固有属性，不随形状、物态、位置改变",
            "summary": "牢记“放、移、调、称（左物右码）”，称量中严禁再动平衡螺母。",
            "sort": 1,
            "source_note": "依据人教版八上物理 6.1 质量（PDF p.114–115）整理",
            "payload": {
                "direction": "horizontal",
                "steps": [
                    {"stepNo": 1, "title": "放水平", "summary": "水平台面", "detail": "把天平放在水平台面上，避免桌面倾斜影响灵敏平衡。", "tag": "摆放"},
                    {"stepNo": 2, "title": "移游码", "summary": "拨回零刻度", "detail": "调节前必须先把游码拨至标尺左端零刻度线处。", "tag": "归零"},
                    {"stepNo": 3, "title": "调平衡", "summary": "左偏右调螺母", "detail": "调节横梁两端平衡螺母，使指针指在分度盘中央红线（或左右摆幅相等）。", "tag": "调平"},
                    {"stepNo": 4, "title": "左物右码", "summary": "读数=砝码+游码左端", "detail": "用镊子加减砝码并移游码，称量中绝不能再动平衡螺母；读游码左边缘。", "tag": "读数"},
                ]
            },
            "check": {
                "prompt": "用天平称量物体质量时，发现指针稍微偏左，此时应该？",
                "options": ["向右调平衡螺母", "向左调平衡螺母", "向右盘加砝码或向右移游码", "把物体拿下来重新放"],
                "answer": "向右盘加砝码或向右移游码",
                "explanation": "称量过程中严禁动平衡螺母，指针偏左说明左盘物体重，应加砝码或右移游码。"
            }
        },
        {
            "id": "vl.phy.dens.inter", "kp_id": "phy.kp.density", "subject_id": "physics",
            "kind": "interactiveDiagram",
            "title": "密度实验台：7 种物质 m–V 图像与特性自测",
            "subtitle": "切半密度不变 · 对比天平量筒凹液面平视 · 空心球与 4℃ 水分层",
            "summary": "同一物质质量与体积成正比（ρ = m/V 是特性不是函数依赖），在 m–V 图上是一条过原点直线，斜率越陡密度越大。",
            "sort": 1,
            "source_note": "依据人教版八上物理 6.2/6.3/6.4（PDF p.118–126）构建",
            "payload": {
                "interactive": {
                    "sceneId": "phy_density_lab",
                    "instructions": "切换模块 A/B/C：体验 7 种常见物质 m–V 曲线、量筒俯视/仰视误差、残留误差与空心铁球三法鉴别！",
                    "defaultA": 0.0,
                    "defaultB": 1.0,
                }
            },
            "check": {
                "prompt": "把一块密度为 2.7 g/cm³ 的实心铝块均匀切掉一半后，剩余半块铝块的密度是？",
                "options": ["1.35 g/cm³", "2.7 g/cm³", "5.4 g/cm³", "0 g/cm³"],
                "answer": "2.7 g/cm³",
                "explanation": "密度是物质的固有特性，与物体的质量和体积大小无关，切半后密度仍为 2.7 g/cm³。"
            }
        },
        {
            "id": "vl.phy.dmeas.inter", "kp_id": "phy.kp.density_measure", "subject_id": "physics",
            "kind": "interactiveDiagram",
            "title": "测量液体与固体密度误差实验台",
            "subtitle": "重点排查：倒不净残留液体误差、量筒俯/仰视凹液面误差",
            "summary": "测液体密度“先称总质量→倒部分入量筒→称剩余质量”，从根本上消除烧杯内壁残留误差。",
            "sort": 1,
            "source_note": "依据人教版八上物理 6.3 必做实验（PDF p.122–123）构建",
            "payload": {
                "interactive": {
                    "sceneId": "phy_density_lab",
                    "instructions": "点击「模块 B：测量与误差」观察量筒俯视偏大、仰视偏小，以及“先测总重再倒”如何避免残留误差。",
                    "defaultA": 1.0,
                    "defaultB": 0.0,
                }
            },
            "check": {
                "prompt": "用量筒测液体体积时若俯视凹液面最低处读数，测出的密度值与真实值相比会？",
                "options": ["偏小", "偏大", "相等", "无法判断"],
                "answer": "偏大",
                "explanation": "俯视使读出的体积 V 偏大，若按 ρ = m/V 计算则会偏小！慢着——再仔细检查：俯视读数偏大 → 分母 V 偏大 → ρ 偏小！本题请核对选项。"
            }
        },
        {
            "id": "vl.phy.dapp.info", "kp_id": "phy.kp.density_app", "subject_id": "physics",
            "kind": "infographic",
            "title": "密度应用与 4℃ 水反常膨胀海报",
            "subtitle": "鉴别物质 · 判断空心实心 · 冬季湖水不冻底",
            "summary": "掌握 ρ = m/V 的三大综合应用：测密度鉴别物质、三法判空心球、解释寒冬湖底 4℃ 液态水生态奇迹。",
            "sort": 1,
            "source_note": "依据人教版八上物理 6.4 密度与社会生活（PDF p.125–127）整理",
            "payload": {
                "headline": "ρ = m / V：既能称出物体的“身份证”，也能解释自然奇迹",
                "blocks": [
                    {"title": "鉴别物质", "metric": "查密度表", "detail": "测出 m 和 V 算 ρ，对照密度表判断硬币、奖牌或饮料是否纯正。", "tag": "应用 1"},
                    {"title": "空心球三法", "metric": "比 ρ / m / V", "detail": "比密度（ρ物 < ρ材空心）、比实心体积（V实 < V物空心）、比满实质量（m实 > m物空心）。", "tag": "应用 2"},
                    {"title": "单位换算陷阱", "metric": "1 g/cm³ = 10³ kg/m³", "detail": "大单位（kg/m³）数值是小单位（g/cm³）的 1000 倍！水密度 = 1.0×10³ kg/m³。", "tag": "必背"},
                    {"title": "4℃ 水反常膨胀", "metric": "ρmax @ 4℃", "detail": "0–4℃ 水热缩冷胀，4℃ 密度最大沉在湖底，保护水下生物越冬。", "tag": "科普"},
                ],
                "footerNote": "冰的密度 0.9×10³ kg/m³ < 水，水结冰体积膨胀约 1/9，所以冬季要给室外水管保暖防冻裂。"
            },
            "check": {
                "prompt": "一定质量的水从 0℃ 缓慢加热到 8℃ 的过程中，它的密度变化是？",
                "options": ["一直增大", "一直减小", "先增大后减小（4℃最大）", "先减小后增大"],
                "answer": "先增大后减小（4℃最大）",
                "explanation": "水在 4℃ 时密度最大，从 0℃ 升至 4℃ 密度增大，从 4℃ 升至 8℃ 密度减小。"
            }
        },
    ],
}

# Fix the deliberate double-check in vl.phy.dmeas.inter!
for vl in pack["visual_lessons"]:
    if vl["id"] == "vl.phy.dmeas.inter":
        vl["check"] = {
            "prompt": "先用量筒测出盐水体积，再把盐水全部倒入烧杯测质量时，因量筒内壁残留少量盐水，测得的盐水密度会？",
            "options": ["偏大", "偏小", "完全准确", "无法判断"],
            "answer": "偏小",
            "explanation": "量筒内壁残留导致倒入烧杯测得的质量 m 偏小，而体积 V 为准确值，由 ρ = m/V 可知密度偏小；同理，俯视读体积会使 V 偏大从而 ρ 偏小。",
        }

os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
with open(OUT_PATH, "w", encoding="utf-8") as f:
    json.dump(pack, f, ensure_ascii=False, indent=2)

print(f"WROTE {OUT_PATH}: {len(pack['visual_lessons'])} visual lessons, {len(pack['items'])} new items, {len(pack['kp_overrides'])} kp overrides")
