#!/usr/bin/env python3
"""
Septem offline content pack builder.
Generates Resources/ContentPack/content.septemcontent (SQLite + FTS5)
and Resources/ContentPack/manifest.json with SHA-256 verification.
"""
import hashlib
import json
import os
import sqlite3
import sys
from datetime import datetime, timezone

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "Resources", "ContentPack")
DB_PATH = os.path.join(OUT_DIR, "content.septemcontent")
MANIFEST_PATH = os.path.join(OUT_DIR, "manifest.json")

SUBJECTS = [
    ("chinese", "语文", "#D98590", "#8A3F4B", "#F9E9EB", 1),
    ("math",    "数学", "#6F94D9", "#34518F", "#E9EFFA", 2),
    ("english", "英语", "#5FB2BA", "#226A72", "#E4F3F4", 3),
    ("history", "历史", "#D6B15E", "#7A5F17", "#F7F0DE", 4),
    ("geo",     "地理", "#7DB591", "#3A6B4C", "#E8F2EC", 5),
    ("physics", "物理", "#E39B66", "#99521F", "#FAEADE", 6),
    ("chem",    "化学", "#A38CD6", "#5C468F", "#EEE9F8", 7),
]

DOMAINS = [
    ("chi.reading", "chinese", "阅读与鉴赏", 1),
    ("chi.writing", "chinese", "表达与交流", 2),
    ("math.algebra", "math", "数与代数", 1),
    ("math.geometry", "math", "图形与几何", 2),
    ("math.stats", "math", "统计与概率", 3),
    ("eng.lang", "english", "语言知识与技能", 1),
    ("eng.comm", "english", "主题语篇与交际", 2),
    ("his.china", "history", "中国历史", 1),
    ("his.world", "history", "世界历史", 2),
    ("geo.earth", "geo", "地球与地图", 1),
    ("geo.region", "geo", "中国与世界地理", 2),
    ("phy.mech", "physics", "运动和相互作用", 1),
    ("phy.optics", "physics", "光学", 2),
    ("phy.elec", "physics", "电学与磁学", 3),
    ("chem.matter", "chem", "物质的组成与结构", 1),
    ("chem.change", "chem", "物质的化学变化", 2),
]

UNITS = [
    ("chi.u.poetry", "chinese", "chi.reading", "古诗文经典诵读", "七年级", "上学期", 1),
    ("chi.u.prose", "chinese", "chi.reading", "名著导读与现代文", "八年级", "上学期", 2),
    ("chi.u.writing", "chinese", "chi.writing", "写作与口语表达", "九年级", "上学期", 3),
    ("math.u.coord", "math", "math.algebra", "平面直角坐标系与函数基础", "八年级", "下学期", 1),
    ("math.u.linear", "math", "math.algebra", "一次函数（八下）", "八年级", "下学期", 2),
    ("math.u.quadratic", "math", "math.algebra", "二次函数与反比例函数", "九年级", "上学期", 3),
    ("math.u.geom", "math", "math.geometry", "三角形、勾股定理与圆", "八年级", "上学期", 4),
    ("math.u.stats", "math", "math.stats", "数据统计与概率初步", "九年级", "下学期", 5),
    ("eng.u.unit6", "english", "eng.comm", "Unit 6 听力与跟读", "八年级", "下学期", 1),
    ("eng.u.vocab", "english", "eng.lang", "课标核心词汇与拼写", "七年级", "上学期", 2),
    ("eng.u.grammar", "english", "eng.lang", "时态、语态与从句", "八年级", "下学期", 3),
    ("eng.u.writing", "english", "eng.comm", "写作与情景表达", "九年级", "上学期", 4),
    ("his.u.ancient", "history", "his.china", "中国古代史", "七年级", "上学期", 1),
    ("his.u.modern", "history", "his.china", "中国近现代史", "八年级", "上学期", 2),
    ("his.u.world", "history", "his.world", "世界史与文明演进", "九年级", "上学期", 3),
    ("geo.u.map", "geo", "geo.earth", "地图与等高线判读", "七年级", "上学期", 1),
    ("geo.u.china", "geo", "geo.region", "中国省级行政区与自然环境", "八年级", "上学期", 2),
    ("geo.u.climate", "geo", "geo.region", "世界气候与区域对比", "七年级", "下学期", 3),
    ("phy.u.optics", "physics", "phy.optics", "光现象与透镜成像", "八年级", "上学期", 1),
    ("phy.u.pressure", "physics", "phy.mech", "压强与浮力", "八年级", "下学期", 2),
    ("phy.u.machines", "physics", "phy.mech", "简单机械与效率", "八年级", "下学期", 3),
    ("phy.u.elec", "physics", "phy.elec", "欧姆定律与电功率", "九年级", "全一册", 4),
    ("chem.u.elements", "chem", "chem.matter", "物质构成的奥秘与元素", "九年级", "上学期", 1),
    ("chem.u.equation", "chem", "chem.change", "质量守恒与化学方程式", "九年级", "上学期", 2),
    ("chem.u.acidbase", "chem", "chem.change", "溶液与酸碱盐", "九年级", "下学期", 3),
]

KNOWLEDGE_POINTS = [
    # Chinese
    ("chi.kp.poetry_recite", "chinese", "chi.reading", "chi.u.poetry", "YW-1.1", "古诗文默写", "课标7-9优秀诗文60篇（段）", "文化自信,语言运用", "准确背诵并默写重点名句", "默写无错字漏字，理解诗句含义", 2, "七上", 1),
    ("chi.kp.imagery", "chinese", "chi.reading", "chi.u.poetry", "YW-1.2", "诗歌意象与赏析", "鉴赏古典诗歌形象与语言", "审美创造,文化自信", "识别常见意象及情感寄托", "能结合语境赏析炼字与手法", 3, "八上", 2),
    ("chi.kp.classics", "chinese", "chi.reading", "chi.u.prose", "YW-2.1", "名著人物与情节", "统编12部名著整本书阅读", "思维能力,文化自信", "掌握名著主要人物、情节与主题", "能概括人物形象并分析其作用", 2, "八下", 3),
    ("chi.kp.narrative", "chinese", "chi.writing", "chi.u.writing", "YW-3.1", "记叙文细节描写", "表达与交流·文学写作", "语言运用,审美创造", "运用多种描写方法表现人物", "叙事完整、细节生动、主题明确", 3, "九上", 4),
    # Math
    ("math.kp.coord", "math", "math.algebra", "math.u.coord", "SX-1.1", "平面直角坐标系", "数与代数·图形与坐标", "抽象能力,几何直观", "理解有序数对与点的坐标", "能确定点所在象限及对称点坐标", 1, "七下", 1),
    ("math.kp.func_def", "math", "math.algebra", "math.u.linear", "SX-2.1", "函数概念", "数与代数·函数", "抽象能力,模型观念", "理解自变量、函数值与对应关系", "能识别函数关系并求自变量取值范围", 2, "八下", 2),
    ("math.kp.direct_prop", "math", "math.algebra", "math.u.linear", "SX-2.2", "正比例函数", "数与代数·函数", "几何直观,运算能力", "掌握 y=kx (k≠0) 的图像与性质", "能根据 k 的符号判断增减性与象限", 2, "八下", 3),
    ("math.kp.linear_graph", "math", "math.algebra", "math.u.linear", "SX-2.3", "一次函数图像", "数与代数·一次函数", "几何直观,模型观念", "掌握 y=kx+b 的图像平移与交点", "能由两点确定解析式并分析 k、b 意义", 3, "八下", 4),
    ("math.kp.linear_sys", "math", "math.algebra", "math.u.linear", "SX-2.4", "二元一次方程组", "数与代数·方程", "运算能力,推理能力", "掌握代入法与加减消元法", "能求解方程组并理解其几何意义", 2, "七下", 5),
    ("math.kp.linear_eq", "math", "math.algebra", "math.u.linear", "SX-2.5", "一次函数与方程", "数与代数·一次函数", "模型观念,推理能力", "理解函数零点与方程解的等价关系", "能用图像法求方程组近似解与不等式解集", 3, "八下", 6),
    ("math.kp.quadratic", "math", "math.algebra", "math.u.quadratic", "SX-3.1", "二次函数图像与性质", "数与代数·二次函数", "几何直观,抽象能力", "掌握 y=ax²+bx+c 顶点与开口方向", "能进行配方求最值并分析对称轴", 4, "九上", 7),
    ("math.kp.triangle_pyth", "math", "math.geometry", "math.u.geom", "SX-4.1", "三角形与勾股定理", "图形与几何·三角形", "几何直观,推理能力", "掌握内角和180°与 a²+b²=c²", "能判定直角三角形并求边长", 2, "八下", 8),
    ("math.kp.circle_angle", "math", "math.geometry", "math.u.geom", "SX-4.2", "圆周角定理", "图形与几何·圆", "空间观念,推理能力", "同弧所对圆周角等于圆心角一半", "能运用直径所对圆周角为直角解题", 3, "九上", 9),
    ("math.kp.probability", "math", "math.stats", "math.u.stats", "SX-5.1", "概率与频率", "统计与概率", "数据观念,应用意识", "理解大量重复试验中频率趋近概率", "能用列表法或树状图求简单事件概率", 2, "九上", 10),
    # English
    ("eng.kp.present_perf", "english", "eng.lang", "eng.u.grammar", "YY-1.1", "现在完成时", "三级语法·动词时态", "语言能力,思维品质", "掌握 have/has + 过去分词及 for/since 用法", "能在语境中区分一般过去时与现在完成时", 3, "八下", 1),
    ("eng.kp.unit6_listen", "english", "eng.comm", "eng.u.unit6", "YY-2.1", "Unit 6 听力与跟读", "三级听说技能", "语言能力,学习能力", "理解对话主旨、重音与连读", "能跟读并准确表达经历与观点", 2, "八下", 2),
    ("eng.kp.vocab_core", "english", "eng.lang", "eng.u.vocab", "YY-3.1", "课标核心词汇", "三级词汇1600词", "语言能力,学习能力", "掌握高频词拼写、音标与词性", "能在语境中正确选用并拼写单词", 2, "七上", 3),
    ("eng.kp.ipa", "english", "eng.lang", "eng.u.vocab", "YY-3.2", "48 个国际音标", "三级语音知识", "语言能力", "辨识元音与辅音发音", "能借助音标正确拼读生词", 2, "七上", 4),
    ("eng.kp.writing_struct", "english", "eng.comm", "eng.u.writing", "YY-4.1", "书面表达与连接词", "三级写作技能", "语言能力,思维品质", "合理使用段落结构与逻辑连接词", "能写出 80-100 词条理清晰的短文", 3, "九上", 5),
    # History
    ("his.kp.ancient_line", "history", "his.china", "his.u.ancient", "LS-1.1", "古代史时间线", "中国古代史·时空观念", "时空观念,唯物史观", "掌握秦汉至明清核心朝代更替", "能按年代排序关键事件并说明影响", 2, "七上", 1),
    ("his.kp.modern_china", "history", "his.china", "his.u.modern", "LS-2.1", "中国近现代探索", "中国近代史·史料实证", "史料实证,家国情怀", "理解近代救亡图存与社会变革", "能结合一手史料分析历史事件因果", 3, "八上", 2),
    ("his.kp.world_civ", "history", "his.world", "his.u.world", "LS-3.1", "世界文明与工业革命", "世界历史·中外比较", "历史解释,唯物史观", "比较古代文明与近代科技变革", "能将中外历史置于同一时空坐标对比", 3, "九上", 3),
    # Geography
    ("geo.kp.contour", "geo", "geo.earth", "geo.u.map", "DL-1.1", "等高线", "地球与地图·地形图判读", "综合思维,地理实践力", "识别山峰、山脊、山谷、鞍部与陡崖", "能根据等高线疏密判断坡度与海拔", 2, "七上", 1),
    ("geo.kp.provinces", "geo", "geo.region", "geo.u.china", "DL-2.1", "34 个省级行政区", "中国地理·疆域与行政区划", "区域认知,地理实践力", "识记简称、行政中心与相对位置", "能在标准地图上准确定位各省区", 2, "八上", 2),
    ("geo.kp.climate", "geo", "geo.region", "geo.u.climate", "DL-3.1", "气候类型判读", "世界地理·气候", "综合思维,人地协调观", "掌握气温曲线与降水柱状图读法", "能根据气候特征判断典型气候类型", 3, "七下", 3),
    # Physics
    ("phy.kp.lens", "physics", "phy.optics", "phy.u.optics", "WL-1.1", "凸透镜成像", "光学·必做实验", "科学探究,物理观念", "探究物距、焦距与像的性质关系", "能运用 1/f=1/u+1/v 判断虚实正倒大小", 3, "八上", 1),
    ("phy.kp.refraction", "physics", "phy.optics", "phy.u.optics", "WL-1.2", "光的反射与折射", "光学·几何光学", "科学思维,物理观念", "理解反射定律与折射规律", "能判断光在不同介质界面的偏折方向", 2, "八上", 2),
    ("phy.kp.pressure", "physics", "phy.mech", "phy.u.pressure", "WL-2.1", "压强", "力学·固体与液体压强", "物理观念,科学思维", "掌握 p=F/S 与液体压强 p=ρgh", "能进行受力分析并带单位计算压强", 3, "八下", 3),
    ("phy.kp.buoyancy", "physics", "phy.mech", "phy.u.pressure", "WL-2.2", "浮力与阿基米德原理", "力学·必做实验", "科学探究,物理观念", "理解 F浮=G排=ρ液gV排", "能判断物体的浮沉条件并求解浮力", 3, "八下", 4),
    ("phy.kp.lever_pulley", "physics", "phy.mech", "phy.u.machines", "WL-3.1", "杠杆与滑轮组", "力学·简单机械", "科学探究,物理观念", "掌握 F1L1=F2L2 与 η=G/(nF)", "能计算机械效率并分析影响因素", 3, "八下", 5),
    ("phy.kp.ohm_power", "physics", "phy.elec", "phy.u.elec", "WL-4.1", "欧姆定律与电功率", "电学·必做实验", "物理观念,科学思维", "掌握 I=U/R、P=UI 及串并联规律", "能分析简单电路变化并计算电功率", 4, "九全", 6),
    # Chemistry
    ("chem.kp.periodic", "chem", "chem.matter", "chem.u.elements", "HX-1.1", "元素周期表与原子结构", "物质构成·微粒观", "化学观念,科学思维", "认识前20号元素及周期律基础", "能读懂元素单元格并绘制原子结构示意图", 2, "九上", 1),
    ("chem.kp.molecules", "chem", "chem.matter", "chem.u.elements", "HX-1.2", "常见分子空间构型", "物质构成·微粒模型", "宏观辨识与微观探析", "理解分子由原子构成及空间结构", "能辨识水、二氧化碳、甲烷等分子构型", 2, "九上", 2),
    ("chem.kp.balancing", "chem", "chem.change", "chem.u.equation", "HX-2.1", "方程式配平", "化学变化·质量守恒", "科学思维,化学观念", "遵循质量守恒定律配平化学方程式", "系数为最小正整数且标明条件与↑↓", 3, "九上", 3),
    ("chem.kp.solution", "chem", "chem.change", "chem.u.acidbase", "HX-3.1", "溶液与酸碱盐反应", "化学变化·实验探究", "科学探究与实践", "掌握溶质质量分数及酸碱中和反应", "能配制一定溶质质量分数的溶液", 3, "九下", 4),
]

