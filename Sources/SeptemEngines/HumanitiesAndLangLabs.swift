import SeptemCore
import SeptemDesign
import SwiftUI

// MARK: - Chinese Studio (matches samples/poem-reader.html + 12 Masterpieces + Writing Workbench)

public struct ChineseStudioView: View {
    public enum ChiTab: String, CaseIterable, Hashable {
        case recitation = "背诵闯关"
        case poetry = "古诗文"
        case classics = "名著导读"
        case writing = "写作工作台"
    }

    public enum ReaderTab: String, CaseIterable, Hashable {
        case note = "注释"
        case translation = "译文"
        case appreciation = "赏析"
        case dictation = "默写"
    }

    public let poems: [PoemEntry]
    public let masterpieces: [MasterpieceEntry]
    public let recitationPassages: [RecitationPassage]
    public let recitationPlan: [RecitationDayPlan]
    public let recitationWordlists: [RecitationWordlistGroup]
    public let speech: SpeechService?
    public let recitationProgress: [String: RecitationProgressRecord]
    public let recitationMistakes: [RecitationMistakeRecord]
    public var onSpeak: ((String) -> Void)?
    public var onOpenKP: ((String, String) -> Void)?
    public var onSaveRecitationProgress: ((RecitationProgressRecord) -> Void)?
    public var onRecordRecitationMistake: ((String, String, String, String) -> Void)?
    public var onResolveRecitationMistake: ((String, String, Bool) -> Void)?
    public var onSyncKPMastery: ((String, Int) -> Void)?

    @State private var tab: ChiTab = .recitation
    @State private var readerTab: ReaderTab = .note
    @State private var selectedPoemId: String = "poem.16" // Default 黄鹤楼 (八上)
    @State private var searchText: String = ""
    @State private var showPinyin: Bool = true
    @State private var localBookmarked: Set<String> = []
    @State private var selectedBookIdx: Int = 0
    @State private var essayDraft: String = ""
    @StateObject private var fallbackSpeech = SpeechService()

    private let chi = SubjectColorSet.forSubject("chinese")

    public init(
        poems: [PoemEntry],
        masterpieces: [MasterpieceEntry],
        recitationPassages: [RecitationPassage] = [],
        recitationPlan: [RecitationDayPlan] = [],
        recitationWordlists: [RecitationWordlistGroup] = [],
        speech: SpeechService? = nil,
        recitationProgress: [String: RecitationProgressRecord] = [:],
        recitationMistakes: [RecitationMistakeRecord] = [],
        onSpeak: ((String) -> Void)? = nil,
        onOpenKP: ((String, String) -> Void)? = nil,
        onSaveRecitationProgress: ((RecitationProgressRecord) -> Void)? = nil,
        onRecordRecitationMistake: ((String, String, String, String) -> Void)? = nil,
        onResolveRecitationMistake: ((String, String, Bool) -> Void)? = nil,
        onSyncKPMastery: ((String, Int) -> Void)? = nil
    ) {
        self.poems = poems
        self.masterpieces = masterpieces
        self.recitationPassages = recitationPassages
        self.recitationPlan = recitationPlan
        self.recitationWordlists = recitationWordlists
        self.speech = speech
        self.recitationProgress = recitationProgress
        self.recitationMistakes = recitationMistakes
        self.onSpeak = onSpeak
        self.onOpenKP = onOpenKP
        self.onSaveRecitationProgress = onSaveRecitationProgress
        self.onRecordRecitationMistake = onRecordRecitationMistake
        self.onResolveRecitationMistake = onResolveRecitationMistake
        self.onSyncKPMastery = onSyncKPMastery
    }

    private func passage(forPoem poemId: String) -> RecitationPassage? {
        recitationPassages.first { $0.poemId == poemId }
    }

    private func isBookmarked(poemId: String) -> Bool {
        if let rec = recitationProgress[poemId] { return rec.bookmarked }
        if let p = passage(forPoem: poemId), let rec = recitationProgress[p.id] { return rec.bookmarked }
        return localBookmarked.contains(poemId)
    }

    private func toggleBookmark(poemId: String) {
        let key = passage(forPoem: poemId)?.id ?? poemId
        let next = !isBookmarked(poemId: poemId)
        if let onSaveRecitationProgress {
            var rec = recitationProgress[key] ?? RecitationProgressRecord(targetId: key)
            rec.bookmarked = next
            onSaveRecitationProgress(rec)
        } else {
            if next { localBookmarked.insert(poemId) } else { localBookmarked.remove(poemId) }
        }
    }

    public var body: some View {
        VStack(spacing: 16) {
            HStack {
                SegmentedModeBar(items: ChiTab.allCases.map { ($0, $0.rawValue) }, selection: $tab, subject: chi)
                Spacer()
            }
            switch tab {
            case .recitation:
                if recitationPassages.isEmpty {
                    poetryView
                } else {
                    ChineseRecitationHubView(
                        passages: recitationPassages,
                        plan: recitationPlan,
                        wordlists: recitationWordlists,
                        speech: speech ?? fallbackSpeech,
                        progressMap: recitationProgress,
                        mistakes: recitationMistakes,
                        onSaveProgress: onSaveRecitationProgress,
                        onRecordMistake: onRecordRecitationMistake,
                        onResolveMistake: onResolveRecitationMistake,
                        onSyncKPMastery: onSyncKPMastery,
                        onOpenReader: { poemId in
                            selectedPoemId = poemId
                            readerTab = .note
                            tab = .poetry
                        },
                        onOpenKP: onOpenKP
                    )
                }
            case .poetry: poetryView
            case .classics: classicsView
            case .writing: writingWorkbench
            }
        }
    }

