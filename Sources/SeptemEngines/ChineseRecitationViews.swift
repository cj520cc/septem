import AppKit
import Combine
import SeptemCore
import SeptemDesign
import SwiftUI
import UniformTypeIdentifiers

// MARK: - Shared Line-by-Line Dictation Diff Engine (0-Typo Pass Gate)

public struct RecitationLineDiffResult: Identifiable, Sendable {
    public let id: Int
    public let expectedLine: String
    public let tokens: [DictationToken]
    public let accuracy: Double
    public let errorCount: Int
    public var isExactPass: Bool { errorCount == 0 }
}

public struct RecitationWrongEntry: Identifiable, Hashable, Sendable {
    public var id: String { "\(lineIndex)::\(expected)::\(actual)::\(kind)" }
    public let lineIndex: Int
    public let contextLine: String
    public let expected: String
    public let actual: String
    public let kind: String
}

public struct RecitationFullDiff: Sendable {
    public let lines: [RecitationLineDiffResult]
    public let totalChars: Int
    public let matchedChars: Int
    public let errorCount: Int
    public let wrongEntries: [RecitationWrongEntry]
    public var accuracy: Double { totalChars == 0 ? 1.0 : Double(matchedChars) / Double(totalChars) }
    public var isExactPass: Bool { errorCount == 0 && totalChars > 0 }
}

public enum ChineseRecitationDiffEngine {
    private static let stripSet: Set<Character> = Set(" \n\r\t　，。！？；：、“”‘’—…《》〈〉（）()【】[]·,.!?;:①②③④⑤⑥⑦⑧⑨⑩")

    public static func cleanChars(_ s: String) -> [Character] {
        Array(s).filter { !stripSet.contains($0) }
    }

    public static func compareLines(expectedLines: [String], input: String) -> RecitationFullDiff {
        let nonEmptyExpected = expectedLines.filter { !cleanChars($0).isEmpty }
        guard !nonEmptyExpected.isEmpty else {
            return RecitationFullDiff(lines: [], totalChars: 0, matchedChars: 0, errorCount: 0, wrongEntries: [])
        }
        let expectedJoined = nonEmptyExpected.joined()
        let overall = ChineseDictationDiff.compare(expected: expectedJoined, input: input)

        // Map overall tokens back onto each expected line by consuming expected character counts.
        var lineBuckets: [[DictationToken]] = Array(repeating: [], count: nonEmptyExpected.count)
        let lineLengths = nonEmptyExpected.map { cleanChars($0).count }
        var curLine = 0
        var consumedInLine = 0
        for tok in overall.tokens {
            if tok.kind == .extra {
                let targetIdx = min(curLine, nonEmptyExpected.count - 1)
                lineBuckets[targetIdx].append(tok)
            } else {
                while curLine < nonEmptyExpected.count - 1 && consumedInLine >= lineLengths[curLine] {
                    curLine += 1
                    consumedInLine = 0
                }
                lineBuckets[curLine].append(tok)
                consumedInLine += 1
            }
        }

        var lineResults: [RecitationLineDiffResult] = []
        var totalChars = 0
        var matchedChars = 0
        var errorCount = 0
        var wrongs: [RecitationWrongEntry] = []

        for idx in nonEmptyExpected.indices {
            let expText = nonEmptyExpected[idx]
            let toks = lineBuckets[idx]
            let lineLen = lineLengths[idx]
            let matched = toks.filter { $0.kind == .match }.count
            let errs = toks.filter { $0.kind != .match }.count
            let acc = lineLen == 0 ? 1.0 : Double(matched) / Double(lineLen)
            lineResults.append(RecitationLineDiffResult(id: idx, expectedLine: expText, tokens: toks, accuracy: acc, errorCount: errs))
            totalChars += lineLen
            matchedChars += matched
            errorCount += errs
            for tok in toks where tok.kind != .match {
                let expStr = tok.expected ?? "（多字）"
                let actStr = tok.kind == .missing ? "（漏字）" : tok.char
                let kindLabel = tok.kind == .wrong ? "错字" : (tok.kind == .missing ? "漏字" : "多字")
                wrongs.append(RecitationWrongEntry(lineIndex: idx, contextLine: expText, expected: expStr, actual: actStr, kind: kindLabel))
            }
        }

        return RecitationFullDiff(lines: lineResults, totalChars: totalChars, matchedChars: matchedChars, errorCount: errorCount, wrongEntries: wrongs)
    }
}

// MARK: - Reusable Multiline Line-by-Line Dictation Component

public struct ChineseLineDictationView: View {
    public let title: String
    public let expectedLines: [String]
    public let hintText: String
    public let accent: SubjectColorSet
    public var onResult: ((RecitationFullDiff) -> Void)?

    @State private var inputText: String = ""
    @State private var result: RecitationFullDiff?
    @State private var retryLineIndices: [Int]?

    public init(
        title: String,
        expectedLines: [String],
        hintText: String = "无需输入标点与换行，系统自动忽略标点；错/漏/多 1 个汉字均不能盖章过关。",
        accent: SubjectColorSet = SubjectColorSet.forSubject("chinese"),
        onResult: ((RecitationFullDiff) -> Void)? = nil
    ) {
        self.title = title
        self.expectedLines = expectedLines
        self.hintText = hintText
        self.accent = accent
        self.onResult = onResult
    }

    private var activeLines: [String] {
        if let idxs = retryLineIndices, !idxs.isEmpty {
            return idxs.compactMap { expectedLines.indices.contains($0) ? expectedLines[$0] : nil }
        }
        return expectedLines
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                if let idxs = retryLineIndices {
                    SubjectCapsule(title: "只重默错句（\(idxs.count) 句）", subject: accent)
                    Button("改默全段") {
                        retryLineIndices = nil
                        inputText = ""
                        result = nil
                    }
                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                } else {
                    Text(title).font(SeptemFonts.ui(13.5, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
                }
                Spacer()
                Text(hintText)
                    .font(SeptemFonts.ui(11.5))
                    .foregroundStyle(SeptemPalette.muted)
                    .lineLimit(1)
            }

            TextEditor(text: $inputText)
                .font(SeptemFonts.reading(16))
                .frame(minHeight: 130, maxHeight: 220)
                .scrollContentBackground(.hidden)
                .padding(10)
                .background(SeptemPalette.paper)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(SeptemPalette.border, lineWidth: 1))

            HStack(spacing: 10) {
                Button("提交批改") {
                    let diff = ChineseRecitationDiffEngine.compareLines(expectedLines: activeLines, input: inputText)
                    result = diff
                    onResult?(diff)
                }
                .buttonStyle(SubjectPrimaryButtonStyle(subject: accent, compact: true))
                .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                Button("清空重写") {
                    inputText = ""
                    result = nil
                }
                .buttonStyle(PaperSecondaryButtonStyle(compact: true))

                if let res = result {
                    Spacer()
                    let statusText = res.isExactPass
                        ? "零错字满分过关 ✓"
                        : String(format: "匹配 %.0f%% · 错/漏/多 %d 字（需 0 错字方可盖章）", res.accuracy * 100, res.errorCount)
                    Text(statusText)
                        .font(SeptemFonts.mono(12.5, weight: .semibold))
                        .foregroundStyle(res.isExactPass ? SeptemPalette.success : SeptemPalette.error)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(res.isExactPass ? SeptemPalette.successTint : SeptemPalette.errorTint)
                        .clipShape(Capsule())
                }
            }

            if let res = result {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(res.lines) { lineRes in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Text("第 \(lineRes.id + 1) 句")
                                    .font(SeptemFonts.mono(10.5, weight: .semibold))
                                    .foregroundStyle(lineRes.isExactPass ? SeptemPalette.success : SeptemPalette.error)
                                Text(lineRes.isExactPass ? "全对 ✓" : "差 \(lineRes.errorCount) 字")
                                    .font(SeptemFonts.ui(10.5))
                                    .foregroundStyle(lineRes.isExactPass ? SeptemPalette.success : SeptemPalette.error)
                            }
                            FlowTokenWrap(tokens: lineRes.tokens)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(lineRes.isExactPass ? SeptemPalette.successTint.opacity(0.45) : SeptemPalette.paper)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(lineRes.isExactPass ? SeptemPalette.success.opacity(0.25) : SeptemPalette.error.opacity(0.25), lineWidth: 1))
                    }

                    if !res.wrongEntries.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                SectionLabel("本次错字清单（共 \(res.wrongEntries.count) 处）")
                                Spacer()
                                if retryLineIndices == nil {
                                    let wrongLines = Array(Set(res.wrongEntries.map(\.lineIndex))).sorted()
                                    Button("只重默这 \(wrongLines.count) 句") {
                                        retryLineIndices = wrongLines
                                        inputText = ""
                                        result = nil
                                    }
                                    .buttonStyle(SubjectPrimaryButtonStyle(subject: accent, compact: true))
                                }
                            }
                            ForEach(res.wrongEntries) { item in
                                HStack(spacing: 8) {
                                    Text(item.kind)
                                        .font(SeptemFonts.ui(10.5, weight: .semibold))
                                        .foregroundStyle(SeptemPalette.error)
                                        .padding(.horizontal, 6).padding(.vertical, 2)
                                        .background(SeptemPalette.errorTint)
                                        .clipShape(RoundedRectangle(cornerRadius: 4))
                                    Text("应写「\(item.expected)」 → 你写成了「\(item.actual)」")
                                        .font(SeptemFonts.ui(12.5, weight: .medium))
                                        .foregroundStyle(SeptemPalette.ink)
                                    Spacer()
                                    Text(item.contextLine)
                                        .font(SeptemFonts.ui(11))
                                        .foregroundStyle(SeptemPalette.muted)
                                        .lineLimit(1)
                                }
                            }
                        }
                        .padding(12)
                        .background(SeptemPalette.errorTint.opacity(0.45))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
        .onChange(of: expectedLines) { _, _ in
            retryLineIndices = nil
            inputText = ""
            result = nil
        }
    }
}

private struct FlowTokenWrap: View {
    let tokens: [DictationToken]

    var body: some View {
        let cols = [GridItem(.adaptive(minimum: 26, maximum: 34), spacing: 3, alignment: .leading)]
        LazyVGrid(columns: cols, alignment: .leading, spacing: 4) {
            ForEach(tokens) { tok in
                let ok = tok.kind == .match
                VStack(spacing: 1) {
                    Text(tok.expected ?? tok.char)
                        .font(SeptemFonts.reading(15))
                        .foregroundStyle(ok ? SeptemPalette.ink : SeptemPalette.error)
                    Text(ok ? " " : (tok.kind == .missing ? "漏" : (tok.kind == .wrong ? "错" : "多")))
                        .font(.system(size: 8.5, weight: .semibold))
                        .foregroundStyle(SeptemPalette.error)
                }
                .frame(minWidth: 24)
                .padding(.vertical, 2)
                .background(ok ? Color.clear : SeptemPalette.errorTint)
                .clipShape(RoundedRectangle(cornerRadius: 4))
            }
        }
    }
}

// MARK: - Main Chinese Recitation Hub View (Issue #12)

public struct ChineseRecitationHubView: View {
    public enum HubTab: String, CaseIterable, Hashable {
        case map = "20天闯关图"
        case recite = "遮字·拼图·录音"
        case dictation = "双通道默写·听写"
        case traps = "找茬·错字炼金"
        case notes = "注释·主旨·常识"
    }

    public enum ReciteSubMode: String, CaseIterable, Hashable {
        case fade = "渐进遮字"
        case puzzle = "拼图归位"
        case relay = "闪电接龙"
        case studio = "录音棚"
    }

    public enum DictationSubMode: String, CaseIterable, Hashable {
        case paper = "纸笔翻牌"
        case keyboard = "键盘精批"
        case ttsTeacher = "TTS听写"
    }

    public enum NotesSubMode: String, CaseIterable, Hashable {
        case treasure = "原文点词"
        case pair = "释义连连看"
        case tongjia = "通假字专题"
        case themeLock = "主旨密码锁"
        case literature = "文学常识"
    }

    public let passages: [RecitationPassage]
    public let plan: [RecitationDayPlan]
    public let wordlists: [RecitationWordlistGroup]
    @ObservedObject public var speech: SpeechService
    public let progressMap: [String: RecitationProgressRecord]
    public let mistakes: [RecitationMistakeRecord]

