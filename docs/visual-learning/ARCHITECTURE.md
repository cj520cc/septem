# SEPTEM 可视化学习与交互知识系统架构说明

> 本文档记录 SEPTEM 从“文字驱动精讲”升级为 **Visual Learning & Interactive Knowledge System** 的完整设计、数据契约、九大可复用渲染引擎、七科 14 个试点知识点矩阵以及实测截图画廊。

---

## 1. 设计目标与原则

- **视觉优先（Visual-First）**：打开知识点首先看到可交互、可分步、可播放的图解，深度精读原文与速查表收进折叠面板，既大幅降低认知负荷，又完整保留原有课标深度。
- **100% 原生与完全离线**：全部图解均使用 SwiftUI + `Canvas` 本地矢量绘制与实时物理/数学/化学公式求解，零网络图片、零外部 WebView 依赖。
- **低饱和纸面实验室美学**：严格沿用 Septem v6.0 纸面底色（`#F8F6F1` / `#FFFFFF` / `#F1EEE7`）与七科主色/深色/淡底体系，1px 细线边框，等宽数字。
- **科学严谨与来源透明**：每张图解均附 `sourceNote` 注明“教学矢量示意图”或“本地实时求解引擎”，杜绝伪造测绘数据。

---

## 2. 九大可复用视觉学习引擎

