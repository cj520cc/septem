#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Generate scripts/content_packs/chinese_g8a_recitation_20days.json (Issue #12).

All 27 passages, footnotes, key characters and 137 Units 4-5 wordlist entries
are verified against the PEP Grade 8 Vol.1 Chinese textbook (2017/2022 printing,
170 pages). See docs/audit/chinese_g8a_recitation_check.md.
"""

import json
import os
import re
from datetime import date, timedelta

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_PATH = os.path.join(ROOT, "scripts", "content_packs", "chinese_g8a_recitation_20days.json")


def line(text, pinyin, translation):
    return {"text": text, "pinyin": pinyin, "translation": translation}


def note(term, pinyin, meaning, tag="重点词"):
    return {"term": term, "pinyin": pinyin, "meaning": meaning, "tag": tag}


def trap(correct_line, wrong_line, wrong_char, correct_char, explanation):
    assert wrong_line != correct_line, f"Identical trap line: {correct_line}"
    assert wrong_char in wrong_line, f"wrong_char '{wrong_char}' not in '{wrong_line}'"
    assert correct_char in correct_line, f"correct_char '{correct_char}' not in '{correct_line}'"
    assert wrong_line.replace(wrong_char, correct_char, 1) == correct_line or (
        len(wrong_char) == 1 and len(correct_char) == 1 and sum(a != b for a, b in zip(wrong_line, correct_line)) <= 2
    ), f"Trap replacement mismatch: {wrong_line} vs {correct_line} ({wrong_char}->{correct_char})"
    return {
        "correctLine": correct_line,
        "wrongLine": wrong_line,
        "wrongChar": wrong_char,
        "correctChar": correct_char,
        "explanation": explanation,
    }


def cl(prompt, answer):
    return {"prompt": prompt, "answer": answer}


def seg(index, label, lines):
    return {"index": index, "label": label, "lines": lines}


# ---------------------------------------------------------------------------
# 1. All 27 textbook-verified passages (18 poems/lyrics + 9 classical prose)
# ---------------------------------------------------------------------------
PASSAGES = [
    # ===== Unit 3 Poems (5 textbook + 4 extracurricular) =====
    {
        "id": "rp.ye_wang",
        "poemId": "poem.61",
        "title": "野望",
        "fullTitle": "野望",
        "author": "王绩",
        "dynasty": "唐",
        "source": "第三单元《唐诗五首》",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全诗", [
                line("东皋薄暮望，徙倚欲何依。", "dōng gāo bó mù wàng, xǐ yǐ yù hé yī", "傍晚时分站在东皋远望，徘徊不定不知该归依何方。"),
                line("树树皆秋色，山山唯落晖。", "shù shù jiē qiū sè, shān shān wéi luò huī", "层层树林都染上秋天的色彩，重重山岭披满落日的余晖。"),
                line("牧人驱犊返，猎马带禽归。", "mù rén qū dú fǎn, liè mǎ dài qín guī", "放牧的人驱赶着牛群返回，猎人骑马带着猎获的鸟兽归来。"),
                line("相顾无相识，长歌怀采薇。", "xiāng gù wú xiāng shí, cháng gē huái cǎi wēi", "大家相对无言彼此不相识，我只能长声吟咏，怀念采薇隐居的伯夷、叔齐。"),
            ])
        ],
        "notes": [
            note("东皋", "dōng gāo", "地名，今属山西万荣，作者弃官后隐居于此", "典故/地名"),
            note("薄暮", "bó mù", "傍晚。薄，接近", "重点词"),
            note("徙倚", "xǐ yǐ", "徘徊", "易错字词"),
            note("犊", "dú", "小牛，这里指牛群", "易错注音"),
            note("采薇", "cǎi wēi", "采食野菜，比喻隐居不仕（伯夷、叔齐典故）", "典故"),
        ],
        "themeKeywords": ["秋景", "孤独", "彷徨", "隐逸"],
        "themeSummary": "描绘傍晚山野秋景，抒发诗人孤独抑郁、彷徨苦闷的心情和避世归隐的愿望。",
        "pitfallChars": ["皋", "薄", "徙", "倚", "晖", "犊", "薇"],
        "typoTraps": [
            trap("东皋薄暮望，徙倚欲何依。", "东皋薄暮望，徒倚欲何依。", "徒", "徙", "“徙倚”是徘徊的意思，左边是双人旁“彳”加“止”（迁徙的徙），不要写成“徒”。"),
            trap("树树皆秋色，山山唯落晖。", "树树皆秋色，山山惟落辉。", "辉", "晖", "教材原文作“落晖”（日字旁），指傍晚落日的余晖，不要写作“辉”。"),
        ],
        "classicLines": [
            cl("《野望》中以动写静、描绘傍晚牧猎归来田园画面的句子", "牧人驱犊返，猎马带禽归"),
            cl("《野望》中直抒孤独彷徨、知音难觅并借典故表归隐之志的句子", "相顾无相识，长歌怀采薇"),
        ],
        "imagery": ["秋色", "落晖", "牧人", "采薇"],
        "appreciation": "《野望》是现存最早的成熟五言律诗之一，全诗以“望”字统领，移步换景，由清冷秋景过渡到人间烟火，最后收束于孤寂的怀古长歌。",
    },
    {
        "id": "rp.huang_he_lou",
        "poemId": "poem.16",
        "title": "黄鹤楼",
        "fullTitle": "黄鹤楼",
        "author": "崔颢",
        "dynasty": "唐",
        "source": "第三单元《唐诗五首》",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全诗", [
                line("昔人已乘黄鹤去，此地空余黄鹤楼。", "xī rén yǐ chéng huáng hè qù, cǐ dì kōng yú huáng hè lóu", "昔日的仙人已经乘着黄鹤离去，这里只留下一座空荡荡的黄鹤楼。"),
                line("黄鹤一去不复返，白云千载空悠悠。", "huáng hè yī qù bù fù fǎn, bái yún qiān zǎi kōng yōu yōu", "黄鹤一去再也没有回来，千百年来只有白云在空中飘荡。"),
                line("晴川历历汉阳树，芳草萋萋鹦鹉洲。", "qíng chuān lì lì hàn yáng shù, fāng cǎo qī qī yīng wǔ zhōu", "阳光照耀下的汉阳平原树木清晰分明，鹦鹉洲上芳草长得茂盛繁密。"),
                line("日暮乡关何处是？烟波江上使人愁。", "rì mù xiāng guān hé chù shì? yān bō jiāng shàng shǐ rén chóu", "傍晚时分故乡究竟在哪里呢？江面上升起迷蒙烟波，更让人倍感忧愁。"),
            ])
        ],
        "notes": [
            note("昔人", "xī rén", "传说中骑鹤飞去的仙人", "典故"),
            note("悠悠", "yōu yōu", "飘飘荡荡的样子", "重点词"),
            note("晴川", "qíng chuān", "晴日里的原野。川，平川、原野", "古今异义"),
            note("历历", "lì lì", "分明的样子", "重点词"),
            note("萋萋", "qī qī", "草木茂盛的样子", "易错字词"),
            note("乡关", "xiāng guān", "故乡", "重点词"),
        ],
        "themeKeywords": ["吊古", "时空", "乡愁", "惆怅"],
        "themeSummary": "将神话传说与眼前景物融为一体，抒发岁月不再的吊古伤怀与日暮江上的思乡之愁。",
        "pitfallChars": ["鹤", "载", "川", "萋", "鹦", "鹉", "洲", "暮"],
        "typoTraps": [
            trap("晴川历历汉阳树，芳草萋萋鹦鹉洲。", "晴川历历汉阳树，芳草凄凄鹦鹉洲。", "凄", "萋", "“萋萋”是草字头，形容草木茂盛；两点水的“凄凄”形容悲伤寒冷。"),
            trap("黄鹤一去不复返，白云千载空悠悠。", "黄鹤一去不复反，白云千载空悠悠。", "反", "返", "这里是诗歌现代规范正字“不复返”（走之旁），不是文言通假字“反”。"),
        ],
        "classicLines": [
            cl("《黄鹤楼》中描绘登楼所见晴日明朗、草木茂盛之景的颔联", "晴川历历汉阳树，芳草萋萋鹦鹉洲"),
            cl("《黄鹤楼》中以景结情、直抒日暮思乡之愁的尾联", "日暮乡关何处是？烟波江上使人愁"),
        ],
        "imagery": ["黄鹤", "白云", "鹦鹉洲", "烟波"],
        "appreciation": "前四句连用三个“黄鹤”、两个“空”，写尽人去楼空的苍茫；后四句由远及近，晴日明景反衬暮色愁思，被誉为唐人七律压卷之作。",
    },
    {
        "id": "rp.shi_zhi_sai_shang",
        "poemId": "poem.17",
        "title": "使至塞上",
        "fullTitle": "使至塞上",
        "author": "王维",
        "dynasty": "唐",
        "source": "第三单元《唐诗五首》",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全诗", [
                line("单车欲问边，属国过居延。", "dān chē yù wèn biān, shǔ guó guò jū yán", "轻车简从要去慰问边关守军，以使者身份经过辽远的居延。"),
                line("征蓬出汉塞，归雁入胡天。", "zhēng péng chū hàn sài, guī yàn rù hú tiān", "像随风飘飞的蓬草一样飞出汉塞，又如北归的大雁飞入胡人天空。"),
                line("大漠孤烟直，长河落日圆。", "dà mò gū yān zhí, cháng hé luò rì yuán", "浩瀚沙漠中一缕烽烟笔直向上，奔腾黄河尽头一轮落日浑圆低垂。"),
                line("萧关逢候骑，都护在燕然。", "xiāo guān féng hòu qí, dū hù zài yān rán", "到了萧关遇到侦察巡逻的骑兵，得知统帅已前出至燕然山前线。"),
            ])
        ],
        "notes": [
            note("单车", "dān chē", "一辆车，表明随从不多", "重点词"),
            note("问边", "wèn biān", "慰问边关守军", "重点词"),
            note("征蓬", "zhēng péng", "飘飞的蓬草，比喻远行之人", "意象"),
            note("孤烟", "gū yān", "指边关烽烟", "重点词"),
            note("长河", "cháng hé", "指黄河", "古今异义"),
            note("燕然", "yān rán", "燕然山，今蒙古国境内杭爱山", "易错注音"),
        ],
        "themeKeywords": ["边塞", "飘零", "壮阔", "孤寂"],
        "themeSummary": "叙述出使边塞行程，以“征蓬”“归雁”暗写孤寂漂泊，又以奇特壮美的塞外风光展现豁达胸襟。",
        "pitfallChars": ["蓬", "雁", "漠", "孤", "候", "燕"],
        "typoTraps": [
            trap("征蓬出汉塞，归雁入胡天。", "征篷出汉塞，归燕入胡天。", "篷", "蓬", "“征蓬”指飘飞的蓬草（草字头），喻游子漂泊；竹字头“篷”是船篷。"),
            trap("萧关逢候骑，都护在燕然。", "萧关逢侯骑，都护在燕然。", "侯", "候", "“候骑”是负责侦察巡逻的骑兵（中间有竖），不要写成王侯的“侯”。"),
        ],
        "classicLines": [
            cl("《使至塞上》中以“直”“圆”二字勾勒奇特壮美边塞风光的颈联", "大漠孤烟直，长河落日圆"),
            cl("《使至塞上》中诗人以物自喻、流露孤寂漂泊感的颔联", "征蓬出汉塞，归雁入胡天"),
        ],
        "imagery": ["征蓬", "归雁", "孤烟", "落日"],
        "appreciation": "颈联构图极简、线条极炼，“直”显孤烟劲拔，“圆”衬落日苍茫，完美体现王维“诗中有画”的艺术境界。",
    },
    {
        "id": "rp.du_jing_men",
        "poemId": "poem.18",
        "title": "渡荆门送别",
        "fullTitle": "渡荆门送别",
        "author": "李白",
        "dynasty": "唐",
        "source": "第三单元《唐诗五首》",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全诗", [
                line("渡远荆门外，来从楚国游。", "dù yuǎn jīng mén wài, lái cóng chǔ guó yóu", "乘船远渡来到荆门山之外，前往楚地游历。"),
                line("山随平野尽，江入大荒流。", "shān suí píng yě jìn, jiāng rù dà huāng liú", "群山随着平坦的原野逐渐消失，江水奔流汇入辽阔无际的荒原。"),
                line("月下飞天镜，云生结海楼。", "yuè xià fēi tiān jìng, yún shēng jié hǎi lóu", "明月映入江水如同天上飞来的明镜，云霞升腾结成海市蜃楼般的奇景。"),
                line("仍怜故乡水，万里送行舟。", "réng lián gù xiāng shuǐ, wàn lǐ sòng xíng zhōu", "我仍然喜爱故乡流来的江水，它不辞万里一路伴送着我的行舟。"),
            ])
        ],
        "notes": [
            note("从", "cóng", "往", "古今异义"),
            note("大荒", "dà huāng", "辽远无际的原野", "重点词"),
            note("海楼", "hǎi lóu", "海市蜃楼，形容江上云霞多变", "重点词"),
            note("怜", "lián", "喜爱", "古今异义"),
            note("故乡水", "gù xiāng shuǐ", "从蜀地流来的长江水", "重点词"),
        ],
        "themeKeywords": ["远游", "豪迈", "思乡", "依恋"],
        "themeSummary": "写青年李白出蜀入楚所见的开阔山水，抒发远游喜悦与豪迈胸怀，结尾含蓄表达对故乡的深情依恋。",
        "pitfallChars": ["荆", "荒", "镜", "生", "怜"],
        "typoTraps": [
            trap("月下飞天镜，云生结海楼。", "月下飞天镜，云升结海楼。", "升", "生", "“云生”指云气产生、涌出，不要同音误写为“云升”。"),
            trap("山随平野尽，江入大荒流。", "山随平野尽，江人大荒流。", "人", "入", "“江入大荒流”是江水奔流入荒原，不要形近误写成“人”。"),
        ],
        "classicLines": [
            cl("《渡荆门送别》中用“随”“入”写景、展现船出三峡豁然开朗视野的颔联", "山随平野尽，江入大荒流"),
            cl("《渡荆门送别》中借故乡之水不舍相送、含蓄抒发思乡之情的尾联", "仍怜故乡水，万里送行舟"),
        ],
        "imagery": ["荆门", "平野", "天镜", "故乡水"],
        "appreciation": "颔联以动态视角捕捉山尽江宽的空间转换，颈联俯仰之间化实为虚，尾联拟人收束，将千里思乡化作江水多情。",
    },
    {
        "id": "rp.qian_tang_hu",
        "poemId": "poem.19",
        "title": "钱塘湖春行",
        "fullTitle": "钱塘湖春行",
        "author": "白居易",
        "dynasty": "唐",
        "source": "第三单元《唐诗五首》",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全诗", [
                line("孤山寺北贾亭西，水面初平云脚低。", "gū shān sì běi jiǎ tíng xī, shuǐ miàn chū píng yún jiǎo dī", "从孤山寺北面走到贾公亭西边，初春湖水刚与岸平，低垂的云脚连着湖面。"),
                line("几处早莺争暖树，谁家新燕啄春泥。", "jǐ chù zǎo yīng zhēng nuǎn shù, shuí jiā xīn yàn zhuó chūn ní", "几处早来的黄莺争相飞向向阳的树枝，谁家新来的燕子正衔啄着春泥筑巢。"),
                line("乱花渐欲迷人眼，浅草才能没马蹄。", "luàn huā jiàn yù mí rén yǎn, qiǎn cǎo cái néng mò mǎ tí", "纷繁的野花渐渐要让人眼花缭乱，浅浅的新草刚刚能够没过马蹄。"),
                line("最爱湖东行不足，绿杨阴里白沙堤。", "zuì ài hú dōng xíng bù zú, lǜ yáng yīn lǐ bái shā dī", "最喜爱湖东的美景，怎么也游赏不够，尤其是翠绿杨树荫下的白沙堤。"),
            ])
        ],
        "notes": [
            note("水面初平", "shuǐ miàn chū píng", "春水初涨，与湖岸齐平", "重点词"),
            note("暖树", "nuǎn shù", "向阳的树", "重点词"),
            note("啄春泥", "zhuó chūn ní", "燕子衔泥筑巢", "易错字词"),
            note("阴", "yīn", "树荫（教材正字作“阴”，非“荫”）", "易错字词"),
            note("白沙堤", "bái shā dī", "杭州西湖的白堤", "地名"),
        ],
        "themeKeywords": ["初春", "西湖", "生机", "喜悦"],
        "themeSummary": "紧扣西湖初春景物特征，抒发诗人对西湖早春生机的由衷喜爱与愉悦之情。",
        "pitfallChars": ["贾", "莺", "暖", "燕", "啄", "没", "阴", "堤"],
        "typoTraps": [
            trap("最爱湖东行不足，绿杨阴里白沙堤。", "最爱湖东行不足，绿杨荫里白沙堤。", "荫", "阴", "教材正文为“绿杨阴里白沙堤”，没有草字头，不要写成“荫”。"),
            trap("几处早莺争暖树，谁家新燕啄春泥。", "几处早莺争暖树，谁家新燕琢春泥。", "琢", "啄", "燕子用嘴叼春泥，用口字旁“啄”，不是玉字旁“琢磨”的“琢”。"),
        ],
        "classicLines": [
            cl("《钱塘湖春行》中借鸟类动态展现早春勃勃生机的颔联", "几处早莺争暖树，谁家新燕啄春泥"),
            cl("《钱塘湖春行》中描写花草渐盛、点明初春时节的颈联", "乱花渐欲迷人眼，浅草才能没马蹄"),
        ],
        "imagery": ["早莺", "新燕", "乱花", "浅草"],
        "appreciation": "“几处”“谁家”“渐欲”“才能”精准写出初春之“早”，以游踪串联全篇，最后直抒“最爱”“行不足”的喜悦。",
    },
    {
        "id": "rp.ting_zhong_you_qi_shu",
        "poemId": "poem.62",
        "title": "庭中有奇树",
        "fullTitle": "庭中有奇树",
        "author": "无名氏（《古诗十九首》）",
        "dynasty": "东汉",
        "source": "第三单元 · 课外古诗词诵读",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全诗", [
                line("庭中有奇树，绿叶发华滋。", "tíng zhōng yǒu qí shù, lǜ yè fā huá zī", "庭院里有一棵珍美的树，绿叶间繁花盛开。"),
                line("攀条折其荣，将以遗所思。", "pān tiáo zhé qí róng, jiāng yǐ wèi suǒ sī", "攀引枝条折下一枝盛开的花，准备送给我思念的人。"),
                line("馨香盈怀袖，路远莫致之。", "xīn xiāng yíng huái xiù, lù yuǎn mò zhì zhī", "花的香气充满了衣襟与衣袖，可是路途遥远无法送到对方手中。"),
                line("此物何足贵？但感别经时。", "cǐ wù hé zú guì? dàn gǎn bié jīng shí", "这花本身有什么值得珍贵的呢？只是感叹与你分别已经太久。"),
            ])
        ],
        "notes": [
            note("华", "huā", "花。下文“荣”也指花", "通假/古字"),
            note("滋", "zī", "繁盛", "重点词"),
            note("遗", "wèi", "给予，馈赠（注意读第四声 wèi）", "易错注音"),
            note("致", "zhì", "送达", "重点词"),
            note("经时", "jīng shí", "历时很久", "重点词"),
        ],
        "themeKeywords": ["折花", "相思", "路远", "离别"],
        "themeSummary": "借春日折花难寄远的细节，委婉含蓄地抒发对远方亲人的深沉思念与久别之悲。",
        "pitfallChars": ["华", "滋", "攀", "遗", "馨", "盈", "致"],
        "typoTraps": [
            trap("庭中有奇树，绿叶发华滋。", "庭中有奇树，绿叶发花滋。", "花", "华", "教材原文作“绿叶发华滋”，“华”是“花”的古字，默写时须写作“华”。"),
            trap("馨香盈怀袖，路远莫致之。", "馨香盈怀袖，路远莫至之。", "至", "致", "“莫致之”意为无法送达，是反文旁“致”（送达），不是“至”。"),
        ],
        "classicLines": [
            cl("《庭中有奇树》中点明折花难送、倍增愁思的原因之句", "馨香盈怀袖，路远莫致之"),
            cl("《庭中有奇树》中直露心曲、说明真正令女主人公伤感的并非花物本身的句子", "此物何足贵？但感别经时"),
        ],
        "imagery": ["奇树", "花香", "长路"],
        "appreciation": "全诗辞浅思深，由春景兴起折花寄远之心，又因“路远莫致”转入无限惆怅，凸显《古诗十九首》委婉含蓄的风格。",
    },
    {
        "id": "rp.gui_sui_shou",
        "poemId": "poem.63",
        "title": "龟虽寿",
        "fullTitle": "龟虽寿",
        "author": "曹操",
        "dynasty": "东汉末",
        "source": "第三单元 · 课外古诗词诵读",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全诗", [
                line("神龟虽寿，犹有竟时；", "shén guī suī shòu, yóu yǒu jìng shí", "神龟虽然长寿，但也总有生命终结的时候；"),
                line("腾蛇乘雾，终为土灰。", "téng shé chéng wù, zhōng wéi tǔ huī", "能腾云驾雾的神蛇，最终也会化为尘土和灰烬。"),
                line("老骥伏枥，志在千里；", "lǎo jì fú lì, zhì zài qiān lǐ", "年老的千里马卧在马槽旁，心中仍怀着奔驰千里的壮志；"),
                line("烈士暮年，壮心不已。", "liè shì mù nián, zhuàng xīn bù yǐ", "有气节有壮志的人到了晚年，奋发图强的雄心仍不停止。"),
                line("盈缩之期，不但在天；", "yíng suō zhī qī, bù dàn zài tiān", "人的寿命长短，并不完全取决于上天安排；"),
                line("养怡之福，可得永年。", "yǎng yí zhī fú, kě dé yǒng nián", "注重调养身心、保持心情愉快，也可以获得长寿。"),
                line("幸甚至哉，歌以咏志。", "xìng shèn zhì zāi, gē yǐ yǒng zhì", "真是幸运到了极点，写这首诗歌唱来抒发我的志向。"),
            ])
        ],
        "notes": [
            note("竟", "jìng", "终结，这里指死去", "重点词"),
            note("腾蛇", "téng shé", "传说中能腾云驾雾的神蛇（教材正字作“腾”）", "易错字词"),
            note("骥", "jì", "骏马，好马", "易错字词"),
            note("枥", "lì", "马槽", "易错字词"),
            note("烈士", "liè shì", "有气节有壮志的人", "古今异义"),
            note("盈缩", "yíng suō", "这里指人寿命的长短", "重点词"),
        ],
        "themeKeywords": ["老当益壮", "自强不息", "乐观", "咏志"],
        "themeSummary": "以“老骥伏枥”自喻，抒发老当益壮、自强不息的进取精神和积极乐观的人生态度。",
        "pitfallChars": ["犹", "竟", "腾", "骥", "枥", "暮", "怡"],
        "typoTraps": [
            trap("腾蛇乘雾，终为土灰。", "螣蛇乘雾，终为土灰。", "螣", "腾", "人教版统编教材正文用字为“腾蛇”（月字旁），默写按教材写“腾”。"),
            trap("老骥伏枥，志在千里；", "老冀伏枥，志在千里；", "冀", "骥", "“骥”是千里马（马字旁），“冀”是河北简称，不要混淆。"),
        ],
        "classicLines": [
            cl("《龟虽寿》中以骏马和志士自喻、最能体现曹操老当益壮进取精神的名句", "老骥伏枥，志在千里；烈士暮年，壮心不已"),
            cl("《龟虽寿》中说明寿命长短并非全由天定的哲理句", "盈缩之期，不但在天；养怡之福，可得永年"),
        ],
        "imagery": ["神龟", "腾蛇", "老骥"],
        "appreciation": "诗由生命有限的哲理起笔，骤然转出“老骥伏枥”的豪情，慷慨悲凉却昂扬向上，尽显建安风骨。",
    },
    {
        "id": "rp.zeng_cong_di",
        "poemId": "poem.64",
        "title": "赠从弟（其二）",
        "fullTitle": "赠从弟（其二）",
        "author": "刘桢",
        "dynasty": "东汉末",
        "source": "第三单元 · 课外古诗词诵读",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全诗", [
                line("亭亭山上松，瑟瑟谷中风。", "tíng tíng shān shàng sōng, sè sè gǔ zhōng fēng", "山上高挺拔立的青松，山谷中瑟瑟呼啸的寒风。"),
                line("风声一何盛，松枝一何劲！", "fēng shēng yī hé shèng, sōng zhī yī hé jìng", "风声是多么猛烈，松枝又是多么刚劲！"),
                line("冰霜正惨凄，终岁常端正。", "bīng shuāng zhèng cǎn qī, zhōng suì cháng duān zhèng", "冰霜正在严酷肆虐，青松一年到头却依然挺拔端正。"),
                line("岂不罹凝寒？松柏有本性。", "qǐ bù lí níng hán? sōng bǎi yǒu běn xìng", "难道它不曾遭受严寒侵袭吗？只因为松柏本就有坚贞耐寒的本性。"),
            ])
        ],
        "notes": [
            note("亭亭", "tíng tíng", "挺拔的样子", "重点词"),
            note("一何", "yī hé", "多么", "重点词"),
            note("惨凄", "cǎn qī", "严酷凄厉", "易错字词"),
            note("罹", "lí", "遭受", "易错字词"),
            note("凝寒", "níng hán", "严寒", "重点词"),
        ],
        "themeKeywords": ["松柏", "坚贞", "托物言志", "勉励"],
        "themeSummary": "借咏颂松柏傲雪凌霜、刚劲端正的品格，勉励堂弟坚守高洁坚贞的节操与志向。",
        "pitfallChars": ["瑟", "劲", "惨", "凄", "罹", "凝"],
        "typoTraps": [
            trap("岂不罹凝寒？松柏有本性。", "岂不离凝寒？松柏有本性。", "离", "罹", "“罹”是遭受的意思，上面有“罒”，不要写成“离开”的“离”。"),
            trap("冰霜正惨凄，终岁常端正。", "冰霜正惨萋，终岁常端正。", "萋", "凄", "“惨凄”形容冰霜严酷寒冷，用两点水“凄”；“萋萋”才指草木茂盛。"),
        ],
        "classicLines": [
            cl("《赠从弟（其二）》中用反问与问答揭示松柏傲雪凌霜品格的尾联", "岂不罹凝寒？松柏有本性"),
            cl("《赠从弟（其二）》中用两个“一何”强烈对比风猛与松劲的句子", "风声一何盛，松枝一何劲"),
        ],
        "imagery": ["山松", "谷风", "冰霜"],
        "appreciation": "以谷风之“盛”衬松枝之“劲”，以冰霜之“惨凄”衬松柏之“端正”，语言质朴峭拔，是托物言志名篇。",
    },
    {
        "id": "rp.liang_fu_xing",
        "poemId": "poem.65",
        "title": "梁甫行",
        "fullTitle": "梁甫行",
        "author": "曹植",
        "dynasty": "三国·魏",
        "source": "第三单元 · 课外古诗词诵读",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全诗", [
                line("八方各异气，千里殊风雨。", "bā fāng gè yì qì, qiān lǐ shū fēng yǔ", "天下八方的气候各不相同，千里之内风雨情形也不一样。"),
                line("剧哉边海民，寄身于草野。", "jù zāi biān hǎi mín, jì shēn yú cǎo yě", "沿海边地的百姓多么艰难啊，只能寄居在荒凉的草野之中。"),
                line("妻子象禽兽，行止依林阻。", "qī zǐ xiàng qín shòu, xíng zhǐ yī lín zǔ", "妻子儿女像禽兽一样生活，行住都只能依托险阻的山林。"),
                line("柴门何萧条，狐兔翔我宇。", "chái mén hé xiāo tiáo, hú tù xiáng wǒ yǔ", "简陋的柴门是多么荒凉冷落，狐狸和兔子竟在屋前院里自由出没。"),
            ])
        ],
        "notes": [
            note("殊", "shū", "不同", "重点词"),
            note("剧", "jù", "艰难", "古今异义"),
            note("妻子", "qī zǐ", "妻子儿女", "古今异义"),
            note("林阻", "lín zǔ", "山林险阻之地", "重点词"),
            note("翔", "xiáng", "自在地行走", "古今异义"),
            note("宇", "yǔ", "房屋", "重点词"),
        ],
        "themeKeywords": ["民生疾苦", "荒凉", "悲愤", "同情"],
        "themeSummary": "如实描写战乱中边海百姓流离失所的悲惨生活，表达诗人对底层人民的深切同情与对统治者的规劝。",
        "pitfallChars": ["殊", "剧", "象", "阻", "萧", "翔"],
        "typoTraps": [
            trap("妻子象禽兽，行止依林阻。", "妻子像禽兽，行止依林阻。", "像", "象", "统编教材《梁甫行》原文作“象”（无单人旁），默写须与教材一致。"),
            trap("柴门何萧条，狐兔翔我宇。", "柴门何箫条，狐兔翔我宇。", "箫", "萧", "“萧条”形容荒凉冷落，用草字头“萧”；竹字头“箫”是乐器。"),
        ],
        "classicLines": [
            cl("《梁甫行》中以家园荒芜、兽类横行收束并深化悲愤情感的尾联", "柴门何萧条，狐兔翔我宇"),
            cl("《梁甫行》中直抒边海百姓生活极端困苦之情的句子", "剧哉边海民，寄身于草野"),
        ],
        "imagery": ["草野", "柴门", "狐兔"],
        "appreciation": "语言几乎不加雕饰，以白描直陈民生之艰，“狐兔翔我宇”一语千钧，极具震撼力。",
    },

    # ===== Unit 3 Classical Prose (4) =====
    {
        "id": "rp.san_xia",
        "poemId": "poem.20",
        "title": "三峡",
        "fullTitle": "三峡",
        "author": "郦道元",
        "dynasty": "北魏（《水经注》）",
        "source": "第三单元 · 文言文",
        "category": "prose",
        "requirement": "recite_dictate_notes_theme",
        "requirementLabel": "背诵、默写、注释与主旨",
        "totalSegments": 1,
        "segments": [
            seg(1, "全文", [
                line("自三峡七百里中，两岸连山，略无阙处。", "zì sān xiá qī bǎi lǐ zhōng, liǎng àn lián shān, lüè wú quē chù", "在七百里长的三峡之中，两岸都是相连的高山，完全没有中断的地方。"),
                line("重岩叠嶂，隐天蔽日，自非亭午夜分，不见曦月。", "chóng yán dié zhàng, yǐn tiān bì rì, zì fēi tíng wǔ yè fēn, bù jiàn xī yuè", "重重叠叠的岩峰像屏障一样遮住了天空和太阳，如果不是正午或半夜，就看不见太阳和月亮。"),
                line("至于夏水襄陵，沿溯阻绝。", "zhì yú xià shuǐ xiāng líng, yán sù zǔ jué", "到了夏天江水暴涨漫上山陵的时候，下行和上行的航道都被阻断。"),
                line("或王命急宣，有时朝发白帝，暮到江陵，其间千二百里，虽乘奔御风，不以疾也。", "huò wáng mìng jí xuān, yǒu shí zhāo fā bái dì, mù dào jiāng líng, qí jiān qiān èr bǎi lǐ, suī chéng bēn yù fēng, bù yǐ jí yě", "有时遇到皇帝的命令需要紧急传达，早晨从白帝城出发，傍晚就能到达江陵，中间相距一千二百里，即使骑着飞奔的马、驾着疾风，也没有这么快。"),
                line("春冬之时，则素湍绿潭，回清倒影，绝巘多生怪柏，悬泉瀑布，飞漱其间，清荣峻茂，良多趣味。", "chūn dōng zhī shí, zé sù tuān lǜ tán, huí qīng dào yǐng, jué yǎn duō shēng guài bǎi, xuán quán pù bù, fēi shù qí jiān, qīng róng jùn mào, liáng duō qù wèi", "到了春冬两季，激起白色浪花的急流和碧绿的深潭，回旋着清波，倒映着山影；极高的山峰上长着许多奇形怪状的柏树，悬泉瀑布在山间飞泻冲刷，水清、树荣、山高、草盛，确实有很多趣味。"),
                line("每至晴初霜旦，林寒涧肃，常有高猿长啸，属引凄异，空谷传响，哀转久绝。", "měi zhì qíng chū shuāng dàn, lín hán jiàn sù, cháng yǒu gāo yuán cháng xiào, zhǔ yǐn qī yì, kōng gǔ chuán xiǎng, āi zhuǎn jiǔ jué", "每逢天刚放晴或降霜的早晨，树林和山涧里一片寒凉肃杀，常常有高处的猿猴拉长声音鸣叫，声音接连不断、凄惨悲凉，空旷的山谷传来回响，悲哀婉转很久才消失。"),
                line("故渔者歌曰：“巴东三峡巫峡长，猿鸣三声泪沾裳。”", "gù yú zhě gē yuē: bā dōng sān xiá wū xiá cháng, yuán míng sān shēng lèi zhān cháng", "所以打鱼的人唱道：“巴东三峡中巫峡最长，猿猴叫上三声，泪水就沾湿了衣裳。”"),
            ])
        ],
        "notes": [
            note("自", "zì", "于，这里是“在”的意思", "重点实词"),
            note("略无", "lüè wú", "完全没有", "重点实词"),
            note("阙", "quē", "同“缺”，空隙、缺口（默写照写“阙”）", "通假字"),
            note("自非", "zì fēi", "如果不是", "重点实词"),
            note("亭午", "tíng wǔ", "正午", "重点实词"),
            note("夜分", "yè fēn", "半夜", "重点实词"),
            note("曦", "xī", "日光，这里指太阳", "重点实词"),
            note("襄陵", "xiāng líng", "水漫上山陵。襄，冲上、漫上", "重点实词"),
            note("沿溯", "yán sù", "沿，顺流而下；溯，逆流而上", "易错注音"),
            note("奔", "bēn", "这里指飞奔的马", "词类活用"),
            note("素湍", "sù tuān", "激起白色浪花的急流。素，白色；湍，急流", "重点实词"),
            note("绝巘", "jué yǎn", "极高的山峰", "易错注音"),
            note("清荣峻茂", "qīng róng jùn mào", "水清、树荣、山高、草盛", "重点实词"),
            note("属引", "zhǔ yǐn", "接连不断。属，连接；引，延长", "易错注音"),
            note("哀转久绝", "āi zhuǎn jiǔ jué", "悲哀婉转，很久才消失。绝，消失", "一词多义"),
        ],
        "themeKeywords": ["山峻", "夏急", "春冬趣", "秋肃"],
        "themeSummary": "先总写三峡山势连绵高耸，再按夏、春冬、秋顺序绘四时之景，抒发对祖国壮丽山河的热爱与赞美（秋景兼寄凄清之感）。",
        "pitfallChars": ["阙", "嶂", "曦", "襄", "溯", "湍", "巘", "漱", "属", "裳"],
        "typoTraps": [
            trap("两岸连山，略无阙处。", "两岸连山，略无缺处。", "缺", "阙", "通假字默写铁律：原文照写“阙”（同“缺”），不可替换成现代本字“缺”。"),
            trap("绝巘多生怪柏，悬泉瀑布，飞漱其间。", "绝献多生怪柏，悬泉瀑布，飞漱其间。", "献", "巘", "“巘”（yǎn）是山字旁加“献”，指极高的山峰，不要漏写山字旁。"),
            trap("常有高猿长啸，属引凄异。", "常有高猿长啸，嘱引凄异。", "嘱", "属", "“属”读 zhǔ，意为连接，不要加口字旁写成“嘱”。"),
        ],
        "classicLines": [
            cl("《三峡》中从侧面烘托山峰高峻、峡谷狭窄的句子", "自非亭午夜分，不见曦月"),
            cl("《三峡》中用夸张和对比写出夏水迅疾奔流的句子", "虽乘奔御风，不以疾也"),
            cl("《三峡》中高度概括春冬景物特点、流露由衷赞叹的句子", "清荣峻茂，良多趣味"),
        ],
        "imagery": ["重岩叠嶂", "夏水襄陵", "素湍绿潭", "高猿长啸"],
        "appreciation": "先山后水，水写夏、春冬、秋三季，句式骈散结合，短短一百五十余字尽收三峡雄奇壮美与四时变幻。",
    },
    {
        "id": "rp.da_xie_zhong_shu",
        "poemId": "poem.21",
        "title": "答谢中书书",
        "fullTitle": "答谢中书书",
        "author": "陶弘景",
        "dynasty": "南朝",
        "source": "第三单元 · 文言文",
        "category": "prose",
        "requirement": "recite_dictate_notes_theme",
        "requirementLabel": "背诵、默写、注释与主旨",
        "totalSegments": 1,
        "segments": [
            seg(1, "全文", [
                line("山川之美，古来共谈。", "shān chuān zhī měi, gǔ lái gòng tán", "山川景色的美丽，自古以来就是文人雅士共同赞叹的话题。"),
                line("高峰入云，清流见底。", "gāo fēng rù yún, qīng liú jiàn dǐ", "巍峨的高峰耸入云端，明净的溪流清澈见底。"),
                line("两岸石壁，五色交辉。", "liǎng àn shí bì, wǔ sè jiāo huī", "两岸的石壁色彩斑斓，交相辉映。"),
                line("青林翠竹，四时俱备。", "qīng lín cuì zhú, sì shí jù bèi", "青葱的树林、翠绿的竹子，四季常存。"),
                line("晓雾将歇，猿鸟乱鸣；夕日欲颓，沉鳞竞跃。", "xiǎo wù jiāng xiē, yuán niǎo luàn míng; xī rì yù tuí, chén lín jìng yuè", "清晨的薄雾将要消散，猿猴和鸟儿此起彼伏地鸣叫；夕阳快要落山了，水中潜游的鱼儿争相跃出水面。"),
                line("实是欲界之仙都。", "shí shì yù jiè zhī xiān dū", "这里实在是人间的仙境啊！"),
                line("自康乐以来，未复有能与其奇者。", "zì kāng lè yǐ lái, wèi fù yǒu néng yù qí qí zhě", "自从南朝宋山水诗人谢灵运以来，就再也没有能够欣赏领悟这种奇丽景色的人了。"),
            ])
        ],
        "notes": [
            note("五色交辉", "wǔ sè jiāo huī", "形容石壁色彩斑斓，交相辉映", "重点实词"),
            note("四时", "sì shí", "四季", "古今异义"),
            note("歇", "xiē", "消散", "古今异义"),
            note("颓", "tuí", "坠落", "重点实词"),
            note("沉鳞", "chén lín", "指水中潜游的鱼", "借代/意象"),
            note("欲界之仙都", "yù jiè zhī xiān dū", "人间仙境", "重点实词"),
            note("康乐", "kāng lè", "指南朝宋山水诗人谢灵运（康乐公）", "典故"),
            note("与", "yù", "参与，这里有“欣赏”“领悟”的意思", "易错注音"),
        ],
        "themeKeywords": ["仙都", "热爱山水", "归隐", "自得"],
        "themeSummary": "以清新峻美的笔触绘出山川朝暮四时之景，表达作者沉醉山水的愉悦及与谢灵运比肩的自得与归隐志趣。",
        "pitfallChars": ["歇", "颓", "鳞", "竞", "欲", "康", "与"],
        "typoTraps": [
            trap("夕日欲颓，沉鳞竞跃。", "夕日欲颓，沉磷竞跃。", "磷", "鳞", "“沉鳞”借代水中潜游的鱼，用鱼字旁“鳞”，不是石字旁“磷”。"),
            trap("夕日欲颓，沉鳞竞跃。", "夕日欲颓，沉鳞竟跃。", "竟", "竞", "“竞跃”是争相跳跃（竞争的“竞”），不是“竟然”的“竟”。"),
        ],
        "classicLines": [
            cl("《答谢中书书》中动静结合、描绘朝暮生机之景的句子", "晓雾将歇，猿鸟乱鸣；夕日欲颓，沉鳞竞跃"),
            cl("《答谢中书书》中流露作者与古贤比肩、自矜自得情怀的结尾句", "自康乐以来，未复有能与其奇者"),
        ],
        "imagery": ["高峰清流", "五色石壁", "晓雾", "沉鳞"],
        "appreciation": "仅六十八字，却从仰视、俯瞰、平视与早晚时段全方位绘景，尾句含蓄传达“唯有我能领悟其妙”的雅士自豪。",
    },
    {
        "id": "rp.ji_cheng_tian_si",
        "poemId": "poem.22",
        "title": "记承天寺夜游",
        "fullTitle": "记承天寺夜游",
        "author": "苏轼",
        "dynasty": "北宋",
        "source": "第三单元 · 文言文",
        "category": "prose",
        "requirement": "recite_dictate_notes_theme",
        "requirementLabel": "背诵、默写、注释与主旨",
        "totalSegments": 1,
        "segments": [
            seg(1, "全文", [
                line("元丰六年十月十二日夜，解衣欲睡，月色入户，欣然起行。", "yuán fēng liù nián shí yuè shí èr rì yè, jiě yī yù shuì, yuè sè rù hù, xīn rán qǐ xíng", "元丰六年十月十二日夜晚，我脱下衣服准备睡觉，月光洒进门来，我便高高兴兴地起身出门。"),
                line("念无与为乐者，遂至承天寺寻张怀民。", "niàn wú yǔ wéi lè zhě, suì zhì chéng tiān sì xún zhāng huái mín", "想到没有可以共同游乐的人，于是到承天寺去找张怀民。"),
                line("怀民亦未寝，相与步于中庭。", "huái mín yì wèi qǐn, xiāng yǔ bù yú zhōng tíng", "张怀民也没有睡，我们便一起在院子里散步。"),
                line("庭下如积水空明，水中藻、荇交横，盖竹柏影也。", "tíng xià rú jī shuǐ kōng míng, shuǐ zhōng zǎo, xìng jiāo héng, gài zhú bǎi yǐng yě", "庭院地面宛如积水般澄澈透明，水中的水藻和荇菜纵横交错，原来那是竹子和柏树的影子啊。"),
                line("何夜无月？何处无竹柏？但少闲人如吾两人者耳。", "hé yè wú yuè? hé chù wú zhú bǎi? dàn shǎo xián rén rú wú liǎng rén zhě ěr", "哪一夜没有月光？哪里没有竹子和柏树？只是缺少像我们俩这样的闲人罢了。"),
            ])
        ],
        "notes": [
            note("念", "niàn", "考虑，想到", "重点实词"),
            note("遂", "suì", "于是，就", "重点实词"),
            note("寝", "qǐn", "睡觉", "重点实词"),
            note("相与", "xiāng yǔ", "共同，一起", "重点实词"),
            note("中庭", "zhōng tíng", "院子里", "古今异义"),
            note("空明", "kōng míng", "形容水的澄澈", "重点实词"),
            note("藻、荇", "zǎo, xìng", "均为水生植物", "易错注音"),
            note("盖", "gài", "大概是（句首表示推测）", "重点虚词"),
            note("但", "dàn", "只是", "古今异义"),
            note("耳", "ěr", "语气词，相当于“罢了”", "重点虚词"),
        ],
        "themeKeywords": ["贬谪悲凉", "人生感慨", "赏月欣喜", "闲人"],
        "themeSummary": "写贬居黄州时夜游承天寺所见的澄澈月色，“闲人”一语折射出贬谪悲凉、人生感慨、赏月欣喜与漫步悠闲的复杂心境。",
        "pitfallChars": ["遂", "寝", "藻", "荇", "柏", "耳"],
        "typoTraps": [
            trap("庭下如积水空明，水中藻、荇交横，盖竹柏影也。", "庭下如积水空明，水中藻、幸交横，盖竹柏影也。", "幸", "荇", "“荇”（xìng）是草字头的水生植物，不要写成“幸福”的“幸”。"),
            trap("念无与为乐者，遂至承天寺寻张怀民。", "念无与为乐者，逐至承天寺寻张怀民。", "逐", "遂", "“遂”（suì）是“于是、就”，比“逐”多两点，不要混淆。"),
        ],
        "classicLines": [
            cl("《记承天寺夜游》中不着一“月”字却写尽月光澄澈、竹柏影动的名句", "庭下如积水空明，水中藻、荇交横，盖竹柏影也"),
            cl("《记承天寺夜游》中浓缩苏轼“闲人”复杂微妙心境的结尾句", "但少闲人如吾两人者耳"),
        ],
        "imagery": ["月色", "积水空明", "竹柏影", "闲人"],
        "appreciation": "八十四字小品，先叙事后写景再抒情，“如积水空明”的比喻奇绝空灵，结句“闲人”余味无穷。",
    },
    {
        "id": "rp.yu_zhu_yuan_si_shu",
        "poemId": "poem.66",
        "title": "与朱元思书",
        "fullTitle": "与朱元思书",
        "author": "吴均",
        "dynasty": "南朝·梁",
        "source": "第三单元 · 文言文",
        "category": "prose",
        "requirement": "recite_dictate_notes_theme",
        "requirementLabel": "背诵、默写、注释与主旨",
        "totalSegments": 1,
        "segments": [
            seg(1, "全文", [
                line("风烟俱净，天山共色。", "fēng yān jù jìng, tiān shān gòng sè", "风和烟雾都消散干净，天空和群山呈现同样的颜色。"),
                line("从流飘荡，任意东西。", "cóng liú piāo dàng, rèn yì dōng xī", "乘船随着江流漂荡，任凭船随意向东或向西。"),
                line("自富阳至桐庐一百许里，奇山异水，天下独绝。", "zì fù yáng zhì tóng lú yī bǎi xǔ lǐ, qí shān yì shuǐ, tiān xià dú jué", "从富阳到桐庐大约一百里，奇特的山、清异的水，天下独一无二。"),
                line("水皆缥碧，千丈见底。游鱼细石，直视无碍。急湍甚箭，猛浪若奔。", "shuǐ jiē piǎo bì, qiān zhàng jiàn dǐ. yóu yú xì shí, zhí shì wú ài. jí tuān shèn jiàn, měng làng ruò bēn", "江水都是浅青色的，深千丈也能看见水底；游动的鱼儿和细小的石头，直看下去毫无阻碍；湍急的水流比箭还快，汹涌的巨浪像飞奔的马。"),
                line("夹岸高山，皆生寒树，负势竞上，互相轩邈，争高直指，千百成峰。", "jiā àn gāo shān, jiē shēng hán shù, fù shì jìng shàng, hù xiāng xuān miǎo, zhēng gāo zhí zhǐ, qiān bǎi chéng fēng", "两岸的高山都生长着浓密令人寒意阵阵的绿树，山峦凭借高峻地势争着向上，仿佛都在往高处远处伸展，笔直向上直插云天，形成千百座山峰。"),
                line("泉水激石，泠泠作响；好鸟相鸣，嘤嘤成韵。蝉则千转不穷，猿则百叫无绝。", "quán shuǐ jī shí, líng líng zuò xiǎng; hǎo niǎo xiāng míng, yīng yīng chéng yùn. chán zé qiān zhuàn bù qióng, yuán zé bǎi jiào wú jué", "泉水冲击石头，发出清越的泠泠声；美丽的鸟儿互相和鸣，嘤嘤成和谐韵律；蝉长久不断地叫着，猿猴百叫不停。"),
                line("鸢飞戾天者，望峰息心；经纶世务者，窥谷忘反。", "yuān fēi lì tiān zhě, wàng fēng xī xīn; jīng lún shì wù zhě, kuī gǔ wàng fǎn", "那些极力追求名利的人，看到这些山峰就会平息热衷功名之心；那些治理国家大事的人，看到这些幽深的山谷也会流连忘返。"),
                line("横柯上蔽，在昼犹昏；疏条交映，有时见日。", "héng kē shàng bì, zài zhòu yóu hūn; shū tiáo jiāo yìng, yǒu shí jiàn rì", "横斜的树枝在上面遮蔽着，白天也像黄昏一样昏暗；稀疏的枝条互相掩映，有时也能透见阳光。"),
            ])
        ],
        "notes": [
            note("从流飘荡", "cóng liú piāo dàng", "乘船随着江流漂荡。从，跟、随", "重点实词"),
            note("许", "xǔ", "表示约数", "重点实词"),
            note("缥碧", "piǎo bì", "浅青色", "易错注音"),
            note("甚箭", "shèn jiàn", "即“甚于箭”，比箭还快", "省略句"),
            note("轩邈", "xuān miǎo", "轩，高；邈，远。这里均作动词，往高处远处伸展", "词类活用"),
            note("泠泠", "líng líng", "拟声词，形容水声清越", "易错注音"),
            note("千转", "qiān zhuàn", "长久不断地叫。转，同“啭”，鸟鸣，这里指蝉鸣", "通假字"),
            note("鸢飞戾天", "yuān fēi lì tiān", "鸢鸟飞到天上，比喻极力追求名利。戾，至、到达", "易错注音"),
            note("经纶世务", "jīng lún shì wù", "治理国家大事。经纶，筹划、治理", "重点实词"),
            note("反", "fǎn", "同“返”，返回（与《愚公移山》“始一反焉”同字对照）", "通假字"),
            note("横柯", "héng kē", "横斜的树枝。柯，树木的枝干", "重点实词"),
        ],
        "themeKeywords": ["奇山异水", "天下独绝", "淡泊名利", "向往自然"],
        "themeSummary": "以骈文笔法盛赞富春江“奇山异水，天下独绝”，流露作者喜爱自然、厌弃世俗名利与向往归隐的志趣。",
        "pitfallChars": ["缥", "湍", "轩", "邈", "泠", "转", "鸢", "戾", "反", "柯"],
        "typoTraps": [
            trap("经纶世务者，窥谷忘反。", "经纶世务者，窥谷忘返。", "返", "反", "通假字默写铁律：原文照写“反”（同“返”），不可写成“返”！与《愚公移山》“始一反焉”同字。"),
            trap("蝉则千转不穷，猿则百叫无绝。", "蝉则千啭不穷，猿则百叫无绝。", "啭", "转", "通假字默写铁律：教材原文是“转”（同“啭”），不可写成带口字旁的“啭”。"),
            trap("鸢飞戾天者，望峰息心。", "鸢飞泪天者，望峰息心。", "泪", "戾", "“戾”（lì）意为到达，户字头下是“犬”，不要写成“泪”。"),
        ],
        "classicLines": [
            cl("《与朱元思书》中总领全文、概括富春江山水总特征的句子", "奇山异水，天下独绝"),
            cl("《与朱元思书》中表达作者淡泊功名、流连山水的对偶名句", "鸢飞戾天者，望峰息心；经纶世务者，窥谷忘反"),
        ],
        "imagery": ["缥碧江水", "寒树", "泉水", "横柯"],
        "appreciation": "吴均以简练骈句绘声绘色、动静相谐，水写清急之异，山写高峻之奇，“望峰息心”更是点睛之笔。",
    },

    # ===== Unit 6 Classical Prose (5) =====
    {
        "id": "rp.de_dao_duo_zhu",
        "poemId": "poem.67",
        "title": "得道多助，失道寡助",
        "fullTitle": "得道多助，失道寡助",
        "author": "孟子",
        "dynasty": "战国（《孟子》）",
        "source": "第六单元 · 《〈孟子〉三章》",
        "category": "prose",
        "requirement": "recite_dictate_notes_theme",
        "requirementLabel": "背诵、默写、注释与主旨",
        "totalSegments": 1,
        "segments": [
            seg(1, "全文", [
                line("天时不如地利，地利不如人和。", "tiān shí bù rú dì lì, dì lì bù rú rén hé", "有利于作战的天气、时令，比不上有利于作战的地理形势；地理形势比不上人心所向、内部团结。"),
                line("三里之城，七里之郭，环而攻之而不胜。", "sān lǐ zhī chéng, qī lǐ zhī guō, huán ér gōng zhī ér bù shèng", "方圆三里的内城，方圆七里的外城，包围起来攻打它却不能取胜。"),
                line("夫环而攻之，必有得天时者矣，然而不胜者，是天时不如地利也。", "fú huán ér gōng zhī, bì yǒu dé tiān shí zhě yǐ, rán ér bù shèng zhě, shì tiān shí bù rú dì lì yě", "既然能够包围攻打，一定得到了有利于作战的天气时令；然而却不能取胜，这是因为天时不如地利。"),
                line("城非不高也，池非不深也，兵革非不坚利也，米粟非不多也，委而去之，是地利不如人和也。", "chéng fēi bù gāo yě, chí fēi bù shēn yě, bīng gé fēi bù jiān lì yě, mǐ sù fēi bù duō yě, wěi ér qù zhī, shì dì lì bù rú rén hé yě", "城墙不是不高，护城河不是不深，武器装备不是不精良，粮食不是不充足，守城人却弃城逃走，这是因为地利不如人和。"),
                line("故曰：域民不以封疆之界，固国不以山溪之险，威天下不以兵革之利。", "gù yuē: yù mín bù yǐ fēng jiāng zhī jiè, gù guó bù yǐ shān xī zhī xiǎn, wēi tiān xià bù yǐ bīng gé zhī lì", "所以说：使人民定居下来不能靠疆域的边界，巩固国防不能靠山河的险要，震慑天下不能靠武器的锐利。"),
                line("得道者多助，失道者寡助。寡助之至，亲戚畔之；多助之至，天下顺之。", "dé dào zhě duō zhù, shī dào zhě guǎ zhù. guǎ zhù zhī zhì, qīn qī pàn zhī; duō zhù zhī zhì, tiān xià shùn zhī", "施行仁政的君主得到的帮助多，不施行仁政的得到的帮助少；帮助少到极点，连内外亲属都背叛他；帮助多到极点，天下人都归顺他。"),
                line("以天下之所顺，攻亲戚之所畔，故君子有不战，战必胜矣。", "yǐ tiān xià zhī suǒ shùn, gōng qīn qī zhī suǒ pàn, gù jūn zǐ yǒu bù zhàn, zhàn bì shèng yǐ", "凭借天下人都归顺的力量，去攻打连亲属都背叛的君主，所以能行仁政的君主不战则已，战就一定能胜利。"),
            ])
        ],
        "notes": [
            note("城 / 郭", "chéng / guō", "城，内城；郭，外城", "重点实词"),
            note("池", "chí", "护城河", "古今异义"),
            note("兵革", "bīng gé", "泛指武器装备。兵，兵器；革，甲胄盾牌", "重点实词"),
            note("委而去之", "wěi ér qù zhī", "弃城而逃。委，放弃；去，离开", "古今异义"),
            note("域民", "yù mín", "使人民定居下来（不迁走）。域，动词", "词类活用"),
            note("威天下", "wēi tiān xià", "震慑天下。威，震慑", "词类活用"),
            note("得道", "dé dào", "施行治国的正道，即行仁政", "重点实词"),
            note("亲戚", "qīn qī", "内外亲属（包括父系和母系亲属）", "古今异义"),
            note("畔", "pàn", "同“叛”，背叛（默写照写“畔”）", "通假字"),
        ],
        "themeKeywords": ["人和", "仁政", "民心向背", "得道多助"],
        "themeSummary": "层层论证“天时不如地利，地利不如人和”，阐明统治者只有施行仁政、赢得民心，才能无往不胜的治国道理。",
        "pitfallChars": ["郭", "粟", "委", "域", "疆", "寡", "畔"],
        "typoTraps": [
            trap("寡助之至，亲戚畔之；多助之至，天下顺之。", "寡助之至，亲戚叛之；多助之至，天下顺之。", "叛", "畔", "通假字默写铁律：原文照写“畔”（同“叛”），不可替换成现代本字“叛”。"),
            trap("米粟非不多也，委而去之。", "米栗非不多也，委而去之。", "栗", "粟", "“粟”（sù）指小米、粮食，下面是“米”；上面是西下面是“木”的是板栗的“栗”。"),
        ],
        "classicLines": [
            cl("《得道多助，失道寡助》开篇提出中心论点的一句话", "天时不如地利，地利不如人和"),
            cl("《得道多助，失道寡助》中直接揭示“人和”本质的排比句", "域民不以封疆之界，固国不以山溪之险，威天下不以兵革之利"),
        ],
        "imagery": ["城郭", "兵革", "封疆", "山溪"],
        "appreciation": "文章开篇立论，继以攻守战例正反论证，再用排比推向“得道者多助”的高峰，雄辩有力、气势磅礴。",
    },
    {
        "id": "rp.fu_gui_bu_neng_yin",
        "poemId": "poem.68",
        "title": "富贵不能淫",
        "fullTitle": "富贵不能淫",
        "author": "孟子",
        "dynasty": "战国（《孟子》）",
        "source": "第六单元 · 《〈孟子〉三章》",
        "category": "prose",
        "requirement": "recite_dictate_notes_theme",
        "requirementLabel": "背诵、默写、注释与主旨",
        "totalSegments": 1,
        "segments": [
            seg(1, "全文", [
                line("景春曰：“公孙衍、张仪岂不诚大丈夫哉？一怒而诸侯惧，安居而天下熄。”", "jǐng chūn yuē: gōng sūn yǎn, zhāng yí qǐ bù chéng dà zhàng fū zāi? yī nù ér zhū hóu jù, ān jū ér tiān xià xī", "景春说：“公孙衍、张仪难道不是真正的大丈夫吗？他们一发怒，诸侯就害怕；他们安静下来，天下就平息战火。”"),
                line("孟子曰：“是焉得为大丈夫乎？子未学礼乎？丈夫之冠也，父命之；女子之嫁也，母命之，往送之门，戒之曰：‘往之女家，必敬必戒，无违夫子！’以顺为正者，妾妇之道也。", "mèng zǐ yuē: shì yān dé wéi dà zhàng fū hū? zǐ wèi xué lǐ hū? zhàng fū zhī guàn yě, fù mìng zhī; nǚ zǐ zhī jià yě, mǔ mìng zhī, wǎng sòng zhī mén, jiè zhī yuē: wǎng zhī rǔ jiā, bì jìng bì jiè, wú wéi fū zǐ! yǐ shùn wéi zhèng zhě, qiè fù zhī dào yě", "孟子说：“这怎么能算是大丈夫呢？你没学过礼吗？男子行冠礼时父亲训导他；女子出嫁时母亲送到门口告诫她：‘到了你的夫家，一定要恭敬谨慎，不要违背丈夫！’以顺从为准则的，只是妾妇之道罢了。"),
                line("居天下之广居，立天下之正位，行天下之大道。", "jū tiān xià zhī guǎng jū, lì tiān xià zhī zhèng wèi, xíng tiān xià zhī dà dào", "住进天下最宽广的住宅——仁，站在天下最正确的位置——礼，走着天下最正确的道路——义。"),
                line("得志，与民由之；不得志，独行其道。", "dé zhì, yǔ mín yóu zhī; bù dé zhì, dú xíng qí dào", "得志时与百姓一同遵循正道而行；不得志时独自坚守自己的道路。"),
                line("富贵不能淫，贫贱不能移，威武不能屈。此之谓大丈夫。”", "fù guì bù néng yín, pín jiàn bù néng yí, wēi wǔ bù néng qū. cǐ zhī wèi dà zhàng fū", "富贵不能迷惑他，贫贱不能动摇他，威武不能使他屈服。这样的人才叫作大丈夫。”"),
            ])
        ],
        "notes": [
            note("诚", "chéng", "真正，确实", "重点实词"),
            note("天下熄", "tiān xià xī", "指战争停息，天下太平", "重点实词"),
            note("焉", "yān", "怎么，哪里", "重点虚词"),
            note("冠", "guàn", "古时男子二十岁行冠礼，表示成年", "易错注音"),
            note("命", "mìng", "教导、训诲", "古今异义"),
            note("女", "rǔ", "同“汝”，你（默写照写“女”）", "通假字"),
            note("广居/正位/大道", "guǎng jū", "分别喻指“仁”“礼”“义”", "重点实词"),
            note("由", "yóu", "遵从", "重点实词"),
            note("淫 / 移 / 屈", "yín / yí / qū", "均为使动用法：使……惑乱/动摇/屈服", "词类活用"),
        ],
        "themeKeywords": ["仁礼义", "气节", "大丈夫", "坚守操守"],
        "themeSummary": "先驳斥公孙衍、张仪仅为“妾妇之道”，再正面阐明真正大丈夫须坚守仁、礼、义，做到富贵不淫、贫贱不移、威武不屈。",
        "pitfallChars": ["衍", "诚", "熄", "冠", "女", "淫", "屈"],
        "typoTraps": [
            trap("戒之曰：‘往之女家，必敬必戒，无违夫子！’", "戒之曰：‘往之汝家，必敬必戒，无违夫子！’", "汝", "女", "通假字默写铁律：原文照写“女”（同“汝”），不要写成“汝”。"),
            trap("富贵不能淫，贫贱不能移，威武不能屈。", "富贵不能淫，贫贱不能移，威武不能曲。", "曲", "屈", "“屈”是屈服（尸字头加“出”），不是弯曲的“曲”。"),
        ],
        "classicLines": [
            cl("《富贵不能淫》中孟子提出真正“大丈夫”三条气节标准的核心名句", "富贵不能淫，贫贱不能移，威武不能屈"),
            cl("《富贵不能淫》中分别比喻“仁、礼、义”的三个排比短语", "居天下之广居，立天下之正位，行天下之大道"),
        ],
        "imagery": ["广居", "正位", "大道"],
        "appreciation": "先破后立，反驳尖锐而正面立论铿锵，末句三组排比千百年来成为中华民族浩然正气的精神格言。",
    },
    {
        "id": "rp.sheng_yu_you_huan",
        "poemId": "poem.28",
        "title": "生于忧患，死于安乐",
        "fullTitle": "生于忧患，死于安乐",
        "author": "孟子",
        "dynasty": "战国（《孟子》）",
        "source": "第六单元 · 《〈孟子〉三章》",
        "category": "prose",
        "requirement": "recite_dictate_notes_theme",
        "requirementLabel": "背诵、默写、注释与主旨",
        "totalSegments": 1,
        "segments": [
            seg(1, "全文", [
                line("舜发于畎亩之中，傅说举于版筑之间，胶鬲举于鱼盐之中，管夷吾举于士，孙叔敖举于海，百里奚举于市。", "shùn fā yú quǎn mǔ zhī zhōng, fù yuè jǔ yú bǎn zhù zhī jiān, jiāo gé jǔ yú yú yán zhī zhōng, guǎn yí wú jǔ yú shì, sūn shū áo jǔ yú hǎi, bǎi lǐ xī jǔ yú shì", "舜从田地中被起用，傅说从筑墙工人中被选拔，胶鬲从贩卖鱼盐中被举荐，管仲从狱官手中被释放任用，孙叔敖从海边被起用，百里奚从集市上被赎出任用。"),
                line("故天将降大任于是人也，必先苦其心志，劳其筋骨，饿其体肤，空乏其身，行拂乱其所为，所以动心忍性，曾益其所不能。", "gù tiān jiāng jiàng dà rèn yú shì rén yě, bì xiān kǔ qí xīn zhì, láo qí jīn gǔ, è qí tǐ fū, kòng fá qí shēn, xíng fú luàn qí suǒ wéi, suǒ yǐ dòng xīn rěn xìng, zēng yì qí suǒ bù néng", "所以上天将要下达重大使命给这样的人，必先使他的内心痛苦、筋骨劳累、体肤饥饿、身处贫困，做事处处不顺，借此使他内心震撼、性格坚忍，增加他原本不具备的能力。"),
                line("人恒过，然后能改；困于心，衡于虑，而后作；征于色，发于声，而后喻。", "rén héng guò, rán hòu néng gǎi; kùn yú xīn, héng yú lǜ, ér hòu zuò; zhēng yú sè, fā yú shēng, ér hòu yù", "人常常犯错误，然后才能改正；内心忧困、思虑堵塞，然后才能奋起有所作为；表现在脸色上、流露在言谈中，然后才能被人们了解。"),
                line("入则无法家拂士，出则无敌国外患者，国恒亡。", "rù zé wú fǎ jiā bì shì, chū zé wú dí guó wài huàn zhě, guó héng wáng", "一个国家在国内如果没有守法度的大臣和辅佐君王的贤士，在国外没有势力相当的敌国和外患，就常常会灭亡。"),
                line("然后知生于忧患而死于安乐也。", "rán hòu zhī shēng yú yōu huàn ér sǐ yú ān lè yě", "这样以后才知道，常处忧患之中使人生存，常处安逸快乐之中使人灭亡。"),
            ])
        ],
        "notes": [
            note("畎亩", "quǎn mǔ", "田地", "易错注音"),
            note("傅说", "fù yuè", "人名，筑墙出身后为殷相", "易错注音"),
            note("胶鬲", "jiāo gé", "人名，贩卖鱼盐出身", "易错注音"),
            note("士", "shì", "狱官", "古今异义"),
            note("空乏", "kòng fá", "财资缺乏（空，读 kòng）", "易错注音"),
            note("拂乱", "fú luàn", "拂，违背；乱，扰乱", "重点实词"),
            note("曾益", "zēng yì", "增加。曾，同“增”", "通假字"),
            note("恒过", "héng guò", "常常犯错误", "重点实词"),
            note("衡于虑", "héng yú lǜ", "思虑堵塞。衡，同“横”，梗塞、不顺", "通假字"),
            note("入 / 出", "rù / chū", "入，在国内；出，在国外", "重点实词"),
            note("拂士", "bì shì", "辅佐君王的贤士。拂，同“弼”，读 bì", "通假字"),
            note("敌国", "dí guó", "势力、地位相当的国家", "古今异义"),
        ],
        "themeKeywords": ["磨砺成才", "忧患意识", "安乐亡国", "居安思危"],
        "themeSummary": "从个人成才推广到国家兴亡，论证经受磨砺与保持忧患意识的重要性，警示人要居安思危、戒奢防逸。",
        "pitfallChars": ["畎", "说", "鬲", "奚", "筋", "曾", "衡", "拂"],
        "typoTraps": [
            trap("所以动心忍性，曾益其所不能。", "所以动心忍性，增益其所不能。", "增", "曾", "通假字三连杀之一：原文照写“曾”（同“增”），不可写成“增”。"),
            trap("困于心，衡于虑，而后作。", "困于心，横于虑，而后作。", "横", "衡", "通假字三连杀之二：原文照写“衡”（同“横”），不可写成“横”。"),
            trap("入则无法家拂士，出则无敌国外患者，国恒亡。", "入则无法家弼士，出则无敌国外患者，国恒亡。", "弼", "拂", "通假字三连杀之三：原文照写“拂”（读 bì，同“弼”），不可写成“弼”。"),
        ],
        "classicLines": [
            cl("《生于忧患，死于安乐》中说明上天降大任前必经多重磨砺的名句", "必先苦其心志，劳其筋骨，饿其体肤，空乏其身，行拂乱其所为"),
            cl("《生于忧患，死于安乐》中从治国角度警示居安思危的名句", "入则无法家拂士，出则无敌国外患者，国恒亡"),
        ],
        "imagery": ["畎亩", "版筑", "法家拂士", "敌国外患"],
        "appreciation": "六位先贤例证铺陈开篇，由个人修身递进到国家治乱，水到渠成收束于“生于忧患而死于安乐”。",
    },
    {
        "id": "rp.yu_gong_yi_shan",
        "poemId": "poem.69",
        "title": "愚公移山",
        "fullTitle": "愚公移山",
        "author": "列子",
        "dynasty": "战国（《列子·汤问》）",
        "source": "第六单元 · 文言文",
        "category": "prose",
        "requirement": "recite_dictate_notes_theme",
        "requirementLabel": "背诵、默写（分段）、注释与主旨",
        "totalSegments": 4,
        "segments": [
            seg(1, "第 1 段", [
                line("太行、王屋二山，方七百里，高万仞，本在冀州之南，河阳之北。", "tài háng, wáng wū èr shān, fāng qī bǎi lǐ, gāo wàn rèn, běn zài jì zhōu zhī nán, hé yáng zhī běi", "太行、王屋两座大山，纵横七百里，高万仞，本来在冀州南面、河阳北面。"),
            ]),
            seg(2, "第 2 段", [
                line("北山愚公者，年且九十，面山而居。", "běi shān yú gōng zhě, nián qiě jiǔ shí, miàn shān ér jū", "北山下面有个叫愚公的人，年纪将近九十岁，面对着大山居住。"),
                line("惩山北之塞，出入之迂也，聚室而谋曰：“吾与汝毕力平险，指通豫南，达于汉阴，可乎？”杂然相许。", "chéng shān běi zhī sè, chū rù zhī yū yě, jù shì ér móu yuē: wú yǔ rǔ bì lì píng xiǎn, zhǐ tōng yù nán, dá yú hàn yīn, kě hū? zá rán xiāng xǔ", "他苦于山北阻塞、进出绕远，就召集全家人商量：“我跟你们尽全力铲平险峻的大山，一直通到豫州南部、汉水南岸，好吗？”大家纷纷表示赞同。"),
                line("其妻献疑曰：“以君之力，曾不能损魁父之丘，如太行、王屋何？且焉置土石？”杂曰：“投诸渤海之尾，隐土之北。”", "qí qī xiàn yí yuē: yǐ jūn zhī lì, céng bù néng sǔn kuí fù zhī qiū, rú tài háng, wáng wū hé? qiě yān zhì tǔ shí? zá yuē: tóu zhū bó hǎi zhī wěi, yǐn tǔ zhī běi", "他的妻子提出疑问说：“凭您的力气，连魁父这样的小山丘都不能削减，又能把太行、王屋怎么样呢？况且把土石放到哪里去呢？”众人说：“扔到渤海边上、隐土北面去。”"),
                line("遂率子孙荷担者三夫，叩石垦壤，箕畚运于渤海之尾。", "suì shuài zǐ sūn hè dàn zhě sān fū, kòu shí kěn rǎng, jī běn yùn yú bó hǎi zhī wěi", "于是率领子孙中三个能挑担的人，敲石头、挖泥土，用箕畚把土石运到渤海边。"),
                line("邻人京城氏之孀妻有遗男，始龀，跳往助之。寒暑易节，始一反焉。", "lín rén jīng chéng shì zhī shuāng qī yǒu yí nán, shǐ chèn, tiào wǎng zhù zhī. hán shǔ yì jié, shǐ yī fǎn yān", "邻居京城氏的寡妇有个死了父亲的男孩，刚刚换牙（七八岁），也蹦跳着去帮忙。冬夏换季，才往返一次。"),
            ]),
            seg(3, "第 3 段", [
                line("河曲智叟笑而止之曰：“甚矣，汝之不惠！以残年余力，曾不能毁山之一毛，其如土石何？”", "hé qū zhì sǒu xiào ér zhǐ zhī yuē: shèn yǐ, rǔ zhī bù huì! yǐ cán nián yú lì, zēng bù néng huǐ shān zhī yī máo, qí rú tǔ shí hé", "河曲智叟笑着阻止他说：“你也太不聪明了！凭你老迈的年纪和残余气力，连山上的一棵草木都毁不了，又能把土石怎么样呢？”"),
                line("北山愚公长息曰：“汝心之固，固不可彻，曾不若孀妻弱子。", "běi shān yú gōng cháng xī yuē: rǔ xīn zhī gù, gù bù kě chè, céng bù ruò shuāng qī ruò zǐ", "北山愚公长叹一声说：“你思想顽固，顽固到不可改变的地步，连寡妇小孩都比不上。"),
                line("虽我之死，有子存焉。子又生孙，孙又生子；子又有子，子又有孙；子子孙孙无穷匮也，而山不加增，何苦而不平？”河曲智叟亡以应。", "suī wǒ zhī sǐ, yǒu zǐ cún yān. zǐ yòu shēng sūn, sūn yòu shēng zǐ; zǐ yòu yǒu zǐ, zǐ yòu yǒu sūn; zǐ zǐ sūn sūn wú qióng kuì yě, ér shān bù jiā zēng, hé kǔ ér bù píng? hé qū zhì sǒu wú yǐ yìng", "即使我死了，还有儿子在；儿子又生孙子，孙子又生儿子……子子孙孙没有穷尽，可是山不会再增高，还担心挖不平吗？”河曲智叟无话可答。"),
            ]),
            seg(4, "第 4 段", [
                line("操蛇之神闻之，惧其不已也，告之于帝。", "cāo shé zhī shén wén zhī, jù qí bù yǐ yě, gào zhī yú dì", "山神听了这件事，害怕愚公不停地挖下去，便向天帝报告。"),
                line("帝感其诚，命夸娥氏二子负二山，一厝朔东，一厝雍南。自此，冀之南，汉之阴，无陇断焉。", "dì gǎn qí chéng, mìng kuā é shì èr zǐ fù èr shān, yī cuò shuò dōng, yī cuò yōng nán. zì cǐ, jì zhī nán, hàn zhī yīn, wú lǒng duàn yān", "天帝被愚公的诚心所感动，命夸娥氏的两个儿子背走两座山，一座放在朔方东部，一座放在雍州南部。从此，冀州南面、汉水南岸，再也没有山冈阻隔了。"),
            ]),
        ],
        "notes": [
            note("方", "fāng", "古代计量面积用语，纵横若干长度", "重点实词"),
            note("且", "qiě", "将近", "古今异义"),
            note("惩 / 塞 / 迂", "chéng / sè / yū", "惩，苦于；塞，阻塞；迂，曲折绕远", "重点实词"),
            note("汉阴", "hàn yīn", "汉水南岸（山北水南为阴）", "重点实词"),
            note("曾", "zēng", "用在“不”前加强否定，可译为“连……都……”", "重点虚词"),
            note("诸", "zhū", "相当于“之于”", "兼词"),
            note("荷担", "hè dàn", "挑担。荷，肩负、扛", "易错注音"),
            note("箕畚", "jī běn", "竹篾、柳条编的器具，这里作状语“用箕畚”", "词类活用"),
            note("始龀", "shǐ chèn", "刚刚换牙，指七八岁", "易错注音"),
            note("反", "fǎn", "同“返”，往返（与《与朱元思书》“窥谷忘反”同字对照）", "通假字"),
            note("惠", "huì", "同“慧”，聪明（默写照写“惠”）", "通假字"),
            note("彻", "chè", "通达，这里指改变", "重点实词"),
            note("穷匮", "qióng kuì", "穷尽", "易错字词"),
            note("亡以应", "wú yǐ yìng", "没有话来回答。亡，同“无”", "通假字"),
            note("厝", "cuò", "放置、安放", "易错注音"),
            note("陇断", "lǒng duàn", "山冈阻隔。陇，同“垄”，高地", "通假字"),
        ],
        "themeKeywords": ["恒心毅力", "不怕困难", "人定胜天", "愚公精神"],
        "themeSummary": "通过愚公一家世代移山感动天帝的寓言，赞美我国古代劳动人民改造自然、不怕困难、坚持不懈的伟大气魄与奋斗精神。",
        "pitfallChars": ["仞", "冀", "惩", "迂", "孀", "龀", "反", "惠", "匮", "亡", "厝", "陇"],
        "typoTraps": [
            trap("寒暑易节，始一反焉。", "寒暑易节，始一返焉。", "返", "反", "通假字默写铁律：原文照写“反”（同“返”），与《与朱元思书》“窥谷忘反”呼应！"),
            trap("甚矣，汝之不惠！", "甚矣，汝之不慧！", "慧", "惠", "通假字默写铁律：原文照写“惠”（同“慧”），不可写成“慧”。"),
            trap("自此，冀之南，汉之阴，无陇断焉。", "自此，冀之南，汉之阴，无垄断焉。", "垄", "陇", "通假字默写铁律：原文照写“陇”（左耳旁，同“垄”），不可写成“垄”。"),
        ],
        "classicLines": [
            cl("《愚公移山》中愚公驳斥智叟、揭示子孙无穷而山不增的辩证名句", "子子孙孙无穷匮也，而山不加增，何苦而不平"),
            cl("《愚公移山》中写出移山路途遥远、往返极难的句子", "寒暑易节，始一反焉"),
        ],
        "imagery": ["太行王屋", "箕畚", "始龀", "夸娥氏"],
        "appreciation": "以寓言形式构筑强烈对比：愚公之大智与智叟之短视、山之高大与人力之微却坚持不懈，结局浪漫而充满力量。",
    },
    {
        "id": "rp.zhou_ya_fu",
        "poemId": "poem.70",
        "title": "周亚夫军细柳",
        "fullTitle": "周亚夫军细柳",
        "author": "司马迁",
        "dynasty": "西汉（《史记》）",
        "source": "第六单元 · 文言文",
        "category": "prose",
        "requirement": "notes_and_theme_optional_original",
        "requirementLabel": "课下注释+主旨（原文选做）",
        "totalSegments": 1,
        "segments": [
            seg(1, "全文", [
                line("文帝之后六年，匈奴大入边。乃以宗正刘礼为将军，军霸上；祝兹侯徐厉为将军，军棘门；以河内守亚夫为将军，军细柳：以备胡。", "wén dì zhī hòu liù nián, xiōng nú dà rù biān. nǎi yǐ zōng zhèng liú lǐ wéi jiāng jūn, jūn bà shàng; zhù zī hóu xú lì wéi jiāng jūn, jūn jí mén; yǐ hé nèi shǒu yà fū wéi jiāng jūn, jūn xì liǔ: yǐ bèi hú", "汉文帝后元六年，匈奴大举侵入边境，于是任命刘礼驻霸上、徐厉驻棘门、周亚夫驻细柳，以防备匈奴。"),
                line("上自劳军。至霸上及棘门军，直驰入，将以下骑送迎。", "shàng zì lào jūn. zhì bà shàng jí jí mén jūn, zhí chí rù, jiàng yǐ xià qí sòng yíng", "皇帝亲自慰劳军队。到霸上和棘门军营，直接驱车进入，将军以下都骑马迎送。"),
                line("已而之细柳军，军士吏被甲，锐兵刃，彀弓弩，持满。", "yǐ ér zhī xì liǔ jūn, jūn shì lì pī jiǎ, ruì bīng rèn, gòu gōng nǔ, chí mǎn", "不久来到细柳营，官兵们全副武装披着铠甲，刀出鞘、张开弓弩并拉满。"),
                line("天子先驱至，不得入。先驱曰：“天子且至！”军门都尉曰：“将军令曰‘军中闻将军令，不闻天子之诏’。”", "tiān zǐ xiān qū zhì, bù dé rù. xiān qū yuē: tiān zǐ qiě zhì! jūn mén dū wèi yuē: jiāng jūn lìng yuē jūn zhōng wén jiāng jūn lìng, bù wén tiān zǐ zhī zhào", "天子的先导到达却不能进入。先导说：“天子就要到了！”军门都尉说：“将军命令：军中只听将军之令，不听天子诏令。”"),
                line("居无何，上至，又不得入。于是上乃使使持节诏将军：“吾欲入劳军。”亚夫乃传言开壁门。", "jū wú hé, shàng zhì, yòu bù dé rù. yú shì shàng nǎi shǐ shǐ chí jié zhào jiāng jūn: wú yù rù lào jūn. yà fū nǎi chuán yán kāi bì mén", "过了不久，皇帝到来，又不能进入。于是皇帝派使者手持符节传令：“我想进营慰劳军队。”周亚夫才传令打开营门。"),
                line("壁门士吏谓从属车骑曰：“将军约，军中不得驱驰。”于是天子乃按辔徐行。", "bì mén shì lì wèi cóng shǔ chē qí yuē: jiāng jūn yuē, jūn zhōng bù dé qū chí. yú shì tiān zǐ nǎi àn pèi xú xíng", "营门官吏对随从车骑说：“将军规定，军营中不准纵马奔驰。”于是天子便控制车马缓慢前行。"),
                line("至营，将军亚夫持兵揖曰：“介胄之士不拜，请以军礼见。”天子为动，改容式车。使人称谢：“皇帝敬劳将军。”成礼而去。", "zhì yíng, jiāng jūn yà fū chí bīng yī yuē: jiè zhòu zhī shì bù bài, qǐng yǐ jūn lǐ jiàn. tiān zǐ wéi dòng, gǎi róng shì chē. shǐ rén chēng xiè: huáng dì jìng láo jiāng jūn. chéng lǐ ér qù", "到了大营，周亚夫手执兵器拱手行礼说：“穿戴盔甲之将不行跪拜礼，请允许我用军礼参见。”天子被感动，面容严肃扶轼致敬，并派人致意：“皇帝敬重慰劳将军。”礼毕离去。"),
                line("既出军门，群臣皆惊。文帝曰：“嗟乎，此真将军矣！曩者霸上、棘门军，若儿戏耳，其将固可袭而虏也。至于亚夫，可得而犯邪！”称善者久之。", "jì chū jūn mén, qún chén jiē jīng. wén dì yuē: jiē hū, cǐ zhēn jiāng jūn yǐ! nǎng zhě bà shàng, jí mén jūn, ruò ér xì ěr, qí jiàng gù kě xí ér lǔ yě. zhì yú yà fū, kě dé ér fàn yé! chēng shàn zhě jiǔ zhī", "出了营门后，群臣都感到惊叹。文帝说：“啊，这才是真正的将军！先前霸上、棘门军营如同儿戏罢了，他们的将军一定会被偷袭俘虏。至于周亚夫，哪能侵犯得了呢！”赞叹了很久。"),
            ])
        ],
        "notes": [
            note("军", "jūn", "驻军、驻扎（名词作动词）；下文“霸上及棘门军”作“军营”", "一词多义"),
            note("劳", "lào", "慰劳", "重点实词"),
            note("已而", "yǐ ér", "不久", "重点实词"),
            note("之", "zhī", "到，往", "一词多义"),
            note("被甲", "pī jiǎ", "被，同“披”，穿着（默写照写“被”）", "通假字"),
            note("彀弓弩", "gòu gōng nǔ", "张开弓弩。彀，张开；弩，用机械发箭的弓", "易错注音"),
            note("且", "qiě", "将要", "重点实词"),
            note("居无何", "jū wú hé", "过了不久。居，经过；无何，不久", "重点实词"),
            note("按辔徐行", "àn pèi xú xíng", "控制住车马缓慢前行", "重点实词"),
            note("揖", "yī", "拱手行礼", "易错注音"),
            note("改容式车", "gǎi róng shì chē", "表情严肃并扶轼致敬。式，同“轼”，车前横木", "通假字"),
            note("称谢", "chēng xiè", "向人致意，表示问候", "古今异义"),
            note("曩", "nǎng", "先前", "易错注音"),
            note("固", "gù", "必，一定", "古今异义"),
        ],
        "themeKeywords": ["治军严明", "刚正不阿", "真将军", "对比衬托"],
        "themeSummary": "通过对比细柳营与霸上、棘门军营，刻画周亚夫治军严明、恪尽职守、刚正不阿的“真将军”形象，亦体现汉文帝识才善任的胸襟。",
        "pitfallChars": ["被", "彀", "弩", "诏", "辔", "揖", "胄", "式", "曩"],
        "typoTraps": [
            trap("军士吏被甲，锐兵刃，彀弓弩，持满。", "军士吏披甲，锐兵刃，彀弓弩，持满。", "披", "被", "通假字默写铁律：原文照写“被”（读 pī，同“披”），不可写成“披”。"),
            trap("天子为动，改容式车。", "天子为动，改容轼车。", "轼", "式", "通假字默写铁律：原文照写“式”（同“轼”），不可写成车字旁的“轼”。"),
        ],
        "classicLines": [
            cl("《周亚夫军细柳》中体现细柳营只奉军令、严守法度的经典语句", "军中闻将军令，不闻天子之诏"),
            cl("《周亚夫军细柳》中汉文帝出营后赞叹周亚夫的评价语", "嗟乎，此真将军矣！"),
        ],
        "imagery": ["细柳营", "符节", "按辔徐行", "真将军"],
        "appreciation": "《史记》善用对比衬托：以霸上、棘门之松弛衬细柳营之严整，以文帝之“不得入”与“改容式车”烘托周亚夫之威。",
    },

    # ===== Unit 6 Poems & Lyrics (5 textbook + 4 extracurricular) =====
    {
        "id": "rp.yin_jiu",
        "poemId": "poem.23",
        "title": "饮酒（其五）",
        "fullTitle": "饮酒（其五）",
        "author": "陶渊明",
        "dynasty": "东晋",
        "source": "第六单元《诗词五首》",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全诗", [
                line("结庐在人境，而无车马喧。", "jié lú zài rén jìng, ér wú chē mǎ xuān", "在喧嚣的尘世里建造房舍，却听不到车马往来的喧闹。"),
                line("问君何能尔？心远地自偏。", "wèn jūn hé néng ěr? xīn yuǎn dì zì piān", "问我怎么能做到这样呢？只要心志远离世俗，居住的地方自然显得偏僻宁静。"),
                line("采菊东篱下，悠然见南山。", "cǎi jú dōng lí xià, yōu rán jiàn nán shān", "在东篱之下采摘菊花，无意间抬头悠然看见南山。"),
                line("山气日夕佳，飞鸟相与还。", "shān qì rì xī jiā, fēi niǎo xiāng yǔ huán", "傍晚山间云气缭绕美妙极了，飞鸟结伴返回山林。"),
                line("此中有真意，欲辨已忘言。", "cǐ zhōng yǒu zhēn yì, yù biàn yǐ wàng yán", "这其中蕴含着人生的真正意趣，想要分辨表达出来，却已忘记该如何言语。"),
            ])
        ],
        "notes": [
            note("结庐", "jié lú", "建造房舍", "重点词"),
            note("尔", "ěr", "如此，这样", "重点词"),
            note("见", "xiàn/jiàn", "无意间看见（教材写作“见”，绝非“现”）", "易错字词"),
            note("日夕", "rì xī", "傍晚", "重点词"),
            note("相与", "xiāng yǔ", "相伴，一起", "重点词"),
            note("欲辨已忘言", "yù biàn yǐ wàng yán", "想要分辨清楚，却已忘了怎样表达", "易错字词"),
        ],
        "themeKeywords": ["心远", "归隐", "悠然", "天人合一"],
        "themeSummary": "写诗人归隐田园后的宁静自得与自然相融，表现不慕名利、淡泊超脱的人生境界。",
        "pitfallChars": ["庐", "喧", "篱", "见", "辨"],
        "typoTraps": [
            trap("采菊东篱下，悠然见南山。", "采菊东篱下，悠然现南山。", "现", "见", "教材原文为“见”而非“现”！“见”表现无意间与南山相遇的闲适自然。"),
            trap("此中有真意，欲辨已忘言。", "此中有真意，欲辩已忘言。", "辩", "辨", "“辨”是分辨、辨析（中间是“刂”），不是争辩的“辩”（中间是“讠”）。"),
        ],
        "classicLines": [
            cl("《饮酒（其五）》中以自问自答揭示内心超脱则身处闹市亦宁静的名句", "问君何能尔？心远地自偏"),
            cl("《饮酒（其五）》中写诗人与自然融为一体、千古传诵的名句", "采菊东篱下，悠然见南山"),
        ],
        "imagery": ["菊", "东篱", "南山", "飞鸟"],
        "appreciation": "平淡中见真醇，“心远地自偏”道破精神自由之秘，“悠然见南山”的“见”字浑然天成。",
    },
    {
        "id": "rp.chun_wang",
        "poemId": "poem.24",
        "title": "春望",
        "fullTitle": "春望",
        "author": "杜甫",
        "dynasty": "唐",
        "source": "第六单元《诗词五首》",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全诗", [
                line("国破山河在，城春草木深。", "guó pò shān hé zài, chéng chūn cǎo mù shēn", "国家破碎只有山河依旧存在，春天来临长安城内却荒草杂木丛生。"),
                line("感时花溅泪，恨别鸟惊心。", "gǎn shí huā jiàn lèi, hèn bié niǎo jīng xīn", "感伤时局见到盛开的花反而落泪，怨恨离别听到鸟鸣也令人心惊。"),
                line("烽火连三月，家书抵万金。", "fēng huǒ lián sān yuè, jiā shū dǐ wàn jīn", "战火连续不断已持续了三个月，一封家信珍贵得抵得上万两黄金。"),
                line("白头搔更短，浑欲不胜簪。", "bái tóu sāo gèng duǎn, hún yù bù shèng zān", "愁苦得抓挠白发愈发稀疏短少，简直连发簪都插不住了。"),
            ])
        ],
        "notes": [
            note("城", "chéng", "指当时被叛军占领的长安城", "重点词"),
            note("烽火", "fēng huǒ", "借指战事", "借代"),
            note("浑", "hún", "简直", "重点词"),
            note("不胜簪", "bù shèng zān", "插不住簪子。胜，承受、禁得起", "易错注音"),
        ],
        "themeKeywords": ["忧国", "伤时", "思家", "沧桑"],
        "themeSummary": "写安史之乱中长安沦陷的荒凉景象，表达诗人深沉的忧国伤时之痛与对家人的强烈思念。",
        "pitfallChars": ["溅", "烽", "抵", "搔", "浑", "胜", "簪"],
        "typoTraps": [
            trap("烽火连三月，家书抵万金。", "峰火连三月，家书底万金。", "峰", "烽", "“烽火”是战争报警的烟火（火字旁），不是山峰的“峰”。"),
            trap("白头搔更短，浑欲不胜簪。", "白头骚更短，浑欲不胜簪。", "骚", "搔", "“搔”是用手抓挠（提手旁），不要写成马字旁的“骚”。"),
        ],
        "classicLines": [
            cl("《春望》中以花鸟反衬诗人感时伤怀、恨别惊心之情的颔联", "感时花溅泪，恨别鸟惊心"),
            cl("《春望》中刻画诗人忧国思家、苍老焦虑形象的尾联", "白头搔更短，浑欲不胜簪"),
        ],
        "imagery": ["草木深", "花鸟", "烽火", "家书"],
        "appreciation": "全诗沉郁顿挫，“破”“深”“溅”“惊”“抵”字字千钧，将家国之痛凝缩于一首五律之中。",
    },
    {
        "id": "rp.yan_men_tai_shou",
        "poemId": "poem.25",
        "title": "雁门太守行",
        "fullTitle": "雁门太守行",
        "author": "李贺",
        "dynasty": "唐",
        "source": "第六单元《诗词五首》",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全诗", [
                line("黑云压城城欲摧，甲光向日金鳞开。", "hēi yún yā chéng chéng yù cuī, jiǎ guāng xiàng rì jīn lín kāi", "敌军如黑云般压城，城墙仿佛要坍塌；将士的铠甲迎着阳光闪烁如金色鱼鳞。"),
                line("角声满天秋色里，塞上燕脂凝夜紫。", "jiǎo shēng mǎn tiān qiū sè lǐ, sài shàng yān zhī níng yè zǐ", "雄壮号角声响彻秋日长空，边塞战场的血迹在寒夜中凝结成深紫。"),
                line("半卷红旗临易水，霜重鼓寒声不起。", "bàn juǎn hóng qí lín yì shuǐ, shuāng zhòng gǔ hán shēng bù qǐ", "夜袭时半卷红旗逼近易水，浓霜沉重战鼓冰冷低沉敲不响亮。"),
                line("报君黄金台上意，提携玉龙为君死。", "bào jūn huáng jīn tái shàng yì, tí xié yù lóng wèi jūn sǐ", "为了报答君王在黄金台上的重用恩情，愿手持宝剑奋战疆场、誓死报国！"),
            ])
        ],
        "notes": [
            note("摧", "cuī", "坍塌、毁坏", "重点词"),
            note("燕脂", "yān zhī", "即胭脂，色深红，形容战场血迹（教材写作“燕”）", "易错字词"),
            note("易水", "yì shuǐ", "河北易县河流，化用荆轲悲壮典故", "典故"),
            note("黄金台", "huáng jīn tái", "燕昭王招揽天下贤士之台", "典故"),
            note("玉龙", "yù lóng", "指宝剑", "典故"),
        ],
        "themeKeywords": ["激战", "悲壮", "忠诚", "报国"],
        "themeSummary": "以浓艳奇诡的色彩描绘边塞激战的壮烈场面，颂扬将士誓死报效朝廷的忠勇精神与英雄气概。",
        "pitfallChars": ["摧", "鳞", "燕", "脂", "凝", "携"],
        "typoTraps": [
            trap("角声满天秋色里，塞上燕脂凝夜紫。", "角声满天秋色里，塞上胭脂凝夜紫。", "胭", "燕", "教材原文写作“燕脂”（读 yān zhī），不要顺手写成月字旁的“胭”。"),
            trap("黑云压城城欲摧，甲光向日金鳞开。", "黑云压城城欲催，甲光向日金鳞开。", "催", "摧", "“摧”是坍塌毁坏（提手旁），不是催促的“催”（单人旁）。"),
        ],
        "classicLines": [
            cl("《雁门太守行》中以黑金对比极写敌军压境与守军严阵以待的首联", "黑云压城城欲摧，甲光向日金鳞开"),
            cl("《雁门太守行》中用典直抒将士誓死报国赤诚之心的尾联", "报君黄金台上意，提携玉龙为君死"),
        ],
        "imagery": ["黑云", "金鳞", "燕脂", "黄金台", "玉龙"],
        "appreciation": "李贺“诗鬼”本色尽显：黑、金、紫、红色彩浓烈交织，视觉听觉双重冲击，悲壮豪迈。",
    },
    {
        "id": "rp.chi_bi",
        "poemId": "poem.26",
        "title": "赤壁",
        "fullTitle": "赤壁",
        "author": "杜牧",
        "dynasty": "唐",
        "source": "第六单元《诗词五首》",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全诗", [
                line("折戟沉沙铁未销，自将磨洗认前朝。", "zhé jǐ chén shā tiě wèi xiāo, zì jiāng mó xǐ rèn qián cháo", "一支折断的铁戟沉埋沙中至今尚未销蚀，我拿起来磨洗一番辨认出是前朝遗物。"),
                line("东风不与周郎便，铜雀春深锁二乔。", "dōng fēng bù yǔ zhōu láng biàn, tóng què chūn shēn suǒ èr qiáo", "如果当年东风不给周瑜以方便，恐怕曹操的铜雀台春深之时早已锁住大乔、小乔。"),
            ])
        ],
        "notes": [
            note("戟", "jǐ", "古代兵器", "易错字词"),
            note("销", "xiāo", "销蚀（教材写作金字旁“销”）", "易错字词"),
            note("将", "jiāng", "拿，取", "古今异义"),
            note("周郎", "zhōu láng", "周瑜，火烧赤壁大败曹军", "典故"),
            note("铜雀", "tóng què", "曹操建于邺城的铜雀台", "典故"),
        ],
        "themeKeywords": ["咏史", "怀古", "机遇", "怀才不遇"],
        "themeSummary": "借赤壁古战场折戟兴感，以小见大假设历史，既感慨机遇对成败的重要，也隐含诗人怀才不遇的抑郁不平。",
        "pitfallChars": ["戟", "销", "磨", "朝", "便", "雀"],
        "typoTraps": [
            trap("折戟沉沙铁未销，自将磨洗认前朝。", "折戟沉沙铁未消，自将磨洗认前朝。", "消", "销", "“销”指金属销蚀，是金字旁“销”，不要写成三点水的“消”。"),
            trap("东风不与周郎便，铜雀春深锁二乔。", "东风不与周朗便，铜雀春深锁二乔。", "朗", "郎", "“周郎”的“郎”是右耳旁，不要写成月字旁的“朗”。"),
        ],
        "classicLines": [
            cl("《赤壁》中以二乔命运折射东吴兴亡、感叹成败关乎机遇的议论句", "东风不与周郎便，铜雀春深锁二乔"),
            cl("《赤壁》中由一件古物引出历史遐思的起笔句", "折戟沉沙铁未销，自将磨洗认前朝"),
        ],
        "imagery": ["折戟", "东风", "铜雀台", "二乔"],
        "appreciation": "短小精悍的咏史绝句，翻案议论角度新奇，以“二乔”之命运以小见大，警策耐读。",
    },
    {
        "id": "rp.yu_jia_ao",
        "poemId": "poem.27",
        "title": "渔家傲（天接云涛连晓雾）",
        "fullTitle": "渔家傲（天接云涛连晓雾）",
        "author": "李清照",
        "dynasty": "宋",
        "source": "第六单元《诗词五首》",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全词", [
                line("天接云涛连晓雾，星河欲转千帆舞。", "tiān jiē yún tāo lián xiǎo wù, xīng hé yù zhuǎn qiān fān wǔ", "天空接连着翻滚的云涛和清晨的薄雾，银河流转仿佛有千帆在风浪中飞舞。"),
                line("仿佛梦魂归帝所，闻天语，殷勤问我归何处。", "fǎng fú mèng hún guī dì suǒ, wén tiān yǔ, yīn qín wèn wǒ guī hé chù", "仿佛我的梦魂飞回了天帝居住的地方，听到天帝声音，情意恳切地问我要归向何处。"),
                line("我报路长嗟日暮，学诗谩有惊人句。", "wǒ bào lù cháng jiē rì mù, xué shī màn yǒu jīng rén jù", "我回答说前路漫长却感叹日已将暮，学写诗文空有惊人佳句却难有知音。"),
                line("九万里风鹏正举。风休住，蓬舟吹取三山去！", "jiǔ wàn lǐ fēng péng zhèng jǔ. fēng xiū zhù, péng zhōu chuī qǔ sān shān qù", "九万里长空大鹏正乘风高飞！风啊不要停歇，快把如飞蓬般的小船吹向海外仙山去吧！"),
            ])
        ],
        "notes": [
            note("星河欲转", "xīng hé yù zhuǎn", "银河流转，指天快亮了", "重点词"),
            note("殷勤", "yīn qín", "情意恳切", "古今异义"),
            note("报", "bào", "回答", "古今异义"),
            note("嗟", "jiē", "叹息，慨叹", "易错字词"),
            note("谩", "màn", "同“漫”，空、徒然（教材写作“谩”）", "通假字"),
            note("蓬舟", "péng zhōu", "如飞蓬般轻快的船", "易错字词"),
            note("三山", "sān shān", "神话中蓬莱、方丈、瀛洲三座仙山", "典故"),
        ],
        "themeKeywords": ["豪放", "苦闷", "追求自由", "鲲鹏之志"],
        "themeSummary": "借奇幻雄浑的梦境抒发作者对现实的苦闷与不满，以及对自由、光明与理想境界的热烈追求（词风豪放浪漫）。",
        "pitfallChars": ["涛", "殷", "勤", "嗟", "谩", "鹏", "蓬"],
        "typoTraps": [
            trap("我报路长嗟日暮，学诗谩有惊人句。", "我报路长嗟日暮，学诗漫有惊人句。", "漫", "谩", "通假字默写铁律：原文照写“谩”（言字旁，同“漫”，空、徒然），不可写作“漫”。"),
            trap("风休住，蓬舟吹取三山去！", "风休住，篷舟吹取三山去！", "篷", "蓬", "“蓬舟”指像飞蓬一样轻快的船（草字头），不是竹字头“船篷”。"),
        ],
        "classicLines": [
            cl("《渔家傲（天接云涛连晓雾）》中想象雄浑、气魄宏大的开篇写景句", "天接云涛连晓雾，星河欲转千帆舞"),
            cl("《渔家傲（天接云涛连晓雾）》中化用《庄子》典故、展现豪迈理想追求的结句", "九万里风鹏正举。风休住，蓬舟吹取三山去！"),
        ],
        "imagery": ["云涛", "星河", "大鹏", "蓬舟", "三山"],
        "appreciation": "李清照婉约之外极具豪放气象之作，梦境奇绝，上片海天苍茫，下片直抒胸臆，“风休住”三字劲健凌云。",
    },
    {
        "id": "rp.huan_xi_sha",
        "poemId": "poem.71",
        "title": "浣溪沙（一曲新词酒一杯）",
        "fullTitle": "浣溪沙（一曲新词酒一杯）",
        "author": "晏殊",
        "dynasty": "北宋",
        "source": "第六单元 · 课外古诗词诵读",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全词", [
                line("一曲新词酒一杯，去年天气旧亭台。夕阳西下几时回？", "yī qǔ xīn cí jiǔ yī bēi, qù nián tiān qì jiù tíng tái. xī yáng xī xià jǐ shí huí", "听一曲新词饮一杯美酒，还是去年的天气和旧日的亭台。西落的太阳何时才能再回来呢？"),
                line("无可奈何花落去，似曾相识燕归来。小园香径独徘徊。", "wú kě nài hé huā luò qù, sì céng xiāng shí yàn guī lái. xiǎo yuán xiāng jìng dú pái huái", "花儿终究无可奈何地凋落了，好似曾经相识的燕子又飞回来了。我独自在落花散香的小园路径上徘徊。"),
            ])
        ],
        "notes": [
            note("浣溪沙", "huàn xī shā", "词牌名，北宋晏殊作品（区别于苏轼《浣溪沙》）", "文学常识"),
            note("夕阳西下几时回", "xī yáng xī xià jǐ shí huí", "叹息时光流逝一去不返", "名句"),
            note("燕归来", "yàn guī lái", "春归的燕子（不可误作“雁”）", "易错字词"),
            note("徘徊", "pái huái", "来回走动", "易错字词"),
        ],
        "themeKeywords": ["惜春", "时光流逝", "哲理", "怅惘"],
        "themeSummary": "借落花归燕、夕阳西下感慨时光飞逝、物是人非，在惋惜伤感之中交织通达欣慰的生活哲理。",
        "pitfallChars": ["奈", "燕", "径", "徘", "徊"],
        "typoTraps": [
            trap("无可奈何花落去，似曾相识燕归来。", "无可奈何花落去，似曾相识雁归来。", "雁", "燕", "晏殊写暮春小园，经典意象是呢喃燕子“燕归来”，不是秋季北南迁徙的大“雁”。"),
            trap("小园香径独徘徊。", "小园香径独徘怀。", "怀", "徊", "“徘徊”二字都是双人旁，不要写成竖心旁的“怀”。"),
        ],
        "classicLines": [
            cl("《浣溪沙（一曲新词酒一杯）》中寓哲理于写景、被誉为“天然奇偶”的千古名联", "无可奈何花落去，似曾相识燕归来"),
        ],
        "imagery": ["夕阳", "落花", "归燕", "香径"],
        "appreciation": "自然流畅、婉转圆润，在看似闲适的饮酒赏春中潜藏对生命流逝与自然轮回的敏锐哲思。",
    },
    {
        "id": "rp.cai_sang_zi",
        "poemId": "poem.72",
        "title": "采桑子（轻舟短棹西湖好）",
        "fullTitle": "采桑子（轻舟短棹西湖好）",
        "author": "欧阳修",
        "dynasty": "北宋",
        "source": "第六单元 · 课外古诗词诵读",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全词", [
                line("轻舟短棹西湖好，绿水逶迤。芳草长堤，隐隐笙歌处处随。", "qīng zhōu duǎn zhào xī hú hǎo, lǜ shuǐ wēi yí. fāng cǎo cháng dī, yǐn yǐn shēng gē chù chù suí", "划着轻快小船短桨游览颍州西湖真美好，碧绿的湖水蜿蜒绵长。长堤上芳草青青，隐隐约约的笙歌声处处相随。"),
                line("无风水面琉璃滑，不觉船移。微动涟漪，惊起沙禽掠岸飞。", "wú fēng shuǐ miàn liú lí huá, bù jué chuán yí. wēi dòng lián yī, jīng qǐ shā qín lüè àn fēi", "没有风时水面像琉璃一样光滑澄碧，几乎感觉不到船在移动。微微荡开的波纹，惊起沙滩上的水鸟贴着湖岸飞去。"),
            ])
        ],
        "notes": [
            note("棹", "zhào", "桨", "易错注音"),
            note("逶迤", "wēi yí", "蜿蜒曲折绵延的样子", "易错字词"),
            note("琉璃", "liú lí", "光滑细腻的釉料，喻指水面平静澄碧", "易错字词"),
            note("涟漪", "lián yī", "细小的波纹", "易错字词"),
        ],
        "themeKeywords": ["西湖春景", "动静相生", "恬淡", "惬意"],
        "themeSummary": "描摹颍州西湖春水如镜、沙禽惊飞的绝美风光，抒发词人恬淡安适、惬意陶醉的情怀。",
        "pitfallChars": ["棹", "逶", "迤", "堤", "琉", "璃", "涟", "漪", "掠"],
        "typoTraps": [
            trap("轻舟短棹西湖好，绿水逶迤。", "轻舟短悼西湖好，绿水逶迤。", "悼", "棹", "“棹”（zhào）是船桨，用木字旁；竖心旁“悼”是哀悼。"),
            trap("微动涟漪，惊起沙禽掠岸飞。", "微动莲漪，惊起沙禽掠岸飞。", "莲", "涟", "“涟漪”指细小的波纹，两个字都是三点水旁。"),
        ],
        "classicLines": [
            cl("《采桑子（轻舟短棹西湖好）》中写无风水面光滑澄碧、以动衬静的妙句", "无风水面琉璃滑，不觉船移"),
            cl("《采桑子》下片以细微水波惊飞沙鸟、极具生趣的句子", "微动涟漪，惊起沙禽掠岸飞"),
        ],
        "imagery": ["轻舟", "琉璃水面", "涟漪", "沙禽"],
        "appreciation": "欧阳修《采桑子》十首之首，观察入微，视听触兼备，“琉璃滑”与“沙禽掠岸飞”动静相生，清新隽永。",
    },
    {
        "id": "rp.xiang_jian_huan",
        "poemId": "poem.73",
        "title": "相见欢（金陵城上西楼）",
        "fullTitle": "相见欢（金陵城上西楼）",
        "author": "朱敦儒",
        "dynasty": "宋",
        "source": "第六单元 · 课外古诗词诵读",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全词", [
                line("金陵城上西楼，倚清秋。万里夕阳垂地大江流。", "jīn líng chéng shàng xī lóu, yǐ qīng qiū. wàn lǐ xī yáng chuí dì dà jiāng liú", "登上金陵城上的西楼，在清冷的秋色中凭栏远望。万里原野上夕阳低垂大地，长江滚滚东流。"),
                line("中原乱，簪缨散，几时收？试倩悲风吹泪过扬州。", "zhōng yuán luàn, zān yīng sàn, jǐ shí shōu? shì qiàn bēi fēng chuī lèi guò yáng zhōu", "中原战乱沦陷，达官显贵四散逃亡，大好河山何时才能收复？试着请这悲凉的秋风把我的眼泪吹过长江，送到战火前线的扬州吧！"),
            ])
        ],
        "notes": [
            note("金陵", "jīn líng", "今江苏南京", "地名"),
            note("簪缨", "zān yīng", "代指达官显贵（古代贵族帽饰）", "借代/易错字"),
            note("倩", "qìng", "请人代自己做（教材明注读 qìng）", "易错注音"),
            note("扬州", "yáng zhōu", "今属江苏，当时为抗金前线", "地名"),
        ],
        "themeKeywords": ["国破家亡", "忧国忧民", "悲愤", "收复失地"],
        "themeSummary": "面对北宋灭亡、中原沦丧，抒发痛斥达官逃散、忧心收复无期与渴望恢复故土的悲壮爱国情怀。",
        "pitfallChars": ["倚", "垂", "簪", "缨", "倩"],
        "typoTraps": [
            trap("中原乱，簪缨散，几时收？试倩悲风吹泪过扬州。", "中原乱，簪缨散，几时收？试请悲风吹泪过扬州。", "请", "倩", "词中原文是“试倩悲风”（单人旁，教材注音 qìng），不是“请”。"),
            trap("万里夕阳垂地大江流。", "万里夕阳陲地大江流。", "陲", "垂", "“垂地”是低垂到地平线，不是边陲的“陲”。"),
        ],
        "classicLines": [
            cl("《相见欢（金陵城上西楼）》中苍凉雄阔、视野宏大的上片写景句", "万里夕阳垂地大江流"),
            cl("《相见欢》中奇思独运、乞求西风吹泪过江的悲慨点睛句", "试倩悲风吹泪过扬州"),
        ],
        "imagery": ["西楼", "清秋", "夕阳", "大江", "悲风"],
        "appreciation": "上片视野苍凉沉郁，下片高亢激越，“乱”“散”二字直刺现实，“试倩”句更是千古绝唱。",
    },
    {
        "id": "rp.ru_meng_ling",
        "poemId": "poem.74",
        "title": "如梦令（常记溪亭日暮）",
        "fullTitle": "如梦令（常记溪亭日暮）",
        "author": "李清照",
        "dynasty": "宋",
        "source": "第六单元 · 课外古诗词诵读",
        "category": "poem",
        "requirement": "recite_and_dictate",
        "requirementLabel": "背诵并默写",
        "totalSegments": 1,
        "segments": [
            seg(1, "全词", [
                line("常记溪亭日暮，沉醉不知归路。", "cháng jì xī tíng rì mù, chén zuì bù zhī guī lù", "时常记起曾在溪边亭子游玩到日暮黄昏，沉醉在美景美酒中忘了回去的路。"),
                line("兴尽晚回舟，误入藕花深处。", "xìng jìn wǎn huí zhōu, wù rù ǒu huā shēn chù", "游兴满足后傍晚划船返回，不小心闯进了荷花深处。"),
                line("争渡，争渡，惊起一滩鸥鹭。", "zhēng dù, zhēng dù, jīng qǐ yī tān ōu lù", "奋力划呀，奋力划出去，却惊飞了满沙滩的鸥鹭！"),
            ])
        ],
        "notes": [
            note("溪亭", "xī tíng", "溪边的亭子", "重点词"),
            note("藕花", "ǒu huā", "荷花", "意象"),
            note("争渡", "zhēng dù", "奋力把船划出去", "古今异义"),
            note("鸥鹭", "ōu lù", "水鸟名，鸥与鹭", "易错字词"),
        ],
        "themeKeywords": ["少女游兴", "欢快", "生活情趣", "误入藕花"],
        "themeSummary": "追忆早年郊游泛舟、沉醉晚归、误入藕花深处惊起鸥鹭的趣事，洋溢着欢快明朗的生活气息。",
        "pitfallChars": ["暮", "藕", "渡", "滩", "鸥", "鹭"],
        "typoTraps": [
            trap("争渡，争渡，惊起一滩鸥鹭。", "争度，争度，惊起一滩鸥鹭。", "度", "渡", "“争渡”指奋力划船渡出，用三点水“渡”，不是“度过”的“度”。"),
            trap("兴尽晚回舟，误入藕花深处。", "兴尽晚回舟，误入耦花深处。", "耦", "藕", "“藕花”指荷花，是草字头的“藕”，不是耒字旁的“耦”。"),
        ],
        "classicLines": [
            cl("《如梦令（常记溪亭日暮）》中充满动感与欢快情趣的结尾句", "争渡，争渡，惊起一滩鸥鹭"),
        ],
        "imagery": ["溪亭", "藕花", "鸥鹭"],
        "appreciation": "仅三十三字却一波三折，“误入”生趣，“争渡”叠咏急促，“惊起一滩鸥鹭”收尾如画龙点睛。",
    },
]

assert len(PASSAGES) == 27, f"Expected 27 passages, got {len(PASSAGES)}"
assert sum(1 for p in PASSAGES if p["category"] == "poem") == 18
assert sum(1 for p in PASSAGES if p["category"] == "prose") == 9

# ---------------------------------------------------------------------------
# 2. Units 4-5 读读写写 (9 lessons, 137 words verified from calligraphy PNGs)
# ---------------------------------------------------------------------------
def w(word, pinyin):
    return {"word": word, "pinyin": pinyin}

WORDLISTS = [
    {
        "unitLabel": "第四单元",
        "lessonTitle": "14 背影",
        "words": [
            w("迂", "yū"), w("拭", "shì"), w("搀", "chān"), w("交卸", "jiāo xiè"),
            w("狼藉", "láng jí"), w("簌簌", "sù sù"), w("赋闲", "fù xián"), w("游逛", "yóu guàng"),
            w("踌躇", "chóu chú"), w("马褂", "mǎ guà"), w("蹒跚", "pán shān"), w("颓唐", "tuí táng"),
            w("琐屑", "suǒ xiè"), w("触目伤怀", "chù mù shāng huái"),
        ],
    },
    {
        "unitLabel": "第四单元",
        "lessonTitle": "15 白杨礼赞",
        "words": [
            w("开垦", "kāi kěn"), w("主宰", "zhǔ zǎi"), w("倦怠", "juàn dài"), w("丫枝", "yā zhī"),
            w("倔强", "jué jiàng"), w("婆娑", "pó suō"), w("虬枝", "qiú zhī"), w("伟岸", "wěi àn"),
            w("傲然", "ào rán"), w("宛然", "wǎn rán"), w("秀颀", "xiù qí"), w("鄙视", "bǐ shì"),
            w("妙手偶得", "miào shǒu ǒu dé"), w("坦荡如砥", "tǎn dàng rú dǐ"), w("潜滋暗长", "qián zī àn zhǎng"),
            w("恹恹欲睡", "yān yān yù shuì"), w("旁逸斜出", "páng yì xié chū"), w("不折不挠", "bù zhé bù náo"),
        ],
    },
    {
        "unitLabel": "第四单元",
        "lessonTitle": "16* 散文二篇",
        "words": [
            w("兴味", "xìng wèi"), w("洗涤", "xǐ dí"), w("卑微", "bēi wēi"), w("牛犊", "niú dú"),
            w("茸毛", "róng máo"), w("消逝", "xiāo shì"), w("繁殖", "fán zhí"), w("凋谢", "diāo xiè"),
            w("遏制", "è zhì"), w("濒临", "bīn lín"), w("深渊", "shēn yuān"), w("星辰", "xīng chén"),
        ],
    },
    {
        "unitLabel": "第四单元",
        "lessonTitle": "17* 昆明的雨",
        "words": [
            w("乍", "zhà"), w("辟邪", "bì xié"), w("鲜腴", "xiān yú"), w("篱笆", "lí ba"),
            w("格调", "gé diào"), w("吆喝", "yāo he"), w("暮年", "mù nián"), w("情味", "qíng wèi"),
            w("苔痕", "tái hén"), w("密匝匝", "mì zā zā"), w("连绵不断", "lián mián bù duàn"), w("张目结舌", "zhāng mù jié shé"),
        ],
    },
    {
        "unitLabel": "第五单元",
        "lessonTitle": "18 中国石拱桥",
        "words": [
            w("雄跨", "xióng kuà"), w("记载", "jì zǎi"), w("残损", "cán sǔn"), w("古朴", "gǔ pǔ"),
            w("桥墩", "qiáo dūn"), w("推崇", "tuī chóng"), w("侵略", "qīn lüè"), w("序幕", "xù mù"),
            w("巧妙绝伦", "qiǎo miào jué lún"), w("交头接耳", "jiāo tóu jiē ěr"), w("惟妙惟肖", "wéi miào wéi xiào"), w("独一无二", "dú yī wú èr"),
        ],
    },
    {
        "unitLabel": "第五单元",
        "lessonTitle": "19 苏州园林",
        "words": [
            w("竿", "gān"), w("映衬", "yìng chèn"), w("败笔", "bài bǐ"), w("丘壑", "qiū hè"),
            w("雷同", "léi tóng"), w("嶙峋", "lín xún"), w("依傍", "yī bàng"), w("蔓延", "màn yán"),
            w("蔷薇", "qiáng wēi"), w("芭蕉", "bā jiāo"), w("雕镂", "diāo lòu"), w("斟酌", "zhēn zhuó"),
            w("明艳", "míng yàn"), w("因地制宜", "yīn dì zhì yí"), w("自出心裁", "zì chū xīn cái"),
            w("重峦叠嶂", "chóng luán dié zhàng"), w("俯仰生姿", "fǔ yǎng shēng zī"),
        ],
    },
    {
        "unitLabel": "第五单元",
        "lessonTitle": "20* 人民英雄永垂不朽",
        "words": [
            w("瞻仰", "zhān yǎng"), w("橘黄", "jú huáng"), w("上溯", "shàng sù"), w("销毁", "xiāo huǐ"),
            w("挑衅", "tiǎo xìn"), w("旌旗", "jīng qí"), w("峻峭", "jùn qiào"), w("天堑", "tiān qiàn"),
            w("永垂不朽", "yǒng chuí bù xiǔ"), w("顶天立地", "dǐng tiān lì dì"), w("慷慨激昂", "kāng kǎi jī áng"),
        ],
    },
    {
        "unitLabel": "第五单元",
        "lessonTitle": "21* 蝉",
        "words": [
            w("轧", "yà"), w("鳍", "qí"), w("暴晒", "bào shài"), w("隧道", "suì dào"),
            w("恶劣", "è liè"), w("倒悬", "dào xuán"), w("折皱", "zhé zhòu"), w("纤维", "xiān wéi"),
            w("防御", "fáng yù"), w("顾忌", "gù jì"), w("联结", "lián jié"), w("跳蚤", "tiào zao"),
            w("车辙", "chē zhé"), w("黏土", "nián tǔ"), w("寻觅", "xún mì"), w("喧嚣", "xuān xiāo"),
            w("欢愉", "huān yú"), w("懒洋洋", "lǎn yáng yáng"), w("不怀好意", "bù huái hǎo yì"), w("无动于衷", "wú dòng yú zhōng"),
        ],
    },
    {
        "unitLabel": "第五单元",
        "lessonTitle": "22* 梦回繁华",
        "words": [
            w("绢", "juàn"), w("驮", "tuó"), w("檀", "tán"), w("冗", "rǒng"),
            w("翰林", "hàn lín"), w("题跋", "tí bá"), w("擅长", "shàn cháng"), w("城郭", "chéng guō"),
            w("考订", "kǎo dìng"), w("田畴", "tián chóu"), w("岔道", "chà dào"), w("簇拥", "cù yōng"),
            w("踏青", "tà qīng"), w("行旅", "xíng lǚ"), w("宏敞", "hóng chǎng"), w("摄取", "shè qǔ"),
            w("遒劲", "qiú jìng"), w("春寒料峭", "chūn hán liào qiào"), w("长途跋涉", "cháng tú bá shè"),
            w("摩肩接踵", "mó jiān jiē zhǒng"), w("络绎不绝", "luò yì bù jué"),
        ],
    },
]
total_words = sum(len(g["words"]) for g in WORDLISTS)
assert len(WORDLISTS) == 9 and total_words == 137, f"Wordlists mismatch: {len(WORDLISTS)} / {total_words}"

# ---------------------------------------------------------------------------
# 3. 20-Day Deduplicated Schedule (2026-12-29 .. 2027-01-17)
# ---------------------------------------------------------------------------
def task(passage_id=None, wordlist_ref=None, from_seg=None, to_seg=None, modes=None, optional_orig=None):
    obj = {"requiredModes": modes or ["recite", "dictate"]}
    if passage_id:
        obj["passageId"] = passage_id
    if wordlist_ref:
        obj["wordlistRef"] = wordlist_ref
    if from_seg is not None:
        obj["fromSegment"] = from_seg
    if to_seg is not None:
        obj["toSegment"] = to_seg
    if optional_orig is not None:
        obj["isOptionalOriginal"] = optional_orig
    return obj


RAW_DAYS = [
    ("诗歌：《野望》、《黄鹤楼》  ", [task("rp.ye_wang"), task("rp.huang_he_lou")]),
    ("诗歌：《使至塞上》、《渡荆门送别》", [task("rp.shi_zhi_sai_shang"), task("rp.du_jing_men")]),
    ("诗歌：《钱塘湖春行》、《庭中有奇树》", [task("rp.qian_tang_hu"), task("rp.ting_zhong_you_qi_shu")]),
    ("诗歌：《龟虽寿》、《赠从弟》", [task("rp.gui_sui_shou"), task("rp.zeng_cong_di")]),
    ("诗歌：《梁甫行》、文言文：《三峡》原文", [task("rp.liang_fu_xing"), task("rp.san_xia", modes=["recite", "dictate"])]),
    ("文言文：《三峡》课下注释和情感主旨", [task("rp.san_xia", modes=["notes", "theme"])]),
    ("文言文：《答谢中书书》原文、课下注释、情感主旨", [task("rp.da_xie_zhong_shu", modes=["recite", "dictate", "notes", "theme"])]),
    ("文言文：《记承天寺夜游》原文、课下注释、情感主旨", [task("rp.ji_cheng_tian_si", modes=["recite", "dictate", "notes", "theme"])]),
    ("文言文：《与朱元思书》原文", [task("rp.yu_zhu_yuan_si_shu", modes=["recite", "dictate"])]),
    ("文言文：《与朱元思书》课下注释、情感主旨", [task("rp.yu_zhu_yuan_si_shu", modes=["notes", "theme"])]),
    ("文言文：《得道多助》原文、课下注释、情感主旨", [task("rp.de_dao_duo_zhu", modes=["recite", "dictate", "notes", "theme"])]),
    ("文言文：《富贵不能淫》原文、课下注释、情感主旨", [task("rp.fu_gui_bu_neng_yin", modes=["recite", "dictate", "notes", "theme"])]),
    ("文言文：《生于忧患，死于安乐》原文、课下注释、情感主旨", [task("rp.sheng_yu_you_huan", modes=["recite", "dictate", "notes", "theme"])]),
    ("文言文：《愚公移山》1、2段原文、注释", [task("rp.yu_gong_yi_shan", from_seg=1, to_seg=2, modes=["recite", "dictate", "notes"])]),
    ("文言文：《愚公移山》3、4段原文、注释、全文主旨情感", [task("rp.yu_gong_yi_shan", from_seg=3, to_seg=4, modes=["recite", "dictate", "notes", "theme"])]),
    ("文言文：《周亚夫军细柳》课下注释、情感主旨", [task("rp.zhou_ya_fu", modes=["notes", "theme"], optional_orig=True)]),
    ("诗歌：《饮酒》、《春望》", [task("rp.yin_jiu"), task("rp.chun_wang")]),
    ("诗歌：《雁门太守行》、《赤壁》《渔家傲》、《浣溪沙》", [task("rp.yan_men_tai_shou"), task("rp.chi_bi"), task("rp.yu_jia_ao"), task("rp.huan_xi_sha")]),
    ("诗歌：《采桑子》、《相见欢》、《如梦令》", [task("rp.cai_sang_zi"), task("rp.xiang_jian_huan"), task("rp.ru_meng_ling")]),
    ("第四、五单元课后词语听写", [task(wordlist_ref="wordlist_4_5", modes=["dictate"])]),
]

TITLE_ALIAS = {
    "赠从弟": "rp.zeng_cong_di",
    "得道多助": "rp.de_dao_duo_zhu",
    "饮酒": "rp.yin_jiu",
    "渔家傲": "rp.yu_jia_ao",
    "浣溪沙": "rp.huan_xi_sha",
    "采桑子": "rp.cai_sang_zi",
    "相见欢": "rp.xiang_jian_huan",
    "如梦令": "rp.ru_meng_ling",
}
for p in PASSAGES:
    TITLE_ALIAS[p["title"]] = p["id"]

start_date = date(2026, 12, 29)
PLAN = []
seen_passage_ids = set()
for idx, (src_text, tasks) in enumerate(RAW_DAYS, start=1):
    # Regex-verify every 《...》 title in sourceText (handles Day 18 missing dunhao!)
    book_titles = re.findall(r"《([^》]+)》", src_text)
    task_pids = [t["passageId"] for t in tasks if "passageId" in t]
    for bt in book_titles:
        assert bt in TITLE_ALIAS, f"Unmapped title 《{bt}》 on Day {idx}"
        assert TITLE_ALIAS[bt] in task_pids, f"Day {idx} missing task for 《{bt}》"
    seen_passage_ids.update(task_pids)
    PLAN.append({
        "dayIndex": idx,
        "defaultDate": (start_date + timedelta(days=idx - 1)).isoformat(),
        "sourceText": src_text,
        "tasks": tasks,
    })

assert len(PLAN) == 20
assert len(seen_passage_ids) == 27, f"Expected 27 unique passages in plan, got {len(seen_passage_ids)}"
assert PLAN[0]["defaultDate"] == "2026-12-29" and PLAN[-1]["defaultDate"] == "2027-01-17"

# ---------------------------------------------------------------------------
# 4. Sync poem_replacements (indices 15..27 -> poem.16..poem.28) & extra_poems (61..74)
# ---------------------------------------------------------------------------
def passage_to_poem_dict(p):
    all_lines = [ln for s in p["segments"] for ln in s["lines"]]
    sep = "\n" if p["category"] == "poem" else "\n"
    return {
        "title": p["title"],
        "author": p["author"],
        "dynasty": p["dynasty"],
        "lines": sep.join(ln["text"] for ln in all_lines),
        "pinyin": sep.join(ln["pinyin"] for ln in all_lines),
        "translation": sep.join(ln["translation"] for ln in all_lines),
        "appreciation": p["appreciation"],
        "imagery": p["imagery"],
    }

# Exact existing indices in build_content_pack.py POEMS (0-based):
REPLACEMENT_MAP = {
    "15": "rp.huang_he_lou",
    "16": "rp.shi_zhi_sai_shang",
    "17": "rp.du_jing_men",
    "18": "rp.qian_tang_hu",
    "19": "rp.san_xia",
    "20": "rp.da_xie_zhong_shu",
    "21": "rp.ji_cheng_tian_si",
    "22": "rp.yin_jiu",
    "23": "rp.chun_wang",
    "24": "rp.yan_men_tai_shou",
    "25": "rp.chi_bi",
    "26": "rp.yu_jia_ao",
    "27": "rp.sheng_yu_you_huan",
}
BY_ID = {p["id"]: p for p in PASSAGES}
POEM_REPLACEMENTS = {k: passage_to_poem_dict(BY_ID[pid]) for k, pid in REPLACEMENT_MAP.items()}

EXTRA_ORDER = [
    "rp.ye_wang", "rp.ting_zhong_you_qi_shu", "rp.gui_sui_shou", "rp.zeng_cong_di",
    "rp.liang_fu_xing", "rp.yu_zhu_yuan_si_shu", "rp.de_dao_duo_zhu", "rp.fu_gui_bu_neng_yin",
    "rp.yu_gong_yi_shan", "rp.zhou_ya_fu", "rp.huan_xi_sha", "rp.cai_sang_zi",
    "rp.xiang_jian_huan", "rp.ru_meng_ling",
]
EXTRA_POEMS = [passage_to_poem_dict(BY_ID[pid]) for pid in EXTRA_ORDER]
for i, pid in enumerate(EXTRA_ORDER, start=61):
    assert BY_ID[pid]["poemId"] == f"poem.{i}", f"Expected {pid} -> poem.{i}, got {BY_ID[pid]['poemId']}"

# ---------------------------------------------------------------------------
# 5. Curriculum: Unit, 4 KPs, 2 Chapters, 4 Study Guides, 4 Flashcards
# ---------------------------------------------------------------------------
UNITS = [
    {
        "id": "chi.u.g8a_recitation",
        "subject_id": "chinese",
        "domain_id": "chi.reading",
        "title": "八上期末古诗文背诵与默写",
        "grade": "八年级",
        "semester": "上学期",
        "sort": 25,
    }
]

KNOWLEDGE_POINTS = [
    {
        "id": "chi.kp.g8a_poems",
        "subject_id": "chinese",
        "domain_id": "chi.reading",
        "unit_id": "chi.u.g8a_recitation",
        "code": "YW-3.2",
        "title": "八上山水田园诗歌（第三单元）",
        "standard_ref": "统编语文八上第三单元《唐诗五首》及课外古诗词诵读（9首）",
        "literacy_tags": "文化自信,语言运用,审美创造",
        "content_requirement": "准确背诵并默写《野望》《黄鹤楼》《使至塞上》《渡荆门送别》《钱塘湖春行》及4首课外古诗",
        "academic_requirement": "默写零错字，辨析《龟虽寿》腾蛇、《钱塘湖春行》绿杨阴、《黄鹤楼》萋萋等教材正字",
        "difficulty": 2,
        "grade_band": "八上",
        "sort": 20,
    },
    {
        "id": "chi.kp.g8a_lyric",
        "subject_id": "chinese",
        "domain_id": "chi.reading",
        "unit_id": "chi.u.g8a_recitation",
        "code": "YW-3.3",
        "title": "八上言志诗词（第六单元及课外词）",
        "standard_ref": "统编语文八上第六单元《诗词五首》及课外古诗词诵读（9首）",
        "literacy_tags": "文化自信,语言运用,审美创造",
        "content_requirement": "背诵默写《饮酒》《春望》《雁门太守行》《赤壁》《渔家傲》及晏殊/欧阳修/朱敦儒/李清照4首词",
        "academic_requirement": "准确区分同名/同词牌作者首句，消灭燕脂/未销/谩有/蓬舟/试倩等高频错字",
        "difficulty": 3,
        "grade_band": "八上",
        "sort": 21,
    },
    {
        "id": "chi.kp.g8a_prose_notes",
        "subject_id": "chinese",
        "domain_id": "chi.reading",
        "unit_id": "chi.u.g8a_recitation",
        "code": "YW-3.4",
        "title": "八上文言课下注释与主旨专项",
        "standard_ref": "统编语文八上第三、六单元9篇文言文课下注释、通假字与情感主旨",
        "literacy_tags": "思维能力,文化自信,语言运用",
        "content_requirement": "掌握9篇文言文全文背默（《周亚夫军细柳》原文选做）、核心实词释义与主旨情感",
        "academic_requirement": "牢记通假字“原文照写”铁律，掌握“反→返”“阙→缺”“曾/衡/拂”等高频通假与易错注音",
        "difficulty": 4,
        "grade_band": "八上",
        "sort": 22,
    },
    {
        "id": "chi.kp.g8a_words",
        "subject_id": "chinese",
        "domain_id": "chi.reading",
        "unit_id": "chi.u.g8a_recitation",
        "code": "YW-3.5",
        "title": "八上第四、五单元字词听写",
        "standard_ref": "统编语文八上第四、五单元9课课后“读读写写”（137词）",
        "literacy_tags": "语言运用,文化自信",
        "content_requirement": "掌握《背影》至《梦回繁华》共9课137个重点字词的音、形、义",
        "academic_requirement": "听写准确无错别字，区分倔强/虬枝/濒临/惟妙惟肖/摩肩接踵/络绎不绝等易错字形注音",
        "difficulty": 2,
        "grade_band": "八上",
        "sort": 23,
    },
]

TEXTBOOK_CHAPTERS = [
    {
        "id": "chi.tongbian.g8u3_recitation",
        "edition_id": "chi.tongbian",
        "grade": "八年级",
        "semester": "上学期",
        "chapter_no": "第三/六单元（期末背诵）",
        "title": "八上古诗文 27 篇背诵默写与注释",
        "sort": 6,
        "kp_ids": ["chi.kp.g8a_poems", "chi.kp.g8a_lyric", "chi.kp.g8a_prose_notes"],
    },
    {
        "id": "chi.tongbian.g8u45_words",
        "edition_id": "chi.tongbian",
        "grade": "八年级",
        "semester": "上学期",
        "chapter_no": "第四、五单元（字词听写）",
        "title": "散文与说明文课后读读写写",
        "sort": 7,
        "kp_ids": ["chi.kp.g8a_words"],
    },
]

RESOURCES = [
    {
        "id": "res.chi.g8r.poems",
        "kp_id": "chi.kp.g8a_poems",
        "type": "guide",
        "title": "第三单元及课外古诗 9 首默写通关指南",
        "payload": {
            "summary": "涵盖《唐诗五首》与《庭中有奇树》《龟虽寿》《赠从弟（其二）》《梁甫行》，核心考查名句理解性默写、教材正字与作者出处防混淆。",
            "formula": "三曹与刘桢：曹操《龟虽寿》 | 曹植《梁甫行》 | 刘桢《赠从弟（其二）》 | 《古诗十九首》无名氏《庭中有奇树》",
            "keyPoints": [
                "《黄鹤楼》必背颔联“晴川历历汉阳树，芳草萋萋鹦鹉洲”。",
                "《龟虽寿》教材正字为“腾蛇乘雾”，非“螣蛇”；《钱塘湖春行》为“绿杨阴里白沙堤”，非“荫”。",
                "《使至塞上》“征蓬”为草字头、“候骑”中间有一竖；《梁甫行》“妻子象禽兽”用无单人旁“象”。",
            ],
            "sections": [
                {"heading": "高频易错字形速记", "body": "徙倚（彳）、落晖（日）、萋萋（艹）、啄春泥（口）、绿杨阴（阝）、老骥伏枥（马/木）、惨凄（冫）、罹凝寒（罒）、萧条（艹）。"},
            ],
            "table": {
                "headers": ["篇名", "作者", "易错字", "必考名句"],
                "rows": [
                    ["野望", "王绩", "徙倚/落晖", "相顾无相识，长歌怀采薇"],
                    ["黄鹤楼", "崔颢", "萋萋/鹦鹉洲", "晴川历历汉阳树，芳草萋萋鹦鹉洲"],
                    ["使至塞上", "王维", "征蓬/候骑", "大漠孤烟直，长河落日圆"],
                    ["龟虽寿", "曹操", "腾蛇/老骥", "老骥伏枥，志在千里"],
                ],
            },
            "example": "《钱塘湖春行》中“几处早莺争暖树，谁家新燕啄春泥”抓住鸟类动态体现初春生机。",
            "pitfall": "《庭中有奇树》出自东汉《古诗十九首》（无名氏），切勿误记为曹操或曹植所作。",
            "memoryTip": "背诗先抓“景—情”线索，默写严守教材正字（腾蛇、绿杨阴、华滋、象禽兽）。",
        },
    },
    {
        "id": "res.chi.g8r.lyric",
        "kp_id": "chi.kp.g8a_lyric",
        "type": "guide",
        "title": "第六单元诗词五首及课外词 4 首通关指南",
        "payload": {
            "summary": "涵盖《饮酒（其五）》《春望》《雁门太守行》《赤壁》《渔家傲》及晏殊、欧阳修、朱敦儒、李清照 4 首词，重点消灭同音字、通假字和词牌作者混淆。",
            "formula": "词牌防混：《渔家傲》（天接云涛）李清照 ≠ 范仲淹《渔家傲·秋思》 | 《浣溪沙》晏殊 | 《采桑子》欧阳修 | 《相见欢》朱敦儒",
            "keyPoints": [
                "《饮酒（其五）》“悠然见南山”“欲辨已忘言”；《赤壁》“铁未销”（金字旁）。",
                "《雁门太守行》“塞上燕脂凝夜紫”（写作燕脂，读 yān zhī）。",
                "《渔家傲》“学诗谩有惊人句”（谩，同漫）、“蓬舟吹取三山去”（草字头蓬）。",
                "《相见欢》“试倩悲风吹泪过扬州”（教材明注倩读 qìng）。",
            ],
            "sections": [
                {"heading": "名家两首李清照对比", "body": "《渔家傲（天接云涛）》为李清照豪放记梦之作；《如梦令（常记溪亭日暮）》追忆少女泛舟游兴，词风欢快明朗。"},
            ],
            "table": {
                "headers": ["篇名/词牌", "作者", "核心意象", "高频陷阱"],
                "rows": [
                    ["饮酒（其五）", "陶渊明", "菊/南山", "见≠现，辨≠辩"],
                    ["赤壁", "杜牧", "折戟/东风", "销≠消，郎≠朗"],
                    ["渔家傲", "李清照", "云涛/大鹏", "谩≠漫，蓬≠篷"],
                    ["浣溪沙", "晏殊", "落花/归燕", "燕≠雁"],
                ],
            },
            "example": "晏殊《浣溪沙》“无可奈何花落去，似曾相识燕归来”兼具伤感与通达哲理。",
            "pitfall": "默写《相见欢》“试倩悲风吹泪过扬州”不可写作“试请”，且注意注音 qìng。",
            "memoryTip": "李清照一豪放（渔家傲）一轻快（如梦令），晏殊小园看燕归，欧阳修泛舟琉璃滑。",
        },
    },
    {
        "id": "res.chi.g8r.prose_notes",
        "kp_id": "chi.kp.g8a_prose_notes",
        "type": "guide",
        "title": "八上 9 篇文言文课下注释、通假字与主旨速查",
        "payload": {
            "summary": "系统归纳第三、六单元 9 篇文言文的通假字、易错注音、词类活用与情感主旨，并给出《愚公移山》分段复习法。",
            "formula": "通假字默写铁律：原文照写，绝不替换成现代本字！（阙/转/反/畔/女/曾/衡/拂/惠/亡/陇/被/式）",
            "keyPoints": [
                "跨篇同字“反→返”：《与朱元思书》“窥谷忘反”与《愚公移山》“始一反焉”。",
                "《生于忧患》通假三连杀：曾→增、衡→横、拂（bì）→弼。",
                "《周亚夫军细柳》被（pī）甲、改容式（同轼）车、彀（gòu）弓弩、曩（nǎng）者。",
            ],
            "sections": [
                {"heading": "易错注音必背清单", "body": "绝巘（yǎn）、沿溯（sù）、属引（zhǔ）、与其奇者（yù）、藻荇（xìng）、缥碧（piǎo）、千转（zhuàn）、鸢飞戾天（lì）、傅说（yuè）、空乏（kòng）、荷担（hè）、始龀（chèn）、厝（cuò）。"},
            ],
            "table": {
                "headers": ["篇目", "通假字", "本字/读音", "原句"],
                "rows": [
                    ["三峡", "阙", "缺（quē）", "略无阙处"],
                    ["与朱元思书", "转/反", "啭/返", "千转不穷 / 窥谷忘反"],
                    ["生于忧患", "曾/衡/拂", "增/横/弼（bì）", "曾益 / 衡于虑 / 法家拂士"],
                    ["愚公移山", "反/惠/亡/陇", "返/慧/无/垄", "始一反焉 / 汝之不惠"],
                    ["周亚夫军细柳", "被/式", "披（pī）/轼", "军士吏被甲 / 改容式车"],
                ],
            },
            "example": "《记承天寺夜游》“闲人”蕴含贬谪悲凉、人生感慨、赏月欣喜与漫步悠闲四层心境。",
            "pitfall": "在理解性默写中把通假字写成现代本字（如把“亲戚畔之”写成“叛”）会直接扣分。",
            "memoryTip": "背文言文抓住“通假原字 + 一词多义 + 情感关键词”三把钥匙。",
        },
    },
    {
        "id": "res.chi.g8r.words",
        "kp_id": "chi.kp.g8a_words",
        "type": "guide",
        "title": "第四、五单元 9 课「读读写写」137 词听写攻略",
        "payload": {
            "summary": "覆盖第四单元《背影》《白杨礼赞》《散文二篇》《昆明的雨》及第五单元《中国石拱桥》《苏州园林》《人民英雄永垂不朽》《蝉》《梦回繁华》全部 137 个核验词条。",
            "formula": "听写闭环：TTS 慢速播报（2 遍）→ 纸笔/键盘核对 → 错词入炼金室 → 次日重播毕业",
            "keyPoints": [
                "高频多音与易读错：倔强（jué jiàng）、虬枝（qiú）、秀颀（qí）、鲜腴（yú）、记载（jì zǎi）、惟妙惟肖（xiào）、轧（yà）、遒劲（qiú jìng）。",
                "高频易写错：狼藉、踌躇、蹒跚、坦荡如砥、濒临、密匝匝、丘壑、嶙峋、雕镂、斟酌、挑衅、天堑、车辙、喧嚣、摩肩接踵、络绎不绝。",
            ],
            "sections": [
                {"heading": "形近字辨析", "body": "坦荡如砥（石）/ 抵挡（扌）；濒临（氵）/ 频繁；销毁（火）/ 悄然（忄）；瞻仰（目）/ 赡养（贝）；摩肩接踵（足）/ 肿瘤（月）。"},
            ],
            "table": {
                "headers": ["单元", "课文数", "词数", "高频难点成语"],
                "rows": [
                    ["第四单元", "4 课", "56 词", "坦荡如砥、潜滋暗长、连绵不断"],
                    ["第五单元", "5 课", "81 词", "巧妙绝伦、重峦叠嶂、摩肩接踵"],
                ],
            },
            "example": "“惟妙惟肖”中的“肖”读 xiào，指相似、逼真；“摩肩接踵”形容人多拥挤。",
            "pitfall": "把“无动于衷”写成“无动于忠”，或把“络绎不绝”写成“洛驿不绝”，是听写最高频失分点。",
            "memoryTip": "按偏旁记含义：水（濒、涟、渊）、足（蹒、跚、踵、跋）、言/口（斟、嚣、吆）。",
        },
    },
]

FLASHCARDS = [
    {"id": "fc.chi.g8r.poems", "kp_id": "chi.kp.g8a_poems", "front": "《黄鹤楼》颔联与《龟虽寿》“腾/螣”正字分别是什么？", "back": "晴川历历汉阳树，芳草萋萋鹦鹉洲；《龟虽寿》教材正字为“腾蛇乘雾”。", "hint": "萋萋草字头；腾蛇月字旁"},
    {"id": "fc.chi.g8r.lyric", "kp_id": "chi.kp.g8a_lyric", "front": "如何快速区分八上 4 首课外词的作者与代表名句？", "back": "晏殊《浣溪沙》燕归来；欧阳修《采桑子》琉璃滑；朱敦儒《相见欢》试倩（qìng）悲风；李清照《如梦令》藕花深处。", "hint": "晏欧朱李，燕水泪鸥"},
    {"id": "fc.chi.g8r.prose", "kp_id": "chi.kp.g8a_prose_notes", "front": "哪两篇文言文同时出现了通假字“反”（同“返”）？", "back": "《与朱元思书》“窥谷忘反”与《愚公移山》“始一反焉”。", "hint": "默写一律照写“反”"},
    {"id": "fc.chi.g8r.words", "kp_id": "chi.kp.g8a_words", "front": "请说出“倔强、虬枝、惟妙惟肖、遒劲、摩肩接踵”的正确注音。", "back": "jué jiàng / qiú zhī / wéi miào wéi xiào / qiú jìng / mó jiān jiē zhǒng", "hint": "强读四声，肖读四声，劲读四声"},
]

# ---------------------------------------------------------------------------
# 6. 64 Balanced MCQ Items (16 per KP; balanced A/B/C/D; >=3 Lv.4-5 per KP)
# ---------------------------------------------------------------------------
def mk_item(idx, kp_id, diff, stem, options, answer, explanation, pitfall, source, year):
    assert answer in options, f"Answer not in options for q{idx}: {answer}"
    assert len(set(options)) == 4, f"Need 4 unique options for q{idx}"
    assert "\\" not in stem and "\\" not in explanation and "\\" not in answer, f"Backslash in q{idx}"
    return {
        "id": f"q.chi.g8r.{idx:02d}",
        "kp_id": kp_id,
        "type": "mcq",
        "difficulty": diff,
        "stem": stem,
        "options": options,
        "answer": answer,
        "explanation": explanation,
        "pitfall": pitfall,
        "source": source,
        "year": year,
        "region": "全国课标",
        "exam_type": "期末背诵与默写",
        "source_exam": f"统编版八上语文期末真题改编（{year}）",
    }

RAW_ITEMS = [
    # --- chi.kp.g8a_poems (16 items: 1-16, diff >=4 count = 4) ---
    (1, "chi.kp.g8a_poems", 2, "下列诗句中，属于《野望》中描绘牧猎归来田园画面的一项是（ ）。",
     ["牧人驱犊返，猎马带禽归", "树树皆秋色，山山唯落晖", "东皋薄暮望，徙倚欲何依", "相顾无相识，长歌怀采薇"],
     "牧人驱犊返，猎马带禽归", "牧人与猎马归来是动态田园画面，以人烟热闹反衬诗人孤寂。", "不要把景物静态描写的颔联误作牧猎动态。", "八上第三单元", 2024),
    (2, "chi.kp.g8a_poems", 3, "下列《黄鹤楼》名句默写完全正确的一项是（ ）。",
     ["晴川历历汉阳树，芳草萋萋鹦鹉洲", "晴川历历汉阳树，芳草凄凄鹦鹉洲", "晴川历历汉阳树，芳草萋萋鹦鹉州", "晴川历历汉阳树，芳草凄凄鹦鹉州"],
     "晴川历历汉阳树，芳草萋萋鹦鹉洲", "“萋萋”草字头指草木茂盛；“鹦鹉洲”为水中陆地，用三点水“洲”。", "凄凄与洲/州极易写错。", "八上第三单元", 2025),
    (3, "chi.kp.g8a_poems", 2, "王维《使至塞上》中被誉为“诗中有画、独绝千古”的颈联是（ ）。",
     ["大漠孤烟直，长河落日圆", "征蓬出汉塞，归雁入胡天", "单车欲问边，属国过居延", "萧关逢候骑，都护在燕然"],
     "大漠孤烟直，长河落日圆", "“直”“圆”二字构图简洁雄浑，描绘出奇特壮美的塞外风光。", "颈联是第三联，不要答成颔联。", "八上第三单元", 2023),
    (4, "chi.kp.g8a_poems", 3, "下列诗句中，没有错别字的一项是（ ）。",
     ["征蓬出汉塞，归雁入胡天", "征篷出汉塞，归雁入胡天", "萧关逢侯骑，都护在燕然", "征蓬出汉塞，归燕入胡天"],
     "征蓬出汉塞，归雁入胡天", "“征蓬”指飘飞的蓬草（草字头），“归雁”指北归大雁，“候骑”中间有一竖。", "蓬/篷、候/侯、雁/燕均为高频混淆。", "八上第三单元", 2024),
    (5, "chi.kp.g8a_poems", 2, "李白《渡荆门送别》中“仍怜故乡水”的“怜”字意思是（ ）。",
     ["喜爱", "可怜", "哀叹", "思念"],
     "喜爱", "“怜”是古今异义词，在句中意为“喜爱”。", "切忌按现代汉语译成“可怜”。", "八上第三单元", 2022),
    (6, "chi.kp.g8a_poems", 3, "下列《钱塘湖春行》诗句与教材原文完全一致的一项是（ ）。",
     ["最爱湖东行不足，绿杨阴里白沙堤", "最爱湖东行不足，绿杨荫里白沙堤", "几处早莺争暖树，谁家新燕琢春泥", "乱花渐欲迷人眼，浅草才能没马题"],
     "最爱湖东行不足，绿杨阴里白沙堤", "教材正字为“绿杨阴里白沙堤”（无草字头），“啄”为口字旁，“蹄”为足字旁。", "不要顺手把“阴”写成“荫”。", "八上第三单元", 2025),
    (7, "chi.kp.g8a_poems", 4, "理解性默写：《渡荆门送别》中通过动态视角展现船出三峡后开阔视野的颔联是（ ）。",
     ["山随平野尽，江入大荒流", "月下飞天镜，云生结海楼", "渡远荆门外，来从楚国游", "仍怜故乡水，万里送行舟"],
     "山随平野尽，江入大荒流", "“随”写出群山随行舟移动而渐尽的动态感，“入”展现江水奔向辽远原野的磅礴气象。", "注意题干限定“颔联”与“空间转换”。", "八上第三单元", 2025),
    (8, "chi.kp.g8a_poems", 4, "关于《庭中有奇树》的文学常识，下列说法完全正确的一项是（ ）。",
     ["选自东汉《古诗十九首》，作者不详", "作者是东汉末诗人曹操", "作者是三国魏诗人曹植", "选自《曹操集》中的《步出夏门行》"],
     "选自东汉《古诗十九首》，作者不详", "《庭中有奇树》是《古诗十九首》第九首，无名氏所作，与曹操《龟虽寿》无关。", "三曹与《古诗十九首》极易混淆。", "八上课外古诗", 2024),
    (9, "chi.kp.g8a_poems", 2, "“攀条折其荣，将以遗所思”中“遗”的正确读音和意思是（ ）。",
     ["wèi，给予、馈赠", "yí，遗留、丢失", "wèi，留恋", "yí，送达"],
     "wèi，给予、馈赠", "“遗”在此作动词读第四声 wèi，意为给予、馈赠。", "不要误读为 yí。", "八上课外古诗", 2023),
    (10, "chi.kp.g8a_poems", 3, "下列《龟虽寿》诗句与教材原文完全一致的一项是（ ）。",
     ["腾蛇乘雾，终为土灰", "螣蛇乘雾，终为土灰", "老冀伏枥，志在千里", "烈士幕年，壮心不已"],
     "腾蛇乘雾，终为土灰", "统编教材正文用字为“腾蛇”（月字旁），“骥”马字旁，“暮”日字底。", "常见错写为“螣蛇”。", "八上课外古诗", 2025),
    (11, "chi.kp.g8a_poems", 2, "《龟虽寿》中“烈士暮年，壮心不已”的“烈士”是指（ ）。",
     ["有气节有壮志的人", "为革命牺牲的人", "勇猛的士兵", "隐居的山野高士"],
     "有气节有壮志的人", "“烈士”在汉魏诗文中指有气节、有远大抱负的人，属古今异义。", "切忌套用现代语义。", "八上课外古诗", 2022),
    (12, "chi.kp.g8a_poems", 3, "《赠从弟（其二）》“岂不罹凝寒？松柏有本性”的作者是（ ）。",
     ["刘桢（建安七子之一）", "曹操", "曹植", "王绩"],
     "刘桢（建安七子之一）", "《赠从弟（其二）》为东汉末“建安七子”之一刘桢所作，借松柏勉励堂弟。", "不要与曹植《梁甫行》作者混淆。", "八上课外古诗", 2024),
    (13, "chi.kp.g8a_poems", 4, "理解性默写：《梁甫行》中以家园荒芜、狐兔出没深化底层百姓悲苦命运的尾联是（ ）。",
     ["柴门何萧条，狐兔翔我宇", "八方各异气，千里殊风雨", "剧哉边海民，寄身于草野", "妻子象禽兽，行止依林阻"],
     "柴门何萧条，狐兔翔我宇", "“翔”意为自在地行走，狐兔出没屋内极具荒凉震撼力。", "“萧条”草字头，勿写“箫条”。", "八上课外古诗", 2025),
    (14, "chi.kp.g8a_poems", 3, "下列句子中“萧”和“凄”的写法完全正确的一项是（ ）。",
     ["冰霜正惨凄 / 柴门何萧条", "冰霜正惨萋 / 柴门何萧条", "冰霜正惨凄 / 柴门何箫条", "冰霜正惨萋 / 柴门何箫条"],
     "冰霜正惨凄 / 柴门何萧条", "“惨凄”两点水表寒凉，“萧条”草字头表荒凉冷落。", "“萋萋”用于芳草，“箫”指乐器。", "八上课外古诗", 2023),
    (15, "chi.kp.g8a_poems", 4, "理解性默写：《钱塘湖春行》中以花草变化暗点初春时令、表达适可而止生机之美的颈联是（ ）。",
     ["乱花渐欲迷人眼，浅草才能没马蹄", "几处早莺争暖树，谁家新燕啄春泥", "孤山寺北贾亭西，水面初平云脚低", "最爱湖东行不足，绿杨阴里白沙堤"],
     "乱花渐欲迷人眼，浅草才能没马蹄", "“渐欲”“才能”精准表现初春花草初绽未盛的动态美。", "不要混淆颔联鸟类动态与颈联花草描写。", "八上第三单元", 2024),
    (16, "chi.kp.g8a_poems", 2, "下列诗句中加点字词解释有误的一项是（ ）。",
     ["《野望》“东皋薄暮望”——薄：微薄", "《野望》“徙倚欲何依”——徙倚：徘徊", "《黄鹤楼》“晴川历历”——历历：分明", "《梁甫行》“妻子象禽兽”——妻子：妻子儿女"],
     "《野望》“东皋薄暮望”——薄：微薄", "“薄暮”中的“薄”是接近的意思，指傍晚。", "古诗“薄”常译为接近、迫近。", "八上第三单元", 2022),

    # --- chi.kp.g8a_lyric (16 items: 17-32, diff >=4 count = 4) ---
    (17, "chi.kp.g8a_lyric", 3, "下列《饮酒（其五）》名句默写完全正确的一项是（ ）。",
     ["采菊东篱下，悠然见南山", "采菊东篱下，悠然现南山", "此中有真意，欲辩已忘言", "问君何能尔？心远地自编"],
     "采菊东篱下，悠然见南山", "教材原文作“见南山”与“欲辨已忘言”（分辨的辨），“地自偏”单人旁。", "绝不能顺手写成“现南山”或“欲辩”。", "八上第六单元", 2025),
    (18, "chi.kp.g8a_lyric", 2, "杜甫《春望》中“白头搔更短，浑欲不胜簪”的“浑”字意思是（ ）。",
     ["简直", "浑浊", "全城", "完全"],
     "简直", "“浑”在句中意为简直，凸显诗人愁绪之深、白发稀疏。", "不要望文生义作“浑浊”。", "八上第六单元", 2023),
    (19, "chi.kp.g8a_lyric", 3, "下列《雁门太守行》诗句写法与教材完全一致的一项是（ ）。",
     ["角声满天秋色里，塞上燕脂凝夜紫", "角声满天秋色里，塞上胭脂凝夜紫", "黑云压城城欲催，甲光向日金鳞开", "报君黄金台上意，提携玉龙为君死。半卷红旗临易水"],
     "角声满天秋色里，塞上燕脂凝夜紫", "教材正文写作“燕脂”（读 yān zhī）；“欲摧”为提手旁。", "别把“燕脂”写成“胭脂”。", "八上第六单元", 2024),
    (20, "chi.kp.g8a_lyric", 2, "《雁门太守行》中“报君黄金台上意”所化用的历史典故人物是（ ）。",
     ["燕昭王筑台招贤", "荆轲易水送别", "周瑜火烧赤壁", "伯夷叔齐采薇"],
     "燕昭王筑台招贤", "战国燕昭王筑黄金台招揽天下贤士，表达将士报答君王知遇之恩。", "荆轲易水对应上一句“临易水”。", "八上第六单元", 2022),
    (21, "chi.kp.g8a_lyric", 3, "杜牧《赤壁》中前两句的正确默写是（ ）。",
     ["折戟沉沙铁未销，自将磨洗认前朝", "折戟沉沙铁未消，自将磨洗认前朝", "折戟沉沙铁未销，自奖磨洗认前朝", "折戟沉沙铁未销，自将摩洗认前朝"],
     "折戟沉沙铁未销，自将磨洗认前朝", "“销”指销蚀，用金字旁；“将”为拿、取之意。", "“消”是错误字形。", "八上第六单元", 2025),
    (22, "chi.kp.g8a_lyric", 3, "李清照《渔家傲（天接云涛连晓雾）》中，完全没有错别字的一项是（ ）。",
     ["学诗谩有惊人句", "学诗漫有惊人句", "篷舟吹取三山去", "我报路长差日暮"],
     "学诗谩有惊人句", "“谩”同“漫”，言字旁，照写原字；“蓬舟”草字头；“嗟日暮”口字旁。", "谩/漫、蓬/篷都是期末必考陷阱。", "八上第六单元", 2024),
    (23, "chi.kp.g8a_lyric", 4, "与范仲淹《渔家傲·秋思》相比，下列关于李清照《渔家傲》的说法正确的一项是（ ）。",
     ["开篇“天接云涛连晓雾”，借奇幻梦境展现豪放浪漫气魄", "描写西北边塞孤城长烟落日的凄凉景象", "抒发守边将士功未就而思乡的悲凉", "收录于八上第三单元《唐诗五首》"],
     "开篇“天接云涛连晓雾”，借奇幻梦境展现豪放浪漫气魄", "八上篇目是李清照《渔家傲（天接云涛连晓雾）》，与范仲淹《渔家傲·秋思》绝不可混淆。", "见到词牌“渔家傲”先看首句和作者。", "八上第六单元", 2025),
    (24, "chi.kp.g8a_lyric", 4, "理解性默写：晏殊《浣溪沙》中将伤春惜时与通达慰藉熔于一炉的“天然奇偶”名联是（ ）。",
     ["无可奈何花落去，似曾相识燕归来", "一曲新词酒一杯，去年天气旧亭台", "夕阳西下几时回", "小园香径独徘徊"],
     "无可奈何花落去，似曾相识燕归来", "此联对仗工整，兼具花落无奈之叹与燕归重逢之喜，含蓄蕴藉。", "“燕”不可误写为“雁”。", "八上课外古词", 2024),
    (25, "chi.kp.g8a_lyric", 2, "下列八上教材收录的词作中，词牌与作者匹配错误的一项是（ ）。",
     ["《浣溪沙》——苏轼", "《采桑子》——欧阳修", "《相见欢》——朱敦儒", "《如梦令》——李清照"],
     "《浣溪沙》——苏轼", "八上教材课外词《浣溪沙（一曲新词酒一杯）》的作者是北宋晏殊，非苏轼。", "词牌同而词不同，务必绑定首句与作者。", "八上课外古词", 2023),
    (26, "chi.kp.g8a_lyric", 3, "欧阳修《采桑子（轻舟短棹西湖好）》中“短棹”的“棹”字读音与含义是（ ）。",
     ["zhào，桨", "dào，船篷", "zhuō，小舟", "zhào，锚"],
     "zhào，桨", "“棹”读 zhào，木字旁，意为船桨。", "切勿误写为竖心旁“悼”。", "八上课外古词", 2022),
    (27, "chi.kp.g8a_lyric", 4, "关于朱敦儒《相见欢》“试倩悲风吹泪过扬州”中“倩”的注音与含义，正确的一项是（ ）。",
     ["qìng，请人代自己做", "qiàn，美好、俊俏", "qǐng，请求", "qiàn，请人代自己做"],
     "qìng，请人代自己做", "八上统编教材明确注音：倩（qìng），意为请人代自己做。", "易按现代“倩影”误读 qiàn。", "八上课外古词", 2025),
    (28, "chi.kp.g8a_lyric", 2, "李清照《如梦令（常记溪亭日暮）》中“争渡”的意思是（ ）。",
     ["奋力把船划出去", "争抢着过桥", "急切地争吵", "争先恐后飞翔"],
     "奋力把船划出去", "“争”在此作副词，意为奋力、拼命，“渡”指划船渡出藕花丛。", "不是“争抢渡口”。", "八上课外古词", 2023),
    (29, "chi.kp.g8a_lyric", 3, "理解性默写：李清照《如梦令》中描写慌乱划舟惊飞满滩水鸟的结尾句是（ ）。",
     ["争渡，争渡，惊起一滩鸥鹭", "常记溪亭日暮，沉醉不知归路", "兴尽晚回舟，误入藕花深处", "无风水面琉璃滑，不觉船移"],
     "争渡，争渡，惊起一滩鸥鹭", "叠用“争渡”烘托出紧张又欢快的少女郊游画面，惊起鸥鹭画龙点睛。", "“渡”是三点水，不要写成“度”。", "八上课外古词", 2024),
    (30, "chi.kp.g8a_lyric", 4, "理解性默写：杜甫《春望》中通过花鸟之态反衬诗人感时伤怀、恨别惊心之情的颔联是（ ）。",
     ["感时花溅泪，恨别鸟惊心", "国破山河在，城春草木深", "烽火连三月，家书抵万金", "白头搔更短，浑欲不胜簪"],
     "感时花溅泪，恨别鸟惊心", "移情于物，以春景之美好反衬乱世家国悲痛。", "注意分辨“花溅泪”与“烽火连三月”。", "八上第六单元", 2025),
    (31, "chi.kp.g8a_lyric", 3, "理解性默写：《采桑子》中写出无风时水面光滑澄碧、几乎不觉船行的句子是（ ）。",
     ["无风水面琉璃滑，不觉船移", "轻舟短棹西湖好，绿水逶迤", "微动涟漪，惊起沙禽掠岸飞", "芳草长堤，隐隐笙歌处处随"],
     "无风水面琉璃滑，不觉船移", "以“琉璃”比喻平静澄碧的湖面，细腻传神。", "“琉璃”“涟漪”笔顺与偏旁易错。", "八上课外古词", 2024),
    (32, "chi.kp.g8a_lyric", 2, "下列诗句中，“烽/峰”“搔/骚”“渡/度”写法全部正确的一项是（ ）。",
     ["烽火连三月 / 白头搔更短 / 争渡", "峰火连三月 / 白头搔更短 / 争渡", "烽火连三月 / 白头骚更短 / 争渡", "烽火连三月 / 白头搔更短 / 争度"],
     "烽火连三月 / 白头搔更短 / 争渡", "烽（火）、搔（扌）、渡（氵）形义对应清晰。", "抓偏旁表义可彻底根治错别字。", "八上第六单元", 2022),

    # --- chi.kp.g8a_prose_notes (16 items: 33-48, diff >=4 count = 5) ---
    (33, "chi.kp.g8a_prose_notes", 3, "《三峡》“两岸连山，略无阙处”中“阙”字的处理规则正确的是（ ）。",
     ["通“缺”，空隙、缺口；默写须照写“阙”", "意思是宫阙，指山上亭台", "默写时应改成现代正字“缺”", "通“掘”，指开凿的山洞"],
     "通“缺”，空隙、缺口；默写须照写“阙”", "文言通假字默写铁律：一律照写教材原文用字，不得擅自换成现代本字。", "写成“略无缺处”在默写题中会判错。", "八上第三单元", 2025),
    (34, "chi.kp.g8a_prose_notes", 4, "《三峡》中“绝巘多生怪柏”与“属引凄异”的加点字读音分别是（ ）。",
     ["yǎn / zhǔ", "xiàn / shǔ", "yǎn / shǔ", "xiàn / zhǔ"],
     "yǎn / zhǔ", "绝巘（yǎn）指极高的山峰；属（zhǔ）引凄异意为声音接连不断。", "属引极易误读 shǔ。", "八上第三单元", 2024),
    (35, "chi.kp.g8a_prose_notes", 3, "《答谢中书书》“未复有能与其奇者”中“与”的读音和意思是（ ）。",
     ["yù，参与，这里指欣赏、领悟", "yǔ，和、跟", "yú，疑问语气词", "yù，给予、赠送"],
     "yù，参与，这里指欣赏、领悟", "“与”在此读 yù，引申为能够欣赏、领悟山水之奇。", "不要按常用义误读 yǔ。", "八上第三单元", 2023),
    (36, "chi.kp.g8a_prose_notes", 2, "《记承天寺夜游》“但少闲人如吾两人者耳”中“但”和“耳”的意思是（ ）。",
     ["只是；罢了", "但是；耳朵", "只要；而已", "只有；而且"],
     "只是；罢了", "“但”古义常为“只是”，“耳”为句末语气词“罢了”。", "避免按现代汉语直译为“但是”。", "八上第三单元", 2022),
    (37, "chi.kp.g8a_prose_notes", 5, "以下哪组两篇八上文言文同时出现了同一个通假字“反”（同“返”）？（ ）",
     ["《与朱元思书》“窥谷忘反”与《愚公移山》“始一反焉”", "《三峡》“略无阙处”与《与朱元思书》“千转不穷”", "《记承天寺夜游》与《答谢中书书》", "《得道多助》“亲戚畔之”与《富贵不能淫》“往之女家”"],
     "《与朱元思书》“窥谷忘反”与《愚公移山》“始一反焉”", "跨篇串联记忆：“反”同“返”，在《与朱元思书》与《愚公移山》中均出现且默写须照写“反”。", "两篇合考属于高频综合考点。", "八上第三/六单元", 2025),
    (38, "chi.kp.g8a_prose_notes", 3, "《与朱元思书》“蝉则千转不穷”中“转”字解释正确的是（ ）。",
     ["同“啭”，鸟鸣，这里指蝉鸣", "转动、盘旋", "转移阵地", "同“传”，流传"],
     "同“啭”，鸟鸣，这里指蝉鸣", "“转”通“啭”，默写原文须写“转”，不可加口字旁。", "易误写成“千啭不穷”。", "八上第三单元", 2024),
    (39, "chi.kp.g8a_prose_notes", 3, "《得道多助，失道寡助》“寡助之至，亲戚畔之”中“亲戚”与“畔”解释正确的一项是（ ）。",
     ["内外亲属；同“叛”，背叛", "远房亲友；河畔", "父母兄弟；反抗", "近臣；背叛"],
     "内外亲属；同“叛”，背叛", "古义“亲戚”指包括父系母系在内的内外亲属；“畔”同“叛”，默写照写“畔”。", "勿将“畔”写作“叛”。", "八上第六单元", 2025),
    (40, "chi.kp.g8a_prose_notes", 4, "《富贵不能淫》“富贵不能淫，贫贱不能移，威武不能屈”三个加点词的共同语法现象是（ ）。",
     ["均为使动用法（使……惑乱/动摇/屈服）", "均为名词作动词", "均为通假字", "均为古今异义词"],
     "均为使动用法（使……惑乱/动摇/屈服）", "淫、移、屈在此均为使动用法，强调外界力量不能使大丈夫惑乱、动摇、屈服。", "理解使动含义有助于准确翻译。", "八上第六单元", 2024),
    (41, "chi.kp.g8a_prose_notes", 4, "《生于忧患，死于安乐》中被称为“通假字三连杀”的一组是（ ）。",
     ["曾→增、衡→横、拂（bì）→弼", "发→拨、举→具、作→做", "空→控、过→祸、征→正", "入→纳、出→屈、亡→忘"],
     "曾→增、衡→横、拂（bì）→弼", "“曾益”“衡于虑”“法家拂士”三个通假字集中在一篇中，是最易漏掉的考点。", "“拂士”读 bì，不同于“行拂乱其所为”的 fú。", "八上第六单元", 2025),
    (42, "chi.kp.g8a_prose_notes", 2, "《生于忧患，死于安乐》中“傅说举于版筑之间”的“说”正确读音是（ ）。",
     ["yuè", "shuō", "shuì", "tuō"],
     "yuè", "人名“傅说”读 yuè，原为版筑工人后被殷王武丁任用为相。", "不可误读 shuō 或 shuì。", "八上第六单元", 2023),
    (43, "chi.kp.g8a_prose_notes", 3, "《愚公移山》“河曲智叟亡以应”和“无陇断焉”中，“亡”和“陇”分别是（ ）。",
     ["同“无”，读 wú；同“垄”，高地", "逃亡；山洞", "死亡；甘肃简称", "同“忘”；同“笼”"],
     "同“无”，读 wú；同“垄”，高地", "《愚公移山》共有反/惠/亡/陇四处通假字，默写均须照写原字。", "“亡”读 wú，“陇”不可写“垄”。", "八上第六单元", 2024),
    (44, "chi.kp.g8a_prose_notes", 3, "《周亚夫军细柳》中“军士吏被甲”和“改容式车”的“被”“式”正确解释是（ ）。",
     ["同“披”，读 pī；同“轼”，指扶轼", "被子；方式", "覆盖；仪式", "忍受；车厢"],
     "同“披”，读 pī；同“轼”，指扶轼", "两处皆为经典通假字，“式”作动词指扶着车前横木俯身致敬。", "默写须保留“被”“式”。", "八上第六单元", 2025),
    (45, "chi.kp.g8a_prose_notes", 4, "《周亚夫军细柳》中“曩者霸上、棘门军”的“曩”和“彀弓弩”的“彀”读音分别是（ ）。",
     ["nǎng / gòu", "rǎng / ké", "náng / gòu", "nǎng / gǔ"],
     "nǎng / gòu", "曩（nǎng）意为先前；彀（gòu）弓弩意为张开弓弩。", "生僻字注音是选择题常客。", "八上第六单元", 2023),
    (46, "chi.kp.g8a_prose_notes", 2, "下列加点“之”字解释与《周亚夫军细柳》“已而之细柳军”相同的一项是（ ）。",
     ["辍耕之垄上（往、到）", "山川之美（的）", "告之于帝（代词）", "称善者久之（音节助词）"],
     "辍耕之垄上（往、到）", "两句中的“之”均为动词，译为“到、往”。", "掌握“之”的动词/助词/代词三大用法。", "八上第六单元", 2022),
    (47, "chi.kp.g8a_prose_notes", 4, "下列关于《记承天寺夜游》“闲人”的理解，最全面的一项是（ ）。",
     ["蕴含贬谪的悲凉、人生的感慨、赏月的欣喜与漫步的悠闲", "仅仅指游手好闲、无事可做的人", "只表达作者被贬后的愤恨与绝望", "仅表达归隐山林后完全脱离尘世的狂喜"],
     "蕴含贬谪的悲凉、人生的感慨、赏月的欣喜与漫步的悠闲", "“闲人”双关精妙，集中折射苏轼豁达自适却难掩壮志难酬的复杂心境。", "避免把情感概括得单一或极端。", "八上第三单元", 2025),
    (48, "chi.kp.g8a_prose_notes", 3, "下列句子中“曾”字含义不同于其他三项的一项是（ ）。",
     ["曾益其所不能", "曾不能损魁父之丘", "曾不能毁山之一毛", "曾不若孀妻弱子"],
     "曾益其所不能", "“曾益”的“曾”同“增”，意为增加；其余三项“曾”均读 zēng，用在“不”前表“连……都……”。", "辨析通假字与副词的一词多义。", "八上第六单元", 2024),

    # --- chi.kp.g8a_words (16 items: 49-64, diff >=4 count = 3) ---
    (49, "chi.kp.g8a_words", 2, "下列词语出自《背影》“读读写写”，注音完全正确的一项是（ ）。",
     ["狼藉（láng jí） / 簌簌（sù sù） / 蹒跚（pán shān）", "狼藉（láng jì） / 簌簌（shù shù） / 蹒跚（pán shān）", "踌躇（chóu zhù） / 颓唐（tuí táng） / 琐屑（suǒ xuè）", "交卸（jiāo yù） / 赋闲（fù xián） / 马褂（mǎ guà）"],
     "狼藉（láng jí） / 簌簌（sù sù） / 蹒跚（pán shān）", "“狼藉”读 jí，“簌”为平舌音 sù，“踌躇”读 chú，“琐屑”读 xiè。", "平翘舌与多音字是常见失分点。", "八上第四单元", 2024),
    (50, "chi.kp.g8a_words", 3, "下列词语字形完全正确的一项是（ ）。",
     ["坦荡如砥 / 潜滋暗长 / 不折不挠", "坦荡如抵 / 潜滋暗长 / 不折不挠", "坦荡如砥 / 潜资暗长 / 不折不挠", "坦荡如砥 / 潜滋暗长 / 不折不饶"],
     "坦荡如砥 / 潜滋暗长 / 不折不挠", "“砥”为磨刀石（石字旁），“滋”三点水，“挠”提手旁。", "这三个成语均出自《白杨礼赞》。", "八上第四单元", 2025),
    (51, "chi.kp.g8a_words", 3, "《白杨礼赞》中“倔强”“虬枝”“秀颀”的正确读音是（ ）。",
     ["jué jiàng / qiú zhī / xiù qí", "juè qiáng / qiú zhī / xiù xīn", "jué qiáng / qíu zhī / xiù qí", "jué jiàng / zhā zhī / xiù qí"],
     "jué jiàng / qiú zhī / xiù qí", "“倔强”读 jué jiàng，“虬枝”读 qiú zhī，“秀颀”读 xiù qí。", "切忌将“倔强”误读为 juè qiáng。", "八上第四单元", 2024),
    (52, "chi.kp.g8a_words", 2, "下列词语中，“濒临”的“濒”和“遏制”的“遏”字形与读音完全正确的一项是（ ）。",
     ["bīn lín / è zhì", "pín lín / è zhì", "bīn lín / jié zhì", "pín lín / hē zhì"],
     "bīn lín / è zhì", "濒临（bīn）指紧接、临近；遏制（è）指制止、控制。", "来自《散文二篇》“读读写写”。", "八上第四单元", 2023),
    (53, "chi.kp.g8a_words", 2, "下列出自《昆明的雨》“读读写写”的词语中，书写有误的一项是（ ）。",
     ["密匝匝（错写为密杂杂）", "鲜腴", "篱笆", "张目结舌"],
     "密匝匝（错写为密杂杂）", "教材正字为“密匝匝”（mì zā zā），意为浓密的样子。", "“匝”是半包围结构，勿混作“杂”。", "八上第四单元", 2022),
    (54, "chi.kp.g8a_words", 3, "《中国石拱桥》“惟妙惟肖”与“记载”的正确读音是（ ）。",
     ["wéi miào wéi xiào / jì zǎi", "wéi miào wéi xiāo / jì zài", "wéi miào wéi xiào / jì zài", "wèi miào wèi xiào / jì zǎi"],
     "wéi miào wéi xiào / jì zǎi", "“惟妙惟肖”的“肖”读 xiào（相似）；“记载”的“载”读 zǎi（记录）。", "这两个多音字是八上期末必考。", "八上第五单元", 2025),
    (55, "chi.kp.g8a_words", 3, "下列出自《苏州园林》“读读写写”的成语，书写全部正确的一项是（ ）。",
     ["因地制宜 / 自出心裁 / 重峦叠嶂 / 俯仰生姿", "因地治宜 / 自出心裁 / 重峦叠嶂 / 俯仰生姿", "因地制宜 / 自出新裁 / 重峦叠嶂 / 俯仰生姿", "因地制宜 / 自出心裁 / 重峦叠障 / 俯仰生姿"],
     "因地制宜 / 自出心裁 / 重峦叠嶂 / 俯仰生姿", "“制宜”制定，“心裁”心中设计，“叠嶂”山字旁高耸山峰。", "勿把“嶂”写成耳刀旁“障”。", "八上第五单元", 2024),
    (56, "chi.kp.g8a_words", 4, "下列《人民英雄永垂不朽》重点词中，注音与字形完全正确的一项是（ ）。",
     ["瞻仰（zhān yǎng） / 挑衅（tiǎo xìn） / 天堑（tiān qiàn）", "赡仰（zhān yǎng） / 挑衅（tiǎo xìn） / 天堑（tiān qiàn）", "瞻仰（zhān yǎng） / 挑衅（tiǎo pàn） / 天堑（tiān zhàn）", "瞻仰（zhān yǎng） / 挑衅（tiǎo xìn） / 天暂（tiān qiàn）"],
     "瞻仰（zhān yǎng） / 挑衅（tiǎo xìn） / 天堑（tiān qiàn）", "“瞻”目字旁表看；“衅”读 xìn；“堑”土字底读 qiàn，意为深沟。", "区分瞻/赡、堑/暂。", "八上第五单元", 2025),
    (57, "chi.kp.g8a_words", 2, "下列词语出自《蝉》“读读写写”，解释或书写错误的一项是（ ）。",
     ["无动于忠", "喧嚣", "隧道", "车辙"],
     "无动于忠", "正确写法是“无动于衷”（衣字旁内包“中”，意为内心毫不感动）。", "“衷”与“忠”极易混写。", "八上第五单元", 2023),
    (58, "chi.kp.g8a_words", 4, "《梦回繁华》中“遒劲”“摩肩接踵”“春寒料峭”的正确读音是（ ）。",
     ["qiú jìng / mó jiān jiē zhǒng / chūn hán liào qiào", "qiú jìn / mó jiān jiē zhǒng / chūn hán liào qiào", "qiú jìng / mó jiān jiē zhōng / chūn hán liào qiào", "jiǔ jìng / mó jiān jiē zhǒng / chūn hán liào qiāo"],
     "qiú jìng / mó jiān jiē zhǒng / chūn hán liào qiào", "“遒劲”的“劲”读 jìng（坚强有力）；“踵”读 zhǒng；“峭”读 qiào。", "“劲”在有力意项中读 jìng。", "八上第五单元", 2025),
    (59, "chi.kp.g8a_words", 3, "下列各组词语中，加点字形全部正确的一项是（ ）。",
     ["雕镂 / 斟酌 / 丘壑 / 嶙峋", "雕搂 / 斟酌 / 丘壑 / 嶙峋", "雕镂 / 勘酌 / 丘壑 / 嶙峋", "雕镂 / 斟酌 / 丘壑 / 邻峋"],
     "雕镂 / 斟酌 / 丘壑 / 嶙峋", "四词均出自《苏州园林》，金字旁“镂”、斗字旁“斟”、山字旁“嶙峋”。", "注意“嶙峋”双山字旁。", "八上第五单元", 2024),
    (60, "chi.kp.g8a_words", 3, "下列出自《梦回繁华》的词语中，字形有误的一项是（ ）。",
     ["洛绎不绝", "长途跋涉", "田畴", "题跋"],
     "洛绎不绝", "正确写法为“络绎不绝”（绞丝旁“络”），形容行人车马来往不断。", "不要误写为三点水“洛”。", "八上第五单元", 2023),
    (61, "chi.kp.g8a_words", 2, "“轧”“鳍”“跳蚤”“黏土”均出自哪篇课文后的「读读写写」？（ ）",
     ["《蝉》", "《背影》", "《苏州园林》", "《梦回繁华》"],
     "《蝉》", "这些词均出现在第五单元《蝉》（法布尔）课后读读写写中。", "熟悉词表归属方便按课听写。", "八上第五单元", 2022),
    (62, "chi.kp.g8a_words", 4, "下列成语中，全部属于“读读写写”且没有错别字的一组是（ ）。",
     ["触目伤怀 / 妙手偶得 / 巧妙绝伦 / 慷慨激昂", "触目伤怀 / 妙手偶得 / 巧妙绝沦 / 慷慨激昂", "触目伤怀 / 妙手偶得 / 巧妙绝伦 / 慷慨激杨", "触目伤怀 / 妙手偶德 / 巧妙绝伦 / 慷慨激昂"],
     "触目伤怀 / 妙手偶得 / 巧妙绝伦 / 慷慨激昂", "分别出自《背影》《白杨礼赞》《中国石拱桥》《人民英雄永垂不朽》。", "伦/沦、昂/杨、得/德都是高频错字。", "八上第四/五单元", 2025),
    (63, "chi.kp.g8a_words", 3, "《白杨礼赞》“恹恹欲睡”和“旁逸斜出”的注音正确的是（ ）。",
     ["yān yān yù shuì / páng yì xié chū", "yǎn yǎn yù shuì / páng yì xié chū", "yān yān yù shuì / páng tù xié chū", "yàn yàn yù shuì / páng yì xié chū"],
     "yān yān yù shuì / páng yì xié chū", "“恹”读一声 yān，形容精神不振；“逸”读 yì，指树枝向旁边伸出。", "不要把“恹”误读为 yǎn 或 yàn。", "八上第四单元", 2024),
    (64, "chi.kp.g8a_words", 2, "下列词语中，“旌旗”和“销毁”的读音分别是（ ）。",
     ["jīng qí / xiāo huǐ", "shēng qí / xiāo huǐ", "jīng qí / xiào huǐ", "qīng qí / xiāo huǐ"],
     "jīng qí / xiāo huǐ", "“旌”读 jīng，指旗帜；“销”读 xiāo，来自《人民英雄永垂不朽》。", "“旌”不是形声右读 shēng。", "八上第五单元", 2023),
]

ITEMS = [mk_item(*args) for args in RAW_ITEMS]
assert len(ITEMS) == 64

# ---------------------------------------------------------------------------
# 7. Unit Exam (12 items covering all 4 KPs)
# ---------------------------------------------------------------------------
UNIT_EXAMS = [
    {
        "id": "exam.chi.g8a_recitation",
        "subject_id": "chinese",
        "unit_id": "chi.u.g8a_recitation",
        "title": "八上语文 · 期末古诗文背诵与字词通关测评",
        "duration_min": 25,
        "item_ids": [
            "q.chi.g8r.02", "q.chi.g8r.07", "q.chi.g8r.10",
            "q.chi.g8r.17", "q.chi.g8r.23", "q.chi.g8r.27",
            "q.chi.g8r.33", "q.chi.g8r.37", "q.chi.g8r.41",
            "q.chi.g8r.50", "q.chi.g8r.56", "q.chi.g8r.58",
        ],
    }
]

PACK = {
    "units": UNITS,
    "knowledge_points": KNOWLEDGE_POINTS,
    "textbook_chapters": TEXTBOOK_CHAPTERS,
    "resources": RESOURCES,
    "flashcards": FLASHCARDS,
    "items": ITEMS,
    "unit_exams": UNIT_EXAMS,
    "poem_replacements": POEM_REPLACEMENTS,
    "extra_poems": EXTRA_POEMS,
    "extra_datasets": {
        "recitation_passages": PASSAGES,
        "recitation_plan": PLAN,
        "recitation_wordlists": WORDLISTS,
    },
}

os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
with open(OUT_PATH, "w", encoding="utf-8") as f:
    json.dump(PACK, f, ensure_ascii=False, indent=2)

print(f"Wrote {OUT_PATH}")
print(f"  passages={len(PASSAGES)} (poem={sum(p['category']=='poem' for p in PASSAGES)}, prose={sum(p['category']=='prose' for p in PASSAGES)})")
print(f"  plan_days={len(PLAN)}, wordlists={len(WORDLISTS)} ({total_words} words)")
print(f"  poem_replacements={len(POEM_REPLACEMENTS)}, extra_poems={len(EXTRA_POEMS)}")
print(f"  kps={len(KNOWLEDGE_POINTS)}, items={len(ITEMS)}, exams={len(UNIT_EXAMS)}")
