import SeptemCore
import SeptemDesign
import SwiftUI

// MARK: - HomeView (matches samples/home.html & PDF p.2)

public struct HomeView: View {
    @EnvironmentObject private var app: AppState

    public init() {}

    public var body: some View {
        let recs = MasteryEngine.buildRecommendations(
            knowledgePoints: app.content.knowledgePoints,
            masteryMap: app.masteryMap,
            reviewQueue: app.reviewItems,
            limit: 3
        )
        let phy = SubjectColorSet.forSubject("physics")

        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                // Header
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(todayHeaderString)
                            .font(SeptemFonts.ui(13))
                            .foregroundStyle(SeptemPalette.muted)
                        Text("今天先做这三件事")
                            .font(SeptemFonts.ui(30, weight: .semibold))
                            .foregroundStyle(SeptemPalette.ink)
                    }
                    Spacer()
                    HStack(spacing: 8) {
                        pillBadge("连续学习 \(app.streakDays) 天")
                        pillBadge(lastSnapshotText)
                    }
                }

                // Today's Tasks + Continue Learning Hero
                HStack(alignment: .top, spacing: 20) {
                    PaperCard(padding: 0) {
                        VStack(alignment: .leading, spacing: 0) {
                            Text("今日任务")
                                .font(SeptemFonts.ui(13, weight: .medium))
                                .foregroundStyle(SeptemPalette.muted)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 14)

                            Divider().overlay(SeptemPalette.hairline)

                            ForEach(Array(recs.enumerated()), id: \.element.id) { idx, rec in
                                let col = SubjectColorSet.forSubject(rec.subjectId)
                                Button {
                                    if rec.targetMode == "review" {
                                        app.route = .review
                                    } else if rec.targetMode == "practice" {
                                        app.openKP(rec.kpId, mode: .practice)
                                    } else {
                                        app.openKP(rec.kpId, mode: .guide)
                                    }
                                } label: {
                                    HStack(spacing: 14) {
                                        Circle().fill(col.main).frame(width: 9, height: 9)
                                        VStack(alignment: .leading, spacing: 3) {
                                            HStack(spacing: 6) {
                                                Text(rec.title)
                                                    .font(SeptemFonts.ui(15, weight: .semibold))
                                                    .foregroundStyle(SeptemPalette.ink)
                                                if app.content.hasVisualLessons(forKP: rec.kpId) {
                                                    Text("✦ 视觉")
                                                        .font(SeptemFonts.ui(10, weight: .semibold))
                                                        .foregroundStyle(col.deep)
                                                        .padding(.horizontal, 6)
                                                        .padding(.vertical, 1.5)
                                                        .background(col.tint)
                                                        .clipShape(Capsule())
                                                }
                                            }
                                            Text(rec.reason)
                                                .font(SeptemFonts.ui(12.5))
                                                .foregroundStyle(SeptemPalette.muted)
                                        }
                                        Spacer()
                                        Text("\(rec.estimatedMinutes) 分钟")
                                            .font(SeptemFonts.mono(12.5))
                                            .foregroundStyle(SeptemPalette.muted)
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 16)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)

                                if idx < recs.count - 1 {
                                    Divider().overlay(SeptemPalette.hairline)
                                        .padding(.horizontal, 20)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)

                    // Continue Learning Hero Card (single visual hero on Home)
                    PaperCard(padding: 24, cornerRadius: SeptemRadius.panel, background: phy.tint, borderColor: phy.main.opacity(0.28)) {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("继续学习")
                                .font(SeptemFonts.ui(12.5, weight: .medium))
                                .foregroundStyle(phy.deep)
                            Text("凸透镜成像")
                                .font(SeptemFonts.ui(26, weight: .semibold))
                                .foregroundStyle(SeptemPalette.ink)
                            Text("物理 · 八上 · 第五章")
                                .font(SeptemFonts.ui(13.5))
                                .foregroundStyle(SeptemPalette.ink2)

                            Spacer(minLength: 26)

                            let lensProgress = min(max(Double(app.masteryMap["phy.kp.lens"]?.level ?? 0) / 5.0, 0.0), 1.0)
                            GeometryReader { g in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(phy.main.opacity(0.22))
                                    Capsule().fill(phy.deep.opacity(0.65)).frame(width: g.size.width * CGFloat(lensProgress))
                                }
                            }
                            .frame(height: 6)

                            HStack(spacing: 8) {
                                Button {
                                    app.openKP("phy.kp.lens", mode: .guide)
                                } label: {
                                    Text("视觉图解")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(SubjectPrimaryButtonStyle(subject: phy, compact: true))

                                Button {
                                    app.openKP("phy.kp.lens", mode: .lab)
                                } label: {
                                    Text("物理实验")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                            }
                        }
                    }
                    .frame(width: 310, height: 224)
                }

                // 7 Subject Cards
                VStack(alignment: .leading, spacing: 12) {
                    Text("七科")
                        .font(SeptemFonts.ui(13, weight: .medium))
                        .foregroundStyle(SeptemPalette.muted)

                    HStack(spacing: 12) {
                        ForEach(SubjectID.allCases) { subj in
                            let col = SubjectColorSet.forSubject(subj.rawValue)
                            let avg = app.subjectAverageMastery(subj.rawValue)
                            let due = app.dueReviewCount(forSubject: subj.rawValue)
                            let visualCount = app.content.visualLessons.filter { $0.subjectId == subj.rawValue }.count
                            Button { app.openSubject(subj) } label: {
                                PaperCard(padding: 16) {
                                    VStack(alignment: .leading, spacing: 14) {
                                        ProgressRingView(progress: avg / 5.0, color: col.main, size: 42, lineWidth: 5)
                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(subj.displayName)
                                                .font(SeptemFonts.ui(15, weight: .semibold))
                                                .foregroundStyle(SeptemPalette.ink)
                                            Text("待复习 \(due) · ✦ \(visualCount) 图解")
                                                .font(SeptemFonts.mono(11))
                                                .foregroundStyle(SeptemPalette.muted)
                                                .lineLimit(1)
                                        }
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(36)
        }
    }

    private var todayHeaderString: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M 月 d 日 · EEEE"
        return f.string(from: Date())
    }

    private var lastSnapshotText: String {
        guard let latest = app.snapshots.first else { return "本机备份 · 未创建" }
        let dt = Date(timeIntervalSince1970: TimeInterval(latest.createdAt))
        let f = DateFormatter()
        f.dateFormat = "MM-dd HH:mm"
        return "本机备份 · \(f.string(from: dt))"
    }

    private func pillBadge(_ text: String) -> some View {
        Text(text)
            .font(SeptemFonts.ui(12, weight: .medium))
            .foregroundStyle(SeptemPalette.ink2)
            .padding(.horizontal, 12).padding(.vertical, 6)
            .background(SeptemPalette.panel)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(SeptemPalette.border, lineWidth: 1))
    }
}

// MARK: - SubjectCenterView (33 volumes + dual-edition switching)

public struct SubjectCenterView: View {
    @EnvironmentObject private var app: AppState
    public let subject: SubjectID

    public init(subject: SubjectID) { self.subject = subject }

    public var body: some View {
        let col = SubjectColorSet.forSubject(subject.rawValue)
        let editions = app.content.editions(forSubject: subject.rawValue)
        let curEdId = app.currentEditionId(forSubject: subject.rawValue)
        let chapters = app.content.chapters(forEdition: curEdId)
        let kps = app.content.knowledgePoints(forSubject: subject.rawValue)

        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 6) {
                        SubjectCapsule(title: subject.displayName, subject: col)
                        Text("\(subject.displayName)学习中心")
                            .font(SeptemFonts.ui(28, weight: .semibold))
                            .foregroundStyle(SeptemPalette.ink)
                    }
                    Spacer()
                    if editions.count > 1 {
                        HStack(spacing: 6) {
                            Text("教材版本").font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.muted)
                            ForEach(editions) { ed in
                                FilterCapsuleButton(title: ed.name, isSelected: ed.id == curEdId, subject: col) {
                                    app.setEdition(ed.id, forSubject: subject.rawValue)
                                }
                            }
                        }
                    }
                }

                // Quick actions
                HStack(spacing: 12) {
                    Button("进入互动实验室 / 工具") {
                        if let first = kps.first { app.openKP(first.id, mode: .lab) }
                    }.buttonStyle(SubjectPrimaryButtonStyle(subject: col))
                    Button("知识图谱") {
                        app.route = .knowledgeGraph(subject)
                    }.buttonStyle(PaperSecondaryButtonStyle())
                    let subjExams = app.content.unitExams(forSubject: subject.rawValue)
                    if subjExams.count > 1 {
                        Menu("单元测评（\(subjExams.count)）") {
                            ForEach(subjExams) { ue in
                                Button(ue.title) {
                                    app.route = .exam(subjectId: subject.rawValue, title: ue.title, unitExamId: ue.id)
                                }
                            }
                        }
                        .menuStyle(.borderlessButton)
                        .fixedSize()
                        .padding(.horizontal, 12).padding(.vertical, 7)
                        .background(SeptemPalette.panel)
                        .clipShape(RoundedRectangle(cornerRadius: SeptemRadius.button))
                        .overlay(RoundedRectangle(cornerRadius: SeptemRadius.button).stroke(SeptemPalette.border, lineWidth: 1))
                    } else {
                        Button("单元测评") {
                            if let uExam = subjExams.first {
                                app.route = .exam(subjectId: subject.rawValue, title: uExam.title, unitExamId: uExam.id)
                            } else {
                                app.route = .exam(subjectId: subject.rawValue, title: "\(subject.displayName) · 阶段测评", unitExamId: nil)
                            }
                        }.buttonStyle(PaperSecondaryButtonStyle())
                    }
                    Button("导出本学科备份") {
                        app.exportSubjectBackupWithPanel(subjectId: subject.rawValue)
                    }.buttonStyle(PaperSecondaryButtonStyle())
                }

                if subject == .chinese && !app.content.recitationPlan.isEmpty {
                    let doneDays = app.content.recitationPlan.filter { day in
                        !day.tasks.isEmpty && day.tasks.allSatisfy { t in
                            let id = t.passageId ?? t.wordlistRef ?? ""
                            guard let rec = app.recitationProgressMap[id] else { return false }
                            return t.requiredModes.allSatisfy { mode in
                                switch mode {
                                case "recite": return rec.recitePassed
                                case "dictate": return rec.dictationPassed
                                case "notes": return rec.notesPassed
                                case "theme": return rec.themePassed
                                default: return true
                                }
                            }
                        }
                    }.count
                    PaperCard(padding: 16, background: col.tint, borderColor: col.main.opacity(0.35)) {
                        HStack(spacing: 14) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("八上期末 20 天背诵默写过关计划 · 山水行旅闯关图")
                                    .font(SeptemFonts.reading(17, weight: .semibold))
                                    .foregroundStyle(col.deep)
                                Text("27 篇古诗文（18 诗词 + 9 文言文）+ 第四、五单元 137 词听写 · 已过关 \(doneDays) / 20 天")
                                    .font(SeptemFonts.ui(12.5))
                                    .foregroundStyle(SeptemPalette.ink2)
                            }
                            Spacer()
                            Button("进入背诵闯关") {
                                app.openKP("chi.kp.g8a_poems", mode: .lab)
                            }
                            .buttonStyle(SubjectPrimaryButtonStyle(subject: col, compact: true))
                        }
                    }
                }

                // Chapters / volumes
                VStack(alignment: .leading, spacing: 10) {
                    SectionLabel("教材册次与章节映射 · 共 \(chapters.count) \(subject == .physics ? "章" : "册")")
                    ForEach(chapters) { ch in
                        PaperCard(padding: 18) {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text("\(ch.grade)\(ch.semester) · \(ch.chapterNo)")
                                        .font(SeptemFonts.mono(12.5, weight: .semibold)).foregroundStyle(col.deep)
                                    Text(ch.title)
                                        .font(SeptemFonts.ui(15.5, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
                                    Spacer()
                                    let unitCounts = ch.kpIds.compactMap { app.content.knowledgePoint(id: $0)?.unitId }
                                        .reduce(into: [String: Int]()) { $0[$1, default: 0] += 1 }
                                    let majorityUnitId = unitCounts.max(by: { $0.value < $1.value })?.key ?? ch.kpIds.first.flatMap { app.content.knowledgePoint(id: $0)?.unitId }
                                    if let unitId = majorityUnitId,
                                       let chExam = app.content.unitExams(forSubject: subject.rawValue).first(where: { $0.unitId == unitId }) {
                                        Button("单元测") {
                                            app.route = .exam(subjectId: subject.rawValue, title: chExam.title, unitExamId: chExam.id)
                                        }
                                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                                    }
                                }
                                HStack(spacing: 8) {
                                    ForEach(ch.kpIds, id: \.self) { kpId in
                                        if let kp = app.content.knowledgePoint(id: kpId) {
                                            let lvl = app.masteryMap[kpId]?.level ?? 0
                                            let hasVisual = app.content.hasVisualLessons(forKP: kpId)
                                            Button { app.openKP(kpId, mode: .guide) } label: {
                                                HStack(spacing: 6) {
                                                    MasteryDotsView(level: lvl, color: col.main)
                                                    Text(kp.title).font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.ink)
                                                    if hasVisual {
                                                        Text("✦ 视觉")
                                                            .font(SeptemFonts.ui(10, weight: .semibold))
                                                            .foregroundStyle(col.deep)
                                                            .padding(.horizontal, 5)
                                                            .padding(.vertical, 1.5)
                                                            .background(col.tint)
                                                            .clipShape(Capsule())
                                                    }
                                                }
                                                .padding(.horizontal, 10).padding(.vertical, 6)
                                                .background(SeptemPalette.paper)
                                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(SeptemPalette.border, lineWidth: 1))
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                }
                                if let firstKP = ch.kpIds.first, let diff = app.content.editionDiffNote(forKP: firstKP, currentEditionId: curEdId) {
                                    Text(diff).font(SeptemFonts.ui(11.5)).foregroundStyle(SeptemPalette.muted)
                                }
                            }
                        }
                    }
                }
            }
            .padding(36)
        }
    }
}