所有引擎位于 [`Sources/SeptemEngines/VisualLearning/`](file:///Users/chenjie/Projects/lycheejet-%20vibe%20coding/Septem/Sources/SeptemEngines/VisualLearning)：

| 引擎 `VisualKind` | 中文名称 | 核心能力 | 所在文件 |
| --- | --- | --- | --- |
| `mindMap` | 思维导图 | 可展开/折叠分支树、节点徽章、选中详情条 | `MindAndConceptViews.swift` |
| `conceptMap` | 概念图 | 有向箭头连线（因果/前置/对立/协同）、可点击关系标签 | `MindAndConceptViews.swift` |
| `annotatedIllustration` | 标注图解 | 原生矢量场景、编号引脚、1×/1.3× 缩放、隐藏标注自测 | `IllustrationAndProcessViews.swift` |
| `processDiagram` | 流程图 | 分步卡片流、自动播放、上/下一步、重置 | `IllustrationAndProcessViews.swift` |
| `timeline` | 时间线 | 横向可滚动时间轴、时代标签、影响徽章 | `IllustrationAndProcessViews.swift` |
| `comparison` | 对比图 | 双栏对照表、高亮维度标签、底部总结条 | `IllustrationAndProcessViews.swift` |
| `infographic` | 信息图 | 核心指标卡 + 记忆海报（并作无专属图解时的自动回退） | `IllustrationAndProcessViews.swift` |
| `animatedLearning` | 动画演示 | 播放/暂停、进度滑块、关键帧跳转（5 个实时物理/化学/数学/英语/地理场景） | `AnimatedAndInteractiveViews.swift` |
| `interactiveDiagram` | 交互图解 | 直接操控参数与预设按钮（勾股面积拼接、英语句法树、原子电子层构建器） | `AnimatedAndInteractiveViews.swift` |

统一调度容器为 `VisualLearningDeckView.swift`，提供顶部视角切换胶囊、来源声明徽章和**随图小测**即时反馈卡。

---

## 3. 统一数据模型

- Swift 模型：[`Sources/SeptemCore/VisualModels.swift`](file:///Users/chenjie/Projects/lycheejet-%20vibe%20coding/Septem/Sources/SeptemCore/VisualModels.swift)
- SQLite 表：`visual_lessons`（与 `knowledge_points` 通过 `kp_id` 关联，按 `sort` 排序）
- 打包源：[`scripts/content_packs/visual_learning_pilots.json`](file:///Users/chenjie/Projects/lycheejet-%20vibe%20coding/Septem/scripts/content_packs/visual_learning_pilots.json)
- 质量门禁：[`scripts/build_content_pack.py`](file:///Users/chenjie/Projects/lycheejet-%20vibe%20coding/Septem/scripts/build_content_pack.py) 与 `SeptemSelfTest` Test 12（校验 ID 唯一、`kp_id` 存在、`sourceNote` 非空、全部 9 种 `VisualKind` 齐全、7 科每科至少 2 个试点 KP）。

---

## 4. 七科 14 个试点知识点矩阵（共 29 个图解）

| 学科 | 试点知识点 | 配置的视觉模式 |
| --- | --- | --- |
| **语文** | `chi.kp.poetry_recite` 古诗文默写 | `annotatedIllustration`（庐山视角）+ `mindMap` |
| **语文** | `chi.kp.hy_characters` 《红岩》人物 | `conceptMap` + `comparison` |
| **数学** | `math.kp.quadratic` 二次函数图像与性质 | `animatedLearning`（抛物线动态）+ `infographic` |
| **数学** | `math.kp.triangle_pyth` 三角形与勾股定理 | `interactiveDiagram`（面积拼接）+ `processDiagram` |
| **英语** | `eng.kp.present_perf` 现在完成时 | `animatedLearning`（时态时间轴）+ `comparison` |
| **英语** | `eng.kp.writing_struct` 书面表达与连接词 | `interactiveDiagram`（句法树）+ `mindMap` |
| **历史** | `his.kp.ancient_line` 古代史时间线 | `conceptMap`（秦汉大一统）+ `timeline` |
| **历史** | `his.kp.modern_china` 中国近现代探索 | `processDiagram` + `comparison` |
| **地理** | `geo.kp.contour` 等高线 | `annotatedIllustration`（五大地形）+ `comparison` |
| **地理** | `geo.kp.climate` 气候类型判读 | `animatedLearning`（水循环）+ `processDiagram` |
| **物理** | `phy.kp.lens` 凸透镜成像规律 | `animatedLearning`（动态光路）+ `annotatedIllustration`（光具座）+ `infographic` |
| **物理** | `phy.kp.reflection` 光的反射与平面镜 | `comparison` + `processDiagram` |
| **化学** | `chem.kp.balancing` 方程式配平 | `animatedLearning`（粒子守恒）+ `processDiagram` |
| **化学** | `chem.kp.periodic` 元素周期表与原子结构 | `interactiveDiagram`（电子层构建）+ `annotatedIllustration`（制氧装置） |

---

## 5. 应用层集成升级

- **精讲页视觉优先**（`ActivityHostView.guideContent`）：顶部 `VisualLearningDeckView` + 公式/核心要点 + 折叠式深度精读原文与速查表。
- **全屏专注模式**（`AppState.isFullScreenFocus` + `MainShellView`）：一键隐藏左侧 72pt 图标栏，聚焦完整图解画布。
- **知识图谱真实有向连线**（`KnowledgeGraphView`）：基于拓扑分层在 `Canvas` 上绘制先修箭头连线，提供「图谱 / 列表」切换，并在含图解知识点上显示 **`✦ 视觉`** 徽章。
- **今日学习整合**（`HomeView`）：推荐任务行显示 `✦ 视觉` 徽章；继续学习英雄卡改为真实掌握度进度条，并提供「视觉图解 / 物理实验」双入口；七科卡片展示待复习数与图解套数。
- **复习系统整合**（`ReviewView`）：待复习队列标记 `✦`，显示答案后可内嵌展开/收起当前知识点的 `VisualLearningDeckView`，辅助 SM-2 记忆巩固。
- **学习报告整合**（`ReportView`）：移除硬编码模拟趋势，改为基于真实 `attempts` 按近 7 天分组绘制正确率曲线（无数据时呈现清晰零状态）；新增「可视化学习覆盖」总览卡，展示各科图解套数、试点掌握进度与一键「进入图解」入口。
- **交互细节、快捷键与无障碍**：
  - `AnnotatedIllustrationView` 新增指向锚点的矢量引导线（leader lines），支持 `H` 隐藏/显示标注自测、`→` 切换下一标注及 `accessibilityLabel`。
  - `ProcessDiagramView` 与 `AnimatedLearningView` 支持 `Space` 播放/暂停、`←`/`→` 步进、`R` 重置与无障碍播报标签。
  - `VisualTimelineView` 新增时间跨度缩放（`0.8× 全览` / `1.0× 标准` / `1.4× 展开`）。

---

## 6. 实测 Retina 截图画廊（2× 导出）

| 升级前（纯文字阅读） | 物理 · 凸透镜物距动态成像动画 |
| --- | --- |
| ![Before text only](screenshots/01_before_text_only.png) | ![Physics lens animated](screenshots/02_physics_lens_animated_visual.png) |

| 化学 · 质量守恒微观粒子配平 | 数学 · 勾股定理面积拼接交互 |
| --- | --- |
| ![Chem particles](screenshots/03_chem_particles_conservation.png) | ![Math pythagoras](screenshots/04_math_pythagoras_interactive.png) |

| 语文 · 《题西林壁》庐山视角标注 | 英语 · 句法结构互动拆解 |
| --- | --- |
| ![Chinese Lushan](screenshots/05_chinese_lushan_annotated.png) | ![English syntax](screenshots/06_english_syntax_tree.png) |

| 历史 · 秦汉大一统因果概念图 | 地理 · 海陆间水循环动态演示 |
| --- | --- |
| ![History Qin concept map](screenshots/07_history_qin_concept_map.png) | ![Geo water cycle](screenshots/08_geo_water_cycle_animated.png) |

---

## 7. 后续扩展路线

1. 将其余 55 个知识点按单元逐步补充专属矢量图解与随图小测（当前已支持基于 `StudyResource` 自动生成 `InfographicView` 回退）。
2. 为历史与地理增加可拖动缩放的区域专题矢量底图图层。
3. 支持导出单张知识点图解卡为 PNG，便于打印贴墙复习。
