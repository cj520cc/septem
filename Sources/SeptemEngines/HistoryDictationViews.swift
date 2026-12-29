import AppKit
import Foundation
import SeptemCore
import SeptemDesign
import SwiftUI

// MARK: - Parser for 17 History Dictation Blocks / 99 Q&As

public struct HistoryQAItem: Identifiable, Hashable, Sendable {
    public let id: String
    public let index: Int
    public let question: String
    public let answer: String
}

public struct HistoryDictationLesson: Identifiable, Hashable, Sendable {
    public let id: String // lessonKey
    public let kpId: String
    public let heading: String
    public let sealTitle: String
    public let editorNote: String?
    public let keyPoints: [String]
    public let memoryTip: String?
    public let qas: [HistoryQAItem]
}

public enum HistoryDictationParser {
    private static let sealNames: [String] = [
        "虎门销烟", "圆明园残柱", "金田起义", "安庆内军械所", "致远舰",
        "公车上书", "廊坊阻击", "东京同盟", "武昌首义", "护国讨袁",
        "新青年", "南湖红船", "黄埔军校", "井冈山", "遵义·赤水",
        "延安宝塔", "西柏坡·赶考",
    ]

    public static func parse(resources: [StudyResource]) -> [HistoryDictationLesson] {
        let g8aKPs = [
            "his.kp.g8a.opium",
            "his.kp.g8a.taiping_yangwu",
            "his.kp.g8a.jiawu_reform_boxer",
            "his.kp.g8a.tongmenghui_xinhai",
            "his.kp.g8a.yuan_warlord",
            "his.kp.g8a.may4_ccp",
            "his.kp.g8a.north_jinggang_longmarch",
            "his.kp.g8a.resist_war",
            "his.kp.g8a.liberation_war",
        ]
        var lessons: [HistoryDictationLesson] = []
        var sealIdx = 0

        for kpId in g8aKPs {
            guard let res = resources.first(where: { $0.kpId == kpId }) else { continue }
            for (sIdx, sec) in (res.payload.sections ?? []).enumerated() {
                var editorNote: String?
                var qas: [HistoryQAItem] = []
                var curQ: String?
                var curA: String = ""
                var curNum = 0

                func flush() {
                    if let q = curQ {
                        let cleanA = curA.trimmingCharacters(in: .whitespacesAndNewlines)
                        qas.append(HistoryQAItem(id: "\(kpId).\(sIdx).\(curNum)", index: curNum, question: q, answer: cleanA))
                    }
                    curQ = nil
                    curA = ""
                }

                for rawLine in sec.body.components(separatedBy: .newlines) {
                    let line = rawLine.trimmingCharacters(in: .whitespaces)
                    if line.isEmpty { continue }
                    if line.hasPrefix("【编注】") {
                        editorNote = line
                        continue
                    }
                    if let range = line.range(of: #"^\d+\.\s*问："#, options: .regularExpression) {
                        flush()
                        curNum += 1
                        curQ = String(line[range.upperBound...]).trimmingCharacters(in: .whitespaces)
                    } else if line.hasPrefix("答：") {
                        let part = String(line.dropFirst(2)).trimmingCharacters(in: .whitespaces)
                        curA = curA.isEmpty ? part : "\(curA)\n\(part)"
                    } else if curQ != nil {
                        curA = curA.isEmpty ? line : "\(curA)\n\(line)"
                    }
                }
                flush()

                let key = "his.d.\(kpId).\(sIdx)"
                let seal = sealIdx < sealNames.count ? sealNames[sealIdx] : "通关"
                sealIdx += 1
                lessons.append(HistoryDictationLesson(
                    id: key, kpId: kpId, heading: sec.heading, sealTitle: seal,
                    editorNote: editorNote, keyPoints: res.payload.keyPoints,
                    memoryTip: res.payload.memoryTip, qas: qas
                ))
            }
        }
        return lessons
    }
}

// MARK: - Main Dictation Hub (17-Lesson Map + 3 Modes + Treaty Match + Passport)