KP_EDGES = [
    ("math.kp.coord", "math.kp.func_def", "prerequisite"),
    ("math.kp.func_def", "math.kp.direct_prop", "prerequisite"),
    ("math.kp.func_def", "math.kp.linear_graph", "prerequisite"),
    ("math.kp.direct_prop", "math.kp.linear_graph", "prerequisite"),
    ("math.kp.linear_sys", "math.kp.linear_eq", "prerequisite"),
    ("math.kp.linear_graph", "math.kp.linear_eq", "prerequisite"),
    ("math.kp.linear_graph", "math.kp.quadratic", "prerequisite"),
    ("math.kp.linear_graph", "phy.kp.pressure", "cross_subject"),
    ("math.kp.linear_graph", "phy.kp.ohm_power", "cross_subject"),
    ("phy.kp.refraction", "phy.kp.lens", "prerequisite"),
    ("phy.kp.pressure", "phy.kp.buoyancy", "prerequisite"),
    ("phy.kp.pressure", "phy.kp.lever_pulley", "prerequisite"),
    ("chem.kp.periodic", "chem.kp.molecules", "prerequisite"),
    ("chem.kp.periodic", "chem.kp.balancing", "prerequisite"),
    ("chem.kp.balancing", "chem.kp.solution", "prerequisite"),
    ("geo.kp.contour", "geo.kp.provinces", "prerequisite"),
    ("his.kp.ancient_line", "his.kp.modern_china", "prerequisite"),
    ("his.kp.modern_china", "his.kp.world_civ", "prerequisite"),
    ("eng.kp.ipa", "eng.kp.vocab_core", "prerequisite"),
    ("eng.kp.vocab_core", "eng.kp.unit6_listen", "prerequisite"),
    ("eng.kp.present_perf", "eng.kp.writing_struct", "prerequisite"),
    ("chi.kp.poetry_recite", "chi.kp.imagery", "prerequisite"),
    ("chi.kp.imagery", "chi.kp.narrative", "prerequisite"),
]

# Dual editions for 5 subjects; unified for Chinese & History
EDITIONS = [
    ("chi.tongbian", "chinese", "统编版", "人民教育出版社"),
    ("math.pep", "math", "人教版", "人民教育出版社"),
    ("math.bnu", "math", "北师大版", "北京师范大学出版社"),
    ("eng.pep", "english", "人教版", "人民教育出版社"),
    ("eng.fltrp", "english", "外研版", "外语教学与研究出版社"),
    ("his.tongbian", "history", "统编版", "人民教育出版社"),
    ("geo.pep", "geo", "人教版", "人民教育出版社"),
    ("geo.xiang", "geo", "湘教版", "湖南教育出版社"),
    ("phy.pep", "physics", "人教版", "人民教育出版社"),
    ("phy.bnu", "physics", "北师大版", "北京师范大学出版社"),
    ("chem.pep", "chem", "人教版", "人民教育出版社"),
    ("chem.lujiao", "chem", "鲁教版", "山东教育出版社"),
]

# All 33 volumes (语文6, 数学6, 英语6, 历史6, 地理4, 物理3, 化学2)
VOLUME_DEFS = [
    ("chi.tongbian", "七年级", "上学期", "第一单元", "四季美景与古代诗歌", ["chi.kp.poetry_recite"]),
    ("chi.tongbian", "七年级", "下学期", "第二单元", "家国情怀与经典诵读", ["chi.kp.poetry_recite"]),
    ("chi.tongbian", "八年级", "上学期", "第三单元", "山水名篇与意象赏析", ["chi.kp.imagery"]),
    ("chi.tongbian", "八年级", "下学期", "第四单元", "民俗文化与名著导读", ["chi.kp.classics"]),
    ("chi.tongbian", "九年级", "上学期", "第五单元", "诗歌鉴赏与叙事写作", ["chi.kp.narrative", "chi.kp.imagery"]),
    ("chi.tongbian", "九年级", "下学期", "第六单元", "古诗文综合复习与表达", ["chi.kp.poetry_recite", "chi.kp.classics"]),

    ("math.pep", "七年级", "上学期", "第一章", "有理数与整式加减", ["math.kp.coord"]),
    ("math.pep", "七年级", "下学期", "第七章", "平面直角坐标系与方程组", ["math.kp.coord", "math.kp.linear_sys"]),
    ("math.pep", "八年级", "上学期", "第十一章", "三角形与全等证明", ["math.kp.triangle_pyth"]),
    ("math.pep", "八年级", "下学期", "第十九章", "一次函数", ["math.kp.func_def", "math.kp.direct_prop", "math.kp.linear_graph", "math.kp.linear_eq"]),
    ("math.pep", "九年级", "上学期", "第二十二章", "二次函数与圆", ["math.kp.quadratic", "math.kp.circle_angle"]),
    ("math.pep", "九年级", "下学期", "第二十五章", "概率初步与总复习", ["math.kp.probability"]),

    # BNU Math intentionally reorders linear functions into 八上 第四章
    ("math.bnu", "七年级", "上学期", "第二章", "有理数及其运算", ["math.kp.coord"]),
    ("math.bnu", "七年级", "下学期", "第一章", "整式与变量关系", ["math.kp.func_def"]),
    ("math.bnu", "八年级", "上学期", "第四章", "一次函数（与人教八下对应）", ["math.kp.func_def", "math.kp.direct_prop", "math.kp.linear_graph", "math.kp.linear_eq"]),
    ("math.bnu", "八年级", "下学期", "第五章", "三角形与勾股定理", ["math.kp.triangle_pyth", "math.kp.linear_sys"]),
    ("math.bnu", "九年级", "上学期", "第三章", "概率的进一步认识", ["math.kp.probability"]),
    ("math.bnu", "九年级", "下学期", "第二章", "二次函数与圆", ["math.kp.quadratic", "math.kp.circle_angle"]),

    ("eng.pep", "七年级", "上学期", "Starter", "音标与核心词汇入门", ["eng.kp.ipa", "eng.kp.vocab_core"]),
    ("eng.pep", "七年级", "下学期", "Unit 1-12", "日常交际与高频词汇", ["eng.kp.vocab_core"]),
    ("eng.pep", "八年级", "上学期", "Unit 1-10", "旅行经历与一般过去时", ["eng.kp.vocab_core", "eng.kp.present_perf"]),
    ("eng.pep", "八年级", "下学期", "Unit 6", "听力跟读与现在完成时", ["eng.kp.unit6_listen", "eng.kp.present_perf"]),
    ("eng.pep", "九年级", "上学期", "Unit 1-10", "阅读理解与写作表达", ["eng.kp.writing_struct"]),
    ("eng.pep", "九年级", "下学期", "Review", "中考综合听说读写", ["eng.kp.unit6_listen", "eng.kp.writing_struct"]),

    ("eng.fltrp", "七年级", "上学期", "Module 1", "语音入门与基础词汇", ["eng.kp.ipa", "eng.kp.vocab_core"]),
    ("eng.fltrp", "七年级", "下学期", "Module 1-12", "话题阅读与拼写", ["eng.kp.vocab_core"]),
    ("eng.fltrp", "八年级", "上学期", "Module 1-12", "文化交流与口语", ["eng.kp.unit6_listen"]),
    ("eng.fltrp", "八年级", "下学期", "Module 3", "现在完成时与跟读训练", ["eng.kp.present_perf", "eng.kp.unit6_listen"]),
    ("eng.fltrp", "九年级", "上学期", "Module 1-12", "语篇写作与连接词", ["eng.kp.writing_struct"]),
    ("eng.fltrp", "九年级", "下学期", "Revision", "学业水平综合模考", ["eng.kp.writing_struct", "eng.kp.present_perf"]),

    ("his.tongbian", "七年级", "上学期", "第一单元", "史前时期与秦汉统一", ["his.kp.ancient_line"]),
    ("his.tongbian", "七年级", "下学期", "第二单元", "隋唐宋元明清", ["his.kp.ancient_line"]),
    ("his.tongbian", "八年级", "上学期", "第三单元", "中国近代史的探索", ["his.kp.modern_china"]),
    ("his.tongbian", "八年级", "下学期", "第四单元", "中华人民共和国史", ["his.kp.modern_china"]),
    ("his.tongbian", "九年级", "上学期", "第五单元", "世界古代与近代史", ["his.kp.world_civ"]),
    ("his.tongbian", "九年级", "下学期", "第六单元", "世界现代史与中外比较", ["his.kp.world_civ", "his.kp.modern_china"]),

    ("geo.pep", "七年级", "上学期", "第一章", "地球与地图·等高线", ["geo.kp.contour"]),
    ("geo.pep", "七年级", "下学期", "第二章", "世界气候与区域地理", ["geo.kp.climate"]),
    ("geo.pep", "八年级", "上学期", "第一章", "中国疆域与34省级行政区", ["geo.kp.provinces"]),
    ("geo.pep", "八年级", "下学期", "第八章", "四大地理区域与会考复习", ["geo.kp.provinces", "geo.kp.climate"]),

    ("geo.xiang", "七年级", "上学期", "第二章", "地球面貌与等高线地图", ["geo.kp.contour"]),
    ("geo.xiang", "七年级", "下学期", "第六章", "世界气候与大洲认识", ["geo.kp.climate"]),
    ("geo.xiang", "八年级", "上学期", "第一章", "中国的疆域与行政区划", ["geo.kp.provinces"]),
    ("geo.xiang", "八年级", "下学期", "第五章", "地域差异与实践探究", ["geo.kp.provinces", "geo.kp.contour"]),

    ("phy.pep", "八年级", "上学期", "第四章", "光现象与凸透镜成像", ["phy.kp.lens", "phy.kp.refraction"]),
    ("phy.pep", "八年级", "下学期", "第九章", "压强、浮力与简单机械", ["phy.kp.pressure", "phy.kp.buoyancy", "phy.kp.lever_pulley"]),
    ("phy.pep", "九年级", "全一册", "第十七章", "欧姆定律与电功率", ["phy.kp.ohm_power"]),

    ("phy.bnu", "八年级", "上学期", "第五章", "光现象与光学仪器", ["phy.kp.refraction", "phy.kp.lens"]),
    ("phy.bnu", "八年级", "下学期", "第八章", "压强与浮力（含简单机械）", ["phy.kp.pressure", "phy.kp.buoyancy", "phy.kp.lever_pulley"]),
    ("phy.bnu", "九年级", "全一册", "第十二章", "欧姆定律与电功电功率", ["phy.kp.ohm_power"]),

    ("chem.pep", "九年级", "上学期", "第五单元", "物质构成与化学方程式", ["chem.kp.periodic", "chem.kp.molecules", "chem.kp.balancing"]),
    ("chem.pep", "九年级", "下学期", "第十单元", "溶液与酸碱盐", ["chem.kp.solution"]),

    ("chem.lujiao", "九年级", "上学期", "第四单元", "元素、分子与定量表示", ["chem.kp.periodic", "chem.kp.molecules", "chem.kp.balancing"]),
    ("chem.lujiao", "九年级", "下学期", "第七单元", "常见的酸碱盐与溶液", ["chem.kp.solution"]),
]

STUDY_RESOURCES = [
    ("res.phy.lens", "phy.kp.lens", "guide", "凸透镜成像规律精讲", {
        "summary": "凸透镜对光线有会聚作用。物距 u、像距 v 与焦距 f 满足高斯成像公式：1/f = 1/u + 1/v。",
        "formula": "1/f = 1/u + 1/v  |  m = -v/u",
        "keyPoints": [
            "u > 2f：倒立、缩小、实像（f < v < 2f），应用：照相机",
            "u = 2f：倒立、等大、实像（v = 2f），可用于测焦距",
            "f < u < 2f：倒立、放大、实像（v > 2f），应用：投影仪",
            "u = f：不成像（平行光射出），应用：探照灯",
            "u < f：正立、放大、虚像（物像同侧），应用：放大镜"
        ],
        "example": "当 f = 10 cm，u = 20 cm 时，1/v = 1/10 - 1/20 = 1/20，得 v = 20 cm，m = -1.0，成倒立等大实像。",
        "pitfall": "实像都能承接在光屏上且都是倒立的；虚像只能用眼睛透过透镜观察且都是正立的。"
    }),
    ("res.phy.pressure", "phy.kp.pressure", "guide", "压强与液体压强精讲", {
        "summary": "压强描述压力的作用效果，单位是帕斯卡（Pa，1 Pa = 1 N/m²）。",
        "formula": "p = F/S  |  p = ρgh",
        "keyPoints": [
            "固体压强：先求压力 F（水平面上 F = G = mg），再除以受力面积 S（注意换算为 m²）。",
            "液体压强：仅与液体密度 ρ 和深度 h（到自由液面的竖直距离）有关，与容器形状无关。",
            "常见常量：水的密度 ρ = 1.0×10³ kg/m³，初中常用 g = 10 N/kg。"
        ],
        "example": "质量 2 kg 的物体放在面积 0.5 m² 桌面上：F = mg = 2×10 = 20 N，p = 20/0.5 = 40 Pa。",
        "pitfall": "最易错：把质量 2 kg 直接当作压力 F（漏乘 g），或忘记将 cm² 换算为 m²（1 m² = 10⁴ cm²）。"
    }),
    ("res.math.linear", "math.kp.linear_graph", "guide", "一次函数图像与性质精讲", {
        "summary": "形如 y = kx + b（k ≠ 0）的函数是一次函数，其图像是一条直线。",
        "formula": "y = kx + b  (k ≠ 0)  |  与 y 轴交点 (0, b)",
        "keyPoints": [
            "k 决定倾斜方向与增减性：k > 0 随 x 增大而增大；k < 0 随 x 增大而减小。",
            "b 决定与 y 轴交点位置：b > 0 交于正半轴，b < 0 交于负半轴，b = 0 过原点。",
            "待定系数法：已知两点坐标代入方程组即可唯一确定 k 与 b。"
        ],
        "example": "直线过 (0, 2) 与 (1, 5)，代入得 b = 2，k + 2 = 5 ⇒ k = 3，故 y = 3x + 2。",
        "pitfall": "不要混淆截距符号：y = 2x - 3 与 y 轴交点是 (0, -3) 而不是 (0, 3)。"
    }),
    ("res.chem.balance", "chem.kp.balancing", "guide", "化学方程式配平方法精讲", {
        "summary": "配平的依据是质量守恒定律：反应前后每种元素的原子总数相等，系数为最简正整数。",
        "formula": "最小公倍数法 / 奇数配偶法 / 观察法",
        "keyPoints": [
            "先找出在反应物和生成物中只出现一次且原子个数较多的元素入手。",
            "化学式右下角角标不可改动，只能调整化学式前面的化学计量数。",
            "最后检查条件（点燃/加热/△/催化剂）及气体 ↑、沉淀 ↓ 符号。"
        ],
        "example": "Fe + O₂ → Fe₃O₄：先配 O 得 2O₂ 与 1Fe₃O₄，再配 Fe 得 3Fe + 2O₂ 点燃→ Fe₃O₄。",
        "pitfall": "气体符号 ↑ 仅在反应物无气体而生成物有气体时标注。"
    }),
    ("res.eng.perf", "eng.kp.present_perf", "guide", "现在完成时精讲", {
        "summary": "结构为 have/has + 过去分词（done），强调过去发生的动作对现在的影响或持续到现在的状态。",
        "formula": "主语 + have/has + V-pp  +  for + 时间段 / since + 时间点",
        "keyPoints": [
            "for 接一段时间（for two years），since 接时间点或一般过去时从句（since 2024）。",
            "持续性动词可与 for/since 连用：live, study, keep, have, be in。",
            "瞬间动词不能直接接时间段，需转换为延续性表达。"
        ],
        "example": "I have lived in this city for two years. / She has studied English since 2023.",
        "pitfall": "I bought this book for 3 days 是错的，应改为 I have had this book for 3 days。"
    }),
    ("res.chi.poetry", "chi.kp.poetry_recite", "guide", "古诗文背诵与默写方法", {
        "summary": "理解诗句意象、画面与情感脉络，是防止默写错别字和混淆篇目的关键。",
        "formula": "读准字音 → 辨析通假 → 理解意象 → 逐字核对",
        "keyPoints": [
            "重点防范同音异形字：如“长风破浪会有时”的“长”，“无可奈何花落去”的“奈”。",
            "注意虚词位置与标点断句，默写后务必通读一遍检查漏字。",
            "结合诗人生平与创作背景理解名句的情感基调。"
        ],
        "example": "《题西林壁》：“不识庐山真面目，只缘身在此山中。”——借景说理，指出当局者迷。",
        "pitfall": "“只缘”不要误写为“只原”或“只因”。"
    }),
    ("res.his.ancient", "his.kp.ancient_line", "guide", "中国古代史核心脉络", {
        "summary": "中国古代史以统一多民族国家的建立、巩固与发展为主线。",
        "formula": "秦汉（统一）→ 魏晋（交融）→ 隋唐（繁荣）→ 宋元（发展）→ 明清（巩固）",
        "keyPoints": [
            "公元前221年秦灭六国，建立我国历史上第一个统一的多民族的封建国家。",
            "汉武帝巩固大一统：推恩令、罢黜百家独尊儒术、北击匈奴、张骞通西域。",
            "唐朝实行开放的对外政策（遣唐使、玄奘西行、鉴真东渡）。"
        ],
        "example": "秦统一六国时间记忆：公元前221年，对应“秦王扫六合，虎视何雄哉”。",
        "pitfall": "注意公元前年代数字越小时间越晚（前221年晚于前230年）。"
    }),
    ("res.geo.contour", "geo.kp.contour", "guide", "等高线地形图判读", {
        "summary": "等高线是海拔相等的点连成的闭合曲线，同一幅图等高距通常相等。",
        "formula": "坡陡线密，坡缓线疏  |  凸高为谷，凸低为脊",
        "keyPoints": [
            "山峰：闭合曲线，数值内高外低。",
            "山脊：等高线向低处凸出（分水岭）。",
            "山谷：等高线向高处凸出（容易发育河流）。",
            "鞍部：两个山峰之间的低洼部位；陡崖：多条等高线重叠处。"
        ],
        "example": "等高线密集处坡度更陡，适合攀岩或修建水库大坝选址评估；缓坡更适合修建梯田或公路。",
        "pitfall": "判断山脊与山谷时，可用“画辅助水平线比较两侧海拔”法避免看错凹凸方向。"
    }),
]