    private var poetryView: some View {
        let filtered = searchText.trimmingCharacters(in: .whitespaces).isEmpty
            ? poems
            : poems.filter { $0.title.contains(searchText) || $0.author.contains(searchText) || $0.lines.contains(searchText) }
        let poem = filtered.first { $0.id == selectedPoemId } ?? filtered.first

        return HStack(alignment: .top, spacing: 18) {
            PaperCard(padding: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    TextField("搜索篇目/作者/名句", text: $searchText)
                        .textFieldStyle(.roundedBorder)
                    ScrollView {
                        VStack(spacing: 3) {
                            ForEach(filtered) { p in
                                let active = p.id == poem?.id
                                let saved = isBookmarked(poemId: p.id)
                                Button {
                                    selectedPoemId = p.id
                                } label: {
                                    HStack {
                                        Text(p.title).font(SeptemFonts.ui(13, weight: active ? .semibold : .regular)).lineLimit(1)
                                        Spacer()
                                        Text(saved ? "★" : p.author)
                                            .font(SeptemFonts.ui(11))
                                            .foregroundStyle(saved ? chi.deep : SeptemPalette.muted)
                                    }
                                    .foregroundStyle(active ? chi.deep : SeptemPalette.ink)
                                    .padding(.horizontal, 10).padding(.vertical, 7)
                                    .background(active ? chi.tint : Color.clear)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .frame(maxHeight: 420)
                }
            }
            .frame(width: 230)

            if let poem {
                let isSaved = isBookmarked(poemId: poem.id)
                let matchedPassage = passage(forPoem: poem.id)
                let subtitle = matchedPassage.map { "\(poem.dynasty) · \(poem.author) · \($0.source) · \($0.requirementLabel)" } ?? "\(poem.dynasty) · \(poem.author)"
                PaperCard(padding: 26) {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(poem.title).font(SeptemFonts.reading(28, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
                                Text(subtitle).font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.muted)
                            }
                            Spacer()
                            HStack(spacing: 8) {
                                Button("拼音：\(showPinyin ? "开" : "关")") { showPinyin.toggle() }
                                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                                Button("朗读") { onSpeak?(poem.lines) }
                                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                                Button(isSaved ? "★ 已收藏" : "加入收藏") { toggleBookmark(poemId: poem.id) }
                                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                                Button("背诵默写") { readerTab = .dictation }
                                    .buttonStyle(SubjectPrimaryButtonStyle(subject: chi, compact: true))
                            }
                        }

                        if showPinyin {
                            Text(poem.pinyin)
                                .font(SeptemFonts.mono(13))
                                .foregroundStyle(chi.deep)
                                .padding(.horizontal, 12).padding(.vertical, 6)
                                .background(chi.tint.opacity(0.65))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }

                        Text(poem.lines)
                            .font(SeptemFonts.reading(22))
                            .lineSpacing(10)
                            .foregroundStyle(SeptemPalette.ink)
                            .padding(.vertical, 8)

                        HStack(spacing: 8) {
                            ForEach(poem.imagery, id: \.self) { im in
                                SubjectCapsule(title: "意象：\(im)", subject: chi)
                            }
                        }

                        Divider()

                        SegmentedModeBar(items: ReaderTab.allCases.map { ($0, $0.rawValue) }, selection: $readerTab, subject: chi)

                        switch readerTab {
                        case .note:
                            if let mp = matchedPassage, !mp.notes.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    SectionLabel("教材课下注释（共 \(mp.notes.count) 条 · 点击可朗读）")
                                    ForEach(mp.notes, id: \.term) { n in
                                        Button {
                                            onSpeak?(n.term + "，" + n.meaning)
                                        } label: {
                                            HStack(alignment: .top, spacing: 10) {
                                                Text(n.term).font(SeptemFonts.reading(14.5, weight: .semibold)).foregroundStyle(chi.deep)
                                                Text(n.pinyin).font(SeptemFonts.mono(12)).foregroundStyle(SeptemPalette.muted)
                                                Text(n.meaning).font(SeptemFonts.ui(13.5)).foregroundStyle(SeptemPalette.ink)
                                                Spacer()
                                                if let tag = n.tag {
                                                    SubjectCapsule(title: tag, subject: chi)
                                                }
                                            }
                                            .padding(8)
                                            .background(SeptemPalette.paper)
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            } else {
                                VStack(alignment: .leading, spacing: 6) {
                                    SectionLabel("课下注释")
                                    Text("暂无逐条课下注释，可结合译文与赏析理解。")
                                        .font(SeptemFonts.ui(14)).foregroundStyle(SeptemPalette.ink2)
                                }
                                .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                                .background(SeptemPalette.paper).clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        case .translation:
                            Text(poem.translation)
                                .font(SeptemFonts.ui(14.5)).lineSpacing(5).foregroundStyle(SeptemPalette.ink)
                                .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                                .background(SeptemPalette.paper).clipShape(RoundedRectangle(cornerRadius: 10))
                        case .appreciation:
                            Text(poem.appreciation)
                                .font(SeptemFonts.ui(14.5)).lineSpacing(5).foregroundStyle(chi.deep)
                                .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                                .background(chi.tint).clipShape(RoundedRectangle(cornerRadius: 10))
                        case .dictation:
                            let expectedLines = matchedPassage?.segments.flatMap(\.lines).map(\.text)
                                ?? poem.lines.split(separator: "\n").map(String.init)
                            ChineseLineDictationView(
                                title: "《\(poem.title)》逐句精批默写",
                                expectedLines: expectedLines,
                                accent: chi
                            ) { diff in
                                if let mp = matchedPassage {
                                    for w in diff.wrongEntries where w.kind != "多字" {
                                        onRecordRecitationMistake?(mp.id, w.expected, w.contextLine, w.actual)
                                    }
                                    if diff.isExactPass, let onSaveRecitationProgress {
                                        var rec = recitationProgress[mp.id] ?? RecitationProgressRecord(targetId: mp.id)
                                        rec.dictationPassed = true
                                        rec.bestDictationAccuracy = 1.0
                                        onSaveRecitationProgress(rec)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private var classicsView: some View {
        let book = masterpieces.indices.contains(selectedBookIdx) ? masterpieces[selectedBookIdx] : masterpieces.first
        return HStack(alignment: .top, spacing: 18) {
            PaperCard(padding: 12) {
                ScrollView {
                    VStack(spacing: 3) {
                        ForEach(Array(masterpieces.enumerated()), id: \.offset) { idx, b in
                            let active = idx == selectedBookIdx
                            Button { selectedBookIdx = idx } label: {
                                HStack {
                                    Text(b.title).font(SeptemFonts.ui(13, weight: active ? .semibold : .regular))
                                    Spacer()
                                    Text(b.grade).font(SeptemFonts.ui(11)).foregroundStyle(SeptemPalette.muted)
                                }
                                .foregroundStyle(active ? chi.deep : SeptemPalette.ink)
                                .padding(.horizontal, 10).padding(.vertical, 7)
                                .background(active ? chi.tint : Color.clear)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .frame(maxHeight: 380)
            }
            .frame(width: 240)

            if let book {
                PaperCard(padding: 24) {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(book.title).font(SeptemFonts.reading(24, weight: .semibold))
                        Text("\(book.author) · \(book.grade)必读").font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.muted)
                        Text(book.summary).font(SeptemFonts.ui(14)).foregroundStyle(SeptemPalette.ink)
                        Text("主题：\(book.theme)").font(SeptemFonts.ui(13.5)).foregroundStyle(chi.deep)
                            .padding(10).frame(maxWidth: .infinity, alignment: .leading)
                            .background(chi.tint).clipShape(RoundedRectangle(cornerRadius: 8))
                        Divider()
                        SectionLabel("主要人物 / 核心意象")
                        HStack(spacing: 10) {
                            ForEach(book.characters, id: \.self) { ch in
                                SubjectCapsule(title: ch, subject: chi)
                            }
                        }
                        if let onOpenKP {
                            let targetKP: String? = book.title.contains("红星照耀中国")
                                ? "chi.kp.redstar_lit"
                                : (book.title.contains("红岩") ? "chi.kp.hy_author_bg" : "chi.kp.classics")
                            if let targetKP {
                                Divider()
                                HStack(spacing: 10) {
                                    Button("进入核心考点精讲") { onOpenKP(targetKP, "guide") }
                                        .buttonStyle(SubjectPrimaryButtonStyle(subject: chi))
                                    Button("专项刷题") { onOpenKP(targetKP, "practice") }
                                        .buttonStyle(PaperSecondaryButtonStyle())
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private var writingWorkbench: some View {
        HStack(alignment: .top, spacing: 18) {
            PaperCard(padding: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    SectionLabel("写作练习 · 细节描写")
                    Text("题目：以《那一刻，我看清了》为题，写一段 200 字以上的记叙片段，至少运用一处环境或神态描写。")
                        .font(SeptemFonts.ui(14, weight: .medium))
                    TextEditor(text: $essayDraft)
                        .font(SeptemFonts.reading(15.5))
                        .frame(minHeight: 260)
                        .scrollContentBackground(.hidden)
                        .padding(10)
                        .background(SeptemPalette.paper)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(SeptemPalette.border, lineWidth: 1))
                }
            }
            PaperCard(padding: 18, background: chi.tint, borderColor: chi.main.opacity(0.35)) {
                VStack(alignment: .leading, spacing: 10) {
                    SectionLabel("自查清单")
                    Text("当前字数：\(essayDraft.filter { !$0.isWhitespace && !$0.isNewline }.count)")
                        .font(SeptemFonts.mono(13.5, weight: .semibold)).foregroundStyle(chi.deep)
                    Text("○ 开头快速切入场景")
                    Text("○ 包含具体动作/神态细节")
                    Text("○ 结尾点明感悟或变化")
                    Text("○ 检查标点与错别字")
                }
                .font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.ink2)
            }
            .frame(width: 240)
        }
    }
}

// MARK: - English Lab (matches samples/english-cards.html + english-speaking.html + WordDrop + IPA + Writing)

public struct EnglishLabView: View {
    public enum EngTab: String, CaseIterable, Hashable {
        case cards = "词汇卡与语法"
        case shadow = "跟读"
        case vocab = "WordDrop"
        case ipa = "48 音标"
        case writing = "写作检查"
    }

    public let sentences: [ShadowSentence]
    public let vocab: [VocabWord]
    public let ipaGroups: [IPAGroup]
    public let grammarCards: [GrammarCard]
    @ObservedObject public var speech: SpeechService

    @State private var tab: EngTab = .cards
    @State private var cardIdx: Int = 9 // Default "journey" matching english-cards.html
    @State private var masteredWords: Set<String> = []
    @State private var reviewWords: Set<String> = []
    @State private var grammarIdx: Int = 0

    @State private var sentIdx: Int = 0
    @State private var accent: String = "en-US"
    @State private var rate: Double = 1.0
    @State private var scores: [Int] = [4, 3, 4, 5]

    @State private var wordIdx: Int = 0
    @State private var spellInput: String = ""
    @State private var spellScore: Int = 0
    @State private var spellCombo: Int = 0
    @State private var spellFeedback: String?

    @State private var essayText: String = "First, reading every morning is a good habit. For example, I spend fifteen minutes on English stories. However, some students think it is boring. In conclusion, practice makes progress."

    private let eng = SubjectColorSet.forSubject("english")

    public init(sentences: [ShadowSentence], vocab: [VocabWord], ipaGroups: [IPAGroup], grammarCards: [GrammarCard] = [], speech: SpeechService) {
        self.sentences = sentences
        self.vocab = vocab
        self.ipaGroups = ipaGroups
        self.grammarCards = grammarCards
        self.speech = speech
    }

    public var body: some View {
        VStack(spacing: 16) {
            HStack {
                SegmentedModeBar(items: EngTab.allCases.map { ($0, $0.rawValue) }, selection: $tab, subject: eng)
                Spacer()
            }
            switch tab {
            case .cards: vocabCardsAndGrammarView
            case .shadow: shadowingView
            case .vocab: vocabGameView
            case .ipa: ipaView
            case .writing: writingView
            }
        }
    }

    // Matches samples/english-cards.html
    private var vocabCardsAndGrammarView: some View {
        let w = vocab.indices.contains(cardIdx) ? vocab[cardIdx] : VocabWord(word: "journey", ipa: "ˈdʒɜːrni", pos: "n.", meaning: "旅程；行程", example: "Their journey to the mountains took two days.", grade: "七下")
        let gr = grammarCards.indices.contains(grammarIdx) ? grammarCards[grammarIdx] : nil

        return HStack(alignment: .top, spacing: 18) {
            PaperCard(padding: 26) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Text("词汇卡 · 第 \(cardIdx + 1) / \(max(vocab.count, 1)) 个")
                            .font(SeptemFonts.mono(12.5, weight: .semibold)).foregroundStyle(SeptemPalette.muted)
                        Spacer()
                        FilterCapsuleButton(title: "en-US", isSelected: accent == "en-US", subject: eng) { accent = "en-US" }
                        FilterCapsuleButton(title: "en-GB", isSelected: accent == "en-GB", subject: eng) { accent = "en-GB" }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 14) {
                            Text(w.word).font(SeptemFonts.ui(34, weight: .bold)).foregroundStyle(SeptemPalette.ink)
                            Button("发音") { speech.speak(w.word, language: accent, rateMultiplier: rate) }
                                .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                        }
                        Text("/\(w.ipa)/  ·  \(w.grade)").font(SeptemFonts.mono(14)).foregroundStyle(eng.deep)
                        Text("\(w.pos)  \(w.meaning)").font(SeptemFonts.ui(18, weight: .medium)).foregroundStyle(SeptemPalette.ink)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        SectionLabel("例句")
                        Text(w.example).font(SeptemFonts.ui(15)).foregroundStyle(SeptemPalette.ink)
                    }
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                    .background(SeptemPalette.paper).clipShape(RoundedRectangle(cornerRadius: 10))

                    Divider()
                    Text("这个词你记得吗？").font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.muted)
                    HStack(spacing: 10) {
                        Button("不认识") {
                            reviewWords.insert(w.word); masteredWords.remove(w.word)
                            cardIdx = (cardIdx + 1) % max(vocab.count, 1)
                        }.buttonStyle(PaperSecondaryButtonStyle())
                        Button("有点模糊") {
                            reviewWords.insert(w.word)
                            cardIdx = (cardIdx + 1) % max(vocab.count, 1)
                        }.buttonStyle(PaperSecondaryButtonStyle())
                        Button("认识") {
                            masteredWords.insert(w.word); reviewWords.remove(w.word)
                            cardIdx = (cardIdx + 1) % max(vocab.count, 1)
                        }.buttonStyle(SubjectPrimaryButtonStyle(subject: eng))
                    }
                }
            }
            .frame(maxWidth: .infinity)

            VStack(spacing: 16) {
                PaperCard(padding: 18) {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionLabel("本单元词汇")
                        HStack {
                            Text("已掌握").font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.ink2)
                            Spacer()
                            Text("\(masteredWords.count) / \(vocab.count)").font(SeptemFonts.mono(13, weight: .semibold))
                        }
                        HStack {
                            Text("待复习").font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.ink2)
                            Spacer()
                            Text("\(reviewWords.count)").font(SeptemFonts.mono(13, weight: .semibold)).foregroundStyle(SeptemPalette.warning)
                        }
                    }
                }

                if let gr {
                    PaperCard(padding: 18, background: eng.tint, borderColor: eng.main.opacity(0.35)) {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                SectionLabel("语法速查 · \(gr.title)")
                                Spacer()
                                if grammarCards.count > 1 {
                                    Button("换一条") { grammarIdx = (grammarIdx + 1) % grammarCards.count }
                                        .buttonStyle(.plain).font(SeptemFonts.ui(11.5)).foregroundStyle(eng.deep)
                                }
                            }
                            Text(gr.formula).font(SeptemFonts.mono(13, weight: .semibold)).foregroundStyle(eng.deep)
                            Text(gr.usage).font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.ink2)
                            ForEach(gr.examples, id: \.self) { ex in
                                Text("• \(ex)").font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.ink)
                            }
                        }
                    }
                }
            }
            .frame(width: 280)
        }
    }

    private var shadowingView: some View {
        let s = sentences.indices.contains(sentIdx) ? sentences[sentIdx] : ShadowSentence(en: "I have lived in this city for two years.", ipa: "/aɪ hæv lɪvd ɪn ðɪs ˈsɪti fɔːr tuː jɪrz/", zh: "我已经在这个城市住了两年。")
        return PaperCard(padding: 24) {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text("Unit 6 · 句子 \(sentIdx + 1) / \(max(sentences.count, 1))")
                        .font(SeptemFonts.mono(12.5, weight: .semibold)).foregroundStyle(SeptemPalette.muted)
                    Spacer()
                    FilterCapsuleButton(title: "en-US", isSelected: accent == "en-US", subject: eng) { accent = "en-US" }
                    FilterCapsuleButton(title: "en-GB", isSelected: accent == "en-GB", subject: eng) { accent = "en-GB" }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(s.en).font(SeptemFonts.ui(24, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
                    Text(s.ipa).font(SeptemFonts.mono(13.5)).foregroundStyle(eng.deep)
                    Text(s.zh).font(SeptemFonts.ui(14)).foregroundStyle(SeptemPalette.muted)
                }

                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("我的录音 \(String(format: "%.1fs", speech.recordingDuration))")
                            .font(SeptemFonts.mono(12)).foregroundStyle(SeptemPalette.muted)
                        HStack(alignment: .center, spacing: 3) {
                            ForEach(Array(speech.waveformLevels.enumerated()), id: \.offset) { _, lvl in
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(speech.isRecording ? eng.main : eng.main.opacity(0.45))
                                    .frame(width: 5, height: max(6, CGFloat(lvl) * 44))
                            }
                        }
                        .frame(height: 48)
                    }
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                    .background(SeptemPalette.panel2)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                if speech.micPermissionDenied {
                    Text("麦克风权限未开启，可在“系统设置 → 隐私与安全性 → 麦克风”中启用。示范朗读仍可正常使用。")
                        .font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.warning)
                        .padding(10).background(SeptemPalette.warningTint).clipShape(RoundedRectangle(cornerRadius: 8))
                }

                HStack(spacing: 10) {
                    Button(speech.isSpeaking ? "停止示范" : "播放示范") {
                        if speech.isSpeaking { speech.stopSpeaking() }
                        else { speech.speak(s.en, language: accent, rateMultiplier: rate) }
                    }.buttonStyle(PaperSecondaryButtonStyle())

                    ForEach([0.85, 1.0, 1.15], id: \.self) { r in
                        FilterCapsuleButton(title: String(format: "%.2g×", r), isSelected: abs(rate - r) < 0.01, subject: eng) { rate = r }
                    }

                    Spacer()

                    Button("回放我的录音") { speech.playRecording() }
                        .buttonStyle(PaperSecondaryButtonStyle())
                        .disabled(!speech.hasRecording)

                    Button(speech.isRecording ? "■ 停止录音" : "● 开始录音") {
                        if speech.isRecording { speech.stopRecording() }
                        else { speech.startRecording() }
                    }.buttonStyle(SubjectPrimaryButtonStyle(subject: eng))
                }

                Divider()
                VStack(alignment: .leading, spacing: 8) {
                    SectionLabel("自评量表（对照示范录音听一听再打分，非自动打分）")
                    let dims = ["发音清晰", "语调自然", "流利度", "句子完整"]
                    HStack(spacing: 24) {
                        ForEach(0..<4, id: \.self) { idx in
                            HStack(spacing: 6) {
                                Text(dims[idx]).font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.ink2)
                                ForEach(1...5, id: \.self) { star in
                                    Circle()
                                        .fill(star <= scores[idx] ? eng.main : SeptemPalette.border)
                                        .frame(width: 9, height: 9)
                                        .onTapGesture { scores[idx] = star }
                                }
                            }
                        }
                    }
                }

                HStack {
                    Button("上一句") { sentIdx = (sentIdx - 1 + max(sentences.count, 1)) % max(sentences.count, 1) }
                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                    Button("下一句") { sentIdx = (sentIdx + 1) % max(sentences.count, 1) }
                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                }
            }
        }
    }

    private var vocabGameView: some View {
        let w = vocab.indices.contains(wordIdx) ? vocab[wordIdx] : VocabWord(word: "achieve", ipa: "əˈtʃiːv", pos: "v.", meaning: "实现；取得", example: "Work hard and you will achieve your dream.", grade: "八下")
        return PaperCard(padding: 24) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    SectionLabel("WORDDROP 拼写挑战")
                    Spacer()
                    Text("得分 \(spellScore) · 连击 \(spellCombo)")
                        .font(SeptemFonts.mono(13, weight: .semibold)).foregroundStyle(eng.deep)
                }
                Text(w.meaning).font(SeptemFonts.ui(22, weight: .semibold))
                Text("\(w.pos) · \(w.ipa) · \(w.grade)").font(SeptemFonts.mono(13)).foregroundStyle(SeptemPalette.muted)
                Text("提示例句：\(w.example.replacingOccurrences(of: w.word, with: "_____", options: .caseInsensitive))")
                    .font(SeptemFonts.ui(13.5)).foregroundStyle(SeptemPalette.ink2)

                HStack(spacing: 10) {
                    TextField("输入英文单词拼写…", text: $spellInput)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 260)
                        .onSubmit(checkSpelling)
                    Button("检查拼写", action: checkSpelling)
                        .buttonStyle(SubjectPrimaryButtonStyle(subject: eng))
                    Button("听发音") { speech.speak(w.word, language: accent, rateMultiplier: rate) }
                        .buttonStyle(PaperSecondaryButtonStyle())
                    Button("跳过") {
                        wordIdx = (wordIdx + 1) % max(vocab.count, 1)
                        spellInput = ""; spellFeedback = nil
                    }.buttonStyle(PaperSecondaryButtonStyle())
                }
                if let spellFeedback {
                    Text(spellFeedback).font(SeptemFonts.ui(13.5, weight: .medium))
                        .foregroundStyle(spellFeedback.hasPrefix("✓") ? SeptemPalette.success : SeptemPalette.error)
                }
            }
        }
    }