public struct HistoryDictationHubView: View {
    public enum SubView: String, CaseIterable, Hashable {
        case lessons = "默写闯关"
        case treaties = "条约对对碰"
        case passport = "通关文牒"
    }
    public enum PracticeMode: String, CaseIterable, Hashable {
        case cloze = "关键词挖空"
        case dictation = "整句默写"
        case blitz = "闪电抽背"
    }

    public let lessons: [HistoryDictationLesson]
    public let treatyLesson: VisualLesson?
    public let progressMap: [String: HistoryDictationProgress]
    public var onSaveProgress: ((HistoryDictationProgress) -> Void)?
    public var onRecordReviewQuality: ((String, Int) -> Void)?

    @State private var subView: SubView = .lessons
    @State private var selectedLessonIdx: Int = 0
    @State private var practiceMode: PracticeMode = .cloze
    @State private var qaIdx: Int = 0
    @State private var dictationInput: String = ""
    @State private var showDiff: Bool = false
    @State private var retryOnlyWrong: Bool = false
    @State private var selectedClozeTokens: [String] = []
    @State private var clozeChecked: Bool = false
    @State private var blitzItems: [(HistoryDictationLesson, HistoryQAItem)] = []
    @State private var blitzCursor: Int = 0
    @State private var blitzRevealed: Bool = false
    @State private var showExtraModal: Bool = false
    @State private var extraQuote: String = ""
    @State private var extraAcc: Double = 1.0

    private let his = SubjectColorSet.forSubject("history")

    public init(
        lessons: [HistoryDictationLesson],
        treatyLesson: VisualLesson? = nil,
        progressMap: [String: HistoryDictationProgress] = [:],
        initialSubView: SubView = .lessons,
        onSaveProgress: ((HistoryDictationProgress) -> Void)? = nil,
        onRecordReviewQuality: ((String, Int) -> Void)? = nil
    ) {
        self.lessons = lessons
        self.treatyLesson = treatyLesson
        self.progressMap = progressMap
        self._subView = State(initialValue: initialSubView)
        self.onSaveProgress = onSaveProgress
        self.onRecordReviewQuality = onRecordReviewQuality
    }

    private var activeLesson: HistoryDictationLesson? {
        lessons.indices.contains(selectedLessonIdx) ? lessons[selectedLessonIdx] : lessons.first
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                ForEach(SubView.allCases, id: \.self) { sv in
                    FilterCapsuleButton(title: sv.rawValue, isSelected: subView == sv, subject: his) {
                        subView = sv
                    }
                }
                Spacer()
                let passedCount = lessons.filter { (progressMap[$0.id]?.bestAccuracy ?? 0) >= 0.85 }.count
                Text("已通关 \(passedCount) / \(lessons.count) 课")
                    .font(SeptemFonts.mono(12.5, weight: .semibold))
                    .foregroundStyle(his.deep)
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(his.tint).clipShape(Capsule())
            }

