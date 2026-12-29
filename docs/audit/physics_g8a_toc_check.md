# 人教版八年级上册物理教材目录核验与重排审计（Issue #11）

> 审计日期：2026-12-29
> 核验依据：
> 1. **2012审定·2022印次人教版八上物理 PDF**（ChinaTextbook 公开电子课本，131 页，本地核验样本 `/tmp/pep_physics_g8a.pdf`，文内页码 1–124，目录见 PDF p.4–5）。
> 2. **2024审定新版人教版八上物理（依据 2022 新课标）目录核对**：确认跨学科实践节与部分节题调整，作为当前 `SEPTEM` 章节与编码对齐参考。
> 3. **SEPTEM 现有离线内容包**（`Resources/ContentPack/content.septemcontent`，commit `d91c3e0`）。

---

## 一、双版目录 ↔ SEPTEM 映射总表

| 序 (`sort`) | 2024 审定新版目录 | 2012 审定 PDF 目录（页码） | SEPTEM `unit_id` | 人教 `chapter_id` | `kp_id` | 统一编码 | 课标 aligned 标题 | 变动说明 |
|---:|---|---|---|---|---|---|---|---|
| 0 | 绪言 开启科学探索之旅 | 致同学们 / 科学之旅（p.1–8） | `phy.u.intro` | `phy.pep.g8u0` | `phy.kp.science_intro` | `WL-0.1` | 开启科学探索之旅 | 新增绪言章与 5 题（含 Lv.4），同步新增 `phy.bnu.g8u0` |
| 1 | 第一章 机械运动 · 1.1 长度和时间的测量 | 第一章 1.1（p.10–15） | `phy.u.mech_motion` | `phy.pep.g8u1` | `phy.kp.length_time` | `WL-1.1` | 长度和时间的测量 | 由 `WL-0.1` 重编 |
| 1 | 1.2 运动的描述 | 1.2 运动的描述（p.16–18） | `phy.u.mech_motion` | `phy.pep.g8u1` | `phy.kp.motion_desc` | `WL-1.2` | 运动的描述 | 由 `WL-0.2` 重编 |
| 1 | 1.3 运动的快慢 | 1.3 运动的快慢（p.19–22） | `phy.u.mech_motion` | `phy.pep.g8u1` | `phy.kp.speed` | `WL-1.3` | 运动的快慢 | 由 `WL-0.3` 重编 |
| 1 | 1.4 速度的测量 | 1.4 测量平均速度（p.23–25） | `phy.u.mech_motion` | `phy.pep.g8u1` | `phy.kp.avg_speed_exp` | `WL-1.4` | 速度的测量（测量平均速度） | 兼容 2024/2012 节名；保留原 ID |
| 2 | 第二章 声现象 · 2.1 声音的产生与传播 | 第二章 2.1（p.27–31） | `phy.u.sound` | `phy.pep.g8u2` | `phy.kp.sound_prod_prop` | `WL-2.1` | 声音的产生与传播 | 由 `WL-0.5` 重编 |
| 2 | 2.2 声音的特性 | 2.2 声音的特性（p.32–37） | `phy.u.sound` | `phy.pep.g8u2` | `phy.kp.sound_traits` | `WL-2.2` | 声音的特性 | 由 `WL-0.6` 重编 |
| 2 | 2.3 声的利用 | 2.3 声的利用（p.38–41） | `phy.u.sound` | `phy.pep.g8u2` | `phy.kp.sound_use` | `WL-2.3` | 声的利用 | 由 `WL-0.7` 重编 |
| 2 | 2.4 噪声的危害和控制 | 2.4 噪声的危害和控制（p.42–45） | `phy.u.sound` | `phy.pep.g8u2` | `phy.kp.noise_ctrl` | `WL-2.4` | 噪声的危害和控制 | 由 `WL-0.8` 重编 |
| 2 | 2.5 跨学科实践：制作隔音房间模型 | （2024 新课标增设） | `phy.u.sound` | `phy.pep.g8u2` | `phy.kp.soundproof_practice` | `WL-2.5` | 跨学科实践：制作隔音房间模型 | 由 `WL-0.9` 重编，对应 `proj.soundproof_room` |
| 3 | 第三章 物态变化 · 3.1 温度 | 第三章 3.1 温度（p.47–52） | `phy.u.phase_change` | `phy.pep.g8u3` | `phy.kp.temperature` | `WL-3.1` | 温度与温度计 | 由 `WL-0.10` 重编 |
| 3 | 3.2 熔化和凝固 | 3.2 熔化和凝固（p.53–57） | `phy.u.phase_change` | `phy.pep.g8u3` | `phy.kp.melting` | `WL-3.2` | 熔化和凝固 | 由 `WL-0.11` 重编 |
| 3 | 3.3 汽化和液化 | 3.3 汽化和液化（p.58–63） | `phy.u.phase_change` | `phy.pep.g8u3` | `phy.kp.vaporization` | `WL-3.3` | 汽化和液化 | 由 `WL-0.12` 重编 |
| 3 | 3.4 升华和凝华 | 3.4 升华和凝华（p.64–67） | `phy.u.phase_change` | `phy.pep.g8u3` | `phy.kp.sublimation` | `WL-3.4` | 升华和凝华 | 由 `WL-0.13` 重编 |
| 3 | 3.5 跨学科实践：探索厨房中的物态变化问题 | （2024 新课标增设） | `phy.u.phase_change` | `phy.pep.g8u3` | `phy.kp.phase_practice` | `WL-3.5` | 跨学科实践：厨房中的物态变化与水循环 | 由 `WL-0.14` 重编 |
| 4 | 第四章 光现象 · 4.1 光的直线传播 | 第四章 4.1（p.69–72） | `phy.u.optics` | `phy.pep.g8u4` | `phy.kp.light_straight` | `WL-4.1` | 光的直线传播 | 新增干净 `phy.pep.g8u4` 取代旧混杂 `phy.pep.45` |
| 4 | 4.2 光的反射 | 4.2 光的反射（p.73–76） | `phy.u.optics` | `phy.pep.g8u4` | `phy.kp.reflection` | `WL-4.2` | 光的反射 | 聚焦反射定律、镜面与漫反射 |
| 4 | 4.3 平面镜成像 | 4.3 平面镜成像（p.77–80） | `phy.u.optics` | `phy.pep.g8u4` | `phy.kp.plane_mirror` | `WL-4.3` | 平面镜成像 | 纳入 `phy.pep.g8u4`（原 `phy.pep.45` 遗漏） |
| 4 | 4.4 光的折射 | 4.4 光的折射（p.81–84） | `phy.u.optics` | `phy.pep.g8u4` | `phy.kp.refraction` | `WL-4.4` | 光的折射 | 定性规律“空气中的角总是大角” |
| 4 | 4.5 光的色散 | 4.5 光的色散（p.85–88） | `phy.u.optics` | `phy.pep.g8u4` | `phy.kp.dispersion` | `WL-4.5` | 光的色散 | 纳入 `phy.pep.g8u4`（原 `phy.pep.45` 遗漏） |
| 5 | 第五章 透镜及其应用 · 5.1 透镜 | 第五章 5.1 透镜（p.90–93） | `phy.u.lens_app` | `phy.pep.g8u5` | `phy.kp.lens_basics` | `WL-5.1` | 透镜 | 由 `WL-1.4a` 重编 |
| 5 | 5.2 生活中的透镜 | 5.2 生活中的透镜（p.94–96） | `phy.u.lens_app` | `phy.pep.g8u5` | `phy.kp.lens_life` | `WL-5.2` | 生活中的透镜 | 由 `WL-1.4b` 重编 |
| 5 | 5.3 凸透镜成像的规律 | 5.3 凸透镜成像的规律（p.97–99） | `phy.u.lens_app` | `phy.pep.g8u5` | `phy.kp.lens` | `WL-5.3` | 凸透镜成像的规律 | **关键修复**：从 `phy.u.optics` 迁入 `phy.u.lens_app`（保留原 ID） |
| 5 | 5.4 眼睛和眼镜 | 5.4 眼睛和眼镜（p.100–102） | `phy.u.lens_app` | `phy.pep.g8u5` | `phy.kp.eye_glasses` | `WL-5.4` | 眼睛和眼镜 | 由 `WL-1.5` 重编 |
| 5 | 5.5 跨学科实践：制作望远镜 | 5.5 显微镜和望远镜（p.103–106） | `phy.u.lens_app` | `phy.pep.g8u5` | `phy.kp.telescope` | `WL-5.5` | 显微镜和望远镜（跨学科实践：制作望远镜） | 兼顾两版节题；保留原 ID |
| 6 | 第六章 质量与密度 · 6.1 质量 | 第六章 6.1 质量（p.108–112） | `phy.u.mass_density` | `phy.pep.g8u6` | `phy.kp.mass` | `WL-6.1` | 质量与托盘天平 | 由 `WL-1.7` 重编 |
| 6 | 6.2 密度 | 6.2 密度（p.113–116） | `phy.u.mass_density` | `phy.pep.g8u6` | `phy.kp.density` | `WL-6.2` | 密度及其特性 | 由 `WL-1.8` 重编 |
| 6 | 6.3 测量液体和固体的密度 | 6.3 测量物质的密度（p.117–119） | `phy.u.mass_density` | `phy.pep.g8u6` | `phy.kp.density_measure` | `WL-6.3` | 测量液体和固体的密度 | 由 `WL-1.9` 重编 |
| 6 | 6.4 密度的应用 | 6.4 密度与社会生活（p.120–123） | `phy.u.mass_density` | `phy.pep.g8u6` | `phy.kp.density_app` | `WL-6.4` | 密度的应用（密度与社会生活） | 由 `WL-1.10` 重编 |