    private func checkSpelling() {
        guard vocab.indices.contains(wordIdx) else { return }
        let target = vocab[wordIdx].word
        if spellInput.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == target.lowercased() {
            spellCombo += 1
            spellScore += 10 + spellCombo * 2
            spellFeedback = "✓ 正确：\(target)"
            wordIdx = (wordIdx + 1) % vocab.count
            spellInput = ""
        } else {
            spellCombo = 0
            spellFeedback = "✕ 正确拼写是：\(target)"
        }
    }

    private var ipaView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(ipaGroups) { grp in
                    PaperCard(padding: 16) {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionLabel(grp.group)
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 8), spacing: 8) {
                                ForEach(grp.symbols, id: \.self) { sym in
                                    Button { speech.speak(sym, language: accent, rateMultiplier: 0.85) } label: {
                                        Text("/\(sym)/")
                                            .font(SeptemFonts.mono(14, weight: .medium))
                                            .foregroundStyle(eng.deep)
                                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                                            .background(eng.tint)
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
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

    private var writingView: some View {
        let analysis = EnglishWritingAnalyzer.analyze(essayText)
        return HStack(alignment: .top, spacing: 18) {
            PaperCard(padding: 18) {
                VStack(alignment: .leading, spacing: 10) {
                    SectionLabel("写作编辑区（规则检查，非 AI 批改）")
                    TextEditor(text: $essayText)
                        .font(SeptemFonts.ui(14))
                        .frame(minHeight: 240)
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .background(SeptemPalette.paper)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(SeptemPalette.border, lineWidth: 1))
                }
            }
            PaperCard(padding: 18, background: eng.tint, borderColor: eng.main.opacity(0.35)) {
                VStack(alignment: .leading, spacing: 10) {
                    SectionLabel("实时结构检查")
                    Text("词数：\(analysis.wordCount)（建议 80–100）").font(SeptemFonts.mono(13))
                    Text("句数：\(analysis.sentenceCount)").font(SeptemFonts.mono(13))
                    Text("开头引入：\(analysis.hasOpening ? "✓" : "○")").font(SeptemFonts.ui(13))
                    Text("结尾总结：\(analysis.hasClosing ? "✓" : "○")").font(SeptemFonts.ui(13))
                    Divider()
                    Text("已识别连接词：").font(SeptemFonts.ui(12.5, weight: .semibold))
                    Text(analysis.foundConnectors.isEmpty ? "暂无" : analysis.foundConnectors.joined(separator: ", "))
                        .font(SeptemFonts.mono(12)).foregroundStyle(eng.deep)
                }
            }
            .frame(width: 260)
        }
    }
}

// MARK: - History Studio (matches samples/timeline.html + samples/source-study.html)

public struct HistoryStudioView: View {
    public enum HisTab: String, CaseIterable, Hashable {
        case timeline = "时空轴"
        case source = "史料研读"
        case dictation = "默写闯关"
    }

    public let events: [HistoryEvent]
    public let sources: [HistoricalSource]
    public let dictationLessons: [HistoryDictationLesson]
    public let treatyLesson: VisualLesson?
    public let dictationProgress: [String: HistoryDictationProgress]
    public var onSaveDictationProgress: ((HistoryDictationProgress) -> Void)?
    public var onRecordReviewQuality: ((String, Int) -> Void)?
    public var onEnterPractice: (() -> Void)?

    @State private var tab: HisTab
    @State private var eraFilter: String = "全部"
    @State private var selectedIdx: Int = 0
    @State private var savedEvents: Set<String> = []
    @State private var puzzleMode: Bool = false
    @State private var shuffledEvents: [HistoryEvent] = []
    @State private var puzzleChecked: Bool = false
    @State private var showLongMarch: Bool = false

    @State private var sourceIdx: Int = 0
    @State private var stepIdx: Int = 1
    @State private var myNote: String = "① 秦把天下分成三十六郡，每郡设郡守、郡尉和监御史。\n② 统一了度量衡、车轨和文字。"
    @State private var showHint: Bool = false
    @State private var savedNotice: String?

    private let his = SubjectColorSet.forSubject("history")

    public init(
        events: [HistoryEvent],
        sources: [HistoricalSource] = [],
        dictationLessons: [HistoryDictationLesson] = [],
        treatyLesson: VisualLesson? = nil,
        dictationProgress: [String: HistoryDictationProgress] = [:],
        initialTab: HisTab = .timeline,
        onSaveDictationProgress: ((HistoryDictationProgress) -> Void)? = nil,
        onRecordReviewQuality: ((String, Int) -> Void)? = nil,
        onEnterPractice: (() -> Void)? = nil
    ) {
        self.events = events
        self.sources = sources
        self.dictationLessons = dictationLessons
        self.treatyLesson = treatyLesson
        self.dictationProgress = dictationProgress
        self._tab = State(initialValue: initialTab)
        self.onSaveDictationProgress = onSaveDictationProgress
        self.onRecordReviewQuality = onRecordReviewQuality
        self.onEnterPractice = onEnterPractice
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                SegmentedModeBar(items: HisTab.allCases.map { ($0, $0.rawValue) }, selection: $tab, subject: his)
                Spacer()
            }
            switch tab {
            case .timeline: timelineView
            case .source: sourceStudyView
            case .dictation:
                HistoryDictationHubView(
                    lessons: dictationLessons,
                    treatyLesson: treatyLesson,
                    progressMap: dictationProgress,
                    onSaveProgress: onSaveDictationProgress,
                    onRecordReviewQuality: onRecordReviewQuality
                )
            }
        }
    }