    public var onSaveProgress: ((RecitationProgressRecord) -> Void)?
    public var onRecordMistake: ((String, String, String, String) -> Void)?
    public var onResolveMistake: ((String, String, Bool) -> Void)?
    public var onSyncKPMastery: ((String, Int) -> Void)?
    public var onOpenReader: ((String) -> Void)?
    public var onOpenKP: ((String, String) -> Void)?

    @AppStorage("septem.recitation.startDateISO") private var customStartDateISO: String = ""
    @AppStorage("septem.recitation.calendarMode") private var isCalendarMode: Bool = false

    @State private var hubTab: HubTab = .map
    @State private var selectedDayIndex: Int = 1
    @State private var selectedPassageId: String = "rp.ye_wang"
    @State private var scopeFromSeg: Int = 1
    @State private var scopeToSeg: Int = 4
    @State private var showOriginalSchedule: Bool = false
    @State private var toastMsg: String?

    // Recite states
    @State private var reciteMode: ReciteSubMode = .fade
    @State private var fadeLevel: Int = 0 // 0=100%, 1=75%, 2=50%, 3=首字韵脚, 4=0%
    @State private var fadeQuizOpen: Bool = false
    @State private var fadeQuizInput: String = ""
    @State private var puzzleOrder: [Int] = []
    @State private var puzzlePool: [Int] = []
    @State private var puzzleCombo: Int = 0
    @State private var proseAnswers: [Int: String] = [:]
    @State private var relayQuestions: [RelayQuestion] = []
    @State private var relayIdx: Int = 0
    @State private var relayScore: Int = 0
    @State private var relayFeedback: String?
    @State private var relayTimed: Bool = true
    @State private var relaySecondsLeft: Int = 15
    @State private var relayTimer: Timer?
    @State private var stumbleIndices: Set<Int> = []

    // Dictation states
    @State private var dictationMode: DictationSubMode = .paper
    @State private var useWordlistMode: Bool = false
    @State private var selectedLessonFilter: String = "全部 9 课（137 词）"
    @State private var paperRevealed: Bool = false
    @State private var paperLineChecks: [Int: Bool] = [:]
    @State private var paperWrongDrafts: [Int: String] = [:]

    // TTS Teacher states
    @State private var ttsRate: Double = 0.85
    @State private var ttsRepeats: Int = 2
    @State private var ttsIntervalSec: Int = 5
    @State private var ttsRunning: Bool = false
    @State private var ttsPaused: Bool = false
    @State private var ttsQueue: [RecitationWordItem] = []
    @State private var ttsCurrentIdx: Int = 0
    @State private var ttsRepeatLeft: Int = 0
    @State private var ttsCountdown: Int = 0
    @State private var ttsFinishedReview: Bool = false
    @State private var ttsWordChecks: [String: Bool] = [:]
    @State private var ttsCountdownTimer: Timer?

    // Traps & Alchemy states
    @State private var trapIndex: Int = 0
    @State private var trapSolved: Bool = false
    @State private var trapMessage: String?
    @State private var showResolvedMistakes: Bool = false
    @State private var alchemyPracticeItem: RecitationMistakeRecord?
    @State private var alchemyInput: String = ""
    @State private var alchemyFeedback: String?

    // Notes / Theme / Literature states
    @State private var notesMode: NotesSubMode = .treasure
    @State private var selectedNotePopup: RecitationNote?
    @State private var unlockedNoteTerms: Set<String> = []
    @State private var pairLeftItems: [MatchEntry] = []
    @State private var pairRightItems: [MatchEntry] = []
    @State private var pairSelectedLeft: String?
    @State private var pairMatchedIds: Set<String> = []
    @State private var pairAttempts: Int = 0
    @State private var pairCorrect: Int = 0
    @State private var tongjiaIdx: Int = 0
    @State private var tongjiaSelected: String?
    @State private var themeSlots: [String] = []
    @State private var themeUnlocked: Bool = false
    @State private var themePool: [String] = []
    @State private var litPairsLeft: [MatchEntry] = []
    @State private var litPairsRight: [MatchEntry] = []
    @State private var litSelectedLeft: String?
    @State private var litMatchedIds: Set<String> = []
    @State private var litAttempts: Int = 0

    private let chi = SubjectColorSet.forSubject("chinese")

    public init(
        passages: [RecitationPassage],
        plan: [RecitationDayPlan],
        wordlists: [RecitationWordlistGroup],
        speech: SpeechService,
        progressMap: [String: RecitationProgressRecord] = [:],
        mistakes: [RecitationMistakeRecord] = [],
        onSaveProgress: ((RecitationProgressRecord) -> Void)? = nil,
        onRecordMistake: ((String, String, String, String) -> Void)? = nil,
        onResolveMistake: ((String, String, Bool) -> Void)? = nil,
        onSyncKPMastery: ((String, Int) -> Void)? = nil,
        onOpenReader: ((String) -> Void)? = nil,
        onOpenKP: ((String, String) -> Void)? = nil
    ) {
        self.passages = passages
        self.plan = plan
        self.wordlists = wordlists
        self.speech = speech
        self.progressMap = progressMap
        self.mistakes = mistakes
        self.onSaveProgress = onSaveProgress
        self.onRecordMistake = onRecordMistake
        self.onResolveMistake = onResolveMistake
        self.onSyncKPMastery = onSyncKPMastery
        self.onOpenReader = onOpenReader
        self.onOpenKP = onOpenKP
    }

    private var currentPassage: RecitationPassage? {
        passages.first { $0.id == selectedPassageId } ?? passages.first
    }

    private var scopedLines: [RecitationLine] {
        guard let p = currentPassage else { return [] }
        let lo = max(1, min(scopeFromSeg, p.totalSegments))
        let hi = max(lo, min(scopeToSeg, p.totalSegments))
        return p.segments.filter { $0.index >= lo && $0.index <= hi }.flatMap(\.lines)
    }

    private var allTraps: [(passage: RecitationPassage, trap: RecitationTypoTrap)] {
        passages.flatMap { p in p.typoTraps.map { (p, $0) } }
    }

    private var unresolvedMistakes: [RecitationMistakeRecord] {
        mistakes.filter { !$0.resolved }
    }

    private var dueReviewPassages: [RecitationPassage] {
        let now = Int64(Date().timeIntervalSince1970)
        return passages.filter { p in
            guard let rec = progressMap[p.id] else { return false }
            let due = (rec.nextReviewAt ?? Int64.max) <= now
            let hasMistake = unresolvedMistakes.contains { $0.passageId == p.id }
            return due || hasMistake
        }
    }

    private var completedDaysCount: Int {
        plan.filter { isDayCompleted($0) }.count
    }

    private var completedPassagesCount: Int {
        passages.filter { isPassageFullyPassed($0) }.count
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                SegmentedModeBar(items: HubTab.allCases.map { ($0, $0.rawValue) }, selection: $hubTab, subject: chi)
                Spacer()
                if let toastMsg {
                    Text(toastMsg)
                        .font(SeptemFonts.ui(12, weight: .semibold))
                        .foregroundStyle(SeptemPalette.success)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(SeptemPalette.successTint)
                        .clipShape(Capsule())
                }
            }