> **说明**：`unit_id`、`chapter_id`、`kp_id` 全部保留既有稳定主键，仅新增绪言章与干净 `phy.pep.g8u4`、`phy.bnu.g8u0`、`phy.bnu.g8u5_light`，确保用户历史作答与复习记录可无缝映射。

---

## 二、教材核心实验、演示与“想想做做”清单（已核验 PDF 页码）

| 章节 | 栏目与实验名称 | PDF/课本页码 | SEPTEM 交互/图解落点 |
|---|---|---|---|
| 绪言 | 演示：冷水让沸水重新沸腾、漏斗吹乒乓球、放大镜看远近、磁铁吸引回形针；想想做做：吹硬币/吸管 | PDF p.8–9（书 p.1–5） | `phy_intro_experiments`（标注图解） |
| 绪言 | 科学之旅/伽利略摆的等时性探究思路 | PDF p.12–13（书 p.6–8） | `res.phy.intro` 精讲 & 5 道启蒙题 |
| 第1章 1.1 | 实验：用刻度尺测长度、用停表测时间 | PDF p.17, p.19（书 p.12–14） | `phy_uniform_motion_graphs` + 单元精讲 |
| 第1章 1.4 | **必做实验**：测量小车沿斜面下滑的平均速度（含扩展：超声波/位置传感器） | PDF p.28–29（书 p.23–24） | `phy_speed_slope` + `PhysicsLabView.slopeSpeed` |
| 第2章 2.1 | 演示：真空罩听闹钟声音（介质传声）；想想做做：轻敲桌面听固体传声 | PDF p.32–34（书 p.27–29） | `phy_sound_world`（标注图解） |
| 第2章 2.2 | 演示：钢尺振动测音调、音叉响度与波形、示波器观察音色波形 | PDF p.37–40（书 p.32–35） | `phy_sound_wave_lab` + `PhysicsLabView.soundWave` |
| 第2章 2.4 | 演示：噪声波形与控制途径；跨学科实践：隔音房间模型 | PDF p.45（书 p.42–45） | `phy_sound_world` + `proj.soundproof_room` |
| 第3章 3.1 | 实验：用温度计测量水的温度 | PDF p.54（书 p.49–51） | 精讲与 `phy_phase_cycle` 配套卡片 |
| 第3章 3.2 | **必做实验**：探究固体熔化时温度的变化规律（海波 vs 石蜡） | PDF p.58–60（书 p.53–55） | `phy_melting_boiling_curves`（动态曲线） |
| 第3章 3.3 | 想想做做：酒精袋汽化/液化；**必做实验**：探究水沸腾前后温度变化特点 | PDF p.63–65（书 p.58–61） | `phy_melting_boiling_curves`（沸腾曲线） |
| 第3章 3.4 | 想想做做：碘的升华与凝华、人造霜 | PDF p.69, p.71（书 p.64–66） | `phy_phase_cycle`（6 条不重叠弧形箭头） |
| 第4章 4.1 | 演示：光在气体/水/玻璃中直线传播；想想做做：自制小孔成像盒 | PDF p.75（书 p.69–71） | `phy_pinhole_shadow` |
| 第4章 4.2 | **必做实验**：探究光反射时的规律（可折转纸板、入射角与反射角、光路可逆） | PDF p.78–79（书 p.73–75） | `phy_reflection_gallery` + `phy_ray_optics_lab` |
| 第4章 4.3 | **必做实验**：探究平面镜成像的特点（薄玻璃板、等大等距对称、虚像检验） | PDF p.82–83（书 p.77–79） | `phy_plane_mirror_gallery` + `phy_ray_optics_lab` |
| 第4章 4.4 | 实验：光从空气斜射入水/玻璃时的折射方向 | PDF p.86（书 p.81–83） | `phy_refraction_gallery` + `phy_ray_optics_lab` |
| 第4章 4.5 | 演示：三棱镜分解太阳光；想想做做：水盘平面镜色散 | PDF p.90（书 p.85–86） | `phy_dispersion_prism` |
| 第5章 5.1 | 演示：凸透镜会聚/凹透镜发散；想想做做：正对太阳光测焦距 | PDF p.97（书 p.90–92） | 精讲与 `PhysicsLabView.lens` |
| 第5章 5.2 | 想想做做：自制模拟照相机与水滴放大镜；演示：投影仪成像 | PDF p.99–100（书 p.94–96） | `phy_lens_four_cases` |
| 第5章 5.3 | **必做实验**：探究凸透镜成像的规律（三心一线、半遮挡、动态规律） | PDF p.102–104（书 p.97–99） | `phy_lens_four_cases` + `PhysicsLabView.lens` |
| 第5章 5.4 | 实验：模拟近视眼与远视眼矫正 | PDF p.107（书 p.100–102） | `phy_eye_correction` |
| 第5章 5.5 | 想想做做：双凸透镜组装开普勒望远镜（2024 跨学科实践） | PDF p.109（书 p.103–105） | 精讲与随图小测 |
| 第6章 6.1 | 实验：用托盘天平测量固体和液体的质量 | PDF p.115（书 p.109–111） | `phy_density_lab` 模块 B |
| 第6章 6.2 | 实验：探究同种物质质量与体积的关系（`m-V` 图像） | PDF p.118（书 p.113–115） | `phy_density_lab` 模块 A |
| 第6章 6.3 | **必做实验**：测量盐水和小石块的密度（量筒凹液面平视、排水法、残留误差） | PDF p.122–123（书 p.117–119） | `phy_density_lab` 模块 B |
| 第6章 6.4 | 想想做做：气体热胀冷缩与密度应用、鉴别物质/空心判断/4℃水反常膨胀 | PDF p.125–128（书 p.120–123） | `phy_density_lab` 模块 C |