    private var timelineView: some View {
        let eras = ["全部", "中国古代", "中国近代", "中国现代", "世界近代", "世界现代"]
        let filtered = eraFilter == "全部" ? events : events.filter { $0.era == eraFilter }
        let selected = filtered.indices.contains(selectedIdx) ? filtered[selectedIdx] : filtered.first

        return VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                ForEach(eras, id: \.self) { era in
                    FilterCapsuleButton(title: era, isSelected: eraFilter == era, subject: his) {
                        eraFilter = era; selectedIdx = 0; puzzleMode = false; puzzleChecked = false
                    }
                }
                Spacer()
                Button(showLongMarch ? "收起长征沙盘" : "长征沙盘") { showLongMarch.toggle() }
                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                Button(puzzleMode ? "退出排序挑战" : "排序挑战") {
                    puzzleMode.toggle()
                    puzzleChecked = false
                    if puzzleMode {
                        let pool = filtered.count >= 5 ? Array(filtered.prefix(6)) : filtered
                        shuffledEvents = pool.shuffled()
                    }
                }
                .buttonStyle(SubjectPrimaryButtonStyle(subject: his, compact: true))
            }

            if showLongMarch {
                PaperCard(padding: 16) {
                    LongMarchSandboxView(subjectColor: his)
                }
            }