# Quiz bank across all 7 subjects (with examFlag for exam sets)
QUIZ_ITEMS = [
    # Physics (including exact sample wrong answer item)
    ("q.phy.1", "phy.kp.pressure", "calc", 2, "质量为 2 kg 的物体放在面积为 0.5 m² 的水平桌面上，求它对桌面的压强。（g 取 10 N/kg）", ["4 Pa", "20 Pa", "40 Pa", "10 Pa"], "40 Pa", "p = F / S，其中 F = G = mg = 2 kg × 10 N/kg = 20 N；S = 0.5 m²，故 p = 20 / 0.5 = 40 Pa。", "易错：把质量 2 kg 当作压力 F，漏乘 g = 10 N/kg。", "教材巩固", 2026),
    ("q.phy.2", "phy.kp.pressure", "single", 2, "在水的深度 h = 0.5 m 处，水产生的压强是多大？（ρ水 = 1.0×10³ kg/m³，g = 10 N/kg）", ["500 Pa", "5000 Pa", "50 Pa", "1000 Pa"], "5000 Pa", "由液体压强公式 p = ρgh = 1000 × 10 × 0.5 = 5000 Pa。", "注意深度 h 是到自由液面的竖直距离。", "教材巩固", 2026),
    ("q.phy.3", "phy.kp.lens", "single", 2, "焦距 f = 10 cm 的凸透镜，当物体放在物距 u = 20 cm 处时，成怎样的像？", ["倒立、缩小、实像", "倒立、等大、实像", "倒立、放大、实像", "正立、放大、虚像"], "倒立、等大、实像", "因为 u = 20 cm = 2f，由 1/f = 1/u + 1/v 得 v = 20 cm = 2f，成倒立、等大、实像。", "u = 2f 是放大与缩小的分界点。", "实验探究", 2026),
    ("q.phy.4", "phy.kp.lens", "single", 2, "利用凸透镜作为放大镜观察邮票时，邮票到透镜的距离 u 应满足：", ["u > 2f", "u = 2f", "f < u < 2f", "u < f"], "u < f", "放大镜利用 u < f 时成正立、放大、虚像的原理。", "虚像在物体同侧，不能呈现在光屏上。", "实验探究", 2026),
    ("q.phy.5", "phy.kp.refraction", "single", 2, "一束光从空气斜射入水中，入射角为 60° 时，折射角最接近：", ["60°", "40.6°", "75°", "30°"], "40.6°", "由斯涅尔定律 sin r = sin 60° / 1.333 ≈ 0.6497，得 r ≈ 40.6°。", "光从空气斜射入水或玻璃时，折射角小于入射角。", "实验探究", 2026),
    ("q.phy.6", "phy.kp.buoyancy", "single", 2, "一物体浸没在水中排开水的体积为 2×10⁻⁴ m³，它受到的浮力是（g = 10 N/kg）：", ["0.2 N", "2 N", "20 N", "200 N"], "2 N", "F浮 = ρ水gV排 = 1000 × 10 × 2×10⁻⁴ = 2 N。", "注意体积单位统一为 m³。", "教材巩固", 2026),
    ("q.phy.7", "phy.kp.lever_pulley", "single", 3, "动力臂 L1 = 0.6 m，阻力臂 L2 = 0.2 m，阻力 F2 = 30 N，杠杆平衡时动力 F1 为：", ["10 N", "30 N", "90 N", "15 N"], "10 N", "由 F1L1 = F2L2 得 F1 = 30 × 0.2 / 0.6 = 10 N。", "动力臂大于阻力臂是省力杠杆。", "教材巩固", 2026),
    ("q.phy.8", "phy.kp.ohm_power", "single", 3, "阻值为 6 Ω 的定值电阻接在 12 V 电源两端，其消耗的电功率为：", ["2 W", "12 W", "24 W", "72 W"], "24 W", "I = U/R = 12/6 = 2 A，P = UI = 12 × 2 = 24 W（或 P = U²/R = 144/6 = 24 W）。", "串联看电流，并联看电压。", "中考模拟", 2026),

    # Math (including exact sample exam & wrong answer items)
    ("q.math.1", "math.kp.linear_graph", "fill", 2, "一次函数 y = 2x − 3 与 y 轴的交点坐标是：", ["(0, -3)", "(0, 3)", "(1.5, 0)", "(-3, 0)"], "(0, -3)", "令 x = 0，得 y = 2×0 − 3 = −3，故与 y 轴交点坐标为 (0, -3)。", "易错：忽略常数项前的负号。", "教材巩固", 2026),
    ("q.math.2", "math.kp.linear_graph", "single", 2, "已知一次函数 y = kx + b 的图像经过点 (0, 2) 和 (1, 5)，则 k 的值为？", ["2", "3", "5", "7"], "3", "把 (0, 2) 代入得 b = 2；再把 (1, 5) 代入得 k + 2 = 5，所以 k = 3。", "先代 (0, b) 可以直接求出 b。", "八下·第十九章 单元测", 2026),
    ("q.math.3", "math.kp.coord", "single", 1, "点 P(-3, 4) 位于平面直角坐标系的第几象限？", ["第一象限", "第二象限", "第三象限", "第四象限"], "第二象限", "横坐标 x < 0 且纵坐标 y > 0 的点在第二象限。", "象限符号记忆：右上(+,+)，左上(-,+)，左下(-,-)，右下(+,-)。", "八下·第十九章 单元测", 2026),
    ("q.math.4", "math.kp.direct_prop", "single", 1, "正比例函数 y = -3x 的图像经过哪两个象限？", ["一、三象限", "二、四象限", "一、二象限", "三、四象限"], "二、四象限", "k = -3 < 0，正比例函数图像经过第二、四象限，y 随 x 增大而减小。", "区分 k > 0（一三）与 k < 0（二四）。", "八下·第十九章 单元测", 2026),
    ("q.math.5", "math.kp.linear_graph", "single", 2, "将直线 y = 2x 向上平移 3 个单位长度，得到的直线解析式是：", ["y = 2x - 3", "y = 2x + 3", "y = 2(x + 3)", "y = 2(x - 3)"], "y = 2x + 3", "函数图像上下平移遵循“上加下减”原则，故为 y = 2x + 3。", "平移前后斜率 k 保持不变。", "八下·第十九章 单元测", 2026),
    ("q.math.6", "math.kp.linear_eq", "single", 2, "一次函数 y = x - 2 与 x 轴的交点横坐标就是哪个方程的解？", ["x - 2 = 0", "x + 2 = 0", "2x = 1", "x - 2 = 2"], "x - 2 = 0", "x 轴上所有点的纵坐标 y = 0，因此交点满足 x - 2 = 0，解得 x = 2。", "数形结合：交点即方程组的解。", "八下·第十九章 单元测", 2026),
    ("q.math.7", "math.kp.linear_sys", "single", 2, "二元一次方程组 x + y = 5 与 x - y = 1 的解是：", ["x=3, y=2", "x=2, y=3", "x=4, y=1", "x=1, y=4"], "x=3, y=2", "两式相加得 2x = 6 ⇒ x = 3，代入得 y = 2。", "加减消元后务必回代验证。", "八下·第十九章 单元测", 2026),
    ("q.math.8", "math.kp.quadratic", "single", 3, "二次函数 y = (x - 1)² + 3 的顶点坐标是：", ["(-1, 3)", "(1, 3)", "(1, -3)", "(-1, -3)"], "(1, 3)", "顶点式 y = a(x - h)² + k 的顶点为 (h, k)，故为 (1, 3)。", "注意括号内是 x 减 h。", "中考模拟", 2026),
    ("q.math.9", "math.kp.triangle_pyth", "single", 2, "直角三角形的两条直角边分别为 6 和 8，则斜边长为：", ["10", "12", "14", "√28"], "10", "由勾股定理 c² = 6² + 8² = 36 + 64 = 100，故 c = 10。", "常见勾股数：3-4-5、6-8-10、5-12-13。", "八下·第十九章 单元测", 2026),
    ("q.math.10", "math.kp.circle_angle", "single", 2, "在圆 O 中，同弧所对的圆心角为 80°，则圆周角的大小为：", ["40°", "80°", "160°", "20°"], "40°", "圆周角定理：同弧所对的圆周角等于圆心角的一半，80°/2 = 40°。", "注意必须是“同弧或等弧”。", "中考模拟", 2026),
    ("q.math.11", "math.kp.probability", "single", 1, "同时抛掷一枚质地均匀的硬币两次，恰好一正一反的概率是：", ["1/4", "1/2", "3/4", "1/3"], "1/2", "共有(正,正)(正,反)(反,正)(反,反) 4 种等可能结果，符合条件的有 2 种，概率为 2/4 = 1/2。", "注意区分(正,反)与(反,正)是两种结果。", "教材巩固", 2026),
    ("q.math.12", "math.kp.func_def", "single", 2, "函数 y = √(x - 2) 中自变量 x 的取值范围是：", ["x > 2", "x ≥ 2", "x ≠ 2", "x ≤ 2"], "x ≥ 2", "二次根式的被开方数必须非负，即 x - 2 ≥ 0 ⇒ x ≥ 2。", "分母不为 0、根号下非负是两大常见限制。", "八下·第十九章 单元测", 2026),
    ("q.math.13", "math.kp.linear_graph", "single", 2, "直线 y = -x + 4 与两坐标轴围成的三角形面积是：", ["4", "8", "12", "16"], "8", "交点为 (4, 0) 与 (0, 4)，面积 = 1/2 × 4 × 4 = 8。", "坐标转线段长度时记得取绝对值。", "八下·第十九章 单元测", 2026),
    ("q.math.14", "math.kp.linear_graph", "judge", 1, "判断：一次函数 y = 3x - 1 的函数值 y 随 x 的增大而增大。", ["正确", "错误"], "正确", "因为斜率 k = 3 > 0，所以 y 随 x 的增大而增大。", "只看 k 的符号，与 b 无关。", "八下·第十九章 单元测", 2026),

    # Chemistry
    ("q.chem.1", "chem.kp.balancing", "fill", 2, "配平 Fe + O₂ 点燃→ Fe₃O₄，三个物质的系数依次为：", ["3, 2, 1", "2, 3, 1", "1, 2, 1", "3, 1, 1"], "3, 2, 1", "左侧 3 个 Fe、4 个 O；右侧 Fe₃O₄ 含 3 个 Fe、4 个 O，原子守恒且为最小正整数。", "易错：系数未化简为最小整数比。", "教材巩固", 2026),
    ("q.chem.2", "chem.kp.periodic", "single", 1, "地壳中含量最多的金属元素是：", ["氧", "硅", "铝", "铁"], "铝", "地壳中元素含量由多到少前四位：氧、硅、铝、铁（“养闺女贴”），其中最多金属元素是铝。", "氧和硅是非金属元素。", "教材巩固", 2026),
    ("q.chem.3", "chem.kp.molecules", "single", 2, "一个水分子（H₂O）的空间构型是：", ["直线形", "V形（折线形）", "正四面体", "平面三角形"], "V形（折线形）", "氧原子上有两对孤对电子，压缩键角至约 104.5°，呈 V 形。", "对比 CO₂ 是直线形（180°）。", "教材巩固", 2026),
    ("q.chem.4", "chem.kp.balancing", "single", 2, "高锰酸钾受热分解制氧气的方程式中，KMnO₄ 前的化学计量数是：", ["1", "2", "3", "4"], "2", "2KMnO₄ △→ K₂MnO₄ + MnO₂ + O₂↑，需要 2 个 K 原子才能生成 K₂MnO₄。", "不要忘记标注 O₂ 的气体符号 ↑。", "实验探究", 2026),
    ("q.chem.5", "chem.kp.solution", "single", 2, "将 10 g 食盐完全溶解在 90 g 水中，所得溶液的溶质质量分数是：", ["10%", "11.1%", "9%", "20%"], "10%", "溶质质量分数 = 10 / (10 + 90) × 100% = 10%。", "分母是溶液总质量（溶质 + 溶剂），不是溶剂质量。", "教材巩固", 2026),

    # English
    ("q.eng.1", "eng.kp.present_perf", "single", 2, "完形填空：I ___ here for two years.", ["live", "lived", "have lived", "will live"], "have lived", "句尾有时间段 for two years，表示从过去持续到现在的动作，需用现在完成时 have lived。", "注意第三人称单数用 has。", "教材巩固", 2026),
    ("q.eng.2", "eng.kp.present_perf", "single", 2, "She has learned to play the piano ___ she was five years old.", ["for", "since", "in", "at"], "since", "since 后接时间点或一般过去时从句，for 后接时间段。", "区分 for + duration 与 since + starting point。", "教材巩固", 2026),
    ("q.eng.3", "eng.kp.vocab_core", "single", 1, "Which word means '环境'?", ["experiment", "environment", "energy", "education"], "environment", "environment 意为“环境”；experiment 实验；energy 能源；education 教育。", "注意拼写中 r-o-n 的顺序。", "教材巩固", 2026),
    ("q.eng.4", "eng.kp.writing_struct", "single", 2, "以下哪个连接词最适合表示转折关系？", ["However", "Besides", "Therefore", "First"], "However", "However 表示转折（然而）；Besides 递进；Therefore 因果；First 顺序。", "作文中多用过渡词增强逻辑衔接。", "中考模拟", 2026),

    # Chinese
    ("q.chi.1", "chi.kp.poetry_recite", "fill", 1, "默写：不识庐山真面目，________。", ["只缘身在此山中", "只因身在此山中", "远近高低各不同", "横看成岭侧成峰"], "只缘身在此山中", "出自宋代苏轼《题西林壁》，“缘”意为“因为”，不能写成“原”或“因”。", "易错字：缘。", "教材巩固", 2026),
    ("q.chi.2", "chi.kp.poetry_recite", "single", 1, "“长风破浪会有时，直挂云帆济沧海”的作者是：", ["李白", "杜甫", "白居易", "苏轼"], "李白", "出自李白《行路难（其一）》，表达了诗人面对挫折仍积极进取的豪情。", "注意篇目为《行路难》。", "教材巩固", 2026),
    ("q.chi.3", "chi.kp.imagery", "single", 2, "古诗中“大雁”意象通常寄托什么情感？", ["思乡或传书", "隐逸田园", "边塞豪情", "离别折柳"], "思乡或传书", "鸿雁南飞常引发游子思乡，亦有“鸿雁传书”之典故。", "折柳多表送别，菊花多表隐逸。", "教材巩固", 2026),
    ("q.chi.4", "chi.kp.classics", "single", 2, "《骆驼祥子》中，祥子最终从勤劳朴实的车夫走向堕落，根本原因是：", ["旧社会的黑暗与压迫", "祥子不愿意工作", "天候过于恶劣", "缺少朋友帮助"], "旧社会的黑暗与压迫", "老舍通过祥子“三起三落”的悲剧，深刻揭露了半殖民地半封建社会的残酷。", "分析名著主旨要联系时代背景。", "名著导读", 2026),

    # Geography
    ("q.geo.1", "geo.kp.contour", "judge", 1, "等高线密集处坡度如何？选择最准确的表述：", ["坡度较陡", "坡度较缓", "海拔最低", "一定为山谷"], "坡度较陡", "同一幅等高线地形图中，等高线越密集说明水平距离内高差越大，坡度越陡。", "口诀：密陡疏缓。", "教材巩固", 2026),
    ("q.geo.2", "geo.kp.provinces", "single", 1, "我国纬度最高的省级行政区是：", ["黑龙江省", "海南省", "新疆维吾尔自治区", "内蒙古自治区"], "黑龙江省", "我国领土最北端在黑龙江省漠河市北端的黑龙江主航道中心线上。", "最南端在海南省南沙群岛曾母暗沙。", "教材巩固", 2026),
    ("q.geo.3", "geo.kp.provinces", "single", 1, "四川省的简称是：", ["川或蜀", "云或滇", "贵或黔", "陕或秦"], "川或蜀", "四川省简称“川”或“蜀”，行政中心成都。", "记住具有双简称的五个省区。", "教材巩固", 2026),
    ("q.geo.4", "geo.kp.climate", "single", 2, "“夏季高温多雨，冬季寒冷干燥”描述的是哪种气候？", ["温带季风气候", "亚热带季风气候", "地中海气候", "温带海洋性气候"], "温带季风气候", "雨热同期且最冷月均温低于 0℃ 是温带季风气候的典型特征。", "亚热带季风气候最冷月均温大于 0℃。", "教材巩固", 2026),

    # History
    ("q.his.1", "his.kp.ancient_line", "single", 1, "秦统一六国的时间是：", ["公元前 221 年", "公元前 202 年", "公元前 230 年", "公元 220 年"], "公元前 221 年", "公元前221年秦灭六国建立秦朝，定都咸阳；公元前202年是西汉建立。", "注意“公元前”时间轴方向。", "教材巩固", 2026),
    ("q.his.2", "his.kp.modern_china", "single", 2, "标志着中国新民主主义革命开端的历史事件是：", ["辛亥革命", "五四运动", "新文化运动", "鸦片战争"], "五四运动", "1919年五四运动中工人阶级登上历史舞台，是中国新民主主义革命的开端。", "1840年鸦片战争是旧民主主义革命/近代史开端。", "教材巩固", 2026),
    ("q.his.3", "his.kp.world_civ", "single", 2, "第一次工业革命中使机器摆脱自然条件限制的关键发明是：", ["珍妮机", "瓦特改进蒸汽机", "火车机车", "电灯泡"], "瓦特改进蒸汽机", "蒸汽机的广泛应用使人类进入“蒸汽时代”，工厂不再局限于河流旁。", "珍妮机是开始的标志，蒸汽机是核心动力标志。", "教材巩固", 2026),
]

