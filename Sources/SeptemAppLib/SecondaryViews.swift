import SeptemCore
import SeptemDesign
import SeptemEngines
import SwiftUI

// MARK: - WrongAnswersView (matches samples/wrong-answers.html)

public struct WrongAnswersView: View {
    @EnvironmentObject private var app: AppState
    @State private var filter: String = "全部学科"
    @State private var selectedItemId: String?

    public init() {}

    public var body: some View {
        let activeMistakes = app.mistakes.filter { app.content.quizItem(id: $0.itemId) != nil }
        let records = activeMistakes.filter { mk in
            if filter == "待重练" { return mk.masteredAt == nil }
            if filter == "掌握中" { return mk.masteredAt != nil }
            return true
        }
        let activeRecord = records.first { $0.itemId == selectedItemId } ?? records.first
        let pendingCount = activeMistakes.filter { $0.masteredAt == nil }.count

        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("错题本").font(SeptemFonts.ui(28, weight: .semibold))
                    Text("共 \(activeMistakes.count) 道 · 待重练 \(pendingCount) 道")
                        .font(SeptemFonts.mono(13)).foregroundStyle(SeptemPalette.muted)
                }
                Spacer()
                HStack(spacing: 8) {
                    ForEach(["全部学科", "待重练", "掌握中"], id: \.self) { f in
                        FilterCapsuleButton(title: f, isSelected: filter == f, subject: .forSubject("physics")) { filter = f }
                    }
                }
            }

            HStack(alignment: .top, spacing: 18) {
                // Table
                PaperCard(padding: 0) {
                    VStack(spacing: 0) {
                        HStack {
                            Text("学科").frame(width: 72, alignment: .leading)
                            Text("题目").frame(maxWidth: .infinity, alignment: .leading)
                            Text("题型").frame(width: 56, alignment: .leading)
                            Text("错次").frame(width: 48, alignment: .trailing)
                            Text("状态").frame(width: 82, alignment: .trailing)
                        }
                        .font(SeptemFonts.ui(12, weight: .semibold))
                        .foregroundStyle(SeptemPalette.muted)
                        .padding(.horizontal, 16).padding(.vertical, 11)
                        .background(SeptemPalette.panel2)

                        Divider().overlay(SeptemPalette.border)

                        ScrollView {
                            VStack(spacing: 0) {
                                ForEach(records) { mk in
                                    if let q = app.content.quizItem(id: mk.itemId),
                                       let kp = app.content.knowledgePoint(id: q.kpId) {
                                        let col = SubjectColorSet.forSubject(kp.subjectId)
                                        let subName = SubjectID(rawValue: kp.subjectId)?.displayName ?? ""
                                        let selected = mk.itemId == activeRecord?.itemId
                                        Button { selectedItemId = mk.itemId } label: {
                                            HStack {
                                                HStack(spacing: 6) {
                                                    Circle().fill(col.main).frame(width: 7, height: 7)
                                                    Text(subName).font(SeptemFonts.ui(12.5))
                                                }.frame(width: 72, alignment: .leading)
                                                Text(q.stem).font(SeptemFonts.ui(13)).lineLimit(1).frame(maxWidth: .infinity, alignment: .leading)
                                                Text(q.typeLabel).font(SeptemFonts.ui(12)).foregroundStyle(SeptemPalette.muted).frame(width: 56, alignment: .leading)
                                                Text("\(mk.wrongCount)").font(SeptemFonts.mono(13, weight: .semibold)).frame(width: 48, alignment: .trailing)
                                                Text(mk.masteredAt == nil ? "↻ 待重练" : "✓ 掌握中")
                                                    .font(SeptemFonts.ui(12, weight: .medium))
                                                    .foregroundStyle(mk.masteredAt == nil ? SeptemPalette.warning : SeptemPalette.success)
                                                    .frame(width: 82, alignment: .trailing)
                                            }
                                            .foregroundStyle(SeptemPalette.ink)
                                            .padding(.horizontal, 16).frame(height: 48)
                                            .background(selected ? col.tint : Color.clear)
                                            .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)
                                        Divider().overlay(SeptemPalette.hairline)
                                    }
                                }
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity)

                // Detail panel (330pt per DESIGN_SPEC.md)
                if let mk = activeRecord, let q = app.content.quizItem(id: mk.itemId), let kp = app.content.knowledgePoint(id: q.kpId) {
                    let col = SubjectColorSet.forSubject(kp.subjectId)
                    let subName = SubjectID(rawValue: kp.subjectId)?.displayName ?? ""
                    PaperCard(padding: 20) {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack(spacing: 6) {
                                SubjectCapsule(title: "\(subName) · \(kp.title)", subject: col)
                                Text(q.difficultyLabel)
                                    .font(SeptemFonts.mono(10.5, weight: .semibold))
                                    .foregroundStyle(q.difficulty >= 4 ? SeptemPalette.error : SeptemPalette.muted)
                                    .padding(.horizontal, 7).padding(.vertical, 3)
                                    .background(q.difficulty >= 4 ? SeptemPalette.errorTint : SeptemPalette.panel2)
                                    .clipShape(Capsule())
                            }
                            Text(q.provenanceText)
                                .font(SeptemFonts.ui(11.5))
                                .foregroundStyle(q.isRealExamAdapted ? col.deep : SeptemPalette.muted)
                            Text(q.stem).font(SeptemFonts.ui(14.5, weight: .medium)).lineSpacing(4)

                            HStack(spacing: 10) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("我的答案").font(SeptemFonts.ui(11)).foregroundStyle(SeptemPalette.muted)
                                    Text("✕ \(mk.lastAnswer)").font(SeptemFonts.mono(13.5, weight: .semibold)).foregroundStyle(SeptemPalette.error)
                                }
                                .padding(10).frame(maxWidth: .infinity, alignment: .leading)
                                .background(SeptemPalette.errorTint).clipShape(RoundedRectangle(cornerRadius: 8))

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("正确答案").font(SeptemFonts.ui(11)).foregroundStyle(SeptemPalette.muted)
                                    Text("✓ \(q.answer)").font(SeptemFonts.mono(13.5, weight: .semibold)).foregroundStyle(SeptemPalette.success)
                                }
                                .padding(10).frame(maxWidth: .infinity, alignment: .leading)
                                .background(SeptemPalette.successTint).clipShape(RoundedRectangle(cornerRadius: 8))
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                SectionLabel("解析")
                                Text(q.explanation).font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.ink2)
                            }

                            Text(q.pitfall)
                                .font(SeptemFonts.ui(12.5)).foregroundStyle(col.deep)
                                .padding(10).frame(maxWidth: .infinity, alignment: .leading)
                                .background(col.tint).clipShape(RoundedRectangle(cornerRadius: 8))

                            Spacer()
                            HStack(spacing: 8) {
                                Button("重练本题") { app.openKP(kp.id, mode: .practice) }
                                    .buttonStyle(SubjectPrimaryButtonStyle(subject: col, compact: true))
                                Button(mk.masteredAt == nil ? "标记已掌握" : "重新加入待练") {
                                    try? app.userStore.markMistakeMastered(profileId: app.activeProfile.id, itemId: mk.itemId, mastered: mk.masteredAt == nil)
                                    app.reloadUserData()
                                }
                                .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                            }
                        }
                    }
                    .frame(width: 330)
                }
            }
        }
        .padding(32)
    }
}