---

## 三、超纲与高中公式边界核查

1. **Snell 定律 `n₁ sin i = n₂ sin r`**：
   - 原 `exp.phy.snell` 已移出八上活跃实验台并设 `is_archived = 1`。
   - 新版 `phy_ray_optics_lab` 与 `PhysicsLabView.rayOptics` **仅展示定性规律**（“空气一侧角总是大角”、光路可逆、垂直入射方向不变），不出现折射率 `n` 或正弦公式。
2. **高斯透镜公式 `1/f = 1/u + 1/v` / `1/v = 1/f - 1/u`**：
   - `visual_learning_pilots.json` 中 `vl.phy.lens.anim` 原 `summary` 与 `source_note` 提及 `1/v = 1/f - 1/u` 与“高斯公式”，已清理为初中课标口径（仅用 `u` 与 `f/2f` 区间及“物近像远像变大”规律）。
   - `PhysicsLabView.lens` 移除“拓展读数（高中定量）”中的 `1/f = 1/u + 1/v` 公式展示，学生面聚焦“三心一线、半遮挡不变形只变暗、物距区间与成像性质”。
3. **眼镜度数 `Φ = 1/f`**：
   - 核验 2012/2022 印次 PDF p.106（书 p.101 科学世界《眼镜的度数》），该公式属于教材明确出现的科学世界科普阅读内容；题目 `q.phy.opt.eg.6` 与 `q.phy.opt.eg.7` 均标明约定口径，予以保留。