EXPERIMENTS = [
    ("exp.phy.lens", "phy.kp.lens", "physics", "凸透镜成像", {"kind": "convex_lens", "u": 20.0, "f": 10.0}),
    ("exp.phy.snell", "phy.kp.refraction", "physics", "Snell 激光折射闯关", {"kind": "snell_laser", "angle": 60.0, "n1": 1.0, "n2": 1.333}),
    ("exp.phy.mech", "phy.kp.pressure", "physics", "压强·浮力·杠杆·滑轮", {"kind": "mechanics"}),
    ("exp.phy.elec", "phy.kp.ohm_power", "physics", "欧姆定律与电功率电路", {"kind": "circuit"}),
    ("exp.math.func", "math.kp.linear_graph", "math", "函数图像画板", {"kind": "function_plot"}),
    ("exp.math.geom", "math.kp.triangle_pyth", "math", "动态几何约束台", {"kind": "geometry"}),
    ("exp.math.prob", "math.kp.probability", "math", "概率收敛模拟器", {"kind": "probability"}),
    ("exp.chem.balance", "chem.kp.balancing", "chem", "化学方程式配平实验室", {"kind": "balancer"}),
    ("exp.chem.periodic", "chem.kp.periodic", "chem", "118 元素周期表", {"kind": "periodic"}),
    ("exp.chem.mol3d", "chem.kp.molecules", "chem", "3D 分子空间构型", {"kind": "molecules"}),
    ("exp.geo.map", "geo.kp.provinces", "geo", "中国 34 省区互动地图", {"kind": "china_map"}),
    ("exp.geo.contour", "geo.kp.contour", "geo", "等高线地形判读台", {"kind": "contour"}),
]

PROJECTS = [
    ("proj.rainwater", "给学校菜园设计雨水收集方案", ["geo", "math", "chem"], "八年级", "下学期", "一个 20 m² 的屋顶，下一场 30 mm 的雨，能收集多少水？够菜园用几天？", ["查本地的月降水量数据", "计算屋顶一场雨的集水量", "设计两步过滤方案", "写成果说明"], ["提出问题", "收集资料", "运算与建模", "表达与反思"]),
    ("proj.bridge", "桥梁设计与受力探究", ["math", "physics"], "八年级", "下学期", "哪种结构能用最少材料承重最大？", ["查阅三角形稳定性与杠杆原理", "绘制桥梁结构草图并标注受力", "计算支撑点压强与安全系数", "撰写承重测试记录与结论"], ["科学原理准确", "数据记录完整", "结构方案合理", "反思与改进"]),
    ("proj.solar", "节气与物候观察", ["geo", "chinese"], "七年级", "上学期", "家乡的节气物候有什么规律？", ["记录二十四节气昼夜与气温变化", "采集对应节气的古诗词名句", "整理本地植物或候鸟物候日志", "制作节气图文卡片"], ["地理规律清晰", "诗文引用准确", "观察持续真实", "版面整洁有序"]),
    ("proj.red", "家乡的红色记忆", ["history", "geo", "chinese"], "八年级", "上学期", "如何用一张地图讲好家乡的近代故事？", ["梳理家乡近代重要历史节点", "在标准地图上标注地点坐标", "整理史料摘要或长辈口述", "编写展板说明文案"], ["史实年代准确", "地图标注规范", "史料来源清晰", "表达真挚客观"]),
    ("proj.water", "水与城市环境", ["chem", "geo", "math"], "九年级", "上学期", "身边的水质如何？如何净化与节约？", ["设计常见水净化流程图", "收集家庭一周用水数据并作图", "了解城市污水处理基本原理", "提出可执行的节水建议书"], ["化学原理正确", "统计图表准确", "方案切实可行", "团队协作记录"]),
    ("proj.motion", "函数与运动", ["math", "physics"], "八年级", "下学期", "如何用函数描述物体的运动？", ["采集匀速直线运动的路程-时间数据", "在坐标纸绘制 s-t 图像", "用一次函数 y=kx+b 拟合数据", "解释斜率 k 的物理意义（速度）"], ["函数拟合准确", "单位标注规范", "跨科联系清晰", "结论可验证"]),
    ("proj.civ", "英语中的世界文明", ["english", "history", "geo"], "九年级", "上学期", "用英语如何介绍一个文明古国？", ["选定一个文明古国并梳理时间轴", "查找其地理位置与河流气候特征", "用英语撰写 100 词解说稿", "完成跟读录音与自评"], ["历史信息准确", "英文语法正确", "连接词使用自然", "口语流畅清晰"]),
    ("proj.energy", "能源与可持续发展", ["physics", "chem", "geo"], "九年级", "下学期", "家乡的能源结构如何走向低碳？", ["统计化石能源与清洁能源占比", "分析燃烧反应与碳排放关系", "评估风能/光伏地理条件", "撰写低碳转型建议书"], ["物理能量守恒准确", "化学方程式无误", "区域分析客观", "建议具有操作性"]),
]