            switch hubTab {
            case .map: mapView
            case .recite: reciteView
            case .dictation: dictationView
            case .traps: trapsAndAlchemyView
            case .notes: notesAndThemeView
            }
        }
        .onDisappear {
            stopTTSTeacher()
            relayTimer?.invalidate()
        }
        .onAppear {
            if let first = passages.first, !passages.contains(where: { $0.id == selectedPassageId }) {
                selectedPassageId = first.id
                scopeFromSeg = 1
                scopeToSeg = first.totalSegments
            }
            if pairLeftItems.isEmpty, let p = currentPassage { setupNotePairs(for: p) }
            if litPairsLeft.isEmpty { setupLiteraturePairs() }
            if themePool.isEmpty, let p = currentPassage { setupThemeLock(for: p) }
            if puzzlePool.isEmpty, let p = currentPassage { setupPuzzle(for: p) }
            if relayQuestions.isEmpty, let p = currentPassage { setupRelay(for: p) }
        }
    }

    // MARK: - Progress Helpers

    private func progress(for targetId: String) -> RecitationProgressRecord {
        progressMap[targetId] ?? RecitationProgressRecord(targetId: targetId)
    }

    private func kpId(for targetId: String) -> String {
        if targetId == "wordlist_4_5" { return "chi.kp.g8a_words" }
        guard let p = passages.first(where: { $0.id == targetId }) else { return "chi.kp.g8a_poems" }
        if p.category == "prose" { return "chi.kp.g8a_prose_notes" }
        if p.source.contains("第三单元") { return "chi.kp.g8a_poems" }
        return "chi.kp.g8a_lyric"
    }

    private func updateStamp(targetId: String, recite: Bool? = nil, dictation: Bool? = nil, notes: Bool? = nil, theme: Bool? = nil, accuracy: Double? = nil, dayIndex: Int? = nil) {
        var rec = progress(for: targetId)
        if let recite { rec.recitePassed = rec.recitePassed || recite }
        if let dictation { rec.dictationPassed = rec.dictationPassed || dictation }
        if let notes { rec.notesPassed = rec.notesPassed || notes }
        if let theme { rec.themePassed = rec.themePassed || theme }
        if let accuracy { rec.bestDictationAccuracy = max(rec.bestDictationAccuracy, accuracy) }
        if let dayIndex { rec.checkinDayIndex = dayIndex }

        let count = [rec.recitePassed, rec.dictationPassed, rec.notesPassed, rec.themePassed].filter { $0 }.count
        rec.stars = min(3, max(rec.stars, count >= 3 ? 3 : (count >= 2 ? 2 : (count >= 1 ? 1 : 0))))

        let now = Int64(Date().timeIntervalSince1970)
        if targetId == "wordlist_4_5" {
            if rec.dictationPassed && rec.passedAt == nil {
                rec.passedAt = now
                rec.nextReviewAt = now + 86_400
            }
        } else if let p = passages.first(where: { $0.id == targetId }), isPassageFullyPassed(p, with: rec), rec.passedAt == nil {
            rec.passedAt = now
            rec.nextReviewAt = now + 86_400
        }

        onSaveProgress?(rec)
        let quality = rec.passedAt != nil ? 5 : 4
        onSyncKPMastery?(kpId(for: targetId), quality)
        flashToast("✓ 印章已点亮并保存到本机")
    }

    private func advanceSpacedReview(for targetId: String) {
        let ladderDays: [Int64] = [1, 2, 4, 7, 15]
        var rec = progress(for: targetId)
        rec.reviewCount += 1
        let idx = min(rec.reviewCount, ladderDays.count - 1)
        let now = Int64(Date().timeIntervalSince1970)
        rec.nextReviewAt = now + ladderDays[idx] * 86_400
        onSaveProgress?(rec)
        onSyncKPMastery?(kpId(for: targetId), 5)
        flashToast("✓ 温故完成，下次安排在 \(ladderDays[idx]) 天后")
    }

    private func isPassageFullyPassed(_ p: RecitationPassage, with rec: RecitationProgressRecord? = nil) -> Bool {
        let r = rec ?? progress(for: p.id)
        if p.requirement == "notes_and_theme_optional_original" {
            return r.notesPassed && r.themePassed
        }
        if p.category == "prose" {
            return r.recitePassed && r.dictationPassed && r.notesPassed && r.themePassed
        }
        return r.recitePassed && r.dictationPassed
    }

    private func isTaskCompleted(_ t: RecitationTaskRef) -> Bool {
        if let wl = t.wordlistRef {
            return progress(for: wl).dictationPassed
        }
        guard let pid = t.passageId else { return false }
        let r = progress(for: pid)
        return t.requiredModes.allSatisfy { mode in
            switch mode {
            case "recite": return r.recitePassed
            case "dictate": return r.dictationPassed
            case "notes": return r.notesPassed
            case "theme": return r.themePassed
            default: return true
            }
        }
    }

    private func isTaskStarted(_ t: RecitationTaskRef) -> Bool {
        let id = t.passageId ?? t.wordlistRef ?? ""
        let r = progress(for: id)
        return r.recitePassed || r.dictationPassed || r.notesPassed || r.themePassed
    }

    private func isDayCompleted(_ day: RecitationDayPlan) -> Bool {
        !day.tasks.isEmpty && day.tasks.allSatisfy(isTaskCompleted)
    }

    private func isDayStarted(_ day: RecitationDayPlan) -> Bool {
        day.tasks.contains(where: isTaskStarted)
    }

    private func displayDate(for day: RecitationDayPlan) -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let baseStr = customStartDateISO.isEmpty ? (plan.first?.defaultDate ?? "2026-12-29") : customStartDateISO
        guard let base = fmt.date(from: baseStr),
              let d = Calendar.current.date(byAdding: .day, value: day.dayIndex - 1, to: base) else {
            return day.defaultDate
        }
        let out = DateFormatter()
        out.dateFormat = "M/d"
        return out.string(from: d)
    }

    private func flashToast(_ msg: String) {
        toastMsg = msg
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
            if toastMsg == msg { toastMsg = nil }
        }
    }

    private func selectPassage(_ pid: String, fromSeg: Int = 1, toSeg: Int? = nil) {
        selectedPassageId = pid
        if let p = passages.first(where: { $0.id == pid }) {
            scopeFromSeg = max(1, min(fromSeg, p.totalSegments))
            scopeToSeg = max(scopeFromSeg, min(toSeg ?? p.totalSegments, p.totalSegments))
            setupPuzzle(for: p)
            setupRelay(for: p)
            setupNotePairs(for: p)
            setupThemeLock(for: p)
            selectedNotePopup = nil
            paperRevealed = false
            paperLineChecks = [:]
            paperWrongDrafts = [:]
            fadeQuizOpen = false
            stumbleIndices = []
        }
    }

    // MARK: - 1. 山水行旅 · 20 天闯关图

    private var mapView: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Top summary bar
            PaperCard(padding: 18) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .center, spacing: 14) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("八上山水行旅 · 20 天背诵默写闯关图")
                                .font(SeptemFonts.reading(21, weight: .semibold))
                                .foregroundStyle(SeptemPalette.ink)
                            Text("27 篇古诗文（18 诗词 + 9 文言文）+ 第四、五单元 137 词听写 · 全部离线核验入库")
                                .font(SeptemFonts.ui(12.5))
                                .foregroundStyle(SeptemPalette.muted)
                        }
                        Spacer()
                        HStack(spacing: 8) {
                            Button(isCalendarMode ? "模式：按日历" : "模式：按顺序") {
                                isCalendarMode.toggle()
                            }
                            .buttonStyle(PaperSecondaryButtonStyle(compact: true))

                            Button("将起始日改为今天") {
                                let fmt = DateFormatter()
                                fmt.dateFormat = "yyyy-MM-dd"
                                customStartDateISO = fmt.string(from: Date())
                                flashToast("✓ 已顺延起始日为今天")
                            }
                            .buttonStyle(PaperSecondaryButtonStyle(compact: true))

                            Button("导出过关喜报 PNG") { exportCertificatePNG() }
                                .buttonStyle(SubjectPrimaryButtonStyle(subject: chi, compact: true))
                        }
                    }

                    HStack(spacing: 12) {
                        summaryBadge(label: "已过关天数", value: "\(completedDaysCount) / 20 天", color: chi.deep, bg: chi.tint)
                        summaryBadge(label: "已点亮诗文", value: "\(completedPassagesCount) / \(passages.count) 篇", color: SeptemPalette.success, bg: SeptemPalette.successTint)
                        summaryBadge(label: "今日温故", value: "\(dueReviewPassages.count) 篇", color: SeptemPalette.warning, bg: SeptemPalette.warningTint)
                        summaryBadge(label: "待消灭错字", value: "\(unresolvedMistakes.count) 个", color: SeptemPalette.error, bg: SeptemPalette.errorTint)
                        Spacer()
                    }

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(SeptemPalette.panel2).frame(height: 8)
                            Capsule().fill(chi.main)
                                .frame(width: max(8, geo.size.width * CGFloat(completedDaysCount) / 20.0), height: 8)
                        }
                    }
                    .frame(height: 8)
                }
            }

            // Spaced review queue
            if !dueReviewPassages.isEmpty {
                PaperCard(padding: 14, background: SeptemPalette.warningTint.opacity(0.6), borderColor: SeptemPalette.warning.opacity(0.3)) {
                    HStack(spacing: 10) {
                        Text("🔔 今日温故").font(SeptemFonts.ui(13, weight: .semibold)).foregroundStyle(SeptemPalette.warning)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(dueReviewPassages.prefix(6)) { p in
                                    HStack(spacing: 6) {
                                        Button("《\(p.title)》快练") {
                                            selectPassage(p.id)
                                            reciteMode = .relay
                                            hubTab = .recite
                                        }
                                        .buttonStyle(.plain)
                                        .font(SeptemFonts.ui(12, weight: .medium))
                                        .foregroundStyle(SeptemPalette.ink)
                                        Button("✓") { advanceSpacedReview(for: p.id) }
                                            .buttonStyle(.plain)
                                            .font(SeptemFonts.ui(11.5, weight: .bold))
                                            .foregroundStyle(SeptemPalette.success)
                                    }
                                    .padding(.horizontal, 10).padding(.vertical, 5)
                                    .background(SeptemPalette.panel)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(SeptemPalette.warning.opacity(0.35), lineWidth: 1))
                                }
                            }
                        }
                    }
                }
            }

            // 20-station grid
            PaperCard(padding: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        SectionLabel("20 个山水驿站（点击驿站查看任务并盖章）")
                        Spacer()
                        Text("⚪ 未开始 · 🔵 进行中 · 🏮 已过关 · 🔔 有温故")
                            .font(SeptemFonts.ui(11))
                            .foregroundStyle(SeptemPalette.muted)
                    }
                    let cols = Array(repeating: GridItem(.flexible(), spacing: 8), count: 5)
                    LazyVGrid(columns: cols, spacing: 8) {
                        ForEach(plan) { day in
                            stationCard(day)
                        }
                    }
                }
            }

            // Selected Day detail
            if let day = plan.first(where: { $0.dayIndex == selectedDayIndex }) ?? plan.first {
                dayDetailCard(day)
            }
        }
    }

    private func summaryBadge(label: String, value: String, color: Color, bg: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(SeptemFonts.ui(11)).foregroundStyle(SeptemPalette.muted)
            Text(value).font(SeptemFonts.mono(14, weight: .semibold)).foregroundStyle(color)
        }
        .padding(.horizontal, 12).padding(.vertical, 7)
        .background(bg)
        .clipShape(RoundedRectangle(cornerRadius: 9))
    }

    private func stationCard(_ day: RecitationDayPlan) -> some View {
        let done = isDayCompleted(day)
        let started = isDayStarted(day)
        let active = day.dayIndex == selectedDayIndex
        let hasDue = day.tasks.contains { t in
            guard let pid = t.passageId else { return false }
            return dueReviewPassages.contains { $0.id == pid }
        }
        let icon = done ? "🏮" : (started ? "🔵" : "⚪")
        let titles = day.tasks.compactMap { t -> String? in
            if t.wordlistRef != nil { return "4-5单元词听写" }
            guard let pid = t.passageId, let p = passages.first(where: { $0.id == pid }) else { return nil }
            if let f = t.fromSegment, let to = t.toSegment { return "\(p.title)(\(f)-\(to))" }
            return p.title
        }.joined(separator: "·")

        return Button {
            selectedDayIndex = day.dayIndex
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text(icon).font(.system(size: 12))
                    Text("第\(day.dayIndex)站").font(SeptemFonts.mono(11.5, weight: .semibold)).foregroundStyle(active ? chi.deep : SeptemPalette.ink)
                    Spacer()
                    if hasDue { Text("🔔").font(.system(size: 10)) }
                    if isCalendarMode {
                        Text(displayDate(for: day)).font(SeptemFonts.mono(10)).foregroundStyle(SeptemPalette.muted)
                    }
                }
                Text(titles)
                    .font(SeptemFonts.ui(11.5))
                    .foregroundStyle(SeptemPalette.ink2)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .padding(9)
            .frame(maxWidth: .infinity, minHeight: 58, alignment: .topLeading)
            .background(done ? SeptemPalette.successTint.opacity(0.65) : (active ? chi.tint : SeptemPalette.paper))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(active ? chi.deep : (done ? SeptemPalette.success.opacity(0.4) : SeptemPalette.border), lineWidth: active ? 1.5 : 1))
        }
        .buttonStyle(.plain)
    }

    private func dayDetailCard(_ day: RecitationDayPlan) -> some View {
        PaperCard(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    SubjectCapsule(title: "第 \(day.dayIndex) 站 · \(displayDate(for: day))", subject: chi)
                    Text(isDayCompleted(day) ? "🏮 今日已盖章过关" : "今日待闯关任务")
                        .font(SeptemFonts.ui(16, weight: .semibold))
                        .foregroundStyle(isDayCompleted(day) ? SeptemPalette.success : SeptemPalette.ink)
                    Spacer()
                    if let firstPid = day.tasks.compactMap(\.passageId).first,
                       let poemId = passages.first(where: { $0.id == firstPid })?.poemId,
                       let onOpenReader {
                        Button("去古诗文阅读") { onOpenReader(poemId) }
                            .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                    }
                }

                DisclosureGroup(isExpanded: $showOriginalSchedule) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("原表日期：\(day.defaultDate) · 原表内容：\(day.sourceText)")
                            .font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.ink2)
                        Text("备注：诗歌和文言文原文要求背诵并默写过关，文言文注释要求背诵过关。")
                            .font(SeptemFonts.ui(12)).foregroundStyle(SeptemPalette.muted)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(SeptemPalette.paper)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                } label: {
                    Text("查看原表安排").font(SeptemFonts.ui(12.5, weight: .medium)).foregroundStyle(chi.deep)
                }

                ForEach(Array(day.tasks.enumerated()), id: \.offset) { _, task in
                    taskRowCard(task, dayIndex: day.dayIndex)
                }
            }
        }
    }

    @ViewBuilder
    private func taskRowCard(_ task: RecitationTaskRef, dayIndex: Int) -> some View {
        if let _ = task.wordlistRef {
            let rec = progress(for: "wordlist_4_5")
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("第四、五单元课后词语听写（9 课 / 137 词）")
                        .font(SeptemFonts.reading(17, weight: .semibold))
                    Spacer()
                    sealPill("听写", passed: rec.dictationPassed)
                }
                HStack(spacing: 8) {
                    Button("打开 TTS 自动听写小老师") {
                        useWordlistMode = true
                        dictationMode = .ttsTeacher
                        hubTab = .dictation
                    }
                    .buttonStyle(SubjectPrimaryButtonStyle(subject: chi, compact: true))
                    Button("标记今日听写已过关") {
                        updateStamp(targetId: "wordlist_4_5", dictation: true, accuracy: 1.0, dayIndex: dayIndex)
                    }
                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                }
            }
            .padding(14)
            .background(SeptemPalette.paper)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(SeptemPalette.border, lineWidth: 1))
        } else if let pid = task.passageId, let p = passages.first(where: { $0.id == pid }) {
            let rec = progress(for: p.id)
            let rangeLabel = (task.fromSegment != nil && task.toSegment != nil) ? " · 第 \(task.fromSegment!)–\(task.toSegment!) 段" : ""
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("《\(p.title)》\(rangeLabel)")
                            .font(SeptemFonts.reading(17, weight: .semibold))
                            .foregroundStyle(SeptemPalette.ink)
                        Text("\(p.dynasty) · \(p.author) · \(p.source)")
                            .font(SeptemFonts.ui(12))
                            .foregroundStyle(SeptemPalette.muted)
                    }
                    Spacer()
                    HStack(spacing: 6) {
                        if task.requiredModes.contains("recite") { sealPill("背诵", passed: rec.recitePassed) }
                        if task.requiredModes.contains("dictate") { sealPill("默写", passed: rec.dictationPassed) }
                        if task.requiredModes.contains("notes") { sealPill("注释", passed: rec.notesPassed) }
                        if task.requiredModes.contains("theme") { sealPill("主旨", passed: rec.themePassed) }
                    }
                }

                if task.isOptionalOriginal == true {
                    HStack(spacing: 8) {
                        Text("提示：原表当日未列原文；备注规定文言文原文需背默。名句常考，建议顺手选做（不影响本关过关√）。")
                            .font(SeptemFonts.ui(12))
                            .foregroundStyle(SeptemPalette.warning)
                        Spacer()
                        Button("练原文/名句默写（选做加分）") {
                            useWordlistMode = false
                            selectPassage(p.id)
                            dictationMode = .keyboard
                            hubTab = .dictation
                        }
                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                    }
                    .padding(9)
                    .background(SeptemPalette.warningTint)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                HStack(spacing: 8) {
                    if task.requiredModes.contains("recite") {
                        Button("渐进遮字背诵") {
                            selectPassage(p.id, fromSeg: task.fromSegment ?? 1, toSeg: task.toSegment)
                            reciteMode = .fade
                            hubTab = .recite
                        }
                        .buttonStyle(SubjectPrimaryButtonStyle(subject: chi, compact: true))
                    }
                    if task.requiredModes.contains("dictate") {
                        Button("默写批改") {
                            useWordlistMode = false
                            selectPassage(p.id, fromSeg: task.fromSegment ?? 1, toSeg: task.toSegment)
                            dictationMode = .paper
                            hubTab = .dictation
                        }
                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                    }
                    if task.requiredModes.contains("notes") {
                        Button("注释寻宝") {
                            selectPassage(p.id, fromSeg: task.fromSegment ?? 1, toSeg: task.toSegment)
                            notesMode = .treasure
                            hubTab = .notes
                        }
                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                    }
                    if task.requiredModes.contains("theme") {
                        Button("主旨密码锁") {
                            selectPassage(p.id, fromSeg: task.fromSegment ?? 1, toSeg: task.toSegment)
                            notesMode = .themeLock
                            hubTab = .notes
                        }
                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                    }
                }
            }
            .padding(14)
            .background(SeptemPalette.paper)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(SeptemPalette.border, lineWidth: 1))
        }
    }

    private func sealPill(_ label: String, passed: Bool) -> some View {
        Text(passed ? "✓ \(label)" : "○ \(label)")
            .font(SeptemFonts.ui(11.5, weight: .semibold))
            .foregroundStyle(passed ? SeptemPalette.success : SeptemPalette.muted)
            .padding(.horizontal, 9).padding(.vertical, 4)
            .background(passed ? SeptemPalette.successTint : SeptemPalette.panel2)
            .clipShape(Capsule())
    }

    // MARK: - 2. 渐进遮字 · 拼图 · 接龙 · 录音棚

    private var reciteView: some View {
        VStack(alignment: .leading, spacing: 14) {
            passagePickerBar(showSegmentSelector: true)
            SegmentedModeBar(items: ReciteSubMode.allCases.map { ($0, $0.rawValue) }, selection: $reciteMode, subject: chi)
            if let p = currentPassage {
                switch reciteMode {
                case .fade: fadeReciteCard(p)
                case .puzzle: puzzleCard(p)
                case .relay: relayCard(p)
                case .studio: recordingStudioCard(p)
                }
            }
        }
    }

    private func passagePickerBar(showSegmentSelector: Bool) -> some View {
        PaperCard(padding: 12) {
            HStack(spacing: 12) {
                Text("当前篇目").font(SeptemFonts.ui(12.5, weight: .medium)).foregroundStyle(SeptemPalette.muted)
                Picker("篇目", selection: Binding(
                    get: { selectedPassageId },
                    set: { selectPassage($0) }
                )) {
                    ForEach(passages) { p in
                        Text("\(p.category == "prose" ? "[文言]" : "[诗词]") \(p.title) · \(p.author)").tag(p.id)
                    }
                }
                .labelsHidden()
                .frame(maxWidth: 320)

                if showSegmentSelector, let p = currentPassage, p.totalSegments > 1 {
                    HStack(spacing: 6) {
                        FilterCapsuleButton(title: "1–2 段", isSelected: scopeFromSeg == 1 && scopeToSeg == 2, subject: chi) {
                            scopeFromSeg = 1; scopeToSeg = 2; paperRevealed = false; paperLineChecks = [:]
                        }
                        FilterCapsuleButton(title: "3–4 段", isSelected: scopeFromSeg == 3 && scopeToSeg == 4, subject: chi) {
                            scopeFromSeg = 3; scopeToSeg = 4; paperRevealed = false; paperLineChecks = [:]
                        }
                        FilterCapsuleButton(title: "全篇", isSelected: scopeFromSeg == 1 && scopeToSeg == p.totalSegments, subject: chi) {
                            scopeFromSeg = 1; scopeToSeg = p.totalSegments; paperRevealed = false; paperLineChecks = [:]
                        }
                    }
                }

                Spacer()
                if let p = currentPassage {
                    let rec = progress(for: p.id)
                    HStack(spacing: 5) {
                        sealPill("背", passed: rec.recitePassed)
                        sealPill("默", passed: rec.dictationPassed)
                        if p.category == "prose" {
                            sealPill("注", passed: rec.notesPassed)
                            sealPill("旨", passed: rec.themePassed)
                        }
                    }
                }
            }
        }
    }

    private func fadeReciteCard(_ p: RecitationPassage) -> some View {
        let levels = ["100% 全显", "75% 微遮", "50% 半遮", "首字与韵脚", "0% 全遮"]
        return PaperCard(padding: 22) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("《\(p.title)》· \(p.dynasty) · \(p.author)")
                            .font(SeptemFonts.reading(22, weight: .semibold))
                        Text(p.source).font(SeptemFonts.ui(12)).foregroundStyle(SeptemPalette.muted)
                    }
                    Spacer()
                    Button("0.8× 领读") {
                        speech.speak(scopedLines.map(\.text).joined(separator: "。"), language: "zh-CN", rateMultiplier: 0.8)
                    }
                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                    Button("停止朗读") { speech.stopSpeaking() }
                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                }

                HStack(spacing: 6) {
                    ForEach(0..<levels.count, id: \.self) { i in
                        FilterCapsuleButton(title: levels[i], isSelected: fadeLevel == i, subject: chi) {
                            fadeLevel = i
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(scopedLines.enumerated()), id: \.offset) { idx, ln in
                        Text(maskedText(ln.text, level: fadeLevel, seed: idx))
                            .font(SeptemFonts.reading(20))
                            .lineSpacing(8)
                            .foregroundStyle(SeptemPalette.ink)
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(SeptemPalette.paper)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                HStack(spacing: 10) {
                    Button("还不熟，退一档") { fadeLevel = max(0, fadeLevel - 1) }
                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                    Button("能背下来，小测后盖背诵章") { fadeQuizOpen = true }
                        .buttonStyle(SubjectPrimaryButtonStyle(subject: chi, compact: true))
                }

                if fadeQuizOpen, let checkLine = scopedLines.first {
                    let target = p.classicLines.first?.answer ?? checkLine.text
                    let prompt = p.classicLines.first?.prompt ?? "默写本段首句自检"
                    VStack(alignment: .leading, spacing: 8) {
                        Text("小测防假性自评：\(prompt)").font(SeptemFonts.ui(13, weight: .semibold)).foregroundStyle(chi.deep)
                        HStack {
                            TextField("输入对应诗句（忽略标点）", text: $fadeQuizInput)
                                .textFieldStyle(.roundedBorder)
                            Button("提交并盖背诵章") {
                                let diff = ChineseDictationDiff.compare(expected: target, input: fadeQuizInput)
                                if diff.accuracy >= 0.85 {
                                    updateStamp(targetId: p.id, recite: true, dayIndex: selectedDayIndex)
                                    fadeQuizOpen = false
                                    fadeQuizInput = ""
                                } else {
                                    flashToast(String(format: "匹配 %.0f%%，再背一遍试试", diff.accuracy * 100))
                                }
                            }
                            .buttonStyle(SubjectPrimaryButtonStyle(subject: chi, compact: true))
                        }
                    }
                    .padding(12)
                    .background(chi.tint)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }

    private func maskedText(_ text: String, level: Int, seed: Int) -> String {
        if level == 0 { return text }
        let chars = Array(text)
        let punct: Set<Character> = Set("，。！？；：、“”‘’—（）《》 ")
        let contentPositions = chars.indices.filter { !punct.contains(chars[$0]) }
        var out: [String] = []
        for (idx, ch) in chars.enumerated() {
            if punct.contains(ch) {
                out.append(String(ch))
                continue
            }
            guard let pos = contentPositions.firstIndex(of: idx) else {
                out.append(String(ch)); continue
            }
            switch level {
            case 1:
                out.append((pos + seed) % 4 == 2 ? "＿" : String(ch))
            case 2:
                out.append((pos + seed) % 2 == 1 ? "＿" : String(ch))
            case 3:
                let isFirst = pos == 0
                let isPrevPunct = idx > 0 && punct.contains(chars[idx - 1])
                let isLast = pos == contentPositions.count - 1
                let isBeforePunct = idx + 1 < chars.count && punct.contains(chars[idx + 1])
                out.append((isFirst || isPrevPunct || isLast || isBeforePunct) ? String(ch) : "＿")
            default:
                out.append("＿")
            }
        }
        return out.joined()
    }

    private func setupPuzzle(for p: RecitationPassage) {
        let count = p.segments.flatMap(\.lines).count
        puzzleOrder = []
        puzzlePool = Array(0..<count).shuffled()
        proseAnswers = [:]
    }

    private func puzzleCard(_ p: RecitationPassage) -> some View {
        let lines = p.segments.flatMap(\.lines).map(\.text)
        let isSolved = puzzleOrder == Array(0..<lines.count)
        return PaperCard(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(p.category == "poem" ? "诗句拼图归位" : "文言意群排序")
                        .font(SeptemFonts.ui(16, weight: .semibold))
                    SubjectCapsule(title: "连击 ×\(puzzleCombo)", subject: chi)
                    Spacer()
                    Button("重新打乱") { setupPuzzle(for: p) }
                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                }

                // Placed slots
                VStack(alignment: .leading, spacing: 6) {
                    SectionLabel("已归位（点击撤回）")
                    if puzzleOrder.isEmpty {
                        Text("从下方乱序词句中按原文顺序依次点选填入…")
                            .font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.muted)
                    } else {
                        ForEach(Array(puzzleOrder.enumerated()), id: \.offset) { pos, origIdx in
                            let right = pos == origIdx
                            Button {
                                puzzleOrder.remove(at: pos)
                                puzzlePool.append(origIdx)
                            } label: {
                                HStack {
                                    Text("\(pos + 1).").font(SeptemFonts.mono(12)).foregroundStyle(SeptemPalette.muted)
                                    Text(lines[origIdx]).font(SeptemFonts.reading(15)).foregroundStyle(right ? SeptemPalette.success : SeptemPalette.error)
                                    Spacer()
                                    Text(right ? "✓" : "顺序有误").font(SeptemFonts.ui(11.5)).foregroundStyle(right ? SeptemPalette.success : SeptemPalette.error)
                                }
                                .padding(10)
                                .background(right ? SeptemPalette.successTint : SeptemPalette.errorTint)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Divider()
                SectionLabel("候选句块（按顺序点击）")
                VStack(spacing: 6) {
                    ForEach(puzzlePool, id: \.self) { origIdx in
                        Button {
                            let expectedNext = puzzleOrder.count
                            puzzleOrder.append(origIdx)
                            puzzlePool.removeAll { $0 == origIdx }
                            if origIdx == expectedNext {
                                puzzleCombo += 1
                            } else {
                                puzzleCombo = 0
                            }
                            if puzzleOrder == Array(0..<lines.count) {
                                flashToast("🎉 拼图全对！")
                            }
                        } label: {
                            Text(lines[origIdx])
                                .font(SeptemFonts.reading(15))
                                .foregroundStyle(SeptemPalette.ink)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(10)
                                .background(SeptemPalette.paper)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(SeptemPalette.border, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }

                if isSolved {
                    HStack {
                        Text("✓ 全篇语序完全正确！").font(SeptemFonts.ui(14, weight: .semibold)).foregroundStyle(SeptemPalette.success)
                        Spacer()
                        Button("盖背诵章") { updateStamp(targetId: p.id, recite: true, dayIndex: selectedDayIndex) }
                            .buttonStyle(SubjectPrimaryButtonStyle(subject: chi, compact: true))
                    }
                }
            }
        }
    }

    private func setupRelay(for p: RecitationPassage) {
        var qs: [RelayQuestion] = []
        let allLines = passages.flatMap { $0.segments.flatMap(\.lines).map(\.text) }
        let targets = p.segments.flatMap(\.lines).map(\.text)
        for (idx, full) in targets.enumerated() {
            let parts = full.split(whereSeparator: { "，。；？！".contains($0) }).map(String.init).filter { $0.count >= 3 }
            if parts.count >= 2 {
                let askSecond = idx % 2 == 0
                let prompt = askSecond ? "上句：\(parts[0])，请接下句：" : "下句：\(parts[1])，请接上句："
                let ans = askSecond ? parts[1] : parts[0]
                var distractors = allLines
                    .flatMap { $0.split(whereSeparator: { "，。；？！".contains($0) }).map(String.init) }
                    .filter { $0 != ans && $0.count >= 3 && abs($0.count - ans.count) <= 3 }
                distractors.shuffle()
                let opts = ([ans] + Array(Set(distractors)).prefix(3)).shuffled()
                qs.append(RelayQuestion(prompt: prompt, answer: ans, options: opts))
            }
        }
        if qs.isEmpty {
            for cl in p.classicLines {
                let opts = ([cl.answer] + passages.compactMap { $0.classicLines.first?.answer }.filter { $0 != cl.answer }.prefix(3)).shuffled()
                qs.append(RelayQuestion(prompt: cl.prompt, answer: cl.answer, options: opts))
            }
        }
        relayQuestions = Array(qs.prefix(10))
        relayIdx = 0
        relayScore = 0
        relayFeedback = nil
        startRelayTimer()
    }

    private func startRelayTimer() {
        relayTimer?.invalidate()
        relaySecondsLeft = 15
        guard relayTimed && relayIdx < relayQuestions.count else { return }
        relayTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                if relaySecondsLeft > 0 { relaySecondsLeft -= 1 }
            }
        }
    }

    private func relayCard(_ p: RecitationPassage) -> some View {
        PaperCard(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("上下句闪电接龙（双向）").font(SeptemFonts.ui(16, weight: .semibold))
                    Spacer()
                    Toggle("15s 限时", isOn: $relayTimed).toggleStyle(.switch).labelsHidden()
                    Text(relayTimed ? "限时 \(relaySecondsLeft)s" : "不限时")
                        .font(SeptemFonts.mono(12, weight: .semibold))
                        .foregroundStyle(relaySecondsLeft <= 5 && relayTimed ? SeptemPalette.error : SeptemPalette.muted)
                    Button("重开一局") { setupRelay(for: p) }
                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                }

                if relayQuestions.isEmpty {
                    Text("当前篇目暂无接龙句，请切换其他篇目。").foregroundStyle(SeptemPalette.muted)
                } else if relayIdx >= relayQuestions.count {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("本局完成！得分 \(relayScore) / \(relayQuestions.count)")
                            .font(SeptemFonts.reading(22, weight: .semibold)).foregroundStyle(chi.deep)
                        if relayScore == relayQuestions.count {
                            Button("全对盖背诵章") { updateStamp(targetId: p.id, recite: true, dayIndex: selectedDayIndex) }
                                .buttonStyle(SubjectPrimaryButtonStyle(subject: chi))
                        }
                    }
                } else {
                    let q = relayQuestions[relayIdx]
                    Text("第 \(relayIdx + 1) / \(relayQuestions.count) 题")
                        .font(SeptemFonts.mono(11.5)).foregroundStyle(SeptemPalette.muted)
                    Text(q.prompt)
                        .font(SeptemFonts.reading(20, weight: .semibold))
                        .foregroundStyle(SeptemPalette.ink)
                    VStack(spacing: 8) {
                        ForEach(q.options, id: \.self) { opt in
                            Button {
                                if opt == q.answer {
                                    relayScore += 1
                                    relayFeedback = "✓ 回答正确！"
                                } else {
                                    relayFeedback = "✗ 应为：\(q.answer)"
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                                    relayFeedback = nil
                                    relayIdx += 1
                                    startRelayTimer()
                                }
                            } label: {
                                Text(opt)
                                    .font(SeptemFonts.reading(15.5))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(12)
                                    .background(SeptemPalette.paper)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(SeptemPalette.border, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    if let fb = relayFeedback {
                        Text(fb).font(SeptemFonts.ui(13, weight: .semibold))
                            .foregroundStyle(fb.hasPrefix("✓") ? SeptemPalette.success : SeptemPalette.error)
                    }
                }
            }
        }
    }

    private func recordingStudioCard(_ p: RecitationPassage) -> some View {
        PaperCard(padding: 22) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("朗读者录音棚 · 脱稿背诵对比").font(SeptemFonts.ui(16, weight: .semibold))
                    Spacer()
                    Text(String(format: "%.1fs", speech.recordingDuration))
                        .font(SeptemFonts.mono(13, weight: .semibold)).foregroundStyle(chi.deep)
                }

                if speech.micPermissionDenied {
                    Text("未授予麦克风权限，已自动降级为「自背自评模式」。你仍可遮字脱稿朗读并手动标记卡壳句后盖章。")
                        .font(SeptemFonts.ui(12.5))
                        .foregroundStyle(SeptemPalette.warning)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(SeptemPalette.warningTint)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                } else {
                    HStack(spacing: 4) {
                        ForEach(Array(speech.waveformLevels.enumerated()), id: \.offset) { _, lvl in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(speech.isRecording ? chi.main : SeptemPalette.border)
                                .frame(width: 6, height: max(6, CGFloat(lvl) * 44))
                        }
                    }
                    .frame(height: 50)
                }

                HStack(spacing: 10) {
                    Button(speech.isRecording ? "■ 停止录音" : "● 开始脱稿录音") {
                        if speech.isRecording { speech.stopRecording() } else { speech.startRecording() }
                    }
                    .buttonStyle(SubjectPrimaryButtonStyle(subject: chi, compact: true))

                    Button(speech.isPlayingRecording ? "播放中…" : "▶ 回放我的录音") {
                        speech.playRecording()
                    }
                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                    .disabled(!speech.hasRecording)

                    Button("🔊 原文 TTS 对比朗读") {
                        speech.speak(scopedLines.map(\.text).joined(separator: "。"), language: "zh-CN", rateMultiplier: 0.9)
                    }
                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                }

                Divider()
                SectionLabel("点击标记卡壳句（再次点击取消）")
                VStack(spacing: 6) {
                    ForEach(Array(scopedLines.enumerated()), id: \.offset) { idx, ln in
                        let hit = stumbleIndices.contains(idx)
                        Button {
                            if hit { stumbleIndices.remove(idx) } else { stumbleIndices.insert(idx) }
                        } label: {
                            HStack {
                                Text(hit ? "⚠ 卡壳" : "流畅")
                                    .font(SeptemFonts.ui(11, weight: .semibold))
                                    .foregroundStyle(hit ? SeptemPalette.warning : SeptemPalette.success)
                                Text(ln.text).font(SeptemFonts.reading(14.5)).foregroundStyle(SeptemPalette.ink)
                                Spacer()
                            }
                            .padding(8)
                            .background(hit ? SeptemPalette.warningTint : SeptemPalette.paper)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }

                HStack {
                    Spacer()
                    Button(stumbleIndices.isEmpty ? "流畅背完，盖背诵章" : "已重练卡壳句，盖背诵章") {
                        updateStamp(targetId: p.id, recite: true, dayIndex: selectedDayIndex)
                    }
                    .buttonStyle(SubjectPrimaryButtonStyle(subject: chi))
                }
            }
        }
    }

    // MARK: - 3. 双通道默写 & TTS 听写小老师

    private var dictationView: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                FilterCapsuleButton(title: "古诗文默写", isSelected: !useWordlistMode, subject: chi) { useWordlistMode = false }
                FilterCapsuleButton(title: "第四、五单元词语听写（137 词）", isSelected: useWordlistMode, subject: chi) {
                    useWordlistMode = true
                    dictationMode = .ttsTeacher
                }
                Spacer()
                SegmentedModeBar(items: DictationSubMode.allCases.map { ($0, $0.rawValue) }, selection: $dictationMode, subject: chi)
            }

            if !useWordlistMode {
                passagePickerBar(showSegmentSelector: true)
            } else {
                PaperCard(padding: 12) {
                    HStack {
                        Text("听写范围").font(SeptemFonts.ui(12.5, weight: .medium)).foregroundStyle(SeptemPalette.muted)
                        Picker("范围", selection: $selectedLessonFilter) {
                            Text("全部 9 课（137 词）").tag("全部 9 课（137 词）")
                            ForEach(wordlists) { g in
                                Text("\(g.unitLabel) · \(g.lessonTitle)（\(g.words.count) 词）").tag(g.lessonTitle)
                            }
                        }
                        .labelsHidden()
                        .frame(maxWidth: 320)
                        Spacer()
                        Text("当前共 \(filteredWords.count) 词").font(SeptemFonts.mono(12)).foregroundStyle(chi.deep)
                    }
                }
            }

            switch dictationMode {
            case .paper: paperDictationCard
            case .keyboard: keyboardDictationCard
            case .ttsTeacher: ttsTeacherCard
            }
        }
    }

    private var filteredWords: [RecitationWordItem] {
        if selectedLessonFilter == "全部 9 课（137 词）" { return wordlists.flatMap(\.words) }
        return wordlists.first { $0.lessonTitle == selectedLessonFilter }?.words ?? []
    }

    private var paperDictationCard: some View {
        PaperCard(padding: 22) {
            VStack(alignment: .leading, spacing: 14) {
                if useWordlistMode {
                    Text("纸笔听写核对（\(selectedLessonFilter)）").font(SeptemFonts.reading(19, weight: .semibold))
                    Button(paperRevealed ? "隐藏答案再默" : "写完了，核对全部词语") { paperRevealed.toggle() }
                        .buttonStyle(SubjectPrimaryButtonStyle(subject: chi, compact: true))
                    if paperRevealed {
                        let cols = [GridItem(.adaptive(minimum: 135), spacing: 8)]
                        LazyVGrid(columns: cols, spacing: 8) {
                            ForEach(filteredWords, id: \.word) { item in
                                let ok = ttsWordChecks[item.word] ?? true
                                Button {
                                    ttsWordChecks[item.word] = !ok
                                    if ok { onRecordMistake?("wordlist_4_5", item.word, item.pinyin, "纸笔标记写错") }
                                } label: {
                                    VStack(spacing: 2) {
                                        Text(item.pinyin).font(SeptemFonts.mono(10.5)).foregroundStyle(SeptemPalette.muted)
                                        Text(item.word).font(SeptemFonts.reading(16, weight: .semibold)).foregroundStyle(ok ? SeptemPalette.ink : SeptemPalette.error)
                                        Text(ok ? "✓ 对" : "✗ 错").font(SeptemFonts.ui(10)).foregroundStyle(ok ? SeptemPalette.success : SeptemPalette.error)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(8)
                                    .background(ok ? SeptemPalette.paper : SeptemPalette.errorTint)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        HStack {
                            Spacer()
                            Button("核对完成，盖听写章") {
                                updateStamp(targetId: "wordlist_4_5", dictation: true, accuracy: 1.0, dayIndex: selectedDayIndex)
                            }
                            .buttonStyle(SubjectPrimaryButtonStyle(subject: chi))
                        }
                    }
                } else if let p = currentPassage {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("纸笔默写 · 《\(p.title)》").font(SeptemFonts.reading(20, weight: .semibold))
                            Text(p.totalSegments > 1 ? "当前范围：第 \(scopeFromSeg)–\(scopeToSeg) 段 · 推荐在纸上写完后逐句核对" : "推荐拿纸笔像考试一样写完，再翻开原文逐句自评")
                                .font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.muted)
                        }
                        Spacer()
                        Button(paperRevealed ? "收起原文" : "写完了，核对原文") { paperRevealed.toggle() }
                            .buttonStyle(SubjectPrimaryButtonStyle(subject: chi, compact: true))
                    }

                    if !paperRevealed {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("意象提示：\(p.imageryOrKeywords.joined(separator: "、"))")
                                .font(SeptemFonts.ui(14)).foregroundStyle(chi.deep)
                            Text("易错字提醒（已隐藏原文）：共需注意 \(p.pitfallChars.count) 处高频陷阱。")
                                .font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.muted)
                        }
                        .padding(24)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .background(SeptemPalette.paper)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    } else {
                        let lines = scopedLines.map(\.text)
                        ForEach(Array(lines.enumerated()), id: \.offset) { idx, ln in
                            let state = paperLineChecks[idx]
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(alignment: .center) {
                                    Text(highlightedPitfallText(ln, pitfalls: p.pitfallChars))
                                        .font(SeptemFonts.reading(17))
                                    Spacer()
                                    Button("全对 ✓") { paperLineChecks[idx] = true }
                                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                                        .opacity(state == true ? 1.0 : 0.65)
                                    Button("写错了 ✗") { paperLineChecks[idx] = false }
                                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                                }
                                if state == false {
                                    HStack {
                                        TextField("输入写错的字（存入错字炼金室）", text: Binding(
                                            get: { paperWrongDrafts[idx] ?? "" },
                                            set: { paperWrongDrafts[idx] = $0 }
                                        ))
                                        .textFieldStyle(.roundedBorder)
                                        Button("记入炼金室") {
                                            let wrong = paperWrongDrafts[idx] ?? ""
                                            onRecordMistake?(p.id, p.pitfallChars.first(where: { ln.contains($0) }) ?? String(ln.prefix(2)), ln, wrong)
                                            flashToast("已收进错字炼金室")
                                        }
                                        .buttonStyle(SubjectPrimaryButtonStyle(subject: chi, compact: true))
                                    }
                                }
                            }
                            .padding(10)
                            .background(state == true ? SeptemPalette.successTint.opacity(0.6) : (state == false ? SeptemPalette.errorTint.opacity(0.6) : SeptemPalette.paper))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }

                        let allPassed = !lines.isEmpty && lines.indices.allSatisfy { paperLineChecks[$0] == true }
                        HStack {
                            Text(allPassed ? "全部句子已自评全对！" : "请将每一句标记为全对后再盖章")
                                .font(SeptemFonts.ui(12.5))
                                .foregroundStyle(allPassed ? SeptemPalette.success : SeptemPalette.muted)
                            Spacer()
                            Button("盖默写过关章") {
                                updateStamp(targetId: p.id, dictation: true, accuracy: 1.0, dayIndex: selectedDayIndex)
                            }
                            .buttonStyle(SubjectPrimaryButtonStyle(subject: chi))
                            .disabled(!allPassed)
                        }
                    }
                }
            }
        }
    }

    private func highlightedPitfallText(_ text: String, pitfalls: [String]) -> AttributedString {
        var attr = AttributedString(text)
        for ch in pitfalls where !ch.isEmpty {
            var start = attr.startIndex
            while start < attr.endIndex, let range = attr[start...].range(of: ch) {
                attr[range].underlineStyle = .single
                attr[range].foregroundColor = SeptemPalette.warning
                start = range.upperBound
            }
        }
        return attr
    }

    private var keyboardDictationCard: some View {
        PaperCard(padding: 20) {
            if useWordlistMode {
                let words = filteredWords.map(\.word)
                ChineseLineDictationView(
                    title: "词语键盘默写（每行一词或空格分隔）",
                    expectedLines: words,
                    accent: chi
                ) { diff in
                    for w in diff.wrongEntries {
                        onRecordMistake?("wordlist_4_5", w.expected, w.contextLine, w.actual)
                    }
                    if diff.isExactPass {
                        updateStamp(targetId: "wordlist_4_5", dictation: true, accuracy: 1.0, dayIndex: selectedDayIndex)
                    }
                }
            } else if let p = currentPassage {
                ChineseLineDictationView(
                    title: "《\(p.title)》" + (p.totalSegments > 1 ? " 第 \(scopeFromSeg)–\(scopeToSeg) 段默写" : " 全文默写"),
                    expectedLines: scopedLines.map(\.text),
                    accent: chi
                ) { diff in
                    for w in diff.wrongEntries where w.kind != "多字" {
                        onRecordMistake?(p.id, w.expected, w.contextLine, w.actual)
                    }
                    if diff.isExactPass {
                        updateStamp(targetId: p.id, dictation: true, accuracy: 1.0, dayIndex: selectedDayIndex)
                    } else {
                        var rec = progress(for: p.id)
                        rec.bestDictationAccuracy = max(rec.bestDictationAccuracy, diff.accuracy)
                        onSaveProgress?(rec)
                    }
                }
            }
        }
    }

    private var ttsTeacherCard: some View {
        PaperCard(padding: 22) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("TTS 自动听写小老师").font(SeptemFonts.reading(19, weight: .semibold))
                    SubjectCapsule(title: "离线语音 · 完成回调防吞词", subject: chi)
                    Spacer()
                }

                HStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(String(format: "语速 %.2f×", ttsRate)).font(SeptemFonts.mono(12))
                        Slider(value: $ttsRate, in: 0.75...1.05, step: 0.05).frame(width: 140)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text("每词读 \(ttsRepeats) 遍").font(SeptemFonts.mono(12))
                        Picker("遍数", selection: $ttsRepeats) {
                            Text("1 遍").tag(1)
                            Text("2 遍").tag(2)
                        }.pickerStyle(.segmented).frame(width: 110)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text("词间间隔 \(ttsIntervalSec)s").font(SeptemFonts.mono(12))
                        Picker("间隔", selection: $ttsIntervalSec) {
                            Text("3s").tag(3)
                            Text("5s").tag(5)
                            Text("8s").tag(8)
                        }.pickerStyle(.segmented).frame(width: 130)
                    }
                    Spacer()
                }

                if ttsRunning {
                    VStack(spacing: 12) {
                        Text("第 \(min(ttsCurrentIdx + 1, ttsQueue.count)) / \(ttsQueue.count) 词")
                            .font(SeptemFonts.mono(34, weight: .semibold))
                            .foregroundStyle(SeptemPalette.ink)
                        Text("（听写专注中，已隐藏目标汉字防照抄）")
                            .font(SeptemFonts.ui(13))
                            .foregroundStyle(SeptemPalette.muted)
                        Text(ttsPaused ? "已暂停" : (ttsCountdown > 0 ? "书写倒计时 \(ttsCountdown)s…" : "正在播报语音…"))
                            .font(SeptemFonts.mono(15, weight: .semibold))
                            .foregroundStyle(chi.deep)
                        HStack(spacing: 10) {
                            Button(ttsPaused ? "继续听写" : "暂停") {
                                ttsPaused.toggle()
                                if !ttsPaused && ttsCountdown == 0 { speakCurrentTTSItem() }
                            }
                            .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                            Button("重读当前词") {
                                ttsCountdownTimer?.invalidate()
                                ttsCountdown = 0
                                ttsRepeatLeft = 1
                                speakCurrentTTSItem()
                            }
                            .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                            Button("手动下一词") {
                                ttsCountdownTimer?.invalidate()
                                advanceTTSItem()
                            }
                            .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                            Button("结束并核对") {
                                stopTTSTeacher()
                                ttsFinishedReview = true
                            }
                            .buttonStyle(SubjectPrimaryButtonStyle(subject: chi, compact: true))
                        }
                    }
                    .padding(28)
                    .frame(maxWidth: .infinity)
                    .background(SeptemPalette.paper)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                } else if ttsFinishedReview {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("听写完毕 · 请核对并标记写错的词").font(SeptemFonts.ui(15, weight: .semibold))
                        let cols = [GridItem(.adaptive(minimum: 130), spacing: 8)]
                        LazyVGrid(columns: cols, spacing: 8) {
                            ForEach(ttsQueue, id: \.word) { item in
                                let ok = ttsWordChecks[item.word] ?? true
                                Button {
                                    ttsWordChecks[item.word] = !ok
                                    if ok { onRecordMistake?("wordlist_4_5", item.word, item.pinyin, "听写写错") }
                                } label: {
                                    VStack(spacing: 2) {
                                        Text(item.pinyin).font(SeptemFonts.mono(10.5)).foregroundStyle(SeptemPalette.muted)
                                        Text(item.word).font(SeptemFonts.reading(15.5, weight: .semibold)).foregroundStyle(ok ? SeptemPalette.ink : SeptemPalette.error)
                                        Text(ok ? "✓ 对" : "✗ 错").font(SeptemFonts.ui(10)).foregroundStyle(ok ? SeptemPalette.success : SeptemPalette.error)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(8)
                                    .background(ok ? SeptemPalette.paper : SeptemPalette.errorTint)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        HStack {
                            Button("重新开始听写") { startTTSTeacher() }
                                .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                            Spacer()
                            Button("确认核对并盖听写章") {
                                let wrongCount = ttsQueue.filter { !(ttsWordChecks[$0.word] ?? true) }.count
                                let acc = ttsQueue.isEmpty ? 1.0 : Double(ttsQueue.count - wrongCount) / Double(ttsQueue.count)
                                updateStamp(targetId: "wordlist_4_5", dictation: wrongCount == 0, accuracy: acc, dayIndex: selectedDayIndex)
                            }
                            .buttonStyle(SubjectPrimaryButtonStyle(subject: chi))
                        }
                    }
                } else {
                    HStack(spacing: 12) {
                        Button("开始自动听写（\(useWordlistMode ? filteredWords.count : (currentPassage?.classicLines.count ?? 0)) 项）") {
                            startTTSTeacher()
                        }
                        .buttonStyle(SubjectPrimaryButtonStyle(subject: chi))
                        Text("播报时将使用 AVSpeechSynthesizer 完成回调，确保长词不会截断。")
                            .font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.muted)
                    }
                }
            }
        }
    }

    private func startTTSTeacher() {
        let items: [RecitationWordItem]
        if useWordlistMode {
            items = filteredWords
        } else if let p = currentPassage {
            items = p.classicLines.map { RecitationWordItem(word: $0.answer, pinyin: $0.prompt) }
        } else {
            items = []
        }
        guard !items.isEmpty else { return }
        ttsQueue = items
        ttsCurrentIdx = 0
        ttsRepeatLeft = ttsRepeats
        ttsCountdown = 0
        ttsWordChecks = [:]
        ttsFinishedReview = false
        ttsPaused = false
        ttsRunning = true
        speakCurrentTTSItem()
    }

    private func speakCurrentTTSItem() {
        guard ttsRunning, !ttsPaused, ttsCurrentIdx < ttsQueue.count else { return }
        let target = ttsQueue[ttsCurrentIdx].word
        speech.speak(target, language: "zh-CN", rateMultiplier: ttsRate) {
            guard ttsRunning, !ttsPaused else { return }
            if ttsRepeatLeft > 1 {
                ttsRepeatLeft -= 1
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                    speakCurrentTTSItem()
                }
            } else {
                startTTSCountdown()
            }
        }
    }

    private func startTTSCountdown() {
        ttsCountdownTimer?.invalidate()
        ttsCountdown = ttsIntervalSec
        ttsCountdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                guard ttsRunning, !ttsPaused else { return }
                if ttsCountdown > 1 {
                    ttsCountdown -= 1
                } else {
                    ttsCountdownTimer?.invalidate()
                    ttsCountdown = 0
                    advanceTTSItem()
                }
            }
        }
    }

    private func advanceTTSItem() {
        if ttsCurrentIdx + 1 < ttsQueue.count {
            ttsCurrentIdx += 1
            ttsRepeatLeft = ttsRepeats
            speakCurrentTTSItem()
        } else {
            stopTTSTeacher()
            ttsFinishedReview = true
        }
    }

    private func stopTTSTeacher() {
        ttsCountdownTimer?.invalidate()
        ttsCountdownTimer = nil
        speech.stopSpeaking()
        ttsRunning = false
        ttsPaused = false
    }

    // MARK: - 4. 易错字火眼金睛 & 错字炼金室

    private var trapsAndAlchemyView: some View {
        HStack(alignment: .top, spacing: 18) {
            // Left: Spot the typo game
            PaperCard(padding: 20) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("易错字 · 火眼金睛找茬").font(SeptemFonts.reading(19, weight: .semibold))
                        Spacer()
                        Text("通假字默写铁律：原文照写，不替换成现代本字！")
                            .font(SeptemFonts.ui(11, weight: .semibold))
                            .foregroundStyle(Color(hex: "#5C468F"))
                            .padding(.horizontal, 9).padding(.vertical, 4)
                            .background(Color(hex: "#EEE9F8"))
                            .clipShape(Capsule())
                    }

                    if !allTraps.isEmpty {
                        let entry = allTraps[trapIndex % allTraps.count]
                        Text("出处：《\(entry.passage.title)》 · \(entry.passage.author) · 第 \(trapIndex % allTraps.count + 1) / \(allTraps.count) 关")
                            .font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.muted)
                        Text("请点击下方句子中故意写错的那个字：").font(SeptemFonts.ui(13.5, weight: .medium))

                        let chars = Array(entry.trap.wrongLine)
                        let cols = [GridItem(.adaptive(minimum: 34, maximum: 40), spacing: 5)]
                        LazyVGrid(columns: cols, alignment: .leading, spacing: 6) {
                            ForEach(Array(chars.enumerated()), id: \.offset) { _, ch in
                                let s = String(ch)
                                let isWrongChar = s == entry.trap.wrongChar
                                Button {
                                    if isWrongChar {
                                        trapSolved = true
                                        trapMessage = "✓ 找到了！应为「\(entry.trap.correctChar)」——\(entry.trap.explanation)"
                                    } else {
                                        trapMessage = "再仔细看看「\(s)」对不对，提示：留意形近字或通假字。"
                                        onRecordMistake?(entry.passage.id, entry.trap.correctChar, entry.trap.correctLine, s)
                                    }
                                } label: {
                                    Text(trapSolved && isWrongChar ? entry.trap.correctChar : s)
                                        .font(SeptemFonts.reading(22, weight: .medium))
                                        .foregroundStyle(trapSolved && isWrongChar ? SeptemPalette.success : SeptemPalette.ink)
                                        .frame(width: 36, height: 40)
                                        .background(trapSolved && isWrongChar ? SeptemPalette.successTint : SeptemPalette.paper)
                                        .clipShape(RoundedRectangle(cornerRadius: 7))
                                        .overlay(RoundedRectangle(cornerRadius: 7).stroke(trapSolved && isWrongChar ? SeptemPalette.success : SeptemPalette.border, lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        if let msg = trapMessage {
                            Text(msg)
                                .font(SeptemFonts.ui(13))
                                .foregroundStyle(trapSolved ? SeptemPalette.success : SeptemPalette.warning)
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(trapSolved ? SeptemPalette.successTint : SeptemPalette.warningTint)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }

                        HStack {
                            Button("上一题") {
                                trapIndex = (trapIndex - 1 + allTraps.count) % allTraps.count
                                trapSolved = false; trapMessage = nil
                            }.buttonStyle(PaperSecondaryButtonStyle(compact: true))
                            Button("下一题") {
                                trapIndex = (trapIndex + 1) % allTraps.count
                                trapSolved = false; trapMessage = nil
                            }.buttonStyle(SubjectPrimaryButtonStyle(subject: chi, compact: true))
                        }
                    }
                }
            }

            // Right: Mistake Alchemy Room
            PaperCard(padding: 18) {
                let resolvedCount = mistakes.filter(\.resolved).count
                let list = mistakes.filter { showResolvedMistakes ? $0.resolved : !$0.resolved }
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("错字炼金室").font(SeptemFonts.reading(18, weight: .semibold))
                        Spacer()
                        Text("已毕业 \(resolvedCount) / \(mistakes.count)")
                            .font(SeptemFonts.mono(12, weight: .semibold)).foregroundStyle(SeptemPalette.success)
                    }
                    HStack(spacing: 6) {
                        FilterCapsuleButton(title: "待炼化 (\(unresolvedMistakes.count))", isSelected: !showResolvedMistakes, subject: chi) { showResolvedMistakes = false }
                        FilterCapsuleButton(title: "已毕业 (\(resolvedCount))", isSelected: showResolvedMistakes, subject: chi) { showResolvedMistakes = true }
                    }

                    if let target = alchemyPracticeItem {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("重炼原句（含「\(target.expectedToken)」）：")
                                .font(SeptemFonts.ui(12.5, weight: .semibold)).foregroundStyle(chi.deep)
                            TextField("重新默写原句或正确字词", text: $alchemyInput)
                                .textFieldStyle(.roundedBorder)
                            HStack {
                                Button("验证毕业") {
                                    let d = ChineseDictationDiff.compare(expected: target.contextText, input: alchemyInput)
                                    let tokenHit = alchemyInput.contains(target.expectedToken)
                                    if d.accuracy == 1.0 || tokenHit {
                                        onResolveMistake?(target.passageId, target.expectedToken, true)
                                        alchemyFeedback = "✓ 炼化成功，已移入毕业库！"
                                        alchemyPracticeItem = nil
                                        alchemyInput = ""
                                    } else {
                                        alchemyFeedback = "还不准确，提示原句：\(target.contextText)"
                                    }
                                }
                                .buttonStyle(SubjectPrimaryButtonStyle(subject: chi, compact: true))
                                Button("取消") { alchemyPracticeItem = nil; alchemyFeedback = nil }
                                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                            }
                            if let fb = alchemyFeedback {
                                Text(fb).font(SeptemFonts.ui(12)).foregroundStyle(SeptemPalette.ink2)
                            }
                        }
                        .padding(10)
                        .background(chi.tint)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }

                    ScrollView {
                        VStack(spacing: 6) {
                            if list.isEmpty {
                                Text(showResolvedMistakes ? "还没有毕业错字" : "太棒了！错字炼金室已清空 🎉")
                                    .font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.muted).padding(.vertical, 24)
                            }
                            ForEach(list) { m in
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text("「\(m.expectedToken)」")
                                            .font(SeptemFonts.reading(15, weight: .semibold)).foregroundStyle(chi.deep)
                                        Text("误 \(m.errorCount) 次")
                                            .font(SeptemFonts.mono(10.5)).foregroundStyle(SeptemPalette.error)
                                        Spacer()
                                        if !m.resolved {
                                            Button("重默炼化") {
                                                alchemyPracticeItem = m; alchemyInput = ""; alchemyFeedback = nil
                                            }
                                            .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                                        }
                                    }
                                    Text(m.contextText).font(SeptemFonts.ui(11.5)).foregroundStyle(SeptemPalette.ink2).lineLimit(2)
                                }
                                .padding(9)
                                .background(SeptemPalette.paper)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                    .frame(maxHeight: 310)
                }
            }
            .frame(width: 340)
        }
    }

    // MARK: - 5. 文言注释寻宝记 · 主旨密码锁 · 文学常识连连看

    private var notesAndThemeView: some View {
        VStack(alignment: .leading, spacing: 14) {
            passagePickerBar(showSegmentSelector: false)
            SegmentedModeBar(items: NotesSubMode.allCases.map { ($0, $0.rawValue) }, selection: $notesMode, subject: chi)
            if let p = currentPassage {
                switch notesMode {
                case .treasure: noteTreasureCard(p)
                case .pair: notePairGameCard(p)
                case .tongjia: tongjiaSpecialCard
                case .themeLock: themeLockCard(p)
                case .literature: literaturePairCard
                }
            }
        }
    }

    private func noteTreasureCard(_ p: RecitationPassage) -> some View {
        let unlockedHere = p.notes.filter { unlockedNoteTerms.contains("\(p.id)::\($0.term)") }.count
        return PaperCard(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("《\(p.title)》课下注释寻宝记").font(SeptemFonts.reading(19, weight: .semibold))
                    SubjectCapsule(title: "已解锁 \(unlockedHere) / \(p.notes.count) 条", subject: chi)
                    Spacer()
                    if unlockedHere >= max(1, p.notes.count - 1) {
                        Button("盖注释章") { updateStamp(targetId: p.id, notes: true, dayIndex: selectedDayIndex) }
                            .buttonStyle(SubjectPrimaryButtonStyle(subject: chi, compact: true))
                    }
                }

                // Tappable chips for every textbook note
                let cols = [GridItem(.adaptive(minimum: 120), spacing: 8)]
                LazyVGrid(columns: cols, spacing: 8) {
                    ForEach(p.notes, id: \.term) { n in
                        let key = "\(p.id)::\(n.term)"
                        let seen = unlockedNoteTerms.contains(key)
                        Button {
                            selectedNotePopup = n
                            unlockedNoteTerms.insert(key)
                            speech.speak(n.term, language: "zh-CN", rateMultiplier: 0.9)
                        } label: {
                            HStack(spacing: 5) {
                                Text(seen ? "★" : "☆").foregroundStyle(seen ? SeptemPalette.warning : SeptemPalette.muted)
                                Text(n.term).font(SeptemFonts.reading(14.5, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
                                Spacer()
                            }
                            .padding(.horizontal, 10).padding(.vertical, 8)
                            .background(selectedNotePopup?.term == n.term ? chi.tint : SeptemPalette.paper)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(seen ? chi.main.opacity(0.55) : SeptemPalette.border, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }

                if let popup = selectedNotePopup {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 10) {
                            Text(popup.term).font(SeptemFonts.reading(22, weight: .semibold)).foregroundStyle(chi.deep)
                            Text(popup.pinyin).font(SeptemFonts.mono(15, weight: .semibold)).foregroundStyle(SeptemPalette.ink2)
                            if let tag = popup.tag { SubjectCapsule(title: tag, subject: chi) }
                            Spacer()
                            Button("🔊 朗读") { speech.speak(popup.term + "，" + popup.meaning, language: "zh-CN") }
                                .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                        }
                        Text(popup.meaning).font(SeptemFonts.ui(15)).foregroundStyle(SeptemPalette.ink)
                    }
                    .padding(14)
                    .background(chi.tint)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }

    private func setupNotePairs(for p: RecitationPassage) {
        var pool = p.notes
        if pool.count < 8 {
            let extra = passages.filter { $0.category == "prose" && $0.id != p.id }.flatMap(\.notes)
            pool.append(contentsOf: extra.shuffled())
        }
        let chosen = Array(pool.prefix(8))
        pairLeftItems = chosen.map { MatchEntry(id: $0.term, text: "\($0.term)（\($0.pinyin)）") }.shuffled()
        pairRightItems = chosen.map { MatchEntry(id: $0.term, text: $0.meaning) }.shuffled()
        pairSelectedLeft = nil
        pairMatchedIds = []
        pairAttempts = 0
        pairCorrect = 0
    }

    private func notePairGameCard(_ p: RecitationPassage) -> some View {
        let acc = pairAttempts == 0 ? 1.0 : Double(pairCorrect) / Double(pairAttempts)
        return PaperCard(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("释义配对连连看（8 对）").font(SeptemFonts.ui(16, weight: .semibold))
                    Text(String(format: "配对 %d / %d · 准确率 %.0f%%", pairMatchedIds.count, pairLeftItems.count, acc * 100))
                        .font(SeptemFonts.mono(12)).foregroundStyle(chi.deep)
                    Spacer()
                    Button("换一组") { setupNotePairs(for: p) }.buttonStyle(PaperSecondaryButtonStyle(compact: true))
                }

                HStack(alignment: .top, spacing: 16) {
                    VStack(spacing: 6) {
                        ForEach(pairLeftItems) { item in
                            let matched = pairMatchedIds.contains(item.id)
                            let selected = pairSelectedLeft == item.id
                            Button { if !matched { pairSelectedLeft = item.id } } label: {
                                Text(item.text).font(SeptemFonts.ui(13.5, weight: .medium))
                                    .frame(maxWidth: .infinity, alignment: .leading).padding(10)
                                    .background(matched ? SeptemPalette.successTint : (selected ? chi.tint : SeptemPalette.paper))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(selected ? chi.deep : SeptemPalette.border, lineWidth: selected ? 1.5 : 1))
                            }.buttonStyle(.plain)
                        }
                    }
                    VStack(spacing: 6) {
                        ForEach(pairRightItems) { item in
                            let matched = pairMatchedIds.contains(item.id)
                            Button {
                                guard !matched, let left = pairSelectedLeft else { return }
                                pairAttempts += 1
                                if left == item.id {
                                    pairCorrect += 1
                                    pairMatchedIds.insert(item.id)
                                    pairSelectedLeft = nil
                                    if pairMatchedIds.count == pairLeftItems.count && acc >= 0.9 {
                                        updateStamp(targetId: p.id, notes: true, dayIndex: selectedDayIndex)
                                    }
                                } else {
                                    flashToast("释义不匹配，再试一次")
                                }
                            } label: {
                                Text(item.text).font(SeptemFonts.ui(12.5))
                                    .frame(maxWidth: .infinity, alignment: .leading).padding(10)
                                    .background(matched ? SeptemPalette.successTint : SeptemPalette.paper)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(SeptemPalette.border, lineWidth: 1))
                            }.buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private let tongjiaItems: [(char: String, benzi: String, pinyin: String, quote: String, source: String)] = [
        ("阙", "缺", "quē", "略无阙处", "《三峡》"),
        ("转", "啭", "zhuàn", "蝉则千转不穷", "《与朱元思书》"),
        ("反", "返", "fǎn", "窥谷忘反 / 始一反焉（跨篇同字！）", "《与朱元思书》&《愚公移山》"),
        ("畔", "叛", "pàn", "亲戚畔之", "《得道多助，失道寡助》"),
        ("女", "汝", "rǔ", "往之女家", "《富贵不能淫》"),
        ("曾", "增", "zēng", "曾益其所不能", "《生于忧患，死于安乐》"),
        ("衡", "横", "héng", "困于心，衡于虑", "《生于忧患，死于安乐》"),
        ("拂", "弼", "bì", "入则无法家拂士", "《生于忧患，死于安乐》"),
        ("惠", "慧", "huì", "甚矣，汝之不惠", "《愚公移山》"),
        ("亡", "无", "wú", "河曲智叟亡以应", "《愚公移山》"),
        ("陇", "垄", "lǒng", "无陇断焉", "《愚公移山》"),
        ("被", "披", "pī", "军士吏被甲", "《周亚夫军细柳》"),
        ("式", "轼", "shì", "改容式车", "《周亚夫军细柳》"),
    ]

    private var tongjiaSpecialCard: some View {
        let cur = tongjiaItems[tongjiaIdx % tongjiaItems.count]
        let opts = [cur.benzi, "缺", "返", "弼", "披", "增"].reduce(into: [String]()) { arr, x in
            if !arr.contains(x) && arr.count < 4 { arr.append(x) }
        }.sorted()
        return PaperCard(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("跨篇通假字 & 易错注音专题").font(SeptemFonts.reading(19, weight: .semibold))
                    SubjectCapsule(title: "默写铁律：写原字", subject: chi)
                    Spacer()
                }
                Text("重点跨篇对照：通假字「反」（同「返」）同时出现在《与朱元思书》“窥谷忘反”与《愚公移山》“始一反焉”！")
                    .font(SeptemFonts.ui(13)).foregroundStyle(chi.deep)
                    .padding(10).frame(maxWidth: .infinity, alignment: .leading)
                    .background(chi.tint).clipShape(RoundedRectangle(cornerRadius: 8))

                HStack(spacing: 14) {
                    Text("原字「\(cur.char)」")
                        .font(SeptemFonts.reading(28, weight: .bold))
                        .foregroundStyle(SeptemPalette.ink)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(cur.source) · \(cur.quote)").font(SeptemFonts.ui(14, weight: .medium))
                        Text("注音：\(cur.pinyin)").font(SeptemFonts.mono(13)).foregroundStyle(chi.deep)
                    }
                    Spacer()
                    Text("\(tongjiaIdx % tongjiaItems.count + 1) / \(tongjiaItems.count)")
                        .font(SeptemFonts.mono(12)).foregroundStyle(SeptemPalette.muted)
                }

                HStack(spacing: 10) {
                    ForEach(opts, id: \.self) { opt in
                        let hit = tongjiaSelected == opt
                        let right = opt == cur.benzi
                        Button("同「\(opt)」") {
                            tongjiaSelected = opt
                        }
                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                        .overlay(RoundedRectangle(cornerRadius: SeptemRadius.button).stroke(hit ? (right ? SeptemPalette.success : SeptemPalette.error) : Color.clear, lineWidth: 2))
                    }
                    Spacer()
                    Button("下一个") {
                        tongjiaIdx = (tongjiaIdx + 1) % tongjiaItems.count
                        tongjiaSelected = nil
                    }
                    .buttonStyle(SubjectPrimaryButtonStyle(subject: chi, compact: true))
                }

                if let sel = tongjiaSelected {
                    Text(sel == cur.benzi ? "✓ 正确！「\(cur.char)」同「\(cur.benzi)」（默写仍照写「\(cur.char)」）。" : "再想想，提示：结合句子意思 \(cur.quote)。")
                        .font(SeptemFonts.ui(13)).foregroundStyle(sel == cur.benzi ? SeptemPalette.success : SeptemPalette.warning)
                }
            }
        }
    }

    private func setupThemeLock(for p: RecitationPassage) {
        themeSlots = []
        themeUnlocked = false
        let distractors = ["喜悦豪迈", "边塞壮阔", "闲适归隐", "忧国忧民", "托物言志"].filter { !p.themeKeywords.contains($0) }
        themePool = (p.themeKeywords + Array(distractors.prefix(2))).shuffled()
    }

    private func themeLockCard(_ p: RecitationPassage) -> some View {
        PaperCard(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("主旨密码锁 · 《\(p.title)》").font(SeptemFonts.reading(19, weight: .semibold))
                    SubjectCapsule(title: themeUnlocked ? "🔓 已解锁" : "🔒 待解锁", subject: chi)
                    Spacer()
                    Button("重置") { setupThemeLock(for: p) }.buttonStyle(PaperSecondaryButtonStyle(compact: true))
                }
                Text("线索：① 作者：\(p.author)（\(p.dynasty)） · ② 代表名句：\(p.classicLines.first?.answer ?? p.title)")
                    .font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.ink2)

                HStack(spacing: 8) {
                    ForEach(0..<p.themeKeywords.count, id: \.self) { i in
                        let filled = i < themeSlots.count ? themeSlots[i] : "？"
                        Text(filled)
                            .font(SeptemFonts.ui(14, weight: .semibold))
                            .foregroundStyle(themeUnlocked ? SeptemPalette.success : chi.deep)
                            .padding(.horizontal, 14).padding(.vertical, 8)
                            .background(themeUnlocked ? SeptemPalette.successTint : chi.tint)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }

                HStack(spacing: 8) {
                    ForEach(themePool, id: \.self) { kw in
                        Button(kw) {
                            if themeSlots.contains(kw) {
                                themeSlots.removeAll { $0 == kw }
                            } else if p.themeKeywords.contains(kw) {
                                themeSlots.append(kw)
                                if Set(themeSlots) == Set(p.themeKeywords) {
                                    themeUnlocked = true
                                    updateStamp(targetId: p.id, theme: true, dayIndex: selectedDayIndex)
                                    speech.speak(p.themeSummary, language: "zh-CN")
                                }
                            } else {
                                flashToast("「\(kw)」不是本篇核心主旨词哦")
                            }
                        }
                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                    }
                }

                if themeUnlocked {
                    Text("完整主旨：\(p.themeSummary)")
                        .font(SeptemFonts.ui(14.5)).lineSpacing(5)
                        .foregroundStyle(SeptemPalette.success)
                        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                        .background(SeptemPalette.successTint).clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }

    private func setupLiteraturePairs() {
        let all: [(String, String)] = [
            ("《庭中有奇树》", "无名氏（《古诗十九首》）"),
            ("《龟虽寿》", "曹操（东汉末）"),
            ("《梁甫行》", "曹植（三国·魏）"),
            ("《赠从弟（其二）》", "刘桢（建安七子）"),
            ("《浣溪沙》（一曲新词）", "晏殊（北宋）"),
            ("《采桑子》（轻舟短棹）", "欧阳修（北宋）"),
            ("《相见欢》（金陵城上）", "朱敦儒（宋）"),
            ("《渔家傲》（天接云涛）", "李清照（豪放记梦）"),
            ("《如梦令》（常记溪亭）", "李清照（少女游兴）"),
            ("《野望》", "王绩（唐）"),
            ("《黄鹤楼》", "崔颢（唐）"),
        ]
        let chosen = Array(all.shuffled().prefix(6))
        litPairsLeft = chosen.map { MatchEntry(id: $0.0, text: $0.0) }.shuffled()
        litPairsRight = chosen.map { MatchEntry(id: $0.0, text: $0.1) }.shuffled()
        litSelectedLeft = nil
        litMatchedIds = []
        litAttempts = 0
    }

    private var literaturePairCard: some View {
        PaperCard(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("文学常识防混连连看（6 组）").font(SeptemFonts.reading(19, weight: .semibold))
                    Text("已配对 \(litMatchedIds.count) / \(litPairsLeft.count)")
                        .font(SeptemFonts.mono(12)).foregroundStyle(chi.deep)
                    Spacer()
                    Button("随机再来一局") { setupLiteraturePairs() }.buttonStyle(PaperSecondaryButtonStyle(compact: true))
                }
                HStack(alignment: .top, spacing: 16) {
                    VStack(spacing: 6) {
                        ForEach(litPairsLeft) { item in
                            let matched = litMatchedIds.contains(item.id)
                            let selected = litSelectedLeft == item.id
                            Button { if !matched { litSelectedLeft = item.id } } label: {
                                Text(item.text).font(SeptemFonts.ui(13.5, weight: .medium))
                                    .frame(maxWidth: .infinity, alignment: .leading).padding(10)
                                    .background(matched ? SeptemPalette.successTint : (selected ? chi.tint : SeptemPalette.paper))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(selected ? chi.deep : SeptemPalette.border, lineWidth: selected ? 1.5 : 1))
                            }.buttonStyle(.plain)
                        }
                    }
                    VStack(spacing: 6) {
                        ForEach(litPairsRight) { item in
                            let matched = litMatchedIds.contains(item.id)
                            Button {
                                guard !matched, let left = litSelectedLeft else { return }
                                litAttempts += 1
                                if left == item.id {
                                    litMatchedIds.insert(item.id)
                                    litSelectedLeft = nil
                                    if litMatchedIds.count == litPairsLeft.count { flashToast("🎉 博学小达人！全对通关") }
                                } else {
                                    flashToast("作者不匹配，留意三曹/刘桢与词牌区分！")
                                }
                            } label: {
                                Text(item.text).font(SeptemFonts.ui(13))
                                    .frame(maxWidth: .infinity, alignment: .leading).padding(10)
                                    .background(matched ? SeptemPalette.successTint : SeptemPalette.paper)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(SeptemPalette.border, lineWidth: 1))
                            }.buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Certificate PNG Export

    @MainActor
    private func exportCertificatePNG() {
        let cert = VStack(spacing: 14) {
            Text("Septem · 八上期末语文")
                .font(SeptemFonts.mono(13, weight: .semibold)).foregroundStyle(chi.deep)
            Text("20 天背诵默写过关喜报")
                .font(SeptemFonts.reading(30, weight: .bold)).foregroundStyle(SeptemPalette.ink)
            Divider().frame(width: 260)
            HStack(spacing: 28) {
                VStack {
                    Text("\(completedDaysCount) / 20").font(SeptemFonts.mono(28, weight: .bold)).foregroundStyle(chi.deep)
                    Text("已过关天数").font(SeptemFonts.ui(12)).foregroundStyle(SeptemPalette.muted)
                }
                VStack {
                    Text("\(completedPassagesCount) / \(passages.count)").font(SeptemFonts.mono(28, weight: .bold)).foregroundStyle(SeptemPalette.success)
                    Text("已点亮古诗文").font(SeptemFonts.ui(12)).foregroundStyle(SeptemPalette.muted)
                }
                VStack {
                    Text("\(mistakes.filter(\.resolved).count)").font(SeptemFonts.mono(28, weight: .bold)).foregroundStyle(SeptemPalette.info)
                    Text("已毕业错字").font(SeptemFonts.ui(12)).foregroundStyle(SeptemPalette.muted)
                }
            }
            Text("教材依据：统编版八年级上册 · 27 篇古诗文 + 第四、五单元 137 词")
                .font(SeptemFonts.ui(12)).foregroundStyle(SeptemPalette.muted)
            Text("家长/老师签字确认：__________________")
                .font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.ink2)
                .padding(.top, 8)
        }
        .padding(36)
        .frame(width: 680, height: 360)
        .background(SeptemPalette.paper)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(chi.deep, lineWidth: 2).padding(10))
        .environment(\.colorScheme, .light)

        let renderer = ImageRenderer(content: cert)
        renderer.scale = 2.0
        guard let img = renderer.nsImage,
              let tiff = img.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff),
              let png = rep.representation(using: .png, properties: [:]) else {
            flashToast("生成喜报失败")
            return
        }
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.png]
        panel.nameFieldStringValue = "八上语文_20天背诵过关喜报.png"
        if panel.runModal() == .OK, let url = panel.url {
            try? png.write(to: url)
            flashToast("✓ 喜报 PNG 已导出")
        }
    }
}

private extension RecitationPassage {
    var imageryOrKeywords: [String] { themeKeywords }
}

private struct RelayQuestion {
    let prompt: String
    let answer: String
    let options: [String]
}

private struct MatchEntry: Identifiable {
    let id: String
    let text: String
}