            switch subView {
            case .lessons:
                lessonsWorkspace
            case .treaties:
                TreatyMatchGameView(treatyLesson: treatyLesson, subjectColor: his)
            case .passport:
                HistoryPassportView(lessons: lessons, progressMap: progressMap, subjectColor: his) { quote, acc in
                    extraQuote = quote; extraAcc = acc; showExtraModal = true
                }
            }
        }
        .sheet(isPresented: $showExtraModal) {
            extraNewspaperCard
        }
    }

    private var lessonsWorkspace: some View {
        HStack(alignment: .top, spacing: 16) {
            // Left 17-lesson map
            PaperCard(padding: 12) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 4) {
                        SectionLabel("17 课默写关卡地图（共 99 问）")
                        ForEach(Array(lessons.enumerated()), id: \.element.id) { idx, lsn in
                            let prog = progressMap[lsn.id]
                            let passed = (prog?.bestAccuracy ?? 0) >= 0.85
                            let active = idx == selectedLessonIdx
                            Button {
                                selectedLessonIdx = idx
                                qaIdx = 0; dictationInput = ""; showDiff = false
                                selectedClozeTokens = []; clozeChecked = false
                            } label: {
                                HStack(spacing: 8) {
                                    Text(passed ? "印" : "\(idx + 1)")
                                        .font(SeptemFonts.mono(10.5, weight: .bold))
                                        .foregroundStyle(passed ? .white : (active ? his.deep : SeptemPalette.muted))
                                        .frame(width: 22, height: 22)
                                        .background(passed ? Color(hex: "#B84739") : (active ? his.tint : SeptemPalette.panel2))
                                        .clipShape(RoundedRectangle(cornerRadius: 5))
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(lsn.sealTitle).font(SeptemFonts.ui(12.5, weight: active ? .semibold : .medium)).foregroundStyle(SeptemPalette.ink)
                                        Text("\(lsn.qas.count) 问\(prog.map { String(format: " · 最佳%.0f%%", $0.bestAccuracy * 100) } ?? "")")
                                            .font(SeptemFonts.mono(10)).foregroundStyle(SeptemPalette.muted)
                                    }
                                    Spacer()
                                }
                                .padding(.horizontal, 8).padding(.vertical, 6)
                                .background(active ? his.tint : Color.clear)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .frame(maxHeight: 490)
            }
            .frame(width: 240)

            // Right practice panel
            if let lesson = activeLesson {
                PaperCard(padding: 20) {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(lesson.heading).font(SeptemFonts.ui(17, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
                                if let tip = lesson.memoryTip {
                                    Text("口诀：\(tip)").font(SeptemFonts.ui(12)).foregroundStyle(his.deep)
                                }
                            }
                            Spacer()
                            SegmentedModeBar(items: PracticeMode.allCases.map { ($0, $0.rawValue) }, selection: $practiceMode, subject: his)
                        }

                        if let note = lesson.editorNote {
                            Text(note)
                                .font(SeptemFonts.ui(11.5)).foregroundStyle(his.deep)
                                .padding(8).frame(maxWidth: .infinity, alignment: .leading)
                                .background(his.tint).clipShape(RoundedRectangle(cornerRadius: 8))
                        }

                        if practiceMode == .blitz {
                            blitzView
                        } else if lesson.qas.indices.contains(qaIdx) {
                            let qa = lesson.qas[qaIdx]
                            HStack {
                                Text("第 \(qaIdx + 1) / \(lesson.qas.count) 问").font(SeptemFonts.mono(12, weight: .semibold)).foregroundStyle(SeptemPalette.muted)
                                Spacer()
                                Button("上一问") { if qaIdx > 0 { qaIdx -= 1; resetQA() } }.buttonStyle(PaperSecondaryButtonStyle(compact: true))
                                Button("下一问") { if qaIdx + 1 < lesson.qas.count { qaIdx += 1; resetQA() } }.buttonStyle(PaperSecondaryButtonStyle(compact: true))
                            }
                            Text(qa.question).font(SeptemFonts.ui(16, weight: .semibold)).foregroundStyle(SeptemPalette.ink)

                            if practiceMode == .cloze {
                                clozeView(lesson: lesson, qa: qa)
                            } else {
                                dictationView(lesson: lesson, qa: qa)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func resetQA() {
        dictationInput = ""; showDiff = false; selectedClozeTokens = []; clozeChecked = false
    }

    private func extractClozeTargets(lesson: HistoryDictationLesson, answer: String) -> [String] {
        var hits: [String] = []
        for kp in lesson.keyPoints where answer.contains(kp) && !hits.contains(kp) {
            hits.append(kp)
            if hits.count >= 2 { return hits }
        }
        if let rx = try? NSRegularExpression(pattern: #"《[^》]+》|\d{4}(?:[.—年]\d{1,2})?"#) {
            let ns = answer as NSString
            for m in rx.matches(in: answer, range: NSRange(location: 0, length: ns.length)) {
                let s = ns.substring(with: m.range)
                if !hits.contains(s) { hits.append(s) }
                if hits.count >= 2 { break }
            }
        }
        if hits.isEmpty {
            let cleaned = answer.replacingOccurrences(of: "。", with: "")
            let endIdx = cleaned.index(cleaned.startIndex, offsetBy: min(6, cleaned.count))
            hits.append(String(cleaned[..<endIdx]))
        }
        return hits
    }

    private func clozeView(lesson: HistoryDictationLesson, qa: HistoryQAItem) -> some View {
        let targets = extractClozeTargets(lesson: lesson, answer: qa.answer)
        let distractors = ["《马关条约》", "1919年", "维新派", "北洋军阀"].filter { !targets.contains($0) && !qa.answer.contains($0) }.prefix(2)
        let pool = (targets + Array(distractors)).sorted()
        var display = qa.answer
        for (i, t) in targets.enumerated() {
            let filled = i < selectedClozeTokens.count ? selectedClozeTokens[i] : "＿＿＿＿"
            display = display.replacingOccurrences(of: t, with: "【\(filled)】")
        }
        let allCorrect = clozeChecked && selectedClozeTokens == targets
        return VStack(alignment: .leading, spacing: 12) {
            Text(display)
                .font(SeptemFonts.reading(15.5)).lineSpacing(6)
                .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                .background(SeptemPalette.paper).clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(SeptemPalette.border, lineWidth: 1))

            SectionLabel("点击候选词依次填入空位（含 2 个干扰项）")
            HStack(spacing: 8) {
                ForEach(pool, id: \.self) { tok in
                    let used = selectedClozeTokens.contains(tok)
                    Button(tok) {
                        guard !clozeChecked else { return }
                        if used {
                            selectedClozeTokens.removeAll { $0 == tok }
                        } else if selectedClozeTokens.count < targets.count {
                            selectedClozeTokens.append(tok)
                        }
                    }
                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                    .opacity(used ? 0.45 : 1.0)
                }
                Spacer()
                Button("清空") { selectedClozeTokens = []; clozeChecked = false }.buttonStyle(PaperSecondaryButtonStyle(compact: true))
                Button("核对") {
                    clozeChecked = true
                    if selectedClozeTokens == targets {
                        recordLessonScore(lesson: lesson, accuracy: 0.90)
                    }
                }
                .buttonStyle(SubjectPrimaryButtonStyle(subject: his, compact: true))
                .disabled(selectedClozeTokens.count < targets.count)
            }
            if clozeChecked {
                Text(allCorrect ? "✓ 全部填对！已计入通关进度。" : "有误：正确顺序为 \(targets.joined(separator: "、"))")
                    .font(SeptemFonts.ui(13, weight: .semibold))
                    .foregroundStyle(allCorrect ? SeptemPalette.success : SeptemPalette.error)
            }
        }
    }

    private func dictationView(lesson: HistoryDictationLesson, qa: HistoryQAItem) -> some View {
        let diff = ChineseDictationDiff.compare(expected: qa.answer, input: dictationInput)
        let passed = diff.accuracy >= 0.85
        return VStack(alignment: .leading, spacing: 10) {
            TextEditor(text: $dictationInput)
                .font(SeptemFonts.ui(14))
                .frame(minHeight: 88, maxHeight: 130)
                .scrollContentBackground(.hidden)
                .padding(8)
                .background(SeptemPalette.paper)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(SeptemPalette.border, lineWidth: 1))
            HStack {
                Text("忽略标点、书名号《》、括号与序号①②③；≥85% 通关。")
                    .font(SeptemFonts.ui(11.5)).foregroundStyle(SeptemPalette.muted)
                Spacer()
                Button("翻面自评") { dictationInput = qa.answer; showDiff = true; recordLessonScore(lesson: lesson, accuracy: 0.85) }
                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                Button("批改") {
                    showDiff = true
                    recordLessonScore(lesson: lesson, accuracy: diff.accuracy)
                }
                .buttonStyle(SubjectPrimaryButtonStyle(subject: his, compact: true))
            }
            if showDiff {
                HStack {
                    Text(String(format: "匹配准确率：%.0f%% %@", diff.accuracy * 100, passed ? "· 通关盖印！" : "· 未达标"))
                        .font(SeptemFonts.mono(13, weight: .semibold))
                        .foregroundStyle(passed ? SeptemPalette.success : SeptemPalette.error)
                    Spacer()
                    if !passed {
                        Button("只练错处") {
                            retryOnlyWrong = true
                            let wrongChars = diff.tokens.filter { $0.kind != .match }.compactMap(\.expected).joined()
                            dictationInput = wrongChars.isEmpty ? "" : ""
                            showDiff = false
                        }
                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                    }
                }
                let shownTokens = retryOnlyWrong ? diff.tokens.filter { $0.kind != .match } : diff.tokens
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 26), spacing: 4)], spacing: 4) {
                    ForEach(shownTokens) { tok in
                        let col: Color = tok.kind == .match ? SeptemPalette.success : (tok.kind == .wrong ? Color(hex: "#B84739") : (tok.kind == .missing ? Color(hex: "#C58B2A") : SeptemPalette.muted))
                        VStack(spacing: 1) {
                            Text(tok.expected ?? tok.char).font(SeptemFonts.reading(13.5)).strikethrough(tok.kind == .extra)
                            Text(tok.kind == .match ? "✓" : (tok.kind == .missing ? "缺" : (tok.kind == .wrong ? "误" : "多")))
                                .font(.system(size: 8.5)).foregroundStyle(col)
                        }
                        .padding(.horizontal, 4).padding(.vertical, 2)
                        .background(col.opacity(0.12)).clipShape(RoundedRectangle(cornerRadius: 4))
                    }
                }
            }
        }
    }

    private var blitzView: some View {
        VStack(alignment: .leading, spacing: 12) {
            if blitzItems.isEmpty {
                Button("抽取 5 题闪电盲盒（接入 SM-2 复习）") {
                    let all = lessons.flatMap { lsn in lsn.qas.map { (lsn, $0) } }
                    blitzItems = Array(all.shuffled().prefix(5))
                    blitzCursor = 0; blitzRevealed = false
                }
                .buttonStyle(SubjectPrimaryButtonStyle(subject: his))
            } else if blitzCursor < blitzItems.count {
                let pair = blitzItems[blitzCursor]
                Text("盲盒第 \(blitzCursor + 1) / \(blitzItems.count) 题 · \(pair.0.sealTitle)")
                    .font(SeptemFonts.mono(12)).foregroundStyle(his.deep)
                Text(pair.1.question).font(SeptemFonts.ui(16, weight: .semibold))
                if blitzRevealed {
                    Text(pair.1.answer).font(SeptemFonts.ui(14)).padding(12).frame(maxWidth: .infinity, alignment: .leading).background(his.tint).clipShape(RoundedRectangle(cornerRadius: 8))
                    HStack(spacing: 10) {
                        Button("没背出 (q=1)") { onRecordReviewQuality?(pair.0.kpId, 1); nextBlitz() }.buttonStyle(PaperSecondaryButtonStyle(compact: true))
                        Button("模糊 (q=3)") { onRecordReviewQuality?(pair.0.kpId, 3); nextBlitz() }.buttonStyle(PaperSecondaryButtonStyle(compact: true))
                        Button("秒答 (q=5)") { onRecordReviewQuality?(pair.0.kpId, 5); nextBlitz() }.buttonStyle(SubjectPrimaryButtonStyle(subject: his, compact: true))
                    }
                } else {
                    Button("翻面看答案") { blitzRevealed = true }.buttonStyle(SubjectPrimaryButtonStyle(subject: his, compact: true))
                }
            } else {
                Text("✓ 5 题闪电盲盒完成，已同步 SM-2 复习队列！").font(SeptemFonts.ui(14, weight: .semibold)).foregroundStyle(SeptemPalette.success)
                Button("再来一盒") { blitzItems = [] }.buttonStyle(PaperSecondaryButtonStyle(compact: true))
            }
        }
    }

    private func nextBlitz() {
        blitzCursor += 1
        blitzRevealed = false
    }

    private func recordLessonScore(lesson: HistoryDictationLesson, accuracy: Double) {
        let prev = progressMap[lesson.id]
        let best = max(prev?.bestAccuracy ?? 0, accuracy)
        let stars = best >= 0.95 ? 3 : (best >= 0.85 ? 2 : (best >= 0.60 ? 1 : 0))
        let now = Int64(Date().timeIntervalSince1970)
        let passedAt = best >= 0.85 ? (prev?.passedAt ?? now) : prev?.passedAt
        let rec = HistoryDictationProgress(
            lessonKey: lesson.id, kpId: lesson.kpId, bestAccuracy: best,
            stars: stars, passedAt: passedAt, attempts: (prev?.attempts ?? 0) + 1
        )
        onSaveProgress?(rec)
        if best >= 0.85 && (prev?.bestAccuracy ?? 0) < 0.85 {
            extraQuote = lesson.memoryTip ?? lesson.heading
            extraAcc = best
            showExtraModal = true
        }
    }

    private var extraNewspaperCard: some View {
        VStack(spacing: 14) {
            Text("号 外！").font(SeptemFonts.reading(30, weight: .bold)).foregroundStyle(Color(hex: "#8F2D22"))
            Text("近代史默写达人诞生").font(SeptemFonts.ui(18, weight: .semibold))
            Text(String(format: "本关最佳准确率：%.0f%%", extraAcc * 100)).font(SeptemFonts.mono(15, weight: .bold)).foregroundStyle(his.deep)
            Text("“\(extraQuote)”").font(SeptemFonts.reading(14)).multilineTextAlignment(.center).padding(12).background(his.tint).clipShape(RoundedRectangle(cornerRadius: 8))
            Button("收下朱印继续闯关") { showExtraModal = false }.buttonStyle(SubjectPrimaryButtonStyle(subject: his))
        }
        .padding(28)
        .frame(width: 380)
        .background(SeptemPalette.paper)
    }
}