// MARK: - ReviewView (matches samples/daily-review.html: 2-col queue + all 6 SM-2 buttons)

public struct ReviewView: View {
    @EnvironmentObject private var app: AppState
    @State private var showAnswer: Bool = false
    @State private var showVisualInReview: Bool = true
    @State private var selectedKPId: String?

    public init() {}

    public var body: some View {
        let now = Int64(Date().timeIntervalSince1970)
        let due = app.reviewItems.filter { $0.dueAt <= now && app.content.knowledgePoint(id: $0.kpId) != nil }
        let activeItem = due.first { $0.kpId == selectedKPId } ?? due.first
        let activeIdx = due.firstIndex { $0.kpId == activeItem?.kpId } ?? 0
        let estMins = max(due.count * 3, 0)

        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("今日复习").font(SeptemFonts.ui(28, weight: .semibold))
                    Text("共 \(due.count) 项 · 预计还需 \(estMins) 分钟")
                        .font(SeptemFonts.mono(13)).foregroundStyle(SeptemPalette.muted)
                }
                Spacer()
            }

            if let current = activeItem, let kp = app.content.knowledgePoint(id: current.kpId) {
                let col = SubjectColorSet.forSubject(kp.subjectId)
                let subName = SubjectID(rawValue: kp.subjectId)?.displayName ?? ""
                let guide = app.content.studyResource(forKP: kp.id)

                HStack(alignment: .top, spacing: 20) {
                    // Left 280pt queue
                    PaperCard(padding: 14) {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 4) {
                                SectionLabel("待复习队列 · \(due.count)")
                                ForEach(due) { rev in
                                    if let rkp = app.content.knowledgePoint(id: rev.kpId) {
                                        let rcol = SubjectColorSet.forSubject(rkp.subjectId)
                                        let isSel = rev.kpId == current.kpId
                                        Button {
                                            selectedKPId = rev.kpId
                                            showAnswer = false
                                        } label: {
                                            HStack(spacing: 8) {
                                                Circle().fill(rcol.main).frame(width: 8, height: 8)
                                                VStack(alignment: .leading, spacing: 2) {
                                                    HStack(spacing: 4) {
                                                        Text(rkp.title).font(SeptemFonts.ui(13, weight: isSel ? .semibold : .regular)).foregroundStyle(SeptemPalette.ink).lineLimit(1)
                                                        if app.content.hasVisualLessons(forKP: rkp.id) {
                                                            Text("✦")
                                                                .font(SeptemFonts.ui(10, weight: .bold))
                                                                .foregroundStyle(rcol.deep)
                                                        }
                                                    }
                                                    Text("\(SubjectID(rawValue: rkp.subjectId)?.displayName ?? "") · 卡片 · 3 分钟")
                                                        .font(SeptemFonts.ui(11)).foregroundStyle(SeptemPalette.muted)
                                                }
                                                Spacer()
                                            }
                                            .padding(.horizontal, 10).padding(.vertical, 8)
                                            .background(isSel ? rcol.tint : Color.clear)
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                    }
                    .frame(width: 280)

                    // Right review card
                    let visualLessons = app.content.visualLessons(forKP: kp.id)
                    PaperCard(padding: 24) {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 18) {
                                HStack {
                                    SubjectCapsule(title: "\(subName) · 卡片 · \(kp.code)", subject: col)
                                    Spacer()
                                    Text("第 \(activeIdx + 1) / \(due.count) 项 · EF \(String(format: "%.2f", current.easeFactor))")
                                        .font(SeptemFonts.mono(12)).foregroundStyle(SeptemPalette.muted)
                                }

                                Text(kp.title).font(SeptemFonts.ui(26, weight: .semibold))
                                Text(kp.contentRequirement).font(SeptemFonts.ui(15.5)).foregroundStyle(SeptemPalette.ink2)

                                if showAnswer {
                                    Divider()
                                    if let guide {
                                        Text(guide.payload.formula)
                                            .font(SeptemFonts.mono(14.5, weight: .semibold)).foregroundStyle(col.deep)
                                            .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                                            .background(SeptemPalette.panel2).clipShape(RoundedRectangle(cornerRadius: 10))
                                        Text(guide.payload.summary).font(SeptemFonts.ui(14.5))
                                        if !guide.payload.keyPoints.isEmpty {
                                            VStack(alignment: .leading, spacing: 4) {
                                                SectionLabel("核心要点")
                                                ForEach(guide.payload.keyPoints.prefix(6), id: \.self) { pt in
                                                    Text("• \(pt)").font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.ink)
                                                }
                                            }
                                        }
                                        if let tip = guide.payload.memoryTip, !tip.isEmpty {
                                            Text("口诀：\(tip)").font(SeptemFonts.ui(13, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
                                                .padding(10).frame(maxWidth: .infinity, alignment: .leading).background(SeptemPalette.panel2).clipShape(RoundedRectangle(cornerRadius: 8))
                                        }
                                        Text("易错点：\(guide.payload.pitfall)").font(SeptemFonts.ui(13)).foregroundStyle(col.deep)
                                            .padding(10).frame(maxWidth: .infinity, alignment: .leading).background(col.tint).clipShape(RoundedRectangle(cornerRadius: 8))
                                    } else {
                                        Text("学业要求：\(kp.academicRequirement)").font(SeptemFonts.ui(14.5))
                                    }

                                    if !visualLessons.isEmpty {
                                        HStack {
                                            SectionLabel("视觉回顾 · ✦ \(visualLessons.count) 套图解")
                                            Spacer()
                                            Button(showVisualInReview ? "收起图解" : "展开图解") {
                                                withAnimation(.easeInOut(duration: 0.18)) {
                                                    showVisualInReview.toggle()
                                                }
                                            }
                                            .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                                        }
                                        if showVisualInReview {
                                            VisualLearningDeckView(
                                                kp: kp,
                                                lessons: visualLessons,
                                                resource: guide,
                                                elements: app.content.elements,
                                                subjectColor: col
                                            )
                                            .id(kp.id)
                                        }
                                    }

                                    VStack(alignment: .leading, spacing: 8) {
                                        SectionLabel("这次回想得怎么样？（SM-2 自动调度）")
                                        let ratings = [(0, "完全忘了"), (1, "看到答案才想起"), (2, "答错但觉得很熟"), (3, "答对但很吃力"), (4, "犹豫后答对"), (5, "轻松答对")]
                                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                                            ForEach(ratings, id: \.0) { q, lbl in
                                                let days = SM2Scheduler.previewIntervalDays(previous: current, quality: q)
                                                Button {
                                                    _ = try? app.userStore.recordReviewQuality(profileId: app.activeProfile.id, kpId: kp.id, quality: q)
                                                    showAnswer = false
                                                    selectedKPId = nil
                                                    app.reloadUserData()
                                                    app.showToast("已安排 \(days) 天后再次复习")
                                                } label: {
                                                    VStack(spacing: 2) {
                                                        Text("\(q) · \(lbl)").font(SeptemFonts.ui(12, weight: .medium)).foregroundStyle(SeptemPalette.ink)
                                                        Text("\(days) 天后").font(SeptemFonts.mono(10.5)).foregroundStyle(SeptemPalette.muted)
                                                    }
                                                    .frame(maxWidth: .infinity).padding(.vertical, 8)
                                                    .background(SeptemPalette.paper)
                                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(SeptemPalette.border, lineWidth: 1))
                                                }
                                                .buttonStyle(.plain)
                                            }
                                        }
                                    }
                                } else {
                                    Button("显示答案") { showAnswer = true }
                                        .buttonStyle(SubjectPrimaryButtonStyle(subject: col))
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            } else {
                PaperCard {
                    EmptyStateView(
                        message: "今日没有到期复习任务，去学习新的知识点吧。",
                        actionTitle: "返回首页",
                        subject: .forSubject("geo")
                    ) { app.route = .home }
                }
            }
            Spacer()
        }
        .padding(36)
    }
}

// MARK: - ReportView (matches samples/report.html)

public struct ReportView: View {
    @EnvironmentObject private var app: AppState
    @State private var period: String = "周报"

    public init() {}

    public var body: some View {
        let weakKPs = app.masteryMap.values
            .filter { $0.level <= 2 }
            .sorted { $0.level < $1.level }
            .prefix(4)

        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("学习记录").font(SeptemFonts.ui(28, weight: .semibold))
                        HStack(spacing: 8) {
                            ForEach(["周报", "月报", "学期"], id: \.self) { p in
                                FilterCapsuleButton(title: p, isSelected: period == p, subject: .forSubject("math")) { period = p }
                            }
                        }
                    }
                    Spacer()
                    Button("导出 PDF") {
                        app.exportReportPDFWithPanel(periodLabel: period)
                    }.buttonStyle(SubjectPrimaryButtonStyle(subject: .forSubject("physics")))
                }

                // 4 KPI Cards (real data, zero fake defaults)
                HStack(spacing: 14) {
                    kpiCard("学习时长", String(format: "%.1f 小时", app.totalHours))
                    kpiCard("连续学习", "\(app.streakDays) 天")
                    kpiCard("本周正确率", app.accuracyText)
                    kpiCard("完成题数", "\(app.attempts.count) 题")
                }

                // 7-Subject Mastery Bars
                PaperCard(padding: 22) {
                    VStack(alignment: .leading, spacing: 14) {
                        SectionLabel("七科掌握度 · 0–5 级")
                        ForEach(SubjectID.allCases) { subj in
                            let avg = app.subjectAverageMastery(subj.rawValue)
                            let col = SubjectColorSet.forSubject(subj.rawValue)
                            HStack(spacing: 14) {
                                Text(subj.displayName).font(SeptemFonts.ui(13.5, weight: .medium)).frame(width: 44, alignment: .leading)
                                GeometryReader { g in
                                    ZStack(alignment: .leading) {
                                        Capsule().fill(SeptemPalette.hairline)
                                        Capsule().fill(col.main).frame(width: g.size.width * CGFloat(avg / 5.0))
                                    }
                                }
                                .frame(height: 12)
                                Text(String(format: "%.1f", avg))
                                    .font(SeptemFonts.mono(13, weight: .semibold)).frame(width: 34, alignment: .trailing)
                            }
                        }
                    }
                }

                // Accuracy trend line chart (real daily accuracy from app.attempts)
                PaperCard(padding: 22) {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel("正确率趋势（近 7 天真实作答）")
                        if app.attempts.isEmpty {
                            Text("完成练习后自动绘制近 7 天真实正确率趋势")
                                .font(SeptemFonts.ui(13.5))
                                .foregroundStyle(SeptemPalette.muted)
                                .frame(maxWidth: .infinity, minHeight: 90, alignment: .center)
                                .background(SeptemPalette.paper)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        } else {
                            let dailyStats = last7DaysAccuracy()
                            Canvas { ctx, size in
                                let ox: CGFloat = 28, oy: CGFloat = 18
                                let w = size.width - 56, h = size.height - 46
                                for g in [0.0, 50.0, 100.0] {
                                    let y = oy + h - CGFloat(g / 100.0) * h
                                    var line = Path()
                                    line.move(to: CGPoint(x: ox, y: y))
                                    line.addLine(to: CGPoint(x: ox + w, y: y))
                                    ctx.stroke(line, with: .color(SeptemPalette.hairline), lineWidth: 1)
                                }
                                let mathCol = SubjectColorSet.forSubject("math")
                                var path = Path()
                                var hasMoved = false
                                for (i, entry) in dailyStats.enumerated() {
                                    let x = ox + CGFloat(i) / CGFloat(max(dailyStats.count - 1, 1)) * w
                                    ctx.draw(Text(entry.label).font(SeptemFonts.mono(9.5)).foregroundStyle(SeptemPalette.muted), at: CGPoint(x: x, y: oy + h + 16))
                                    guard let pct = entry.pct else { continue }
                                    let y = oy + h - CGFloat(min(max(pct, 0), 100) / 100.0) * h
                                    if !hasMoved { path.move(to: CGPoint(x: x, y: y)); hasMoved = true }
                                    else { path.addLine(to: CGPoint(x: x, y: y)) }
                                }
                                ctx.stroke(path, with: .color(mathCol.deep), lineWidth: 2.2)
                                for (i, entry) in dailyStats.enumerated() {
                                    guard let pct = entry.pct else { continue }
                                    let x = ox + CGFloat(i) / CGFloat(max(dailyStats.count - 1, 1)) * w
                                    let y = oy + h - CGFloat(min(max(pct, 0), 100) / 100.0) * h
                                    ctx.fill(Path(ellipseIn: CGRect(x: x - 4, y: y - 4, width: 8, height: 8)), with: .color(mathCol.main))
                                    ctx.draw(Text("\(Int(pct.rounded()))%").font(SeptemFonts.mono(9.5)).foregroundStyle(SeptemPalette.muted), at: CGPoint(x: x, y: y - 12))
                                }
                            }
                            .frame(height: 148)
                        }
                    }
                }

                // Visual Learning Coverage across all 7 subjects
                let totalVisualLessons = app.content.visualLessons.count
                let totalPilotKPs = Set(app.content.visualLessons.map(\.kpId)).count
                PaperCard(padding: 22) {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel("可视化学习覆盖（7 科 · \(totalPilotKPs) 试点 KP · \(totalVisualLessons) 套图解）")
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 12)], spacing: 12) {
                            ForEach(SubjectID.allCases) { subj in
                                let col = SubjectColorSet.forSubject(subj.rawValue)
                                let lessons = app.content.visualLessons.filter { $0.subjectId == subj.rawValue }
                                let pilotKPIds = Array(Set(lessons.map(\.kpId))).sorted()
                                let masteredCount = pilotKPIds.filter { (app.masteryMap[$0]?.level ?? 0) >= 3 }.count
                                HStack(spacing: 10) {
                                    Circle().fill(col.main).frame(width: 9, height: 9)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("\(subj.displayName) · ✦ \(lessons.count) 套图解")
                                            .font(SeptemFonts.ui(13.5, weight: .semibold))
                                            .foregroundStyle(SeptemPalette.ink)
                                        Text("试点掌握 \(masteredCount)/\(pilotKPIds.count)")
                                            .font(SeptemFonts.mono(11.5))
                                            .foregroundStyle(SeptemPalette.muted)
                                    }
                                    Spacer()
                                    if let firstKP = pilotKPIds.first {
                                        Button("进入图解") {
                                            app.openKP(firstKP, mode: .guide)
                                        }
                                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                                    }
                                }
                                .padding(12)
                                .background(SeptemPalette.paper)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(SeptemPalette.border, lineWidth: 1))
                            }
                        }
                    }
                }

                // Weak Knowledge Points Top 4
                PaperCard(padding: 22) {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel("薄弱知识点 Top 4")
                        ForEach(Array(weakKPs), id: \.kpId) { m in
                            if let kp = app.content.knowledgePoint(id: m.kpId),
                               let sub = SubjectID(rawValue: kp.subjectId) {
                                let col = SubjectColorSet.forSubject(sub.rawValue)
                                HStack {
                                    Circle().fill(col.main).frame(width: 8, height: 8)
                                    Text("\(sub.displayName) · \(kp.title)").font(SeptemFonts.ui(14))
                                    Spacer()
                                    Text("\(m.level)/5").font(SeptemFonts.mono(13, weight: .semibold)).foregroundStyle(SeptemPalette.muted)
                                    Button("去巩固") { app.openKP(kp.id, mode: .guide) }
                                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                }
            }
            .padding(36)
        }
    }

    private func last7DaysAccuracy() -> [(label: String, pct: Double?)] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let fmt = DateFormatter()
        fmt.dateFormat = "M/d"
        var grouped: [Date: (total: Int, correct: Int)] = [:]
        for att in app.attempts {
            let day = cal.startOfDay(for: Date(timeIntervalSince1970: TimeInterval(att.createdAt)))
            var cur = grouped[day] ?? (0, 0)
            cur.total += 1
            if att.correct { cur.correct += 1 }
            grouped[day] = cur
        }
        return (0..<7).reversed().map { offset in
            let d = cal.date(byAdding: .day, value: -offset, to: today) ?? today
            let lbl = fmt.string(from: d)
            if let stat = grouped[d], stat.total > 0 {
                return (lbl, Double(stat.correct) / Double(stat.total) * 100.0)
            }
            return (lbl, nil)
        }
    }

    private func kpiCard(_ label: String, _ val: String) -> some View {
        PaperCard(padding: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text(label).font(SeptemFonts.ui(12)).foregroundStyle(SeptemPalette.muted)
                Text(val).font(SeptemFonts.mono(22, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - ProjectsView (matches samples/project.html: calculator + 4-dim rubric + Export PDF)

public struct ProjectsView: View {
    @EnvironmentObject private var app: AppState
    @State private var selectedIdx: Int = 0
    @State private var noteText: String = "1 m³ = 1000 L，所以 0.6 m³ 就是 600 L。菜园每天大约用多少水，还要自己测一测。"
    @State private var roofArea: Double = 20.0
    @State private var rainMm: Double = 30.0
    @State private var rubricScores: [Int] = [4, 5, 3, 3]

    public init() {}

    public var body: some View {
        let projects = app.content.projects
        let proj = projects.indices.contains(selectedIdx) ? projects[selectedIdx] : projects.first

        HStack(alignment: .top, spacing: 18) {
            PaperCard(padding: 14) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        SectionLabel("跨学科主题项目 · \(projects.count)")
                        ForEach(Array(projects.enumerated()), id: \.offset) { idx, p in
                            let active = idx == selectedIdx
                            Button {
                                selectedIdx = idx
                                noteText = app.projectProgressMap[p.id]?.note ?? ""
                            } label: {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(p.title).font(SeptemFonts.ui(13, weight: active ? .semibold : .regular)).foregroundStyle(SeptemPalette.ink)
                                    Text("\(p.grade)\(p.semester)").font(SeptemFonts.ui(11)).foregroundStyle(SeptemPalette.muted)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(10)
                                .background(active ? SeptemPalette.panel2 : Color.clear)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .frame(width: 240)

            if let proj {
                let doneSet = Set(app.projectProgressMap[proj.id]?.completedTasks ?? [])
                let accent = SubjectColorSet.forSubject(proj.subjectIds.first ?? "geo")
                ScrollView {
                    PaperCard(padding: 24) {
                        VStack(alignment: .leading, spacing: 16) {
                            HStack(spacing: 8) {
                                ForEach(proj.subjectIds, id: \.self) { sid in
                                    SubjectCapsule(title: SubjectID(rawValue: sid)?.displayName ?? sid, subject: .forSubject(sid))
                                }
                                Spacer()
                                Text("进度 \(doneSet.count) / \(proj.tasks.count)")
                                    .font(SeptemFonts.mono(12.5, weight: .semibold)).foregroundStyle(SeptemPalette.muted)
                                Button("导出成果 PDF") {
                                    app.exportReportPDFWithPanel(periodLabel: proj.title)
                                }.buttonStyle(PaperSecondaryButtonStyle(compact: true))
                            }
                            Text(proj.title).font(SeptemFonts.ui(24, weight: .semibold))
                            Text("驱动问题：\(proj.drivingQuestion)")
                                .font(SeptemFonts.ui(15)).foregroundStyle(SeptemPalette.ink2)
                                .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                                .background(SeptemPalette.paper).clipShape(RoundedRectangle(cornerRadius: 10))

                            Divider()
                            SectionLabel("任务分解")
                            ForEach(Array(proj.tasks.enumerated()), id: \.offset) { idx, t in
                                let done = doneSet.contains(idx)
                                Button {
                                    var next = doneSet
                                    if done { next.remove(idx) } else { next.insert(idx) }
                                    let p = ProjectProgress(projectId: proj.id, completedTasks: Array(next).sorted(), note: noteText, updatedAt: Int64(Date().timeIntervalSince1970))
                                    try? app.userStore.saveProjectProgress(profileId: app.activeProfile.id, progress: p)
                                    app.reloadUserData()
                                } label: {
                                    HStack(spacing: 10) {
                                        Text(done ? "✓" : "○")
                                            .font(SeptemFonts.mono(14, weight: .bold))
                                            .foregroundStyle(done ? SeptemPalette.success : SeptemPalette.muted)
                                        Text(t).font(SeptemFonts.ui(14)).strikethrough(done).foregroundStyle(done ? SeptemPalette.muted : SeptemPalette.ink)
                                        Spacer()
                                        Text(done ? "已完成" : "待完成").font(SeptemFonts.ui(11.5)).foregroundStyle(done ? SeptemPalette.success : SeptemPalette.muted)
                                    }
                                    .padding(8).background(done ? SeptemPalette.successTint : Color.clear).clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                                .buttonStyle(.plain)
                            }

                            if proj.id == "proj.rainwater" {
                                Divider()
                                let vol = (roofArea * rainMm) / 1000.0
                                let liters = vol * 1000.0
                                VStack(alignment: .leading, spacing: 8) {
                                    SectionLabel("集水量计算器 · V = S × h")
                                    HStack(spacing: 24) {
                                        VStack(alignment: .leading) {
                                            Text(String(format: "屋顶面积 S = %.0f m²", roofArea)).font(SeptemFonts.mono(12.5))
                                            Slider(value: $roofArea, in: 10...100, step: 5).frame(width: 170)
                                        }
                                        VStack(alignment: .leading) {
                                            Text(String(format: "降水深度 h = %.0f mm", rainMm)).font(SeptemFonts.mono(12.5))
                                            Slider(value: $rainMm, in: 5...100, step: 5).frame(width: 170)
                                        }
                                        Spacer()
                                        Text(String(format: "%.2f m³ = %.0f L", vol, liters))
                                            .font(SeptemFonts.mono(18, weight: .bold)).foregroundStyle(accent.deep)
                                    }
                                }
                                .padding(14).background(accent.tint).clipShape(RoundedRectangle(cornerRadius: 10))
                            }

                            Divider()
                            SectionLabel("素养自评（由你自己打分，不会自动评分）")
                            HStack(spacing: 20) {
                                ForEach(Array(proj.rubric.enumerated()), id: \.offset) { idx, label in
                                    let val = idx < rubricScores.count ? rubricScores[idx] : 3
                                    HStack(spacing: 6) {
                                        Text(label).font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.ink2)
                                        ForEach(1...5, id: \.self) { s in
                                            Circle()
                                                .fill(s <= val ? accent.main : SeptemPalette.border)
                                                .frame(width: 8, height: 8)
                                                .onTapGesture {
                                                    if idx < rubricScores.count { rubricScores[idx] = s }
                                                }
                                        }
                                    }
                                }
                            }

                            Divider()
                            SectionLabel("我的记录")
                            TextEditor(text: $noteText)
                                .font(SeptemFonts.ui(13.5))
                                .frame(height: 84).padding(6)
                                .background(SeptemPalette.paper).clipShape(RoundedRectangle(cornerRadius: 8))
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(SeptemPalette.border, lineWidth: 1))
                            Button("保存记录") {
                                let p = ProjectProgress(projectId: proj.id, completedTasks: Array(doneSet).sorted(), note: noteText, updatedAt: Int64(Date().timeIntervalSince1970))
                                try? app.userStore.saveProjectProgress(profileId: app.activeProfile.id, progress: p)
                                app.reloadUserData()
                                app.showToast("✓ 项目记录已保存")
                            }.buttonStyle(SubjectPrimaryButtonStyle(subject: accent))
                        }
                    }
                }
            }
        }
        .padding(32)
    }
}
