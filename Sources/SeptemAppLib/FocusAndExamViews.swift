import Combine
import SeptemCore
import SeptemDesign
import SeptemEngines
import SwiftUI

// MARK: - ActivityHostView (Focus mode: 精讲 / 实验 / 练习)

public struct ActivityHostView: View {
    @EnvironmentObject private var app: AppState
    public let kpId: String
    @State private var mode: ActivityMode
    @State private var practiceIdx: Int = 0
    @State private var selectedOption: String?
    @State private var submitted: Bool = false
    @State private var practiceCompleted: Bool = false
    @State private var sessionCorrect: Int = 0
    @State private var sessionWrongIds: [String] = []
    @State private var showDeepReading: Bool = false
    @State private var difficultyFilter: String = "全部"

    public init(kpId: String, initialMode: ActivityMode) {
        self.kpId = kpId
        self._mode = State(initialValue: initialMode)
    }

    public var body: some View {
        let kp = app.content.knowledgePoint(id: kpId)
        let sid = kp?.subjectId ?? "physics"
        let subName = SubjectID(rawValue: sid)?.displayName ?? "物理"
        let col = SubjectColorSet.forSubject(sid)

        VStack(spacing: 0) {
            // 60pt Focus Header Bar (matches PDF p.3)
            HStack {
                Button {
                    if let s = SubjectID(rawValue: sid) { app.openSubject(s) }
                    else { app.route = .home }
                } label: {
                    Text("\(subName) › \(kp?.gradeBand ?? "") › \(kp?.title ?? "")")
                        .font(SeptemFonts.ui(14, weight: .medium))
                        .foregroundStyle(SeptemPalette.ink2)
                }
                .buttonStyle(.plain)

                Spacer()

                SegmentedModeBar(
                    items: ActivityMode.allCases.map { ($0, $0.rawValue) },
                    selection: $mode,
                    subject: col
                )

                Spacer()

                HStack(spacing: 8) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            app.isFullScreenFocus.toggle()
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: app.isFullScreenFocus ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right")
                                .font(.system(size: 11))
                            Text(app.isFullScreenFocus ? "退出全屏" : "全屏专注")
                        }
                    }
                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))

                    Button("返回首页") {
                        app.isFullScreenFocus = false
                        app.route = .home
                    }
                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                }
            }
            .padding(.horizontal, 28)
            .frame(height: 60)
            .background(SeptemPalette.paper)
            .overlay(Divider().overlay(SeptemPalette.border), alignment: .bottom)

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    switch mode {
                    case .guide:
                        guideContent(kp: kp, col: col)
                    case .lab:
                        labContent(subjectId: sid)
                    case .practice:
                        practiceContent(kpId: kpId, subjectId: sid, col: col)
                    }
                }
                .padding(28)
            }
        }
    }

    @ViewBuilder
    private func guideContent(kp: KnowledgePoint?, col: SubjectColorSet) -> some View {
        let res = app.content.studyResource(forKP: kpId)
        let baseVisuals = app.content.visualLessons(forKP: kpId)
        let sharedModernIds: Set<String> = ["his.kp.g8a.taiping_yangwu", "his.kp.g8a.jiawu_reform_boxer", "his.kp.g8a.may4_ccp"]
        let extraModernVisuals: [VisualLesson] = sharedModernIds.contains(kpId)
            ? app.content.visualLessons.filter { lesson in (lesson.id == "vl.his.modern.proc" || lesson.id == "vl.his.modern.cmp") && !baseVisuals.contains(where: { b in b.id == lesson.id }) }
            : []
        let visualLessons = baseVisuals + extraModernVisuals
        if let kp {
            VStack(alignment: .leading, spacing: 18) {
                // Visual-first compact header
                HStack(alignment: .center, spacing: 10) {
                    SubjectCapsule(title: kp.code, subject: col)
                    Text(res?.title ?? kp.title)
                        .font(SeptemFonts.ui(22, weight: .semibold))
                        .foregroundStyle(SeptemPalette.ink)
                    if !visualLessons.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "sparkles").font(.system(size: 10.5, weight: .semibold))
                            Text("图示与交互课件（\(visualLessons.count) 项）")
                                .font(SeptemFonts.ui(11.5, weight: .semibold))
                        }
                        .foregroundStyle(col.deep)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3)
                        .background(col.tint)
                        .clipShape(Capsule())
                    }
                    Spacer()
                    if kp.subjectId == "physics" {
                        Button("打开本章实验台") { mode = .lab }
                            .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                    }
                    if let res {
                        Button("朗读") { app.speech.speak(res.payload.summary, language: "zh-CN") }
                            .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                    }
                }

                // Hero Visual Learning Deck (curated 9-mode lessons OR synthesized infographic fallback)
                if !visualLessons.isEmpty || res != nil {
                    VisualLearningDeckView(
                        kp: kp,
                        lessons: visualLessons,
                        resource: res,
                        elements: app.content.elements,
                        subjectColor: col
                    )
                    .id(kp.id)
                }

                if let res {
                    PaperCard(padding: 24) {
                        VStack(alignment: .leading, spacing: 16) {
                            Text(res.payload.summary)
                                .font(SeptemFonts.ui(15))
                                .lineSpacing(5)
                                .foregroundStyle(SeptemPalette.ink)

                            if !res.payload.formula.isEmpty {
                                Text(res.payload.formula)
                                    .font(SeptemFonts.mono(14.5, weight: .semibold))
                                    .foregroundStyle(col.deep)
                                    .padding(13)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(col.tint)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }

                            VStack(alignment: .leading, spacing: 7) {
                                SectionLabel("核心要点")
                                ForEach(res.payload.keyPoints, id: \.self) { pt in
                                    Text("• \(pt)")
                                        .font(SeptemFonts.ui(14))
                                        .foregroundStyle(SeptemPalette.ink)
                                }
                            }

                            // Collapsible deep-dive reading sections & summary table
                            let hasSections = !(res.payload.sections ?? []).isEmpty
                            let hasTable = !(res.payload.table?.headers ?? []).isEmpty
                            if hasSections || hasTable {
                                Divider()
                                DisclosureGroup(isExpanded: $showDeepReading) {
                                    VStack(alignment: .leading, spacing: 14) {
                                        if let sections = res.payload.sections, !sections.isEmpty {
                                            ForEach(Array(sections.enumerated()), id: \.offset) { _, sec in
                                                VStack(alignment: .leading, spacing: 5) {
                                                    Text(sec.heading).font(SeptemFonts.ui(15, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
                                                    Text(sec.body).font(SeptemFonts.ui(14)).lineSpacing(5.5).foregroundStyle(SeptemPalette.ink2)
                                                }
                                            }
                                        }
                                        if let tbl = res.payload.table, !tbl.headers.isEmpty {
                                            VStack(spacing: 0) {
                                                HStack {
                                                    ForEach(tbl.headers, id: \.self) { h in
                                                        Text(h).font(SeptemFonts.ui(12, weight: .semibold)).foregroundStyle(SeptemPalette.muted)
                                                            .frame(maxWidth: .infinity, alignment: .leading)
                                                    }
                                                }
                                                .padding(.horizontal, 12).padding(.vertical, 8)
                                                .background(SeptemPalette.panel2)
                                                ForEach(Array(tbl.rows.enumerated()), id: \.offset) { _, row in
                                                    HStack {
                                                        ForEach(Array(row.enumerated()), id: \.offset) { _, cell in
                                                            Text(cell).font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.ink)
                                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                        }
                                                    }
                                                    .padding(.horizontal, 12).padding(.vertical, 8)
                                                    .overlay(Divider().overlay(SeptemPalette.hairline), alignment: .bottom)
                                                }
                                            }
                                            .clipShape(RoundedRectangle(cornerRadius: 10))
                                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(SeptemPalette.border, lineWidth: 1))
                                        }
                                    }
                                    .padding(.top, 10)
                                } label: {
                                    Text(showDeepReading ? "收起深度精读原文与速查表" : "展开深度精读原文与速查表")
                                        .font(SeptemFonts.ui(13.5, weight: .semibold))
                                        .foregroundStyle(col.deep)
                                }
                            }

                            Divider()
                            Text("例题：\(res.payload.example)")
                                .font(SeptemFonts.ui(13.5))
                                .foregroundStyle(SeptemPalette.ink2)
                                .lineSpacing(4)
                            Text("易错提醒：\(res.payload.pitfall)")
                                .font(SeptemFonts.ui(13.5)).foregroundStyle(col.deep)
                                .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                                .background(col.tint).clipShape(RoundedRectangle(cornerRadius: 10))
                            if let tip = res.payload.memoryTip, !tip.isEmpty {
                                Text("一句话记住：\(tip)")
                                    .font(SeptemFonts.ui(13.5, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
                                    .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                                    .background(SeptemPalette.panel2).clipShape(RoundedRectangle(cornerRadius: 10))
                                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(col.main.opacity(0.45), lineWidth: 1))
                            }
                            HStack {
                                Spacer()
                                Button("进入实验 / 工具") { mode = .lab }.buttonStyle(PaperSecondaryButtonStyle())
                                Button("开始练习") { mode = .practice }.buttonStyle(SubjectPrimaryButtonStyle(subject: col))
                            }
                        }
                    }
                } else {
                    PaperCard(padding: 24) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("课标要求：\(kp.standardRef)").font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.muted)
                            Text("学习目标：\(kp.contentRequirement)").font(SeptemFonts.ui(15))
                            Text("学业要求：\(kp.academicRequirement)").font(SeptemFonts.ui(14.5)).foregroundStyle(SeptemPalette.ink2)
                            HStack {
                                Spacer()
                                Button("进入实验 / 工具") { mode = .lab }.buttonStyle(PaperSecondaryButtonStyle())
                                Button("开始练习") { mode = .practice }.buttonStyle(SubjectPrimaryButtonStyle(subject: col))
                            }
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func labContent(subjectId: String) -> some View {
        switch subjectId {
        case "physics":
            let route = PhysicsLabView.route(forKP: kpId)
            PhysicsLabView(
                initialTab: route.tab,
                onSaveRecord: { params, res in
                    try? app.userStore.logExperimentRun(profileId: app.activeProfile.id, experimentId: route.experimentId, paramsSummary: params, resultSummary: res)
                    app.showToast("✓ 实验记录已保存到本机")
                },
                onEnterPractice: { mode = .practice }
            )
        case "math":
            MathLabView(
                onSaveRecord: { params, res in
                    try? app.userStore.logExperimentRun(profileId: app.activeProfile.id, experimentId: "exp.math.func", paramsSummary: params, resultSummary: res)
                    app.showToast("✓ 实验记录已保存到本机")
                },
                onEnterPractice: { mode = .practice }
            )
        case "chem":
            ChemLabView(equations: app.content.equations, elements: app.content.elements, molecules: app.content.molecules)
        case "chinese":
            ChineseStudioView(
                poems: app.content.poems,
                masterpieces: app.content.masterpieces,
                recitationPassages: app.content.recitationPassages,
                recitationPlan: app.content.recitationPlan,
                recitationWordlists: app.content.recitationWordlists,
                speech: app.speech,
                recitationProgress: app.recitationProgressMap,
                recitationMistakes: app.recitationMistakes,
                onSpeak: { text in app.speech.speak(text, language: "zh-CN") },
                onOpenKP: { targetKP, targetMode in
                    app.openKP(targetKP, mode: targetMode == "practice" ? .practice : .guide)
                },
                onSaveRecitationProgress: { rec in
                    try? app.userStore.saveRecitationProgress(profileId: app.activeProfile.id, record: rec)
                    app.reloadUserData()
                },
                onRecordRecitationMistake: { pid, expected, ctx, wrong in
                    try? app.userStore.recordRecitationMistake(profileId: app.activeProfile.id, passageId: pid, expectedToken: expected, contextText: ctx, wrongText: wrong)
                    app.reloadUserData()
                },
                onResolveRecitationMistake: { pid, expected, resolved in
                    try? app.userStore.resolveRecitationMistake(profileId: app.activeProfile.id, passageId: pid, expectedToken: expected, resolved: resolved)
                    app.reloadUserData()
                },
                onSyncKPMastery: { targetKP, q in
                    _ = try? app.userStore.recordReviewQuality(profileId: app.activeProfile.id, kpId: targetKP, quality: q)
                    app.reloadUserData()
                }
            )
        case "english":
            EnglishLabView(sentences: app.content.shadowSentences, vocab: app.content.vocab, ipaGroups: app.content.ipaGroups, grammarCards: app.content.grammarCards, speech: app.speech)
        case "history":
            let lessons = HistoryDictationParser.parse(resources: app.content.resources)
            let treatyLesson = app.content.visualLessons.first(where: { $0.id == "vl.his.g8a.treaty_cmp" })
            HistoryStudioView(
                events: app.content.historyEvents,
                sources: app.content.historicalSources,
                dictationLessons: lessons,
                treatyLesson: treatyLesson,
                dictationProgress: app.historyDictationMap,
                initialTab: kpId.hasPrefix("his.kp.g8a.") ? .dictation : .timeline,
                onSaveDictationProgress: { rec in
                    try? app.userStore.saveHistoryDictationProgress(profileId: app.activeProfile.id, record: rec)
                    app.reloadUserData()
                    app.showToast("✓ 默写闯关进度已保存")
                },
                onRecordReviewQuality: { targetKP, q in
                    _ = try? app.userStore.recordReviewQuality(profileId: app.activeProfile.id, kpId: targetKP, quality: q)
                    app.reloadUserData()
                },
                onEnterPractice: { mode = .practice }
            )
        case "geo":
            GeoMapView(provinces: app.content.provinces, stations: app.content.climateStations)
        default:
            EmptyStateView(message: "暂未配置该学科工具")
        }
    }

    @ViewBuilder
    private func practiceContent(kpId: String, subjectId: String, col: SubjectColorSet) -> some View {
        let rawPool = app.content.items(forKP: kpId).isEmpty ? app.content.items(forSubject: subjectId) : app.content.items(forKP: kpId)
        let pool = rawPool.filter { item in
            switch difficultyFilter {
            case "基础": return item.difficulty <= 2
            case "中档": return item.difficulty == 3
            case "拔高": return item.difficulty >= 4
            default: return true
            }
        }
        let optionLetters = ["A", "B", "C", "D"]
        VStack(alignment: .leading, spacing: 14) {
            if !rawPool.isEmpty {
                HStack(spacing: 8) {
                    Text("难度筛选")
                        .font(SeptemFonts.ui(12, weight: .medium))
                        .foregroundStyle(SeptemPalette.muted)
                    ForEach(["全部", "基础", "中档", "拔高"], id: \.self) { label in
                        FilterCapsuleButton(title: label, isSelected: difficultyFilter == label, subject: col) {
                            difficultyFilter = label
                            practiceIdx = 0; selectedOption = nil; submitted = false
                            practiceCompleted = false; sessionCorrect = 0; sessionWrongIds = []
                        }
                    }
                    Spacer()
                    Text("当前 \(pool.count) / \(rawPool.count) 题")
                        .font(SeptemFonts.mono(11.5))
                        .foregroundStyle(SeptemPalette.muted)
                }
            }

            if rawPool.isEmpty {
                EmptyStateView(message: "暂无题目")
            } else if pool.isEmpty {
                PaperCard(padding: 28) {
                    EmptyStateView(
                        message: "该知识点暂无「\(difficultyFilter)」难度题目。",
                        actionTitle: "切换为全部难度",
                        subject: col
                    ) {
                        difficultyFilter = "全部"
                        practiceIdx = 0; selectedOption = nil; submitted = false; practiceCompleted = false
                    }
                }
            } else if practiceCompleted {
                let lvl = app.masteryMap[kpId]?.level ?? 0
                PaperCard(padding: 32) {
                    VStack(alignment: .leading, spacing: 16) {
                        SubjectCapsule(title: "本轮完成", subject: col)
                        Text("你已完成全部 \(pool.count) 道练习题")
                            .font(SeptemFonts.ui(24, weight: .semibold))
                        HStack(spacing: 24) {
                            Text("答对：\(sessionCorrect) / \(pool.count)")
                                .font(SeptemFonts.mono(15, weight: .semibold)).foregroundStyle(SeptemPalette.success)
                            Text("错题：\(sessionWrongIds.count) 道")
                                .font(SeptemFonts.mono(15, weight: .semibold)).foregroundStyle(sessionWrongIds.isEmpty ? SeptemPalette.success : SeptemPalette.error)
                            Text("当前掌握度：\(lvl) / 5")
                                .font(SeptemFonts.mono(15, weight: .semibold)).foregroundStyle(col.deep)
                        }
                        HStack(spacing: 12) {
                            Button("再练一次") {
                                practiceIdx = 0; selectedOption = nil; submitted = false
                                practiceCompleted = false; sessionCorrect = 0; sessionWrongIds = []
                            }.buttonStyle(PaperSecondaryButtonStyle())
                            if !sessionWrongIds.isEmpty {
                                Button("查看错题本") { app.route = .wrongAnswers }
                                    .buttonStyle(PaperSecondaryButtonStyle())
                            }
                            let kpUnitId = app.content.knowledgePoint(id: kpId)?.unitId
                            let matchedExam = app.content.unitExams.first(where: { $0.unitId == kpUnitId }) ?? app.content.unitExams(forSubject: subjectId).first
                            if let uExam = matchedExam {
                                Button("进入单元测") {
                                    app.route = .exam(subjectId: subjectId, title: uExam.title, unitExamId: uExam.id)
                                }.buttonStyle(SubjectPrimaryButtonStyle(subject: col))
                            } else {
                                Button("返回首页") { app.route = .home }
                                    .buttonStyle(SubjectPrimaryButtonStyle(subject: col))
                            }
                        }
                    }
                }
            } else {
                let safeIdx = min(max(practiceIdx, 0), pool.count - 1)
                let item = pool[safeIdx]
                PaperCard(padding: 26) {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack(spacing: 8) {
                            Text("第 \(safeIdx + 1) / \(pool.count) 题").font(SeptemFonts.mono(13, weight: .semibold)).foregroundStyle(SeptemPalette.muted)
                            SubjectCapsule(title: item.typeLabel, subject: col)
                            Text(item.difficultyLabel)
                                .font(SeptemFonts.mono(11, weight: .semibold))
                                .foregroundStyle(item.difficulty >= 4 ? SeptemPalette.error : SeptemPalette.ink2)
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(item.difficulty >= 4 ? SeptemPalette.errorTint : SeptemPalette.panel2)
                                .clipShape(Capsule())
                            Spacer()
                            Text(item.provenanceText)
                                .font(SeptemFonts.ui(11.5, weight: item.isRealExamAdapted ? .semibold : .regular))
                                .foregroundStyle(item.isRealExamAdapted ? col.deep : SeptemPalette.muted)
                                .padding(.horizontal, 9).padding(.vertical, 3)
                                .background(item.isRealExamAdapted ? col.tint : SeptemPalette.panel2)
                                .clipShape(Capsule())
                        }
                        Text(item.stem).font(SeptemFonts.ui(18, weight: .medium)).foregroundStyle(SeptemPalette.ink)

                        VStack(spacing: 10) {
                            ForEach(Array(item.options.enumerated()), id: \.offset) { optIdx, opt in
                                let letter = optIdx < optionLetters.count ? optionLetters[optIdx] : "\(optIdx + 1)"
                                let isSel = selectedOption == opt
                                let isCorrect = opt == item.answer
                                let bg: Color = {
                                    if submitted && isCorrect { return SeptemPalette.successTint }
                                    if submitted && isSel && !isCorrect { return SeptemPalette.errorTint }
                                    return isSel ? col.tint : SeptemPalette.paper
                                }()
                                Button {
                                    guard !submitted else { return }
                                    selectedOption = opt
                                } label: {
                                    HStack(spacing: 10) {
                                        Text(letter)
                                            .font(SeptemFonts.mono(12, weight: .bold))
                                            .foregroundStyle(isSel ? col.deep : SeptemPalette.muted)
                                            .frame(width: 24, height: 24)
                                            .background(isSel ? col.main.opacity(0.28) : SeptemPalette.panel2)
                                            .clipShape(Circle())
                                        Text(opt).font(SeptemFonts.ui(14.5)).foregroundStyle(SeptemPalette.ink)
                                        Spacer()
                                        if submitted && isCorrect { Text("✓ 正确").font(SeptemFonts.ui(12.5, weight: .semibold)).foregroundStyle(SeptemPalette.success) }
                                        if submitted && isSel && !isCorrect { Text("✕ 错误").font(SeptemFonts.ui(12.5, weight: .semibold)).foregroundStyle(SeptemPalette.error) }
                                    }
                                    .padding(14).background(bg).clipShape(RoundedRectangle(cornerRadius: 10))
                                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(isSel ? col.main : SeptemPalette.border, lineWidth: isSel ? 1.5 : 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        if submitted {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("解析：\(item.explanation)").font(SeptemFonts.ui(13.5)).foregroundStyle(SeptemPalette.ink)
                                Text("易错点：\(item.pitfall)").font(SeptemFonts.ui(13)).foregroundStyle(col.deep)
                            }
                            .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                            .background(col.tint).clipShape(RoundedRectangle(cornerRadius: 10))
                        }

                        HStack {
                            Spacer()
                            if !submitted {
                                Button("提交答案") {
                                    guard let sel = selectedOption else { return }
                                    let ok = app.recordAnswer(item: item, answer: sel, context: "practice")
                                    if ok { sessionCorrect += 1 } else { sessionWrongIds.append(item.id) }
                                    submitted = true
                                    app.showToast(ok ? "✓ 回答正确" : "已自动加入错题本")
                                }
                                .buttonStyle(SubjectPrimaryButtonStyle(subject: col))
                                .disabled(selectedOption == nil)
                            } else {
                                Button(practiceIdx + 1 >= pool.count ? "查看本轮结果" : "下一题") {
                                    if practiceIdx + 1 >= pool.count {
                                        practiceCompleted = true
                                    } else {
                                        practiceIdx += 1
                                    }
                                    selectedOption = nil; submitted = false
                                }
                                .buttonStyle(SubjectPrimaryButtonStyle(subject: col))
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - ExamView (matches samples/exam.html)

public struct ExamView: View {
    @EnvironmentObject private var app: AppState
    public let subjectId: String
    public let title: String
    public let unitExamId: String?

    @State private var items: [QuizItem] = []
    @State private var currentIdx: Int = 0
    @State private var answers: [String: String] = [:]
    @State private var flagged: Set<String> = []
    @State private var remainingSec: Int = 45 * 60
    @State private var submitted: Bool = false
    @State private var score: Int = 0

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    public init(subjectId: String, title: String, unitExamId: String? = nil) {
        self.subjectId = subjectId
        self.title = title
        self.unitExamId = unitExamId
    }

    public var body: some View {
        let col = SubjectColorSet.forSubject(subjectId)
        let mm = remainingSec / 60, ss = remainingSec % 60
        let currentItem = items.indices.contains(currentIdx) ? items[currentIdx] : nil

        VStack(spacing: 0) {
            HStack {
                Text(title).font(SeptemFonts.ui(15, weight: .semibold))
                Spacer()
                Text(String(format: "剩余时间 %02d:%02d", mm, ss))
                    .font(SeptemFonts.mono(13.5, weight: .semibold))
                    .foregroundStyle(SeptemPalette.ink)
                Button(submitted ? "返回" : "交卷") {
                    if submitted { app.route = .home }
                    else { submitExam() }
                }
                .buttonStyle(SubjectPrimaryButtonStyle(subject: col, compact: true))
            }
            .padding(.horizontal, 28).frame(height: 60)
            .overlay(Divider().overlay(SeptemPalette.border), alignment: .bottom)

            HStack(alignment: .top, spacing: 20) {
                if submitted {
                    PaperCard(padding: 32) {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("测评完成").font(SeptemFonts.ui(24, weight: .semibold))
                            Text("得分：\(score) / \(items.count * 10)")
                                .font(SeptemFonts.mono(28, weight: .bold)).foregroundStyle(col.deep)
                            Text("错题已自动入库，可前往错题本进行针对性重练。")
                                .font(SeptemFonts.ui(14)).foregroundStyle(SeptemPalette.muted)
                            HStack(spacing: 12) {
                                Button("查看错题本") { app.route = .wrongAnswers }.buttonStyle(SubjectPrimaryButtonStyle(subject: col))
                                Button("返回首页") { app.route = .home }.buttonStyle(PaperSecondaryButtonStyle())
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                } else if let q = currentItem {
                    let optionLetters = ["A", "B", "C", "D"]
                    PaperCard(padding: 26) {
                        VStack(alignment: .leading, spacing: 18) {
                            HStack(spacing: 8) {
                                Text("第 \(currentIdx + 1) / \(items.count) 题").font(SeptemFonts.mono(13, weight: .semibold)).foregroundStyle(SeptemPalette.muted)
                                SubjectCapsule(title: q.typeLabel, subject: col)
                                Text(q.difficultyLabel)
                                    .font(SeptemFonts.mono(11, weight: .semibold))
                                    .foregroundStyle(q.difficulty >= 4 ? SeptemPalette.error : SeptemPalette.ink2)
                                    .padding(.horizontal, 8).padding(.vertical, 3)
                                    .background(q.difficulty >= 4 ? SeptemPalette.errorTint : SeptemPalette.panel2)
                                    .clipShape(Capsule())
                                Spacer()
                                Text(q.provenanceText)
                                    .font(SeptemFonts.ui(11.5, weight: q.isRealExamAdapted ? .semibold : .regular))
                                    .foregroundStyle(q.isRealExamAdapted ? col.deep : SeptemPalette.muted)
                                    .padding(.horizontal, 9).padding(.vertical, 3)
                                    .background(q.isRealExamAdapted ? col.tint : SeptemPalette.panel2)
                                    .clipShape(Capsule())
                            }
                            Text(q.stem).font(SeptemFonts.ui(18, weight: .medium))
                            VStack(spacing: 10) {
                                ForEach(Array(q.options.enumerated()), id: \.offset) { optIdx, opt in
                                    let letter = optIdx < optionLetters.count ? optionLetters[optIdx] : "\(optIdx + 1)"
                                    let sel = answers[q.id] == opt
                                    Button {
                                        answers[q.id] = opt
                                        saveCheckpoint()
                                    } label: {
                                        HStack(spacing: 10) {
                                            Text(letter)
                                                .font(SeptemFonts.mono(12, weight: .bold))
                                                .foregroundStyle(sel ? col.deep : SeptemPalette.muted)
                                                .frame(width: 24, height: 24)
                                                .background(sel ? col.main.opacity(0.28) : SeptemPalette.panel2)
                                                .clipShape(Circle())
                                            Text(opt).font(SeptemFonts.ui(14.5)).foregroundStyle(SeptemPalette.ink)
                                            Spacer()
                                            if sel { Text("已选").font(SeptemFonts.ui(12, weight: .semibold)).foregroundStyle(col.deep) }
                                        }
                                        .padding(14)
                                        .background(sel ? col.tint : SeptemPalette.paper)
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(sel ? col.main : SeptemPalette.border, lineWidth: sel ? 1.5 : 1))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            HStack {
                                Button("上一题") { if currentIdx > 0 { currentIdx -= 1 } }.buttonStyle(PaperSecondaryButtonStyle())
                                Button(flagged.contains(q.id) ? "取消标记" : "标记本题") {
                                    if flagged.contains(q.id) { flagged.remove(q.id) } else { flagged.insert(q.id) }
                                    saveCheckpoint()
                                }.buttonStyle(PaperSecondaryButtonStyle())
                                Spacer()
                                Button("下一题") { if currentIdx + 1 < items.count { currentIdx += 1 } }
                                    .buttonStyle(SubjectPrimaryButtonStyle(subject: col))
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }

                // Answer Sheet Grid
                PaperCard(padding: 18) {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            SectionLabel("答题卡")
                            Spacer()
                            Text("已答 \(answers.count)/\(items.count)").font(SeptemFonts.mono(12)).foregroundStyle(SeptemPalette.muted)
                        }
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 5), spacing: 8) {
                            ForEach(Array(items.enumerated()), id: \.offset) { idx, q in
                                let answered = answers[q.id] != nil
                                let isFlag = flagged.contains(q.id)
                                let active = idx == currentIdx
                                Button { currentIdx = idx } label: {
                                    Text("\(idx + 1)")
                                        .font(SeptemFonts.mono(12.5, weight: .semibold))
                                        .foregroundStyle(isFlag ? SeptemPalette.warning : (answered ? col.deep : SeptemPalette.ink2))
                                        .frame(width: 34, height: 34)
                                        .background(answered ? col.tint : SeptemPalette.paper)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(active ? SeptemPalette.ink : (isFlag ? SeptemPalette.warning : SeptemPalette.border), lineWidth: active ? 2 : 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        Text("答案会自动保存在本机；退出后可继续作答。")
                            .font(SeptemFonts.ui(11.5)).foregroundStyle(SeptemPalette.muted)
                    }
                }
                .frame(width: 248)
            }
            .padding(28)
            Spacer()
        }
        .onAppear(perform: loadOrInit)
        .onReceive(timer) { _ in
            if !submitted && remainingSec > 0 { remainingSec -= 1 }
        }
    }

    private func loadOrInit() {
        if let ueId = unitExamId, let ue = app.content.unitExam(id: ueId) {
            items = ue.itemIds.compactMap { app.content.quizItem(id: $0) }
            remainingSec = ue.durationMin * 60
        } else {
            let pool = app.content.items(forSubject: subjectId)
            items = pool.isEmpty ? Array(app.content.items.prefix(10)) : pool
        }
        let sessionKey = unitExamId ?? "exam.\(subjectId)"
        if let saved = app.userStore.loadExamSession(profileId: app.activeProfile.id, id: sessionKey), !saved.submitted {
            answers = saved.answers
            flagged = Set(saved.flaggedIds)
            currentIdx = min(saved.currentIndex, max(items.count - 1, 0))
            remainingSec = saved.remainingSeconds
        }
    }

    private func saveCheckpoint() {
        let sessionKey = unitExamId ?? "exam.\(subjectId)"
        let s = ExamSession(
            id: sessionKey, title: title, subjectId: subjectId,
            itemIds: items.map(\.id), answers: answers, flaggedIds: Array(flagged),
            currentIndex: currentIdx, remainingSeconds: remainingSec,
            submitted: submitted, score: score, totalScore: items.count * 10,
            updatedAt: Int64(Date().timeIntervalSince1970)
        )
        try? app.userStore.saveExamSession(profileId: app.activeProfile.id, session: s)
    }

    private func submitExam() {
        var correctCount = 0
        for q in items {
            let ans = answers[q.id] ?? ""
            if app.recordAnswer(item: q, answer: ans, context: "exam") { correctCount += 1 }
        }
        score = correctCount * 10
        submitted = true
        saveCheckpoint()
    }
}
