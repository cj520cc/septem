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
                                            Text(rec.title)
                                                .font(SeptemFonts.ui(15, weight: .semibold))
                                                .foregroundStyle(SeptemPalette.ink)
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
                            Text("物理 · 八上 · 第四章")
                                .font(SeptemFonts.ui(13.5))
                                .foregroundStyle(SeptemPalette.ink2)

                            Spacer(minLength: 26)

                            GeometryReader { g in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(phy.main.opacity(0.22))
                                    Capsule().fill(phy.deep.opacity(0.65)).frame(width: g.size.width * 0.62)
                                }
                            }
                            .frame(height: 6)

                            Button {
                                app.openKP("phy.kp.lens", mode: .lab)
                            } label: {
                                Text("继续实验")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(SubjectPrimaryButtonStyle(subject: phy))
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
                            Button { app.openSubject(subj) } label: {
                                PaperCard(padding: 16) {
                                    VStack(alignment: .leading, spacing: 14) {
                                        ProgressRingView(progress: avg / 5.0, color: col.main, size: 42, lineWidth: 5)
                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(subj.displayName)
                                                .font(SeptemFonts.ui(15, weight: .semibold))
                                                .foregroundStyle(SeptemPalette.ink)
                                            Text("待复习 \(due)")
                                                .font(SeptemFonts.mono(12))
                                                .foregroundStyle(SeptemPalette.muted)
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

                // Chapters / volumes
                VStack(alignment: .leading, spacing: 10) {
                    SectionLabel("教材册次与章节映射 · 共 \(chapters.count) 册")
                    ForEach(chapters) { ch in
                        PaperCard(padding: 18) {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text("\(ch.grade)\(ch.semester) · \(ch.chapterNo)")
                                        .font(SeptemFonts.mono(12.5, weight: .semibold)).foregroundStyle(col.deep)
                                    Text(ch.title)
                                        .font(SeptemFonts.ui(15.5, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
                                    Spacer()
                                    if let unitId = ch.kpIds.first.flatMap({ app.content.knowledgePoint(id: $0)?.unitId }),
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
                                            Button { app.openKP(kpId, mode: .guide) } label: {
                                                HStack(spacing: 6) {
                                                    MasteryDotsView(level: lvl, color: col.main)
                                                    Text(kp.title).font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.ink)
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

        VStack(alignment: .leading, spacing: 18) {
            HStack {
                SubjectCapsule(title: subject.displayName, subject: col)
                Text("知识图谱").font(SeptemFonts.ui(24, weight: .semibold))
                Spacer()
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
                                Button { selectedKPId = kp.id } label: {
                                    HStack {
                                        Text(kp.title)
                                            .font(SeptemFonts.ui(13, weight: active ? .semibold : .regular))
                                            .foregroundStyle(active ? col.deep : SeptemPalette.ink)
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

                // Right node graph grid
                PaperCard(padding: 20) {
                    VStack(alignment: .leading, spacing: 14) {
                        SectionLabel("先修关系与掌握度节点")
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 168), spacing: 14)], spacing: 14) {
                            ForEach(filtered) { kp in
                                let lvl = app.masteryMap[kp.id]?.level ?? 0
                                let active = kp.id == activeKP?.id
                                Button { selectedKPId = kp.id } label: {
                                    HStack(spacing: 10) {
                                        ProgressRingView(progress: Double(lvl) / 5.0, color: col.main, size: 30, lineWidth: 3.5)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(kp.title).font(SeptemFonts.ui(12.5, weight: .semibold)).foregroundStyle(SeptemPalette.ink).lineLimit(1)
                                            Text(lvl == 0 ? "未学" : (lvl <= 2 ? "薄弱 · \(lvl)/5" : "掌握 \(lvl)/5"))
                                                .font(SeptemFonts.mono(10.5)).foregroundStyle(SeptemPalette.muted)
                                        }
                                        Spacer()
                                    }
                                    .padding(10)
                                    .frame(height: 54)
                                    .background(active ? col.tint : SeptemPalette.paper)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(active ? col.main : SeptemPalette.border, lineWidth: active ? 2 : 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        Spacer()
                    }
                }
            }

            // Bottom detail bar
            if let kp = activeKP {
                let lvl = app.masteryMap[kp.id]?.level ?? 0
                let prereqs = app.content.prerequisites(forKP: kp.id).map(\.title).joined(separator: "、")
                let qCount = app.content.items(forKP: kp.id).count
                PaperCard(padding: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(kp.title).font(SeptemFonts.ui(16, weight: .semibold))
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
}