// MARK: - KnowledgeGraphView (matches samples/knowledge-graph.html)

public struct KnowledgeGraphView: View {
    @EnvironmentObject private var app: AppState
    public let subject: SubjectID
    @State private var filter: String = "全部"
    @State private var viewMode: String = "图谱"
    @State private var selectedKPId: String?

    public init(subject: SubjectID) { self.subject = subject }

    public var body: some View {
        let col = SubjectColorSet.forSubject(subject.rawValue)
        let kps = app.content.knowledgePoints(forSubject: subject.rawValue)
        let filtered = kps.filter { kp in
            let lvl = app.masteryMap[kp.id]?.level ?? 0
            switch filter {
            case "未学": return lvl == 0
            case "薄弱": return lvl >= 1 && lvl <= 2
            case "已掌握": return lvl >= 3
            default: return true
            }
        }
        let activeKP = filtered.first { $0.id == selectedKPId } ?? filtered.first ?? kps.first
        let relevantEdges = app.content.edges.filter { edge in
            filtered.contains(where: { $0.id == edge.fromKP }) && filtered.contains(where: { $0.id == edge.toKP })
        }

        VStack(alignment: .leading, spacing: 18) {
            HStack {
                SubjectCapsule(title: subject.displayName, subject: col)
                Text("知识图谱").font(SeptemFonts.ui(24, weight: .semibold))
                Spacer()
                SegmentedModeBar(
                    items: [("图谱", "图谱"), ("列表", "列表")],
                    selection: $viewMode,
                    subject: col
                )
                ForEach(["全部", "未学", "薄弱", "已掌握"], id: \.self) { f in
                    FilterCapsuleButton(title: f, isSelected: filter == f, subject: col) { filter = f }
                }
            }

            HStack(alignment: .top, spacing: 18) {
                // Left 290pt Tree
                PaperCard(padding: 14) {
                    ScrollView {
                        VStack(spacing: 4) {
                            ForEach(filtered) { kp in
                                let lvl = app.masteryMap[kp.id]?.level ?? 0
                                let active = kp.id == activeKP?.id
                                let hasVisual = app.content.hasVisualLessons(forKP: kp.id)
                                Button { selectedKPId = kp.id } label: {
                                    HStack(spacing: 6) {
                                        Text(kp.title)
                                            .font(SeptemFonts.ui(13, weight: active ? .semibold : .regular))
                                            .foregroundStyle(active ? col.deep : SeptemPalette.ink)
                                            .lineLimit(1)
                                        if hasVisual {
                                            Text("✦")
                                                .font(SeptemFonts.ui(10, weight: .bold))
                                                .foregroundStyle(col.deep)
                                        }
                                        Spacer()
                                        MasteryDotsView(level: lvl, color: col.main)
                                    }
                                    .padding(.horizontal, 10).padding(.vertical, 8)
                                    .background(active ? col.tint : Color.clear)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .frame(width: 290)

                // Right directed prerequisite graph OR list grid
                PaperCard(padding: 20) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            SectionLabel(viewMode == "图谱" ? "先修依赖有向图（共 \(relevantEdges.count) 条连线）" : "先修关系与掌握度节点")
                            Spacer()
                            if viewMode == "图谱" {
                                Text("箭头方向：先修 → 进阶")
                                    .font(SeptemFonts.ui(11.5))
                                    .foregroundStyle(SeptemPalette.muted)
                            }
                        }

                        if viewMode == "图谱" {
                            directedGraphCanvas(nodes: filtered, edges: relevantEdges, activeKP: activeKP, col: col)
                        } else {
                            ScrollView {
                                LazyVGrid(columns: [GridItem(.adaptive(minimum: 178), spacing: 14)], spacing: 14) {
                                    ForEach(filtered) { kp in
                                        let lvl = app.masteryMap[kp.id]?.level ?? 0
                                        let active = kp.id == activeKP?.id
                                        let hasVisual = app.content.hasVisualLessons(forKP: kp.id)
                                        Button { selectedKPId = kp.id } label: {
                                            HStack(spacing: 10) {
                                                ProgressRingView(progress: Double(lvl) / 5.0, color: col.main, size: 30, lineWidth: 3.5)
                                                VStack(alignment: .leading, spacing: 2) {
                                                    HStack(spacing: 4) {
                                                        Text(kp.title).font(SeptemFonts.ui(12.5, weight: .semibold)).foregroundStyle(SeptemPalette.ink).lineLimit(1)
                                                        if hasVisual {
                                                            Text("✦ 视觉")
                                                                .font(SeptemFonts.ui(9.5, weight: .semibold))
                                                                .foregroundStyle(col.deep)
                                                                .padding(.horizontal, 4).padding(.vertical, 1)
                                                                .background(col.tint).clipShape(Capsule())
                                                        }
                                                    }
                                                    Text(lvl == 0 ? "未学" : (lvl <= 2 ? "薄弱 · \(lvl)/5" : "掌握 \(lvl)/5"))
                                                        .font(SeptemFonts.mono(10.5)).foregroundStyle(SeptemPalette.muted)
                                                }
                                                Spacer()
                                            }
                                            .padding(10)
                                            .frame(height: 56)
                                            .background(active ? col.tint : SeptemPalette.paper)
                                            .clipShape(RoundedRectangle(cornerRadius: 12))
                                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(active ? col.main : SeptemPalette.border, lineWidth: active ? 2 : 1))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Bottom detail bar
            if let kp = activeKP {
                let lvl = app.masteryMap[kp.id]?.level ?? 0
                let prereqs = app.content.prerequisites(forKP: kp.id).map(\.title).joined(separator: "、")
                let qCount = app.content.items(forKP: kp.id).count
                let vCount = app.content.visualLessons(forKP: kp.id).count
                PaperCard(padding: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 8) {
                                Text(kp.title).font(SeptemFonts.ui(16, weight: .semibold))
                                if vCount > 0 {
                                    Text("✦ \(vCount) 个视觉图解")
                                        .font(SeptemFonts.ui(11, weight: .semibold))
                                        .foregroundStyle(col.deep)
                                        .padding(.horizontal, 8).padding(.vertical, 2)
                                        .background(col.tint).clipShape(Capsule())
                                }
                            }
                            Text("掌握度 \(lvl)/5 · 先修：\(prereqs.isEmpty ? "无" : prereqs) · 关联题目 \(qCount)")
                                .font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.muted)
                        }
                        Spacer()
                        Button("练题") { app.openKP(kp.id, mode: .practice) }.buttonStyle(PaperSecondaryButtonStyle())
                        Button("实验") { app.openKP(kp.id, mode: .lab) }.buttonStyle(PaperSecondaryButtonStyle())
                        Button("开始学习") { app.openKP(kp.id, mode: .guide) }.buttonStyle(SubjectPrimaryButtonStyle(subject: col))
                    }
                }
            }
        }
        .padding(32)
    }

    private func computePositions(nodes: [KnowledgePoint], edges: [KPEdge], size: CGSize) -> [String: CGPoint] {
        guard !nodes.isEmpty else { return [:] }
        let nodeSet = Set(nodes.map(\.id))
        var indeg: [String: Int] = Dictionary(uniqueKeysWithValues: nodes.map { ($0.id, 0) })
        var adj: [String: [String]] = [:]
        for e in edges where nodeSet.contains(e.fromKP) && nodeSet.contains(e.toKP) && e.type == "prerequisite" {
            adj[e.fromKP, default: []].append(e.toKP)
            indeg[e.toKP, default: 0] += 1
        }
        var depth: [String: Int] = [:]
        var queue = nodes.filter { (indeg[$0.id] ?? 0) == 0 }.map(\.id)
        for id in queue { depth[id] = 0 }
        while !queue.isEmpty {
            let cur = queue.removeFirst()
            for nxt in adj[cur] ?? [] {
                depth[nxt] = max(depth[nxt] ?? 0, (depth[cur] ?? 0) + 1)
                indeg[nxt, default: 1] -= 1
                if indeg[nxt] == 0 { queue.append(nxt) }
            }
        }
        var layers: [Int: [KnowledgePoint]] = [:]
        for kp in nodes {
            let d = depth[kp.id] ?? 0
            layers[d, default: []].append(kp)
        }
        let sortedLayers = layers.keys.sorted()
        let colCount = max(sortedLayers.count, 1)
        let padX: CGFloat = 100
        let padY: CGFloat = 46
        let usableW = max(size.width - padX * 2, 120)
        let usableH = max(size.height - padY * 2, 120)
        var pos: [String: CGPoint] = [:]
        for (cIdx, layerKey) in sortedLayers.enumerated() {
            let items = layers[layerKey] ?? []
            let x = colCount == 1 ? size.width * 0.5 : padX + (CGFloat(cIdx) / CGFloat(colCount - 1)) * usableW
            for (rIdx, kp) in items.enumerated() {
                let y = items.count == 1 ? size.height * 0.5 : padY + (CGFloat(rIdx) / CGFloat(items.count - 1)) * usableH
                pos[kp.id] = CGPoint(x: x, y: y)
            }
        }
        return pos
    }

    private func directedGraphCanvas(nodes: [KnowledgePoint], edges: [KPEdge], activeKP: KnowledgePoint?, col: SubjectColorSet) -> some View {
        ScrollView([.horizontal, .vertical], showsIndicators: false) {
            let canvasW: CGFloat = max(720, CGFloat(max(nodes.count, 4)) * 115)
            let canvasH: CGFloat = max(360, CGFloat(min(max(nodes.count, 3), 6)) * 68)
            GeometryReader { geo in
                let positions = computePositions(nodes: nodes, edges: edges, size: geo.size)
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(SeptemPalette.paper)
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(SeptemPalette.border, lineWidth: 1))

                    Canvas { ctx, _ in
                        for edge in edges {
                            guard let p1 = positions[edge.fromKP], let p2 = positions[edge.toKP] else { continue }
                            let dx = p2.x - p1.x
                            let dy = p2.y - p1.y
                            let dist = max(hypot(dx, dy), 1)
                            let ux = dx / dist
                            let uy = dy / dist
                            let start = CGPoint(x: p1.x + ux * 68, y: p1.y + uy * 24)
                            let end = CGPoint(x: p2.x - ux * 74, y: p2.y - uy * 24)
                            let highlighted = activeKP?.id == edge.fromKP || activeKP?.id == edge.toKP
                            var line = Path()
                            line.move(to: start)
                            line.addLine(to: end)
                            ctx.stroke(
                                line,
                                with: .color(highlighted ? col.deep : SeptemPalette.orbitLine),
                                style: StrokeStyle(lineWidth: highlighted ? 2.4 : 1.6, lineCap: .round)
                            )
                            let angle = atan2(uy, ux)
                            let len: CGFloat = 9
                            var head = Path()
                            head.move(to: end)
                            head.addLine(to: CGPoint(x: end.x - len * cos(angle - 0.42), y: end.y - len * sin(angle - 0.42)))
                            head.addLine(to: CGPoint(x: end.x - len * cos(angle + 0.42), y: end.y - len * sin(angle + 0.42)))
                            head.closeSubpath()
                            ctx.fill(head, with: .color(highlighted ? col.deep : SeptemPalette.muted.opacity(0.65)))
                        }
                    }

                    ForEach(nodes) { kp in
                        if let pt = positions[kp.id] {
                            let lvl = app.masteryMap[kp.id]?.level ?? 0
                            let active = kp.id == activeKP?.id
                            let hasVisual = app.content.hasVisualLessons(forKP: kp.id)
                            Button { selectedKPId = kp.id } label: {
                                HStack(spacing: 8) {
                                    ProgressRingView(progress: Double(lvl) / 5.0, color: col.main, size: 26, lineWidth: 3)
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(kp.title)
                                            .font(SeptemFonts.ui(12, weight: .semibold))
                                            .foregroundStyle(SeptemPalette.ink)
                                            .lineLimit(1)
                                        HStack(spacing: 4) {
                                            Text(lvl == 0 ? "未学" : "\(lvl)/5")
                                                .font(SeptemFonts.mono(10))
                                                .foregroundStyle(SeptemPalette.muted)
                                            if hasVisual {
                                                Text("✦ 视觉")
                                                    .font(SeptemFonts.ui(9.5, weight: .semibold))
                                                    .foregroundStyle(col.deep)
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .frame(width: 152, alignment: .leading)
                                .background(active ? col.tint : SeptemPalette.panel)
                                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                                        .stroke(active ? col.deep : SeptemPalette.border, lineWidth: active ? 2 : 1)
                                )
                                .shadow(color: Color.black.opacity(0.05), radius: 3, y: 1.5)
                            }
                            .buttonStyle(.plain)
                            .position(pt)
                        }
                    }
                }
            }
            .frame(width: canvasW, height: canvasH)
        }
    }
}