# 60 authentic junior-high classical poems / prose excerpts (2022 curriculum standard)
POEMS = [
    ("观沧海", "曹操", "东汉", "东临碣石，以观沧海。水何澹澹，山岛竦峙。", "dōng lín jié shí，yǐ guān cāng hǎi", "东行登上碣石山，来观赏苍茫的大海。", "借景抒情，展现诗人博大胸襟。", "沧海,日月"),
    ("闻王昌龄左迁龙标遥有此寄", "李白", "唐", "杨花落尽子规啼，闻道龙标过五溪。我寄愁心与明月，随君直到夜郎西。", "wǒ jì chóu xīn yǔ míng yuè", "我把忧愁的心思寄托给明月，随你一直到夜郎以西。", "奇特想象，将明月人格化表达思念。", "明月,杨花"),
    ("次北固山下", "王湾", "唐", "海日生残夜，江春入旧年。乡书何处达？归雁洛阳边。", "hǎi rì shēng cán yè，jiāng chūn rù jiù nián", "夜幕尚未退尽，旭日已在江面升起。", "蕴含新事物取代旧事物的哲理。", "归雁,海日"),
    ("天净沙·秋思", "马致远", "元", "枯藤老树昏鸦，小桥流水人家，古道西风瘦马。夕阳西下，断肠人在天涯。", "xī yáng xī xià，duàn cháng rén zài tiān yá", "夕阳渐渐西沉，极度忧伤的旅人仍在天涯。", "意象密集，被誉为“秋思之祖”。", "枯藤,夕阳"),
    ("论语十二章", "孔子及其弟子", "春秋", "学而时习之，不亦说乎？温故而知新，可以为师矣。", "wēn gù ér zhī xīn，kě yǐ wéi shī yǐ", "温习学过的知识，从而获得新的理解与体会。", "阐述学习方法与修身之道。", "求学,修身"),
    ("诫子书", "诸葛亮", "三国", "夫君子之行，静以修身，俭以养德。非淡泊无以明志，非宁静无以致远。", "fēi dàn bó wú yǐ míng zhì", "不恬静寡欲就无法明确志向，不排除外来干扰就无法达到远大目标。", "家书典范，告诫后人宁静致远。", "淡泊,宁静"),
    ("木兰诗", "乐府民歌", "北朝", "万里赴戎机，关山度若飞。朔气传金柝，寒光照铁衣。", "wàn lǐ fù róng jī，guān shān dù ruò fēi", "不远万里奔赴战场，飞快越过关卡和山岭。", "叙事详略得当，塑造巾帼英雄形象。", "关山,铁衣"),
    ("登幽州台歌", "陈子昂", "唐", "前不见古人，后不见来者。念天地之悠悠，独怆然而涕下！", "niàn tiān dì zhī yōu yōu", "想到宇宙如此辽阔永恒，我不禁独自悲伤流泪。", "苍凉雄浑，抒发怀才不遇之感。", "天地,独"),
    ("望岳", "杜甫", "唐", "会当凌绝顶，一览众山小。", "huì dāng líng jué dǐng，yī lǎn zhòng shān xiǎo", "终有一天要登上泰山最高峰，俯瞰群山显得多么渺小。", "青年杜甫的雄心壮志。", "泰山,绝顶"),
    ("登飞来峰", "王安石", "宋", "不畏浮云遮望眼，自缘身在最高层。", "bù wèi fú yún zhē wàng yǎn", "不怕层层浮云遮住远望的视线，只因我站在最高层。", "站得高看得远的哲理名句。", "浮云,高"),
    ("游山西村", "陆游", "宋", "山重水复疑无路，柳暗花明又一村。", "shān chóng shuǐ fù yí wú lù", "山峦重叠水流曲折正担心无路可走，柳绿花艳处又出现一个村庄。", "寓意困境中往往孕育希望。", "柳暗,花明"),
    ("己亥杂诗（其五）", "龚自珍", "清", "落红不是无情物，化作春泥更护花。", "luò hóng bù shì wú qíng wù", "落花并非无情之物，化作春泥仍能滋养新花。", "以落花自喻，表达奉献精神。", "落红,春泥"),
    ("陋室铭", "刘禹锡", "唐", "山不在高，有仙则名。水不在深，有龙则灵。斯是陋室，惟吾德馨。", "sī shì lòu shì，wéi wú dé xīn", "这是简陋的屋子，只因我品德高尚就不觉得简陋。", "托物言志，安贫乐道。", "陋室,德馨"),
    ("爱莲说", "周敦颐", "宋", "予独爱莲之出淤泥而不染，濯清涟而不妖。", "chū yū ní ér bù rǎn", "我唯独喜爱莲花从污泥中长出却不沾染污秽。", "赞美君子洁身自好的品格。", "莲,清涟"),
    ("泊秦淮", "杜牧", "唐", "商女不知亡国恨，隔江犹唱后庭花。", "shāng nǚ bù zhī wáng guó hèn", "歌女不懂得亡国之恨，隔江还在唱着亡国之曲。", "借古讽今，抒发忧国之情。", "秦淮,月"),
    ("黄鹤楼", "崔颢", "唐", "昔人已乘黄鹤去，此地空余黄鹤楼。日暮乡关何处是？烟波江上使人愁。", "rì mù xiāng guān hé chù shì", "傍晚时分故乡在何处？江上烟雾迷蒙使人愁绪满怀。", "七律压卷之作，时空交融。", "黄鹤,烟波"),
    ("使至塞上", "王维", "唐", "大漠孤烟直，长河落日圆。", "dà mò gū yān zhí，cháng hé luò rì yuán", "浩瀚沙漠中一道孤烟直上，黄河尽头一轮落日又大又圆。", "诗中有画，构图雄奇壮丽。", "大漠,落日"),
    ("渡荆门送别", "李白", "唐", "月下飞天镜，云生结海楼。仍怜故乡水，万里送行舟。", "réng lián gù xiāng shuǐ，wàn lǐ sòng xíng zhōu", "我仍然喜爱故乡的江水，不远万里送我行舟。", "奇丽意象与思乡之情。", "天镜,故乡水"),
    ("钱塘湖春行", "白居易", "唐", "乱花渐欲迷人眼，浅草才能没马蹄。", "luàn huā jiàn yù mí rén yǎn", "野花渐多使人眼花缭乱，浅浅青草刚能遮没马蹄。", "细腻捕捉西湖早春生机。", "早春,莺燕"),
    ("三峡", "郦道元", "北魏", "自三峡七百里中，两岸连山，略无阙处。", "zì sān xiá qī bǎi lǐ zhōng", "在三峡七百里的范围里，两岸群山相连，几乎没有中断处。", "绘尽四季山水雄奇多变。", "三峡,猿鸣"),
    ("答谢中书书", "陶弘景", "南朝", "山川之美，古来共谈。高峰入云，清流见底。", "gāo fēng rù yún，qīng liú jiàn dǐ", "高峻的山峰直入云端，清澈的溪流见到底部。", "凝练如画，赞美山川之美。", "高峰,清流"),
    ("记承天寺夜游", "苏轼", "宋", "庭下如积水空明，水中藻、荇交横，盖竹柏影也。", "tíng xià rú jī shuǐ kōng míng", "庭院中的月光像积水一样澄澈透明。", "借月抒怀，体现豁达心境。", "月光,竹柏影"),
    ("饮酒（其五）", "陶渊明", "东晋", "采菊东篱下，悠然见南山。", "cǎi jú dōng lí xià，yōu rán jiàn nán shān", "在东篱下采摘菊花，悠然间远处的南山映入眼帘。", "自然闲适，物我合一。", "菊,南山"),
    ("春望", "杜甫", "唐", "国破山河在，城春草木深。感时花溅泪，恨别鸟惊心。", "gǎn shí huā jiàn lèi，hèn bié niǎo jīng xīn", "感伤时事花儿也仿佛落泪，痛恨别离鸟儿也令人惊心。", "沉郁顿挫，抒发忧国思家。", "春草,家书"),
    ("雁门太守行", "李贺", "唐", "黑云压城城欲摧，甲光向日金鳞开。", "hēi yún yā chéng chéng yù cuī", "乌云低压仿佛要摧毁城池，阳光照在铠甲上如金鳞闪耀。", "色彩强烈，烘托激战氛围。", "黑云,金鳞"),
    ("赤壁", "杜牧", "唐", "东风不与周郎便，铜雀春深锁二乔。", "dōng fēng bù yǔ zhōu láng biàn", "倘若东风不给周瑜以方便，结局或许改写。", "借史实发表独特议论。", "折戟,东风"),
    ("渔家傲", "李清照", "宋", "九万里风鹏正举。风休住，蓬舟吹取三山去！", "jiǔ wàn lǐ fēng péng zhèng jǔ", "大鹏正乘着万里长风高飞。", "豪放激越，突破婉约风格。", "大鹏,蓬舟"),
    ("生于忧患，死于安乐", "孟子", "战国", "然后知生于忧患而死于安乐也。", "shēng yú yōu huàn ér sǐ yú ān lè", "这才知道在忧患中生存，在安乐中灭亡。", "层层推理，论证磨难成才。", "忧患,安乐"),
    ("桃花源记", "陶渊明", "东晋", "芳草鲜美，落英缤纷。", "fāng cǎo xiān měi，luò yīng bīn fēn", "芳香的野草鲜艳美丽，落花繁多。", "寄托作者的社会理想。", "桃花,桃源"),
    ("小石潭记", "柳宗元", "唐", "潭中鱼可百许头，皆若空游无所依。", "jiē ruò kōng yóu wú suǒ yī", "鱼儿都像在空中游动，没有任何依靠。", "侧面描写潭水清澈见底。", "潭水,游鱼"),
    ("关雎", "诗经", "先秦", "关关雎鸠，在河之洲。窈窕淑女，君子好逑。", "guān guān jū jiū，zài hé zhī zhōu", "水鸟在河中小洲和鸣。", "起兴手法，质朴真挚。", "雎鸠,河洲"),
    ("蒹葭", "诗经", "先秦", "蒹葭苍苍，白露为霜。所谓伊人，在水一方。", "jiān jiā cāng cāng，bái lù wéi shuāng", "芦苇苍苍，白露凝结成霜。", "重章叠句，营造朦胧美。", "芦苇,白露"),
    ("送杜少府之任蜀州", "王勃", "唐", "海内存知己，天涯若比邻。", "hǎi nèi cún zhī jǐ，tiān yá ruò bǐ lín", "只要四海之内有知己，即使远在天涯也像邻居一样。", "一洗送别诗的悲戚。", "知己,天涯"),
    ("茅屋为秋风所破歌", "杜甫", "唐", "安得广厦千万间，大庇天下寒士俱欢颜！", "ān dé guǎng shà qiān wàn jiān", "哪里能得到千万间宽敞高大的房屋，庇护天下贫寒的读书人。", "彰显推己及人的济世情怀。", "广厦,寒士"),
    ("卖炭翁", "白居易", "唐", "可怜身上衣正单，心忧炭贱愿天寒。", "xīn yōu tàn jiàn yuàn tiān hán", "心里担忧炭价低廉，反而希望天气更冷。", "深刻揭示劳动者矛盾心理。", "炭,冷"),
    ("北冥有鱼", "庄子", "战国", "水击三千里，抟扶摇而上者九万里。", "tuán fú yáo ér shàng zhě jiǔ wàn lǐ", "乘着旋风盘旋飞上九万里高空。", "想象奇特，气势磅礴。", "鲲鹏,沧海"),
    ("虽有嘉肴", "礼记", "西汉", "教学相长也。", "jiào xué xiāng zhǎng yě", "教与学互相促进。", "揭示教育与学习的辩证关系。", "教,学"),
    ("马说", "韩愈", "唐", "世有伯乐，然后有千里马。", "shì yǒu bó lè，rán hòu yǒu qiān lǐ mǎ", "世上先有伯乐，然后才会有千里马。", "托物寓意，呼吁识别人才。", "伯乐,千里马"),
    ("岳阳楼记", "范仲淹", "宋", "先天下之忧而忧，后天下之乐而乐。", "xiān tiān xià zhī yōu ér yōu", "在天下人忧愁之前先忧愁，在天下人快乐之后才快乐。", "千古名句，士人精神写照。", "忧乐,洞庭"),
    ("醉翁亭记", "欧阳修", "宋", "醉翁之意不在酒，在乎山水之间也。", "zuì wēng zhī yì bù zài jiǔ", "醉翁的情趣不在于喝酒，而在于欣赏山水之美。", "与民同乐的宽阔胸怀。", "山水,酒"),
    ("行路难（其一）", "李白", "唐", "长风破浪会有时，直挂云帆济沧海。", "cháng fēng pò làng huì yǒu shí", "终有一天会乘长风破万里浪，挂起高帆渡过沧海。", "积极进取的浪漫主义豪情。", "长风,云帆"),
    ("酬乐天扬州初逢席上见赠", "刘禹锡", "唐", "沉舟侧畔千帆过，病树前头万木春。", "chén zhōu cè pàn qiān fān guò", "沉船旁边有千百艘帆船驶过，病树前头有万千树木迎春。", "新陈代谢的辩证哲理。", "千帆,万木春"),
    ("水调歌头", "苏轼", "宋", "但愿人长久，千里共婵娟。", "dàn yuàn rén cháng jiǔ，qiān lǐ gòng chán juān", "只希望人人平安长久，虽相隔千里也能共享明月。", "中秋绝唱，寄托美好祝愿。", "婵娟,月"),
    ("湖心亭看雪", "张岱", "明末清初", "雾凇沆砀，天与云与山与水，上下一白。", "tiān yǔ yún yǔ shān yǔ shuǐ", "天空与云雾、山岭、湖水上下一片洁白。", "白描手法，意境空灵。", "雪,雾凇"),
    ("渔家傲·秋思", "范仲淹", "宋", "浊酒一杯家万里，燕然未勒归无计。", "zhuó jiǔ yī bēi jiā wàn lǐ", "饮一杯浊酒思念万里外的家乡，未立战功归期难料。", "边塞词开山之作。", "塞下,孤城"),
    ("江城子·密州出猎", "苏轼", "宋", "会挽雕弓如满月，西北望，射天狼。", "huì wǎn diāo gōng rú mǎn yuè", "定将拉满雕花长弓，向西北射杀天狼星。", "豪放激昂的报国之志。", "雕弓,天狼"),
    ("破阵子", "辛弃疾", "宋", "了却君王天下事，赢得生前身后名。", "liǎo què jūn wáng tiān xià shì", "完成君王统一天下的大业，赢得生前身后美名。", "壮志未酬的悲愤。", "铁马,秋风"),
    ("满江红", "秋瑾", "近代", "身不得，男儿列，心却比，男儿烈。", "xīn què bǐ，nán ér liè", "身体虽不在男儿行列，心志却比男儿更刚烈。", "巾帼豪情，铿锵有力。", "男儿,烈"),
    ("曹刿论战", "左传", "春秋", "一鼓作气，再而衰，三而竭。", "yī gǔ zuò qì，zài ér shuāi", "第一次击鼓士气最盛，第二次衰减，第三次枯竭。", "战争叙事与谋略典范。", "鼓,气"),
    ("邹忌讽齐王纳谏", "战国策", "西汉", "群臣吏民能面刺寡人之过者，受上赏。", "néng miàn cì guǎ rén zhī guò zhě", "能当面指责我过错的人，受上等奖赏。", "类比说理，善于纳谏。", "镜,谏"),
    ("出师表", "诸葛亮", "三国", "鞠躬尽瘁，死而后已。", "jū gōng jìn cuì，sǐ ér hòu yǐ", "竭尽全部心力，直到生命结束。", "赤诚忠心，感人至深。", "忠,恩"),
    ("送东阳马生序", "宋濂", "明", "以中有足乐者，不知口体之奉不若人也。", "yǐ zhōng yǒu zú lè zhě", "因为心中有足以快乐的事，不觉得吃穿不如别人。", "勤学苦读的励志名篇。", "书,乐"),
    ("过零丁洋", "文天祥", "宋", "人生自古谁无死？留取丹心照汗青。", "liú qǔ dān xīn zhào hàn qīng", "留下赤诚忠心照耀史册。", "浩然正气，宁死不屈。", "丹心,汗青"),
    ("山坡羊·潼关怀古", "张养浩", "元", "兴，百姓苦；亡，百姓苦！", "xīng，bǎi xìng kǔ；wáng，bǎi xìng kǔ", "王朝兴盛百姓受苦，王朝灭亡百姓依然受苦。", "心系苍生的深沉哀叹。", "潼关,百姓"),
    ("白雪歌送武判官归京", "岑参", "唐", "忽如一夜春风来，千树万树梨花开。", "qiān shù wàn shù lí huā kāi", "仿佛一夜春风吹来，千万棵树开满梨花。", "奇丽比喻描绘雪景。", "梨花,雪"),
    ("南乡子·登京口北固亭有怀", "辛弃疾", "宋", "千古兴亡多少事？悠悠。不尽长江滚滚流。", "bù jìn cháng jiāng gǔn gǔn liú", "千古兴亡有多少事？只有不尽的长江滚滚东流。", "深沉历史感怀。", "长江,兴亡"),
    ("题西林壁", "苏轼", "宋", "不识庐山真面目，只缘身在此山中。", "bù shí lú shān zhēn miàn mù", "之所以辨不清庐山真面目，只因身处庐山之中。", "当局者迷的经典哲理。", "庐山,峰"),
    ("游山西村（二）", "陆游", "宋", "从今若许闲乘月，拄杖无时夜叩门。", "zhǔ zhàng wú shí yè kòu mén", "今后若允许我趁月色闲游，定拄杖随时夜里敲门。", "质朴田园情谊。", "明月,村"),
    ("静夜思", "李白", "唐", "举头望明月，低头思故乡。", "jǔ tóu wàng míng yuè", "抬头望着皎洁明月，低头思念远方故乡。", "浅显真挚的永恒乡愁。", "明月,故乡"),
    ("春夜喜雨", "杜甫", "唐", "随风潜入夜，润物细无声。", "rùn wù xì wú shēng", "春雨伴随夜风悄悄落下，细密滋润万物。", "拟人细腻，生机盎然。", "春雨,夜"),
]