---

## 四、可逆归档清单（方案 A：`is_archived = 1`）

| 数据表 | 归档 ID | 归档原因 |
|---|---|---|
| `units` | `phy.u.pressure`, `phy.u.machines`, `phy.u.elec` | 属于八下/九全，不在八上物理活跃目录 |
| `knowledge_points` | `phy.kp.pressure`, `phy.kp.buoyancy`, `phy.kp.lever_pulley`, `phy.kp.ohm_power` | 属于八下/九全；保留 ID 与历史数据，前端不再展示 |
| `items` | 上述 4 个归档 KP 下的全部题目（含 `q.phy.1` 等） | 自动随归档 KP 标记 `is_archived = 1`，避免污染练习与质量门禁 |
| `textbook_chapters` | `phy.pep.45`, `phy.pep.46`, `phy.pep.47`, `phy.bnu.48`, `phy.bnu.49`, `phy.bnu.50` | 旧混杂章（45/48 混入凸透镜且缺平面镜/色散）及八下/九全章节 |
| `unit_exams` | `exam.phy.g8u4` | 旧混杂“第四章 光现象与凸透镜成像”单元测，被干净的 `exam.phy.g8u4_light`（12题）与 `exam.phy.g8u5_lens`（12题）替代 |
| `experiments` | `exp.phy.snell`, `exp.phy.mech`, `exp.phy.elec` | 超纲折射率实验与八下/九全力学/电学实验 |

---

## 五、三个维护者确认问题的决议

1. **归档策略**：采用 **方案 A（`is_archived INTEGER NOT NULL DEFAULT 0` 可逆归档）**，保留全部旧表记录与历史主键，在 `ContentStore` / `AppState` / 视图层统一过滤。
2. **是否纳入绪言**：**是**，新增 `phy.u.intro`（`sort=0`）、`phy.pep.g8u0`、`phy.bnu.g8u0`、`phy.kp.science_intro`（`WL-0.1`），配精讲 `res.phy.intro`、闪卡、5 题（含 Lv.4）与 `phy_intro_experiments` 图解。
3. **第五章四种成像情景**：保留原有 3 套 `phy.kp.lens` 视觉课件并新增 `phy_lens_four_cases` 交互卡片（`u>2f`、`f<u<2f`、`u<f`、`u=2f` 及 `u=f` 边界提示），直连支持“半遮挡镜片”和“三心高度偏置”开关的实时光具座实验台。