            if puzzleMode {
                let inversions = countInversions(shuffledEvents)
                PaperCard(padding: 18) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            SectionLabel("时空拼图：用 ← / → 按年份从早到晚排序")
                            Spacer()
                            if puzzleChecked {
                                Text(inversions == 0 ? "✓ 全部排对！时间线管理大师" : "当前仍有 \(inversions) 处逆序")
                                    .font(SeptemFonts.mono(12, weight: .bold))
                                    .foregroundStyle(inversions == 0 ? SeptemPalette.success : SeptemPalette.error)
                            }
                            Button("交卷核对") { puzzleChecked = true }
                                .buttonStyle(SubjectPrimaryButtonStyle(subject: his, compact: true))
                        }
                        HStack(spacing: 8) {
                            ForEach(Array(shuffledEvents.enumerated()), id: \.element.id) { idx, ev in
                                let wrong = puzzleChecked && idx + 1 < shuffledEvents.count && ev.year > shuffledEvents[idx + 1].year
                                VStack(spacing: 6) {
                                    Text(puzzleChecked ? "\(ev.year)" : "？？？").font(SeptemFonts.mono(11, weight: .bold)).foregroundStyle(wrong ? SeptemPalette.error : his.deep)
                                    Text(ev.title).font(SeptemFonts.ui(12, weight: .semibold)).multilineTextAlignment(.center).lineLimit(2)
                                    HStack(spacing: 6) {
                                        Button("←") { if idx > 0 { shuffledEvents.swapAt(idx, idx - 1); puzzleChecked = false } }.buttonStyle(.plain)
                                        Button("→") { if idx + 1 < shuffledEvents.count { shuffledEvents.swapAt(idx, idx + 1); puzzleChecked = false } }.buttonStyle(.plain)
                                    }
                                    .font(SeptemFonts.mono(13, weight: .bold))
                                }
                                .padding(10).frame(maxWidth: .infinity, minHeight: 90)
                                .background(wrong ? SeptemPalette.errorTint : SeptemPalette.paper)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(wrong ? SeptemPalette.error : SeptemPalette.border, lineWidth: 1))
                            }
                        }
                    }
                }
            }

            ScrollView(.horizontal, showsIndicators: true) {
                HStack(spacing: 14) {
                    ForEach(Array(filtered.enumerated()), id: \.offset) { idx, ev in
                        let active = ev.id == selected?.id
                        let yr = ev.year < 0 ? "前\(-ev.year)" : "\(ev.year)"
                        Button { selectedIdx = idx } label: {
                            VStack(spacing: 6) {
                                Text(yr).font(SeptemFonts.mono(12.5, weight: .bold)).foregroundStyle(his.deep)
                                Circle().fill(active ? his.deep : his.main).frame(width: active ? 14 : 10, height: active ? 14 : 10)
                                Text(ev.title).font(SeptemFonts.ui(12, weight: active ? .semibold : .regular)).foregroundStyle(SeptemPalette.ink).lineLimit(1)
                            }
                            .frame(width: 124).padding(.vertical, 12)
                            .background(active ? his.tint : SeptemPalette.panel)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(active ? his.main : SeptemPalette.border, lineWidth: active ? 1.5 : 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 4)
            }

            if let ev = selected {
                let isSaved = savedEvents.contains(ev.id)
                PaperCard(padding: 22) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            SubjectCapsule(title: ev.era, subject: his)
                            Text(ev.year < 0 ? "公元前 \(-ev.year) 年" : "\(ev.year) 年")
                                .font(SeptemFonts.mono(14, weight: .semibold)).foregroundStyle(his.deep)
                            Spacer()
                            Button(isSaved ? "★ 已收藏" : "加入收藏") {
                                if isSaved { savedEvents.remove(ev.id) } else { savedEvents.insert(ev.id) }
                            }.buttonStyle(PaperSecondaryButtonStyle(compact: true))
                            if let onEnterPractice {
                                Button("做相关练习", action: onEnterPractice)
                                    .buttonStyle(SubjectPrimaryButtonStyle(subject: his, compact: true))
                            }
                        }
                        Text(ev.title).font(SeptemFonts.reading(24, weight: .semibold))
                        Text(ev.summary).font(SeptemFonts.ui(14.5)).foregroundStyle(SeptemPalette.ink)
                        Text("史料摘录：\(ev.sourceQuote)")
                            .font(SeptemFonts.reading(15)).foregroundStyle(SeptemPalette.ink2)
                            .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                            .background(his.tint).clipShape(RoundedRectangle(cornerRadius: 10))
                        Text("历史影响：\(ev.impact)").font(SeptemFonts.ui(13.5)).foregroundStyle(SeptemPalette.muted)
                    }
                }
            }
        }
    }

    private func countInversions(_ list: [HistoryEvent]) -> Int {
        var c = 0
        for i in 0..<list.count {
            for j in (i + 1)..<list.count where list[i].year > list[j].year { c += 1 }
        }
        return c
    }

    // Matches samples/source-study.html
    private var sourceStudyView: some View {
        let src = sources.indices.contains(sourceIdx) ? sources[sourceIdx] : sources.first
        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                ForEach(Array(sources.enumerated()), id: \.offset) { idx, s in
                    FilterCapsuleButton(title: s.title, isSelected: idx == sourceIdx, subject: his) {
                        sourceIdx = idx
                        showHint = false
                        savedNotice = nil
                        myNote = s.notes.map { "\($0.marker) \($0.detail)" }.joined(separator: "\n")
                    }
                }
            }

            if let src {
                HStack(alignment: .top, spacing: 18) {
                    PaperCard(padding: 24) {
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                SubjectCapsule(title: src.sourceType, subject: his)
                                Spacer()
                                Text(src.citation).font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.muted)
                            }
                            Text(src.excerpt)
                                .font(SeptemFonts.reading(20))
                                .lineSpacing(10)
                                .foregroundStyle(SeptemPalette.ink)
                                .padding(18).frame(maxWidth: .infinity, alignment: .leading)
                                .background(SeptemPalette.paper)
                                .clipShape(RoundedRectangle(cornerRadius: 12))

                            VStack(alignment: .leading, spacing: 8) {
                                SectionLabel("点击标记同步到右侧「我的解读」")
                                ForEach(src.notes) { n in
                                    Button {
                                        let line = "\(n.marker) \(n.detail)"
                                        if !myNote.contains(n.marker) {
                                            myNote = myNote.isEmpty ? line : "\(myNote)\n\(line)"
                                        }
                                    } label: {
                                        HStack(alignment: .top, spacing: 8) {
                                            Text(n.marker).font(SeptemFonts.mono(13, weight: .bold)).foregroundStyle(his.deep)
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(n.label).font(SeptemFonts.ui(13, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
                                                Text(n.detail).font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.ink2)
                                            }
                                            Spacer()
                                        }
                                        .padding(10).background(his.tint).clipShape(RoundedRectangle(cornerRadius: 8))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)

                    PaperCard(padding: 20) {
                        VStack(alignment: .leading, spacing: 14) {
                            SectionLabel("研读步骤")
                            ForEach(Array(src.steps.enumerated()), id: \.offset) { idx, st in
                                let done = idx < stepIdx
                                Button { stepIdx = idx + 1 } label: {
                                    HStack(spacing: 8) {
                                        Text(done ? "✓" : "\(idx + 1)")
                                            .font(SeptemFonts.mono(11.5, weight: .bold))
                                            .foregroundStyle(done ? SeptemPalette.success : his.deep)
                                            .frame(width: 22, height: 22)
                                            .background(done ? SeptemPalette.successTint : his.tint)
                                            .clipShape(Circle())
                                        Text(st).font(SeptemFonts.ui(13, weight: idx == stepIdx ? .semibold : .regular)).foregroundStyle(SeptemPalette.ink)
                                        Spacer()
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                            Divider()
                            SectionLabel("我的解读")
                            TextEditor(text: $myNote)
                                .font(SeptemFonts.ui(13.5))
                                .frame(minHeight: 130)
                                .scrollContentBackground(.hidden)
                                .padding(8)
                                .background(SeptemPalette.paper)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(SeptemPalette.border, lineWidth: 1))
                            if showHint {
                                Text("提示：\(src.hint)")
                                    .font(SeptemFonts.ui(12)).foregroundStyle(his.deep)
                                    .padding(8).background(his.tint).clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            if let savedNotice {
                                Text(savedNotice).font(SeptemFonts.ui(12, weight: .medium)).foregroundStyle(SeptemPalette.success)
                            }
                            HStack {
                                Button("查看提示") { showHint.toggle() }.buttonStyle(PaperSecondaryButtonStyle(compact: true))
                                Spacer()
                                Button("保存解读") { savedNotice = "✓ 已保存到本地笔记" }
                                    .buttonStyle(SubjectPrimaryButtonStyle(subject: his, compact: true))
                            }
                        }
                    }
                    .frame(width: 310)
                }
            }
        }
    }
}

// MARK: - Geography Studio (globe.html + contour.html + climate-chart.html + geo-map.html)

public struct GeoMapView: View {
    public enum GeoTab: String, CaseIterable, Hashable {
        case globe = "地球仪与经纬网"
        case contour = "等高线"
        case climate = "气候资料图"
        case map = "中国政区示意与定位"
    }

    public let provinces: [ChinaProvince]
    public let stations: [ClimateStation]

    @State private var tab: GeoTab = .globe

    // Globe state (default 40°N, 30°E matching globe.html)
    @State private var lat: Double = 40
    @State private var lon: Double = 30
    @State private var showEquator = true
    @State private var showTropics = true
    @State private var showPolar = false
    @State private var showLabels = true

    // Contour state (matching contour.html)
    @State private var contourInterval: Double = 100
    @State private var showElevationLabels = true
    @State private var showProfileLine = true

    // Climate quiz state (matching climate-chart.html)
    @State private var stationIdx: Int = 0
    @State private var climateGuess: String?

    // Standard map & quiz state
    @State private var selectedProvince: ChinaProvince?
    @State private var showAdmin = true
    @State private var showRivers = true
    @State private var showCapitals = true
    @State private var quizMode = false
    @State private var quizTargetIdx: Int = 0
    @State private var quizMessage: String?
    @State private var quizScore: Int = 0

    private let geo = SubjectColorSet.forSubject("geo")

    public init(provinces: [ChinaProvince], stations: [ClimateStation]) {
        self.provinces = provinces
        self.stations = stations
    }

    public var body: some View {
        VStack(spacing: 16) {
            HStack {
                SegmentedModeBar(items: GeoTab.allCases.map { ($0, $0.rawValue) }, selection: $tab, subject: geo)
                Spacer()
            }
            switch tab {
            case .globe: globeView
            case .contour: contourView
            case .climate: climateView
            case .map: mapView
            }
        }
    }

    // MARK: Globe (samples/globe.html)

    private var globeView: some View {
        let info = GeoSolvers.globeInfo(lat: lat, lon: lon)
        return HStack(alignment: .top, spacing: 20) {
            Canvas { ctx, size in
                let cx = size.width / 2, cy = size.height / 2
                let r = min(size.width, size.height) * 0.40
                let sphere = Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
                ctx.fill(sphere, with: .radialGradient(Gradient(colors: [Color(hex: "#E8F2EC"), Color(hex: "#9DC6AE")]), center: CGPoint(x: cx - r * 0.25, y: cy - r * 0.25), startRadius: 10, endRadius: r * 1.15))
                ctx.stroke(sphere, with: .color(geo.deep.opacity(0.6)), lineWidth: 1.5)

                func yForLat(_ d: Double) -> CGFloat { cy - sin(d * .pi / 180) * r }
                func drawParallel(_ deg: Double, color: Color, dash: [CGFloat], label: String?) {
                    let y = yForLat(deg)
                    let hw = cos(deg * .pi / 180) * r
                    var p = Path(); p.move(to: CGPoint(x: cx - hw, y: y)); p.addLine(to: CGPoint(x: cx + hw, y: y))
                    ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: 1.2, dash: dash))
                    if showLabels, let label {
                        ctx.draw(Text(label).font(SeptemFonts.mono(9.5)).foregroundStyle(geo.deep), at: CGPoint(x: cx - hw - 28, y: y))
                    }
                }

                for d in [-60.0, -30.0, 30.0, 60.0] { drawParallel(d, color: geo.deep.opacity(0.22), dash: [], label: showLabels ? "\(Int(abs(d)))°" : nil) }
                if showEquator { drawParallel(0, color: SeptemPalette.error.opacity(0.8), dash: [], label: "0° 赤道") }
                if showTropics {
                    drawParallel(23.5, color: SeptemPalette.warning.opacity(0.85), dash: [4, 3], label: "23.5°N")
                    drawParallel(-23.5, color: SeptemPalette.warning.opacity(0.85), dash: [4, 3], label: "23.5°S")
                }
                if showPolar {
                    drawParallel(66.5, color: SeptemPalette.info.opacity(0.85), dash: [4, 3], label: "66.5°N")
                    drawParallel(-66.5, color: SeptemPalette.info.opacity(0.85), dash: [4, 3], label: "66.5°S")
                }

                // Meridians
                for m in stride(from: -60.0, through: 60.0, by: 30.0) {
                    let rx = abs(sin(m * .pi / 180)) * r
                    if m == 0 {
                        var mer = Path(); mer.move(to: CGPoint(x: cx, y: cy - r)); mer.addLine(to: CGPoint(x: cx, y: cy + r))
                        ctx.stroke(mer, with: .color(geo.deep.opacity(0.55)), lineWidth: 1.2)
                    } else {
                        ctx.stroke(Path(ellipseIn: CGRect(x: cx - rx, y: cy - r, width: rx * 2, height: r * 2)), with: .color(geo.deep.opacity(0.18)), lineWidth: 1)
                    }
                }

                // Pinpoint at (lat, lon) clamped to front hemisphere
                let py = yForLat(lat)
                let hw = cos(lat * .pi / 180) * r
                let px = cx + sin(max(-90, min(90, lon)) * .pi / 180) * hw
                ctx.fill(Path(ellipseIn: CGRect(x: px - 6, y: py - 6, width: 12, height: 12)), with: .color(SeptemPalette.error))
                ctx.stroke(Path(ellipseIn: CGRect(x: px - 6, y: py - 6, width: 12, height: 12)), with: .color(.white), lineWidth: 2)
                if showLabels {
                    let latStr = String(format: "%.0f°%@", abs(lat), lat >= 0 ? "N" : "S")
                    let lonStr = String(format: "%.0f°%@", abs(lon), lon >= 0 ? "E" : "W")
                    ctx.draw(Text("\(latStr), \(lonStr)").font(SeptemFonts.mono(11, weight: .bold)).foregroundStyle(SeptemPalette.ink), at: CGPoint(x: px, y: py - 16))
                }
            }
            .frame(maxWidth: .infinity, minHeight: 400)
            .background(SeptemPalette.panel)
            .clipShape(RoundedRectangle(cornerRadius: SeptemRadius.card))
            .overlay(RoundedRectangle(cornerRadius: SeptemRadius.card).stroke(SeptemPalette.border, lineWidth: 1))

            VStack(spacing: 16) {
                PaperCard(padding: 18) {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel("位置")
                        Text(String(format: "纬度 %.0f°%@", abs(lat), lat >= 0 ? "N" : "S")).font(SeptemFonts.mono(13, weight: .semibold))
                        Slider(value: $lat, in: -85...85, step: 5).tint(geo.main)
                        Text(String(format: "经度 %.0f°%@", abs(lon), lon >= 0 ? "E" : "W")).font(SeptemFonts.mono(13, weight: .semibold))
                        Slider(value: $lon, in: -180...180, step: 5).tint(geo.main)
                    }
                }
                PaperCard(padding: 18, background: SeptemPalette.panel2) {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionLabel("读数")
                        geoRow("半球", info.hemisphere)
                        geoRow("纬度范围", info.latitudeBand)
                        geoRow("温度带", info.climateZone)
                    }
                }
                PaperCard(padding: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        SectionLabel("显示")
                        Toggle("赤道", isOn: $showEquator).font(SeptemFonts.ui(12.5))
                        Toggle("回归线", isOn: $showTropics).font(SeptemFonts.ui(12.5))
                        Toggle("极圈", isOn: $showPolar).font(SeptemFonts.ui(12.5))
                        Toggle("经纬度标注", isOn: $showLabels).font(SeptemFonts.ui(12.5))
                    }
                }
            }
            .frame(width: 270)
        }
    }

    // MARK: Contour (samples/contour.html)

    private var contourView: some View {
        HStack(alignment: .top, spacing: 20) {
            VStack(spacing: 14) {
                Canvas { ctx, size in
                    let px = size.width * 0.56, py = size.height * 0.50
                    let levels = contourInterval == 50 ? [100, 150, 200, 250, 300, 350, 400, 450, 500] : [100, 200, 300, 400, 500]
                    for elev in levels {
                        let t = CGFloat(540 - elev) / 480.0
                        let rx = 28 + t * 145
                        let ry = 22 + t * 92
                        let shiftX = -t * 48 // steeper east slope, gentler west slope
                        let rect = CGRect(x: px - rx + shiftX, y: py - ry, width: rx * 2, height: ry * 2)
                        let oval = Path(ellipseIn: rect)
                        ctx.stroke(oval, with: .color(geo.deep.opacity(0.75)), lineWidth: 1.4)
                        if showElevationLabels {
                            ctx.draw(Text("\(elev)").font(SeptemFonts.mono(9.5)).foregroundStyle(geo.deep), at: CGPoint(x: rect.minX + 10, y: py - 8))
                        }
                    }
                    ctx.draw(Text("▲ 540 m").font(SeptemFonts.mono(11, weight: .bold)).foregroundStyle(SeptemPalette.ink), at: CGPoint(x: px, y: py))
                    if showProfileLine {
                        var ab = Path(); ab.move(to: CGPoint(x: 40, y: py)); ab.addLine(to: CGPoint(x: size.width - 36, y: py))
                        ctx.stroke(ab, with: .color(SeptemPalette.error), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                        ctx.draw(Text("A").font(SeptemFonts.mono(11, weight: .bold)).foregroundStyle(SeptemPalette.error), at: CGPoint(x: 28, y: py))
                        ctx.draw(Text("B").font(SeptemFonts.mono(11, weight: .bold)).foregroundStyle(SeptemPalette.error), at: CGPoint(x: size.width - 24, y: py))
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 245)
                .background(SeptemPalette.panel)
                .clipShape(RoundedRectangle(cornerRadius: SeptemRadius.card))
                .overlay(RoundedRectangle(cornerRadius: SeptemRadius.card).stroke(SeptemPalette.border, lineWidth: 1))

                if showProfileLine {
                    Canvas { ctx, size in
                        var curve = Path()
                        let baseY = size.height - 20
                        curve.move(to: CGPoint(x: 32, y: baseY))
                        curve.addCurve(to: CGPoint(x: size.width * 0.62, y: 24), control1: CGPoint(x: size.width * 0.25, y: baseY - 22), control2: CGPoint(x: size.width * 0.45, y: 26))
                        curve.addCurve(to: CGPoint(x: size.width - 32, y: baseY), control1: CGPoint(x: size.width * 0.72, y: 24), control2: CGPoint(x: size.width * 0.76, y: baseY - 10))
                        ctx.stroke(curve, with: .color(geo.deep), lineWidth: 2.2)
                        ctx.draw(Text("A–B 地形剖面图（西缓东陡）").font(SeptemFonts.ui(11.5)).foregroundStyle(SeptemPalette.muted), at: CGPoint(x: size.width / 2, y: size.height - 10))
                    }
                    .frame(maxWidth: .infinity, minHeight: 120)
                    .background(SeptemPalette.panel)
                    .clipShape(RoundedRectangle(cornerRadius: SeptemRadius.card))
                    .overlay(RoundedRectangle(cornerRadius: SeptemRadius.card).stroke(SeptemPalette.border, lineWidth: 1))
                }
            }

            VStack(spacing: 16) {
                PaperCard(padding: 18) {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionLabel("参数")
                        HStack(spacing: 8) {
                            FilterCapsuleButton(title: "50 m", isSelected: contourInterval == 50, subject: geo) { contourInterval = 50 }
                            FilterCapsuleButton(title: "100 m", isSelected: contourInterval == 100, subject: geo) { contourInterval = 100 }
                        }
                        Toggle("高程标注", isOn: $showElevationLabels).font(SeptemFonts.ui(12.5))
                        Toggle("剖面线 A–B", isOn: $showProfileLine).font(SeptemFonts.ui(12.5))
                    }
                }
                PaperCard(padding: 18, background: SeptemPalette.panel2) {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionLabel("读数")
                        geoRow("山顶海拔", "约 540 m")
                        geoRow("等高距", "\(Int(contourInterval)) m")
                        geoRow("东坡", "等高线密，坡陡")
                        geoRow("西坡", "等高线疏，坡缓")
                    }
                }
                PaperCard(padding: 16, background: geo.tint, borderColor: geo.main.opacity(0.35)) {
                    Text("读图要点：同一条等高线上各点海拔相同；等高线越密，坡越陡；等高线越疏，坡越缓。")
                        .font(SeptemFonts.ui(12.5)).foregroundStyle(geo.deep)
                }
            }
            .frame(width: 270)
        }
    }

    // MARK: Climate Chart (samples/climate-chart.html)

    private var climateView: some View {
        let st = stations.indices.contains(stationIdx) ? stations[stationIdx] : stations.first
        let stats = st.map { GeoSolvers.climateStats(temps: $0.temps, rain: $0.rain) }
        let choices = ["热带雨林气候", "地中海气候", "温带季风气候", "温带海洋性气候"]

        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                ForEach(Array(stations.enumerated()), id: \.offset) { idx, s in
                    FilterCapsuleButton(title: s.name, isSelected: idx == stationIdx, subject: geo) {
                        stationIdx = idx; climateGuess = nil
                    }
                }
            }

            if let st, let stats {
                HStack(alignment: .top, spacing: 18) {
                    PaperCard(padding: 20) {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text(st.name).font(SeptemFonts.ui(17, weight: .semibold))
                                Spacer()
                                Text("示意数据，用于练习读图").font(SeptemFonts.ui(11.5)).foregroundStyle(SeptemPalette.muted)
                            }
                            Canvas { ctx, size in
                                let w = size.width - 56, h = size.height - 46
                                let ox: CGFloat = 34, oy: CGFloat = 18
                                let maxRain = max(st.rain.max() ?? 200, 200)
                                let barW = w / 12.0 * 0.56
                                for i in 0..<12 {
                                    let x = ox + (CGFloat(i) + 0.5) * (w / 12.0)
                                    let bh = CGFloat(st.rain[i] / maxRain) * h
                                    ctx.fill(Path(CGRect(x: x - barW/2, y: oy + h - bh, width: barW, height: bh)), with: .color(geo.main.opacity(0.72)))
                                    ctx.draw(Text("\(i+1)").font(SeptemFonts.mono(10)).foregroundStyle(SeptemPalette.muted), at: CGPoint(x: x, y: oy + h + 14))
                                }
                                var line = Path()
                                for i in 0..<12 {
                                    let x = ox + (CGFloat(i) + 0.5) * (w / 12.0)
                                    let ty = oy + h - CGFloat((st.temps[i] + 20) / 55.0) * h
                                    if i == 0 { line.move(to: CGPoint(x: x, y: ty)) } else { line.addLine(to: CGPoint(x: x, y: ty)) }
                                }
                                ctx.stroke(line, with: .color(SeptemPalette.error), lineWidth: 2.2)
                            }
                            .frame(height: 250)
                            Text("柱状：降水量（mm） · 折线：平均气温（℃）").font(SeptemFonts.ui(12)).foregroundStyle(SeptemPalette.muted)
                        }
                    }

                    VStack(spacing: 14) {
                        PaperCard(padding: 18, background: SeptemPalette.panel2) {
                            VStack(alignment: .leading, spacing: 8) {
                                SectionLabel("读数")
                                geoRow("年平均气温", String(format: "%.1f °C", stats.meanTemp))
                                geoRow("气温年较差", String(format: "%.0f °C", stats.tempRange))
                                geoRow("年降水量", String(format: "%.0f mm", stats.annualRain))
                                geoRow("6–9 月降水占比", String(format: "%.0f%%", stats.summerRainSharePct))
                            }
                        }
                        PaperCard(padding: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                SectionLabel("判断气候类型")
                                ForEach(choices, id: \.self) { ch in
                                    let isSel = climateGuess == ch
                                    let isRight = st.name.contains(ch.prefix(4))
                                    Button { climateGuess = ch } label: {
                                        HStack {
                                            Text(ch).font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.ink)
                                            Spacer()
                                            if isSel {
                                                Text(isRight ? "✓ 正确" : "再看气温").font(SeptemFonts.ui(12, weight: .semibold)).foregroundStyle(isRight ? SeptemPalette.success : SeptemPalette.error)
                                            }
                                        }
                                        .padding(8).background(isSel ? (isRight ? SeptemPalette.successTint : SeptemPalette.errorTint) : SeptemPalette.paper)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .frame(width: 260)
                }
            }
        }
    }

    // MARK: Standard Map & Location Quiz (samples/geo-map.html)

    private var mapView: some View {
        let target = provinces.indices.contains(quizTargetIdx) ? provinces[quizTargetIdx] : provinces.first
        return HStack(alignment: .top, spacing: 18) {
            GeometryReader { g in
                ZStack {
                    RoundedRectangle(cornerRadius: SeptemRadius.card)
                        .fill(geo.tint.opacity(0.45))
                        .overlay(RoundedRectangle(cornerRadius: SeptemRadius.card).stroke(SeptemPalette.border, lineWidth: 1))

                    if showRivers {
                        Canvas { ctx, size in
                            var yellow = Path()
                            yellow.move(to: CGPoint(x: size.width * 0.30, y: size.height * 0.45))
                            yellow.addCurve(to: CGPoint(x: size.width * 0.72, y: size.height * 0.40), control1: CGPoint(x: size.width * 0.48, y: size.height * 0.34), control2: CGPoint(x: size.width * 0.62, y: size.height * 0.50))
                            ctx.stroke(yellow, with: .color(SeptemPalette.info.opacity(0.45)), lineWidth: 2)
                            var yangtze = Path()
                            yangtze.move(to: CGPoint(x: size.width * 0.28, y: size.height * 0.56))
                            yangtze.addCurve(to: CGPoint(x: size.width * 0.79, y: size.height * 0.58), control1: CGPoint(x: size.width * 0.46, y: size.height * 0.64), control2: CGPoint(x: size.width * 0.66, y: size.height * 0.56))
                            ctx.stroke(yangtze, with: .color(SeptemPalette.info.opacity(0.55)), lineWidth: 2.2)
                        }
                    }

                    if showAdmin {
                        ForEach(provinces) { pr in
                            let isSel = selectedProvince?.name == pr.name
                            Button {
                                selectedProvince = pr
                                if quizMode, let target {
                                    if pr.name == target.name {
                                        quizScore += 10
                                        quizMessage = "✓ 定位准确：\(pr.name)（\(pr.capital)）"
                                        quizTargetIdx = (quizTargetIdx + 7) % provinces.count
                                    } else {
                                        quizMessage = "✕ 你点的是 \(pr.name)，请再找「\(target.name)」"
                                    }
                                }
                            } label: {
                                Text(showCapitals ? pr.shortName : "·")
                                    .font(SeptemFonts.ui(10.5, weight: .semibold))
                                    .foregroundStyle(isSel ? .white : geo.deep)
                                    .padding(.horizontal, 6).padding(.vertical, 3)
                                    .background(isSel ? geo.deep : SeptemPalette.panel)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(geo.main, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                            .position(x: pr.x * g.size.width, y: pr.y * g.size.height)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 400)

            VStack(spacing: 14) {
                PaperCard(padding: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        SectionLabel("图层")
                        Toggle("行政区划", isOn: $showAdmin).font(SeptemFonts.ui(12.5))
                        Toggle("河流湖泊", isOn: $showRivers).font(SeptemFonts.ui(12.5))
                        Toggle("省会简称", isOn: $showCapitals).font(SeptemFonts.ui(12.5))
                        Toggle("定位挑战模式", isOn: $quizMode).font(SeptemFonts.ui(12.5, weight: .medium))
                    }
                }

                PaperCard(padding: 18) {
                    VStack(alignment: .leading, spacing: 10) {
                        if quizMode, let target {
                            SectionLabel("定位挑战 · 得分 \(quizScore)")
                            Text("请点击：\(target.name)").font(SeptemFonts.ui(17, weight: .semibold))
                            if let quizMessage {
                                Text(quizMessage).font(SeptemFonts.ui(12.5))
                                    .foregroundStyle(quizMessage.hasPrefix("✓") ? SeptemPalette.success : SeptemPalette.error)
                            }
                        } else if let pr = selectedProvince ?? provinces.first {
                            SectionLabel("省区详情")
                            Text(pr.name).font(SeptemFonts.ui(18, weight: .semibold))
                            Text("简称：\(pr.shortName) · 中心：\(pr.capital)").font(SeptemFonts.ui(13)).foregroundStyle(geo.deep)
                            Text(pr.note).font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.ink2)
                        }
                    }
                }

                PaperCard(padding: 12, background: SeptemPalette.panel2) {
                    Text("提示：正式发布需使用带审图号的标准地图数据。本页为示意教学定位坐标。")
                        .font(SeptemFonts.ui(11)).foregroundStyle(SeptemPalette.muted)
                }
            }
            .frame(width: 260)
        }
    }

    private func geoRow(_ l: String, _ v: String) -> some View {
        HStack {
            Text(l).font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.ink2)
            Spacer()
            Text(v).font(SeptemFonts.mono(12.5, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
        }
    }
}