MASTERPIECES = [
    ("《朝花夕拾》", "鲁迅", "七上", "回忆散文集，记录童年到青年求学经历。", ["鲁迅", "长妈妈", "藤野先生", "寿镜吾"], "温情回忆与理性批判并存"),
    ("《西游记》", "吴承恩", "七上", "神魔小说，师徒四人西行取经。", ["唐僧", "孙悟空", "猪八戒", "沙僧"], "理想、勇气与团队成长"),
    ("《骆驼祥子》", "老舍", "七下", "底层车夫祥子的“三起三落”。", ["祥子", "虎妞", "小福子", "刘四爷"], "旧社会压迫下小人物悲剧"),
    ("《海底两万里》", "凡尔纳", "七下", "科幻冒险，鹦鹉螺号环游海底。", ["尼摩船长", "阿龙纳斯", "康塞尔", "尼德·兰"], "科学想象与自由追求"),
    ("《红星照耀中国》", "埃德加·斯诺", "八上", "纪实文学，客观记录陕北苏区。", ["斯诺", "毛泽东", "周恩来", "彭德怀"], "信仰力量与实事求是"),
    ("《昆虫记》", "法布尔", "八上", "科学观察与文学抒情结合。", ["法布尔", "蝉", "螳螂", "圣甲虫"], "敬畏生命与科学精神"),
    ("《经典常谈》", "朱自清", "八下", "介绍中国古代经史子集常识。", ["说文解字", "诗经", "史记", "唐诗"], "文化传承与经典导读"),
    ("《钢铁是怎样炼成的》", "奥斯特洛夫斯基", "八下", "保尔·柯察金的成长与奋斗。", ["保尔", "冬妮娅", "朱赫来", "达雅"], "理想信念与顽强意志"),
    ("《艾青诗选》", "艾青", "九上", "意象“土地”与“太阳”的现代诗。", ["艾青", "土地", "太阳", "大堰河"], "深沉爱国与光明向往"),
    ("《水浒传》", "施耐庵", "九上", "一百零八将聚义梁山。", ["宋江", "林冲", "鲁智深", "武松"], "反抗压迫与侠义精神"),
    ("《儒林外史》", "吴敬梓", "九下", "讽刺小说，批判科举功名。", ["范进", "严监生", "杜少卿", "匡超人"], "反思礼教与倡导真性情"),
    ("《简·爱》", "夏洛蒂·勃朗特", "九下", "独立女性追求平等与尊严。", ["简·爱", "罗切斯特", "海伦", "谭波儿小姐"], "自尊自爱与灵魂平等"),
]

# Full 118 elements (symbol, zh, en, mass, cat, period, group)
ELEMENTS_RAW = [
    ("H","氢","Hydrogen",1.008,"nonmetal",1,1),("He","氦","Helium",4.003,"noble",1,18),
    ("Li","锂","Lithium",6.941,"alkali",2,1),("Be","铍","Beryllium",9.012,"alkaline",2,2),("B","硼","Boron",10.81,"metalloid",2,13),("C","碳","Carbon",12.01,"nonmetal",2,14),("N","氮","Nitrogen",14.01,"nonmetal",2,15),("O","氧","Oxygen",16.00,"nonmetal",2,16),("F","氟","Fluorine",19.00,"halogen",2,17),("Ne","氖","Neon",20.18,"noble",2,18),
    ("Na","钠","Sodium",22.99,"alkali",3,1),("Mg","镁","Magnesium",24.31,"alkaline",3,2),("Al","铝","Aluminum",26.98,"post",3,13),("Si","硅","Silicon",28.09,"metalloid",3,14),("P","磷","Phosphorus",30.97,"nonmetal",3,15),("S","硫","Sulfur",32.07,"nonmetal",3,16),("Cl","氯","Chlorine",35.45,"halogen",3,17),("Ar","氩","Argon",39.95,"noble",3,18),
    ("K","钾","Potassium",39.10,"alkali",4,1),("Ca","钙","Calcium",40.08,"alkaline",4,2),("Sc","钪","Scandium",44.96,"transition",4,3),("Ti","钛","Titanium",47.87,"transition",4,4),("V","钒","Vanadium",50.94,"transition",4,5),("Cr","铬","Chromium",52.00,"transition",4,6),("Mn","锰","Manganese",54.94,"transition",4,7),("Fe","铁","Iron",55.85,"transition",4,8),("Co","钴","Cobalt",58.93,"transition",4,9),("Ni","镍","Nickel",58.69,"transition",4,10),("Cu","铜","Copper",63.55,"transition",4,11),("Zn","锌","Zinc",65.38,"transition",4,12),("Ga","镓","Gallium",69.72,"post",4,13),("Ge","锗","Germanium",72.63,"metalloid",4,14),("As","砷","Arsenic",74.92,"metalloid",4,15),("Se","硒","Selenium",78.97,"nonmetal",4,16),("Br","溴","Bromine",79.90,"halogen",4,17),("Kr","氪","Krypton",83.80,"noble",4,18),
    ("Rb","铷","Rubidium",85.47,"alkali",5,1),("Sr","锶","Strontium",87.62,"alkaline",5,2),("Y","钇","Yttrium",88.91,"transition",5,3),("Zr","锆","Zirconium",91.22,"transition",5,4),("Nb","铌","Niobium",92.91,"transition",5,5),("Mo","钼","Molybdenum",95.95,"transition",5,6),("Tc","锝","Technetium",98.0,"transition",5,7),("Ru","钌","Ruthenium",101.1,"transition",5,8),("Rh","铑","Rhodium",102.9,"transition",5,9),("Pd","钯","Palladium",106.4,"transition",5,10),("Ag","银","Silver",107.9,"transition",5,11),("Cd","镉","Cadmium",112.4,"transition",5,12),("In","铟","Indium",114.8,"post",5,13),("Sn","锡","Tin",118.7,"post",5,14),("Sb","锑","Antimony",121.8,"metalloid",5,15),("Te","碲","Tellurium",127.6,"metalloid",5,16),("I","碘","Iodine",126.9,"halogen",5,17),("Xe","氙","Xenon",131.3,"noble",5,18),
    ("Cs","铯","Cesium",132.9,"alkali",6,1),("Ba","钡","Barium",137.3,"alkaline",6,2),
    ("La","镧","Lanthanum",138.9,"lanth",6,3),("Ce","铈","Cerium",140.1,"lanth",8,4),("Pr","镨","Praseodymium",140.9,"lanth",8,5),("Nd","钕","Neodymium",144.2,"lanth",8,6),("Pm","钷","Promethium",145.0,"lanth",8,7),("Sm","钐","Samarium",150.4,"lanth",8,8),("Eu","铕","Europium",152.0,"lanth",8,9),("Gd","钆","Gadolinium",157.3,"lanth",8,10),("Tb","铽","Terbium",158.9,"lanth",8,11),("Dy","镝","Dysprosium",162.5,"lanth",8,12),("Ho","钬","Holmium",164.9,"lanth",8,13),("Er","铒","Erbium",167.3,"lanth",8,14),("Tm","铥","Thulium",168.9,"lanth",8,15),("Yb","镱","Ytterbium",173.0,"lanth",8,16),("Lu","镥","Lutetium",175.0,"lanth",8,17),
    ("Hf","铪","Hafnium",178.5,"transition",6,4),("Ta","钽","Tantalum",180.9,"transition",6,5),("W","钨","Tungsten",183.8,"transition",6,6),("Re","铼","Rhenium",186.2,"transition",6,7),("Os","锇","Osmium",190.2,"transition",6,8),("Ir","铱","Iridium",192.2,"transition",6,9),("Pt","铂","Platinum",195.1,"transition",6,10),("Au","金","Gold",197.0,"transition",6,11),("Hg","汞","Mercury",200.6,"transition",6,12),("Tl","铊","Thallium",204.4,"post",6,13),("Pb","铅","Lead",207.2,"post",6,14),("Bi","铋","Bismuth",209.0,"post",6,15),("Po","钋","Polonium",209.0,"metalloid",6,16),("At","砹","Astatine",210.0,"halogen",6,17),("Rn","氡","Radon",222.0,"noble",6,18),
    ("Fr","钫","Francium",223.0,"alkali",7,1),("Ra","镭","Radium",226.0,"alkaline",7,2),
    ("Ac","锕","Actinium",227.0,"act",7,3),("Th","钍","Thorium",232.0,"act",9,4),("Pa","镤","Protactinium",231.0,"act",9,5),("U","铀","Uranium",238.0,"act",9,6),("Np","镎","Neptunium",237.0,"act",9,7),("Pu","钚","Plutonium",244.0,"act",9,8),("Am","镅","Americium",243.0,"act",9,9),("Cm","锔","Curium",247.0,"act",9,10),("Bk","锫","Berkelium",247.0,"act",9,11),("Cf","锎","Californium",251.0,"act",9,12),("Es","锿","Einsteinium",252.0,"act",9,13),("Fm","镄","Fermium",257.0,"act",9,14),("Md","钔","Mendelevium",258.0,"act",9,15),("No","锘","Nobelium",259.0,"act",9,16),("Lr","铹","Lawrencium",266.0,"act",9,17),
    ("Rf","𬬻","Rutherfordium",267.0,"transition",7,4),("Db","𬭊","Dubnium",268.0,"transition",7,5),("Sg","𬭳","Seaborgium",269.0,"transition",7,6),("Bh","𬭛","Bohrium",270.0,"transition",7,7),("Hs","𬭶","Hassium",277.0,"transition",7,8),("Mt","鿏","Meitnerium",278.0,"transition",7,9),("Ds","𫟼","Darmstadtium",281.0,"transition",7,10),("Rg","𬬭","Roentgenium",282.0,"transition",7,11),("Cn","鿔","Copernicium",285.0,"transition",7,12),("Nh","鿭","Nihonium",286.0,"post",7,13),("Fl","𫓧","Flerovium",289.0,"post",7,14),("Mc","镆","Moscovium",290.0,"post",7,15),("Lv","𫟷","Livermorium",293.0,"post",7,16),("Ts","鿬","Tennessine",294.0,"halogen",7,17),("Og","鿫","Oganesson",294.0,"noble",7,18),
]

def calc_shells(z):
    caps = [2, 8, 18, 32, 32, 18, 8]
    rem = z
    out = []
    for c in caps:
        if rem <= 0: break
        take = min(c, rem)
        out.append(take)
        rem -= take
    return out

ELEMENTS = [
    {"z": i + 1, "symbol": s, "zh": zh, "en": en, "mass": m, "category": cat, "period": p, "group": g, "shells": calc_shells(i + 1)}
    for i, (s, zh, en, m, cat, p, g) in enumerate(ELEMENTS_RAW)
]

EQUATIONS = [
    {"id": "eq1", "reactants": ["H2", "O2"], "products": ["H2O"], "condition": "点燃", "display": "2H₂ + O₂ 点燃→ 2H₂O"},
    {"id": "eq2", "reactants": ["Fe", "O2"], "products": ["Fe3O4"], "condition": "点燃", "display": "3Fe + 2O₂ 点燃→ Fe₃O₄"},
    {"id": "eq3", "reactants": ["KMnO4"], "products": ["K2MnO4", "MnO2", "O2"], "condition": "△", "display": "2KMnO₄ △→ K₂MnO₄ + MnO₂ + O₂↑"},
    {"id": "eq4", "reactants": ["CaCO3", "HCl"], "products": ["CaCl2", "H2O", "CO2"], "condition": "", "display": "CaCO₃ + 2HCl → CaCl₂ + H₂O + CO₂↑"},
    {"id": "eq5", "reactants": ["Mg", "O2"], "products": ["MgO"], "condition": "点燃", "display": "2Mg + O₂ 点燃→ 2MgO"},
    {"id": "eq6", "reactants": ["P", "O2"], "products": ["P2O5"], "condition": "点燃", "display": "4P + 5O₂ 点燃→ 2P₂O₅"},
    {"id": "eq7", "reactants": ["C", "O2"], "products": ["CO2"], "condition": "点燃", "display": "C + O₂ 点燃→ CO₂"},
    {"id": "eq8", "reactants": ["H2O2"], "products": ["H2O", "O2"], "condition": "MnO₂", "display": "2H₂O₂ MnO₂→ 2H₂O + O₂↑"},
    {"id": "eq9", "reactants": ["H2O"], "products": ["H2", "O2"], "condition": "通电", "display": "2H₂O 通电→ 2H₂↑ + O₂↑"},
    {"id": "eq10", "reactants": ["KClO3"], "products": ["KCl", "O2"], "condition": "MnO₂, △", "display": "2KClO₃ MnO₂/△→ 2KCl + 3O₂↑"},
    {"id": "eq11", "reactants": ["Cu", "O2"], "products": ["CuO"], "condition": "△", "display": "2Cu + O₂ △→ 2CuO"},
    {"id": "eq12", "reactants": ["Al", "O2"], "products": ["Al2O3"], "condition": "点燃", "display": "4Al + 3O₂ 点燃→ 2Al₂O₃"},
    {"id": "eq13", "reactants": ["Zn", "H2SO4"], "products": ["ZnSO4", "H2"], "condition": "", "display": "Zn + H₂SO₄ → ZnSO₄ + H₂↑"},
    {"id": "eq14", "reactants": ["Fe", "CuSO4"], "products": ["FeSO4", "Cu"], "condition": "", "display": "Fe + CuSO₄ → FeSO₄ + Cu"},
    {"id": "eq15", "reactants": ["CO", "Fe2O3"], "products": ["Fe", "CO2"], "condition": "高温", "display": "3CO + Fe₂O₃ 高温→ 2Fe + 3CO₂"},
    {"id": "eq16", "reactants": ["CH4", "O2"], "products": ["CO2", "H2O"], "condition": "点燃", "display": "CH₄ + 2O₂ 点燃→ CO₂ + 2H₂O"},
    {"id": "eq17", "reactants": ["NaOH", "HCl"], "products": ["NaCl", "H2O"], "condition": "", "display": "NaOH + HCl → NaCl + H₂O"},
    {"id": "eq18", "reactants": ["NaOH", "CuSO4"], "products": ["Cu(OH)2", "Na2SO4"], "condition": "", "display": "2NaOH + CuSO₄ → Cu(OH)₂↓ + Na₂SO₄"},
    {"id": "eq19", "reactants": ["C", "CuO"], "products": ["Cu", "CO2"], "condition": "高温", "display": "C + 2CuO 高温→ 2Cu + CO₂↑"},
    {"id": "eq20", "reactants": ["Na2CO3", "HCl"], "products": ["NaCl", "H2O", "CO2"], "condition": "", "display": "Na₂CO₃ + 2HCl → 2NaCl + H₂O + CO₂↑"},
]

MOLECULES = [
    {"id": "h2o", "name": "水 H₂O", "geometry": "V形 (104.5°)", "atoms": [{"el":"O","x":0,"y":0,"z":0},{"el":"H","x":0.76,"y":0.58,"z":0},{"el":"H","x":-0.76,"y":0.58,"z":0}], "bonds": [[0,1],[0,2]]},
    {"id": "co2", "name": "二氧化碳 CO₂", "geometry": "直线形 (180°)", "atoms": [{"el":"C","x":0,"y":0,"z":0},{"el":"O","x":-1.16,"y":0,"z":0},{"el":"O","x":1.16,"y":0,"z":0}], "bonds": [[0,1],[0,2]]},
    {"id": "ch4", "name": "甲烷 CH₄", "geometry": "正四面体 (109.5°)", "atoms": [{"el":"C","x":0,"y":0,"z":0},{"el":"H","x":0.63,"y":0.63,"z":0.63},{"el":"H","x":-0.63,"y":-0.63,"z":0.63},{"el":"H","x":-0.63,"y":0.63,"z":-0.63},{"el":"H","x":0.63,"y":-0.63,"z":-0.63}], "bonds": [[0,1],[0,2],[0,3],[0,4]]},
    {"id": "nh3", "name": "氨气 NH₃", "geometry": "三角锥形 (107°)", "atoms": [{"el":"N","x":0,"y":-0.2,"z":0},{"el":"H","x":0.94,"y":0.35,"z":0},{"el":"H","x":-0.47,"y":0.35,"z":0.81},{"el":"H","x":-0.47,"y":0.35,"z":-0.81}], "bonds": [[0,1],[0,2],[0,3]]},
    {"id": "o2", "name": "氧气 O₂", "geometry": "双原子直线", "atoms": [{"el":"O","x":-0.6,"y":0,"z":0},{"el":"O","x":0.6,"y":0,"z":0}], "bonds": [[0,1]]},
    {"id": "hcl", "name": "氯化氢 HCl", "geometry": "双原子直线", "atoms": [{"el":"H","x":-0.65,"y":0,"z":0},{"el":"Cl","x":0.65,"y":0,"z":0}], "bonds": [[0,1]]},
]