// MARK: - Treaty Matching Game (Consumes vl.his.g8a.treaty_cmp)

public struct TreatyMatchGameView: View {
    public let treatyLesson: VisualLesson?
    public let subjectColor: SubjectColorSet

    @State private var selectedTreaty: String?
    @State private var matched: Set<String> = []
    @State private var feedback: String = "先点左侧条约，再点右侧对应条款！"
    @State private var isSniperMode: Bool = false
    @State private var sniperIdx: Int = 0

    private var pairs: [(treaty: String, clause: String)] {
        let cols = treatyLesson?.payload.columns ?? ["维度", "《南京条约》", "《天津条约》", "《北京条约》", "《马关条约》", "《辛丑条约》"]
        let clauseRow = treatyLesson?.payload.comparisonRows?.first(where: { $0.aspect.contains("特权") || $0.aspect.contains("条款") })?.values
            ?? ["五口通商、割香港岛、协定关税", "外国军舰商船长江自由航行", "割九龙半岛南端", "允许在通商口岸开设工厂", "保证严禁人民参加反帝活动"]
        let treaties = Array(cols.dropFirst())
        return zip(treaties, clauseRow).map { ($0, $1) }
    }

    public init(treatyLesson: VisualLesson?, subjectColor: SubjectColorSet) {
        self.treatyLesson = treatyLesson
        self.subjectColor = subjectColor
    }