# 34 Chinese Provincial Administrative Regions (schematic normalized coords [0..1, 0..1])
PROVINCES = [
    ("北京市","京","北京","华北",0.68,0.34,"温带季风气候，政治文化中心"),
    ("天津市","津","天津","华北",0.71,0.36,"渤海之滨，华北港口城市"),
    ("河北省","冀","石家庄","华北",0.66,0.39,"环抱京津，太行山东侧"),
    ("山西省","晋","太原","华北",0.60,0.40,"黄土高原东部，表里山河"),
    ("内蒙古自治区","内蒙古","呼和浩特","华北",0.56,0.24,"东西狭长，草原与高原广布"),
    ("辽宁省","辽","沈阳","东北",0.79,0.29,"东北重工业基地，临渤海黄海"),
    ("吉林省","吉","长春","东北",0.84,0.23,"长白山脉与松嫩平原"),
    ("黑龙江省","黑","哈尔滨","东北",0.85,0.14,"我国最北最东，三江平原粮仓"),
    ("上海市","沪","上海","华东",0.79,0.58,"长江入海口，国际经济中心"),
    ("江苏省","苏","南京","华东",0.74,0.54,"江淮平原，河网密布"),
    ("浙江省","浙","杭州","华东",0.76,0.63,"钱塘江流域，七山一水二分田"),
    ("安徽省","皖","合肥","华东",0.69,0.56,"江淮之间，黄山与徽文化"),
    ("福建省","闽","福州","华东",0.73,0.72,"东南丘陵，海峡西岸"),
    ("江西省","赣","南昌","华东",0.67,0.68,"鄱阳湖流域，红土地"),
    ("山东省","鲁","济南","华东",0.72,0.44,"齐鲁大地，泰山与山东半岛"),
    ("河南省","豫","郑州","华中",0.62,0.50,"中原腹地，黄河中下游"),
    ("湖北省","鄂","武汉","华中",0.61,0.60,"千湖之省，九省通衢"),
    ("湖南省","湘","长沙","华中",0.59,0.69,"洞庭湖以南，芙蓉国"),
    ("广东省","粤","广州","华南",0.63,0.80,"珠江三角洲，改革开放前沿"),
    ("广西壮族自治区","桂","南宁","华南",0.53,0.80,"喀斯特地貌，桂林山水"),
    ("海南省","琼","海口","华南",0.57,0.92,"热带岛屿省份，最南至曾母暗沙"),
    ("重庆市","渝","重庆","西南",0.50,0.63,"山城江城，长江上游枢纽"),
    ("四川省","川/蜀","成都","西南",0.43,0.60,"天府之国，盆地与川西高原"),
    ("贵州省","贵/黔","贵阳","西南",0.50,0.72,"云贵高原，喀斯特地形"),
    ("云南省","云/滇","昆明","西南",0.40,0.76,"彩云之南，生物多样性丰富"),
    ("西藏自治区","藏","拉萨","西南",0.22,0.56,"青藏高原主体，世界屋脊"),
    ("陕西省","陕/秦","西安","西北",0.53,0.48,"关中平原与秦岭南北"),
    ("甘肃省","甘/陇","兰州","西北",0.40,0.42,"河西走廊，丝绸之路要道"),
    ("青海省","青","西宁","西北",0.30,0.45,"三江源头，青海湖"),
    ("宁夏回族自治区","宁","银川","西北",0.47,0.39,"塞上江南，黄河灌区"),
    ("新疆维吾尔自治区","新","乌鲁木齐","西北",0.18,0.28,"三山夹两盆，面积最大省区"),
    ("台湾省","台","台北","华东",0.80,0.75,"我国第一大岛，中央山脉"),
    ("香港特别行政区","港","香港","华南",0.67,0.83,"珠江口东侧，国际金融中心"),
    ("澳门特别行政区","澳","澳门","华南",0.64,0.84,"珠江口西侧，中西文化交融"),
]

CLIMATE_STATIONS = [
    {"name": "北京（温带季风）", "temps": [-4, -1, 6, 14, 20, 25, 26, 25, 20, 13, 5, -2], "rain": [3, 6, 10, 22, 34, 78, 185, 160, 48, 22, 8, 2]},
    {"name": "上海（亚热带季风）", "temps": [4, 5, 9, 15, 20, 24, 28, 28, 24, 19, 13, 7], "rain": [52, 62, 95, 92, 110, 165, 140, 138, 155, 65, 55, 42]},
    {"name": "伦敦（温带海洋性）", "temps": [5, 5, 7, 9, 12, 16, 18, 18, 15, 11, 8, 5], "rain": [55, 40, 42, 43, 49, 45, 44, 49, 49, 68, 59, 55]},
    {"name": "罗马（地中海气候）", "temps": [8, 9, 11, 14, 18, 22, 25, 25, 21, 17, 12, 9], "rain": [76, 65, 58, 54, 42, 20, 14, 22, 68, 95, 110, 88]},
    {"name": "新加坡（热带雨林）", "temps": [26, 27, 27, 28, 28, 28, 27, 27, 27, 27, 26, 26], "rain": [230, 150, 170, 165, 170, 135, 150, 170, 160, 185, 250, 270]},
    {"name": "乌鲁木齐（温带大陆性）", "temps": [-13, -10, 0, 11, 18, 23, 25, 23, 17, 8, -2, -10], "rain": [8, 9, 18, 30, 32, 34, 20, 18, 22, 20, 16, 10]},
]

HISTORY_EVENTS = [
    (-221, "秦统一六国", "中国古代", "秦王嬴政灭六国，建立中央集权封建国家，统一文字、货币、度量衡。", "“秦王扫六合，虎视何雄哉。”——李白", "郡县制奠定两千余年地方行政格局"),
    (-138, "张骞出使西域", "中国古代", "汉武帝派张骞通西域，开辟丝绸之路。", "《史记·大宛列传》称“凿空”。", "促进中原与西域经济文化交流"),
    (105, "蔡伦改进造纸术", "中国古代", "东汉蔡伦改进造纸工艺，降低书写材料成本。", "《后汉书》：“天下咸称蔡侯纸。”", "推动世界文明传播"),
    (618, "唐朝建立", "中国古代", "李渊称帝建唐，后迎来贞观之治与开元盛世。", "《旧唐书》载唐初政治清明。", "中华文化对外影响达高峰"),
    (1000, "活字印刷术发明", "中国古代", "北宋毕昇发明胶泥活字印刷术。", "沈括《梦溪笔谈》详载其法。", "大幅提升文化典籍传播效率"),
    (1405, "郑和下西洋", "中国古代", "明成祖派郑和七下西洋，远至非洲东海岸。", "宣扬国威、和平交流。", "世界航海史上的壮举"),
    (1840, "鸦片战争", "中国近代", "英国发动侵华战争，中国开始沦为半殖民地半封建社会。", "1842年签订《南京条约》。", "中国近代史开端"),
    (1898, "戊戌变法", "中国近代", "康有为、梁启超等倡导维新变法，学习西方政治制度。", "百日维新虽败但启迪民智。", "推动近代思想解放"),
    (1911, "辛亥革命", "中国近代", "武昌起义爆发，推翻清王朝统治，结束两千多年君主专制。", "1912年中华民国成立。", "民主共和观念深入人心"),
    (1919, "五四运动", "中国近代", "反帝反封建爱国运动，工人阶级登上历史舞台。", "“外争主权，内除国贼。”", "中国新民主主义革命开端"),
    (1921, "中国共产党成立", "中国近代", "中共一大召开，中国革命面貌焕然一新。", "红船精神启航。", "确立无产阶级领导核心"),
    (1949, "中华人民共和国成立", "中国现代", "开国大典举行，中国人民从此站起来了。", "《共同纲领》起临时宪法作用。", "开辟中国历史新纪元"),
    (1978, "改革开放", "中国现代", "十一届三中全会作出改革开放历史性决策。", "解放思想、实事求是。", "开启社会主义现代化建设新时期"),
    (1492, "哥伦布到达美洲", "世界近代", "新航路开辟，世界开始连为一个整体。", "航海日志记录跨洋探索。", "推动欧洲资本原始积累"),
    (1765, "第一次工业革命", "世界近代", "哈格里夫斯发明珍妮机，瓦特随后改进蒸汽机。", "人类进入“蒸汽时代”。", "生产力飞跃与城市化"),
    (1789, "法国大革命", "世界近代", "攻占巴士底狱，颁布《人权宣言》。", "自由、平等、法治原则传播。", "沉重打击欧洲封建制度"),
    (1879, "第二次工业革命", "世界近代", "电力与内燃机广泛应用，爱迪生发明耐用白炽灯。", "人类进入“电气时代”。", "现代工业体系形成"),
    (1945, "二战结束与联合国成立", "世界现代", "反法西斯战争胜利，维护战后国际和平。", "《联合国宪章》生效。", "确立战后国际秩序"),
]

VOCAB_CORE = [
    ("achieve","əˈtʃiːv","v.","实现；取得","Work hard and you will achieve your dream.","八下"),
    ("balance","ˈbæləns","n./v.","平衡","Keep a good balance between study and rest.","八下"),
    ("century","ˈsentʃəri","n.","世纪","This bridge was built a century ago.","八下"),
    ("discover","dɪˈskʌvər","v.","发现","Scientists discover new species every year.","九上"),
    ("environment","ɪnˈvaɪrənmənt","n.","环境","We should protect our environment.","八上"),
    ("experiment","ɪkˈsperɪmənt","n.","实验","We did a physics experiment today.","九上"),
    ("gravity","ˈɡrævəti","n.","重力；引力","Gravity pulls everything toward the Earth.","九下"),
    ("horizon","həˈraɪzn","n.","地平线","The sun rose above the horizon.","八下"),
    ("improve","ɪmˈpruːv","v.","改善；提高","Reading aloud helps improve pronunciation.","八上"),
    ("journey","ˈdʒɜːrni","n.","旅行；历程","Life is a wonderful journey.","七下"),
    ("knowledge","ˈnɒlɪdʒ","n.","知识","Knowledge is power.","九上"),
    ("library","ˈlaɪbreri","n.","图书馆","I often study in the school library.","七上"),
    ("measure","ˈmeʒər","v.","测量","Please measure the length of the table.","八下"),
    ("natural","ˈnætʃərəl","adj.","自然的","We should love the natural world.","七下"),
    ("observe","əbˈzɜːrv","v.","观察","Observe the change carefully.","八下"),
    ("planet","ˈplænɪt","n.","行星","Earth is our home planet.","八上"),
    ("quality","ˈkwɒləti","n.","质量；品质","Quality matters more than quantity.","九上"),
    ("research","rɪˈsɜːrtʃ","n./v.","研究","She is doing research on climate.","九下"),
    ("science","ˈsaɪəns","n.","科学","Physics is an important branch of science.","八上"),
    ("tradition","trəˈdɪʃn","n.","传统","Respect local culture and tradition.","九上"),
    ("universe","ˈjuːnɪvɜːrs","n.","宇宙","The universe is vast and mysterious.","八下"),
    ("victory","ˈvɪktəri","n.","胜利","They celebrated the great victory.","九上"),
    ("weather","ˈweðər","n.","天气","What is the weather like today?","七下"),
    ("oxygen","ˈɒksɪdʒən","n.","氧气","Plants release oxygen in sunlight.","九上"),
    ("energy","ˈenərdʒi","n.","能量；精力","Solar energy is clean and renewable.","九下"),
    ("friction","ˈfrɪkʃn","n.","摩擦；摩擦力","Friction slows down a moving box.","八下"),
    ("history","ˈhɪstəri","n.","历史","We learn wisdom from history.","七上"),
    ("culture","ˈkʌltʃər","n.","文化","Every country has its own culture.","八上"),
    ("future","ˈfjuːtʃər","n.","未来","The future belongs to curious learners.","八上"),
    ("garden","ˈɡɑːrdn","n.","花园","There are many flowers in the garden.","七上"),
]

IPA_48 = [
    ("单元音", ["iː","ɪ","e","æ","ɑː","ɒ","ɔː","ʊ","uː","ʌ","ɜː","ə"]),
    ("双元音", ["eɪ","aɪ","ɔɪ","əʊ","aʊ","ɪə","eə","ʊə"]),
    ("爆破/摩擦辅音", ["p","b","t","d","k","g","f","v","θ","ð","s","z","ʃ","ʒ","h","r"]),
    ("破擦/鼻/边/半元音", ["tʃ","dʒ","tr","dr","ts","dz","m","n","ŋ","l","j","w"]),
]

SHADOW_SENTENCES = [
    ("I have lived in this city for two years.", "/aɪ hæv lɪvd ɪn ðɪs ˈsɪti fɔːr tuː jɪrz/", "我已经在这个城市住了两年。"),
    ("Have you ever visited the science museum?", "/hæv juː ˈevər ˈvɪzɪtɪd ðə ˈsaɪəns mjuˈziːəm/", "你曾经去过科学博物馆吗？"),
    ("She has studied English since she was eight.", "/ʃiː hæz ˈstʌdid ˈɪŋɡlɪʃ sɪns ʃiː wəz eɪt/", "她从八岁开始就一直在学英语。"),
    ("Reading every morning helps me focus better.", "/ˈriːdɪŋ ˈevri ˈmɔːrnɪŋ helps miː ˈfoʊkəs ˈbetər/", "每天早晨阅读帮助我更专注。"),
    ("Light travels faster than sound in the air.", "/laɪt ˈtrævəlz ˈfæstər ðæn saʊnd ɪn ði er/", "光在空气中传播得比声音快。"),
    ("We finished the chemistry experiment on time.", "/wiː ˈfɪnɪʃt ðə ˈkemɪstri ɪkˈsperɪmənt ɑːn taɪm/", "我们按时完成了化学实验。"),
    ("Protecting nature is protecting our future.", "/prəˈtektɪŋ ˈneɪtʃər ɪz prəˈtektɪŋ ˈaʊər ˈfjuːtʃər/", "保护自然就是保护我们的未来。"),
    ("Practice makes progress step by step.", "/ˈpræktɪs meɪks ˈproʊɡres step baɪ step/", "一步步练习带来实实在在的进步。"),
]