    public var body: some View {
        let rightPool = (pairs.map(\.clause) + ["裁撤冗官冗员，允许士民上书言事", "鼓励私人兴办工矿企业"]).sorted()
        return PaperCard(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    SectionLabel(isSniperMode ? "最字题狙击（反向选条约）" : "五大不平等条约对对碰")
                    Spacer()
                    Button(isSniperMode ? "切回连线配对" : "挑战「最字题狙击」") { isSniperMode.toggle() }
                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                    Button("重置") { matched.removeAll(); selectedTreaty = nil; feedback = "已重置，请重新配对。" }
                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                }

                if isSniperMode {
                    let prompts = [
                        ("最能体现清政府沦为帝国主义统治工具", "《辛丑条约》"),
                        ("标志着侵略方式从商品输出转向资本输出", "《马关条约》"),
                        ("赋予外国商船和军舰长江各口岸自由航行权", "《天津条约》"),
                    ]
                    let cur = prompts[sniperIdx % prompts.count]
                    Text("情境题：\(cur.0)").font(SeptemFonts.ui(16, weight: .semibold))
                    HStack(spacing: 8) {
                        ForEach(pairs.map(\.treaty), id: \.self) { t in
                            Button(t) {
                                feedback = t == cur.1 ? "✓ 命中！\(cur.1)" : "再想想：商品输出看五口，资本输出看设厂，工具地位看严禁反帝。"
                                if t == cur.1 { sniperIdx += 1 }
                            }
                            .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                        }
                    }
                    Text(feedback).font(SeptemFonts.ui(13, weight: .medium)).foregroundStyle(subjectColor.deep)
                } else {
                    Text(feedback).font(SeptemFonts.ui(12.5, weight: .medium)).foregroundStyle(subjectColor.deep)
                    HStack(alignment: .top, spacing: 20) {
                        VStack(spacing: 8) {
                            ForEach(pairs, id: \.treaty) { p in
                                let done = matched.contains(p.treaty)
                                let active = selectedTreaty == p.treaty
                                Button {
                                    guard !done else { return }
                                    selectedTreaty = p.treaty
                                } label: {
                                    HStack {
                                        Text(p.treaty).font(SeptemFonts.ui(13.5, weight: .semibold))
                                        Spacer()
                                        if done { Text("朱印✓").font(SeptemFonts.mono(11)).foregroundStyle(Color(hex: "#B84739")) }
                                    }
                                    .padding(10)
                                    .frame(maxWidth: .infinity)
                                    .background(done ? SeptemPalette.successTint : (active ? subjectColor.tint : SeptemPalette.paper))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(active ? subjectColor.deep : SeptemPalette.border, lineWidth: active ? 1.8 : 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .frame(width: 190)

                        VStack(spacing: 8) {
                            ForEach(rightPool, id: \.self) { cl in
                                let done = pairs.first(where: { $0.clause == cl }).map { matched.contains($0.treaty) } ?? false
                                Button {
                                    guard let sel = selectedTreaty, !done else { return }
                                    if let pair = pairs.first(where: { $0.treaty == sel }), pair.clause == cl {
                                        matched.insert(sel)
                                        selectedTreaty = nil
                                        feedback = "✓ 配对成功：\(sel) → \(cl)"
                                    } else {
                                        feedback = "提示：商品输出看五口通商，长江航行看《天津》，设厂资本输出看《马关》，严禁反帝看《辛丑》。"
                                    }
                                } label: {
                                    Text(cl)
                                        .font(SeptemFonts.ui(12.5))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(10)
                                        .background(done ? SeptemPalette.successTint : SeptemPalette.paper)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(SeptemPalette.border, lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - 17-Seal Passport ("近代史通关文牒")

public struct HistoryPassportView: View {
    public let lessons: [HistoryDictationLesson]
    public let progressMap: [String: HistoryDictationProgress]
    public let subjectColor: SubjectColorSet
    public var onShowExtra: ((String, Double) -> Void)?

    public init(
        lessons: [HistoryDictationLesson],
        progressMap: [String: HistoryDictationProgress],
        subjectColor: SubjectColorSet,
        onShowExtra: ((String, Double) -> Void)? = nil
    ) {
        self.lessons = lessons
        self.progressMap = progressMap
        self.subjectColor = subjectColor
        self.onShowExtra = onShowExtra
    }

    public var body: some View {
        let passedCount = lessons.filter { (progressMap[$0.id]?.bestAccuracy ?? 0) >= 0.85 }.count
        PaperCard(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("近代史通关文牒").font(SeptemFonts.reading(22, weight: .semibold))
                        Text("集齐 17 枚考点地名朱文印章 · 当前 \(passedCount) / \(lessons.count)")
                            .font(SeptemFonts.mono(12.5)).foregroundStyle(SeptemPalette.muted)
                    }
                    Spacer()
                    if passedCount > 0 {
                        Button("查看「号外」战报") {
                            onShowExtra?("读史明智，以史为鉴！已完成 \(passedCount) 课朱印通关。", Double(passedCount) / Double(max(lessons.count, 1)))
                        }
                        .buttonStyle(SubjectPrimaryButtonStyle(subject: subjectColor, compact: true))
                    }
                }

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 6), spacing: 10) {
                    ForEach(Array(lessons.enumerated()), id: \.element.id) { idx, lsn in
                        let passed = (progressMap[lsn.id]?.bestAccuracy ?? 0) >= 0.85
                        VStack(spacing: 6) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(passed ? Color(hex: "#B84739") : SeptemPalette.paper)
                                    .frame(width: 58, height: 58)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(passed ? Color(hex: "#8F2D22") : SeptemPalette.border, lineWidth: passed ? 2 : 1)
                                    )
                                Text(lsn.sealTitle)
                                    .font(SeptemFonts.reading(11, weight: .bold))
                                    .multilineTextAlignment(.center)
                                    .foregroundStyle(passed ? .white : SeptemPalette.muted)
                                    .padding(4)
                            }
                            Text("第\(idx + 1)关").font(SeptemFonts.mono(10)).foregroundStyle(SeptemPalette.muted)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - 5-Node Interactive Long March Sandbox

public struct LongMarchSandboxView: View {
    let subjectColor: SubjectColorSet
    @State private var selectedIdx: Int = 1

    private let nodes: [(title: String, time: String, meaning: String)] = [
        ("中央苏区出发", "1934.10", "博古、李德“左”的错误致第五次反围剿失败，被迫战略转移。"),
        ("遵义会议", "1935.1", "生死攸关的转折点！开始确立毛泽东领导地位，中共从幼年走向成熟。"),
        ("四渡赤水", "1935 春", "声东击西，打乱敌人追剿计划！"),
        ("巧渡金沙江", "1935.5", "跳出数十万敌人的包围圈！"),
        ("甘肃会宁会师", "1936.10", "红军三大主力会师，长征胜利结束！"),
    ]

    public init(subjectColor: SubjectColorSet) {
        self.subjectColor = subjectColor
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel("红军长征五节点沙盘")
            HStack(spacing: 6) {
                ForEach(Array(nodes.enumerated()), id: \.offset) { idx, node in
                    Button { selectedIdx = idx } label: {
                        VStack(spacing: 3) {
                            Text(node.time).font(SeptemFonts.mono(10)).foregroundStyle(idx == selectedIdx ? .white : subjectColor.deep)
                            Text(node.title).font(SeptemFonts.ui(11.5, weight: .semibold)).foregroundStyle(idx == selectedIdx ? .white : SeptemPalette.ink)
                        }
                        .padding(.horizontal, 10).padding(.vertical, 7)
                        .frame(maxWidth: .infinity)
                        .background(idx == selectedIdx ? Color(hex: "#B84739") : SeptemPalette.paper)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(subjectColor.main.opacity(0.45), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    if idx < nodes.count - 1 {
                        Text("→").font(SeptemFonts.mono(12)).foregroundStyle(SeptemPalette.muted)
                    }
                }
            }
            Text("\(nodes[selectedIdx].title)（\(nodes[selectedIdx].time)）：\(nodes[selectedIdx].meaning)")
                .font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.ink2)
                .padding(10).frame(maxWidth: .infinity, alignment: .leading)
                .background(subjectColor.tint).clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}