HISTORICAL_SOURCES = [
    {
        "id": "src.qin",
        "title": "史料一 · 秦巩固统一的措施",
        "sourceType": "文献史料",
        "citation": "《史记·秦始皇本纪》（西汉 · 司马迁）",
        "excerpt": "分天下以为三十六郡，郡置守、尉、监。…… 一法度衡石丈尺。车同轨。书同文字。",
        "notes": [
            {"marker": "①", "label": "地方行政", "detail": "秦把天下分成三十六郡，每郡设郡守、郡尉和监御史，加强中央集权。"},
            {"marker": "②", "label": "统一制度", "detail": "统一度量衡、车轨和文字，便利经济文化交流与政令推行。"}
        ],
        "steps": ["辨认出处与史料类型", "提取两条关键信息", "结合所学说明意义"],
        "hint": "注意《史记》为西汉司马迁所著纪传体通史；从政治制度和经济文化两个维度概括措施的作用。"
    },
    {
        "id": "src.silkroad",
        "title": "史料二 · 张骞通西域",
        "sourceType": "文献史料",
        "citation": "《史记·大宛列传》",
        "excerpt": "然张骞凿空，其后使往者皆称博望侯，以为质于外国，外国由此信之。",
        "notes": [
            {"marker": "①", "label": "凿空之举", "detail": "汉武帝派张骞首次打通中原通往西域的道路，史称“凿空”。"},
            {"marker": "②", "label": "信任基础", "detail": "张骞诚信守义，使西域各国愿与汉朝友好往来，奠定丝绸之路基础。"}
        ],
        "steps": ["辨认出处与史料类型", "理解“凿空”的含义", "说明丝绸之路的历史意义"],
        "hint": "“凿空”比喻开通前人未曾走过的道路，反映了汉代中外交流的开创性。"
    },
    {
        "id": "src.wusi",
        "title": "史料三 · 五四运动宣言",
        "sourceType": "文献史料",
        "citation": "《北京学界全体宣言》（1919年5月）",
        "excerpt": "务望全国工商各界，一律起来设法开国民大会，外争主权，内除国贼。中国存亡，就在此一举了。",
        "notes": [
            {"marker": "①", "label": "反帝反封建", "detail": "“外争主权”针对帝国主义侵略，“内除国贼”针对北洋军阀卖国行径。"},
            {"marker": "②", "label": "广泛动员", "detail": "呼吁工商各界共同响应，后来工人阶级登上历史舞台。"}
        ],
        "steps": ["明确宣言发表时间与背景", "区分“外争主权”与“内除国贼”", "阐述五四运动的里程碑地位"],
        "hint": "巴黎和会外交失败是直接导火索；五四运动标志着中国新民主主义革命的开端。"
    },
    {
        "id": "src.industrial",
        "title": "史料四 · 蒸汽时代的来临",
        "sourceType": "二手史料",
        "citation": "《世界近代经济史摘编》",
        "excerpt": "瓦特改进的蒸汽机投入纺织、采矿和冶金部门后，工厂不再受河流位置和水量的限制，近代工业城市迅速兴起。",
        "notes": [
            {"marker": "①", "label": "动力突破", "detail": "蒸汽机摆脱自然条件束缚，提供稳定持久的机械动力。"},
            {"marker": "②", "label": "城市化", "detail": "工厂集聚推动人口迁移与近代工业城市发展。"}
        ],
        "steps": ["识别史料类型", "概括蒸汽机的核心作用", "分析工业革命对社会的影响"],
        "hint": "可从生产力、交通工具（火车/轮船）和城市格局变化三个方面展开。"
    }
]

GRAMMAR_CARDS = [
    {
        "id": "gr.perf",
        "title": "现在完成时",
        "formula": "have / has + 过去分词",
        "usage": "表示过去发生的事对现在有影响，或从过去持续到现在的状态。",
        "examples": ["I have lived here for two years.", "She has just finished her homework."]
    },
    {
        "id": "gr.passive",
        "title": "一般过去时被动语态",
        "formula": "was / were + 过去分词",
        "usage": "强调动作承受者或不知道动作执行者时使用。",
        "examples": ["This bridge was built a century ago.", "The kite was made by my brother."]
    },
    {
        "id": "gr.if",
        "title": "条件状语从句（主将从现）",
        "formula": "If + 一般现在时, 主句 will + 动词原形",
        "usage": "表达在某种条件下将来可能发生的结果。",
        "examples": ["If it rains tomorrow, we will stay inside.", "Work hard and you will achieve your dream."]
    },
    {
        "id": "gr.comp",
        "title": "形容词比较级与最高级",
        "formula": "A + be + 比较级 + than + B / the + 最高级",
        "usage": "用于两者或三者以上的程度比较。",
        "examples": ["Light travels faster than sound.", "He is the tallest student in our class."]
    }
]

def check_dag_acyclic(edges):
    adj = {}
    nodes = set()
    for u, v, t in edges:
        if t != "prerequisite": continue
        adj.setdefault(u, []).append(v)
        nodes.add(u); nodes.add(v)
    state = {}  # 0 unvisited, 1 visiting, 2 done
    def dfs(n):
        state[n] = 1
        for nxt in adj.get(n, []):
            if state.get(nxt) == 1:
                raise RuntimeError(f"Cycle detected involving {n} -> {nxt}")
            if state.get(nxt, 0) == 0:
                dfs(nxt)
        state[n] = 2
    for n in nodes:
        if state.get(n, 0) == 0:
            dfs(n)

def build():
    os.makedirs(OUT_DIR, exist_ok=True)
    if os.path.exists(DB_PATH):
        os.remove(DB_PATH)

    check_dag_acyclic(KP_EDGES)

    conn = sqlite3.connect(DB_PATH)
    c = conn.cursor()

    c.executescript("""
    CREATE TABLE subjects (id TEXT PRIMARY KEY, name TEXT, accent TEXT, deep TEXT, tint TEXT, sort INTEGER);
    CREATE TABLE domains (id TEXT PRIMARY KEY, subject_id TEXT, name TEXT, sort INTEGER);
    CREATE TABLE units (id TEXT PRIMARY KEY, subject_id TEXT, domain_id TEXT, title TEXT, grade TEXT, semester TEXT, sort INTEGER);
    CREATE TABLE knowledge_points (
        id TEXT PRIMARY KEY, subject_id TEXT, domain_id TEXT, unit_id TEXT,
        code TEXT, title TEXT, standard_ref TEXT, literacy_tags TEXT,
        content_requirement TEXT, academic_requirement TEXT, difficulty INTEGER,
        grade_band TEXT, sort INTEGER
    );
    CREATE TABLE kp_edges (from_kp TEXT, to_kp TEXT, type TEXT, PRIMARY KEY (from_kp, to_kp, type));
    CREATE TABLE textbook_editions (id TEXT PRIMARY KEY, subject_id TEXT, name TEXT, publisher TEXT);
    CREATE TABLE textbook_chapters (id TEXT PRIMARY KEY, edition_id TEXT, grade TEXT, semester TEXT, chapter_no TEXT, title TEXT, sort INTEGER);
    CREATE TABLE chapter_kp_map (chapter_id TEXT, kp_id TEXT, PRIMARY KEY (chapter_id, kp_id));
    CREATE TABLE resources (id TEXT PRIMARY KEY, kp_id TEXT, type TEXT, title TEXT, payload_json TEXT);
    CREATE TABLE items (
        id TEXT PRIMARY KEY, kp_id TEXT, type TEXT, difficulty INTEGER, stem TEXT,
        options_json TEXT, answer_json TEXT, explanation TEXT, pitfall TEXT, source TEXT, year INTEGER
    );
    CREATE TABLE experiments (id TEXT PRIMARY KEY, kp_id TEXT, engine TEXT, title TEXT, config_json TEXT);
    CREATE TABLE projects (id TEXT PRIMARY KEY, title TEXT, subject_ids TEXT, grade TEXT, semester TEXT, driving_question TEXT, tasks_json TEXT, rubric_json TEXT);
    CREATE TABLE datasets (key TEXT PRIMARY KEY, payload_json TEXT);
    """)

    c.executemany("INSERT INTO subjects VALUES (?,?,?,?,?,?)", SUBJECTS)
    c.executemany("INSERT INTO domains VALUES (?,?,?,?)", DOMAINS)
    c.executemany("INSERT INTO units VALUES (?,?,?,?,?,?,?)", UNITS)
    c.executemany("INSERT INTO knowledge_points VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)", KNOWLEDGE_POINTS)
    c.executemany("INSERT INTO kp_edges VALUES (?,?,?)", KP_EDGES)
    c.executemany("INSERT INTO textbook_editions VALUES (?,?,?,?)", EDITIONS)

    kp_set = {k[0] for k in KNOWLEDGE_POINTS}
    for i, (ed_id, grade, sem, ch_no, title, kps) in enumerate(VOLUME_DEFS):
        ch_id = f"{ed_id}.{i+1}"
        c.execute("INSERT INTO textbook_chapters VALUES (?,?,?,?,?,?,?)", (ch_id, ed_id, grade, sem, ch_no, title, i + 1))
        for kp in kps:
            assert kp in kp_set, f"Missing KP {kp}"
            c.execute("INSERT OR IGNORE INTO chapter_kp_map VALUES (?,?)", (ch_id, kp))

    for rid, kpid, rtype, title, payload in STUDY_RESOURCES:
        c.execute("INSERT INTO resources VALUES (?,?,?,?,?)", (rid, kpid, rtype, title, json.dumps(payload, ensure_ascii=False)))

    for qid, kpid, qtype, diff, stem, opts, ans, exp, pitfall, src, year in QUIZ_ITEMS:
        assert kpid in kp_set, f"Item {qid} missing KP {kpid}"
        assert ans in opts, f"Item {qid} answer not in options"
        assert exp.strip(), f"Item {qid} empty explanation"
        c.execute("INSERT INTO items VALUES (?,?,?,?,?,?,?,?,?,?,?)",
                  (qid, kpid, qtype, diff, stem, json.dumps(opts, ensure_ascii=False), json.dumps(ans, ensure_ascii=False), exp, pitfall, src, year))

    for eid, kpid, eng, title, cfg in EXPERIMENTS:
        c.execute("INSERT INTO experiments VALUES (?,?,?,?,?)", (eid, kpid, eng, title, json.dumps(cfg, ensure_ascii=False)))

    for pid, title, sids, grade, sem, dq, tasks, rubric in PROJECTS:
        c.execute("INSERT INTO projects VALUES (?,?,?,?,?,?,?,?)",
                  (pid, title, json.dumps(sids, ensure_ascii=False), grade, sem, dq, json.dumps(tasks, ensure_ascii=False), json.dumps(rubric, ensure_ascii=False)))

    poems_json = [
        {"id": f"poem.{i+1}", "title": t, "author": a, "dynasty": d, "lines": l, "pinyin": py, "translation": tr, "appreciation": ap, "imagery": im.split(",")}
        for i, (t, a, d, l, py, tr, ap, im) in enumerate(POEMS)
    ]
    masterpieces_json = [
        {"id": f"book.{i+1}", "title": t, "author": a, "grade": g, "summary": s, "characters": ch, "theme": th}
        for i, (t, a, g, s, ch, th) in enumerate(MASTERPIECES)
    ]
    provinces_json = [
        {"name": n, "shortName": sh, "capital": cap, "region": reg, "x": x, "y": y, "note": note}
        for n, sh, cap, reg, x, y, note in PROVINCES
    ]
    history_json = [
        {"id": f"his.{i+1}", "year": y, "title": t, "era": era, "summary": s, "sourceQuote": sq, "impact": imp}
        for i, (y, t, era, s, sq, imp) in enumerate(HISTORY_EVENTS)
    ]
    vocab_json = [
        {"word": w, "ipa": ipa, "pos": pos, "meaning": mn, "example": ex, "grade": gr}
        for w, ipa, pos, mn, ex, gr in VOCAB_CORE
    ]
    ipa_json = [{"group": g, "symbols": syms} for g, syms in IPA_48]
    shadow_json = [{"en": en, "ipa": ipa, "zh": zh} for en, ipa, zh in SHADOW_SENTENCES]

    datasets = {
        "poems": poems_json,
        "masterpieces": masterpieces_json,
        "elements": ELEMENTS,
        "equations": EQUATIONS,
        "molecules": MOLECULES,
        "provinces": provinces_json,
        "climate_stations": CLIMATE_STATIONS,
        "history_events": history_json,
        "vocab": vocab_json,
        "ipa": ipa_json,
        "shadow_sentences": shadow_json,
        "historical_sources": HISTORICAL_SOURCES,
        "grammar_cards": GRAMMAR_CARDS,
    }
    for k, v in datasets.items():
        c.execute("INSERT INTO datasets VALUES (?,?)", (k, json.dumps(v, ensure_ascii=False)))

    conn.commit()
    conn.close()

    # Validations
    assert len(SUBJECTS) == 7
    assert len(ELEMENTS) == 118, f"Expected 118 elements, got {len(ELEMENTS)}"
    assert len(POEMS) == 60, f"Expected 60 poems, got {len(POEMS)}"
    assert len(MASTERPIECES) == 12, f"Expected 12 masterpieces, got {len(MASTERPIECES)}"
    assert len(PROVINCES) == 34, f"Expected 34 provinces, got {len(PROVINCES)}"
    assert len(EQUATIONS) == 20, f"Expected 20 equations, got {len(EQUATIONS)}"
    assert sum(len(syms) for _, syms in IPA_48) == 48, "Expected 48 IPA symbols"

    with open(DB_PATH, "rb") as f:
        sha256 = hashlib.sha256(f.read()).hexdigest()

    # Count primary-edition volumes
    primary_editions = {"chi.tongbian", "math.pep", "eng.pep", "his.tongbian", "geo.pep", "phy.pep", "chem.pep"}
    primary_vols = sum(1 for v in VOLUME_DEFS if v[0] in primary_editions)
    assert primary_vols == 33, f"Expected 33 primary volumes, got {primary_vols}"

    manifest = {
        "packId": "com.veritas.septem.base",
        "version": "1.0.0",
        "schemaVersion": 1,
        "contentVersion": "2026.12.1",
        "fileName": "content.septemcontent",
        "sha256": sha256,
        "builtAt": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "subjects": [s[0] for s in SUBJECTS],
        "stats": {
            "subjects": len(SUBJECTS),
            "primaryVolumes": primary_vols,
            "editions": len(EDITIONS),
            "knowledgePoints": len(KNOWLEDGE_POINTS),
            "questions": len(QUIZ_ITEMS),
            "experiments": len(EXPERIMENTS),
            "projects": len(PROJECTS),
            "poems": len(POEMS),
            "masterpieces": len(MASTERPIECES),
            "elements": len(ELEMENTS),
            "equations": len(EQUATIONS),
            "provinces": len(PROVINCES),
            "historyEvents": len(HISTORY_EVENTS),
            "historicalSources": len(HISTORICAL_SOURCES),
            "grammarCards": len(GRAMMAR_CARDS),
            "ipaSymbols": 48,
        },
    }
    with open(MANIFEST_PATH, "w", encoding="utf-8") as f:
        json.dump(manifest, f, ensure_ascii=False, indent=2)

    print("CONTENT PACK BUILT OK:", json.dumps(manifest["stats"], ensure_ascii=False))
    print("SHA-256:", sha256)

if __name__ == "__main__":
    build()
