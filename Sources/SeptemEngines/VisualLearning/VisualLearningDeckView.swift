import SwiftUI
import SeptemCore
import SeptemDesign

public struct VisualLearningDeckView: View {
    public let kp: KnowledgePoint
    public let lessons: [VisualLesson]
    public let resource: StudyResource?
    public let elements: [ChemElement]
    public let subjectColor: SubjectColorSet

    @State private var selectedIndex: Int = 0
    @State private var selectedCheckOption: String? = nil
    @State private var showCheckFeedback: Bool = false

    public init(
        kp: KnowledgePoint,
        lessons: [VisualLesson],
        resource: StudyResource? = nil,
        elements: [ChemElement] = [],
        subjectColor: SubjectColorSet,
        initialIndex: Int = 0
    ) {
        self.kp = kp
        self.lessons = lessons
        self.resource = resource
        self.elements = elements
        self.subjectColor = subjectColor
        self._selectedIndex = State(initialValue: min(max(initialIndex, 0), max(lessons.count - 1, 0)))
    }

    private var activeLesson: VisualLesson? {
        guard !lessons.isEmpty else { return nil }
        return lessons[min(max(selectedIndex, 0), lessons.count - 1)]
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let lesson = activeLesson {
                // Header & mode switcher
                HStack(alignment: .center, spacing: 10) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(subjectColor.deep)
                    Text("可视化图解学习")
                        .font(SeptemFonts.ui(13, weight: .semibold))
                        .foregroundStyle(SeptemPalette.ink)
                    if lessons.count > 1 {
                        Text("共 \(lessons.count) 种视觉视角")
                            .font(SeptemFonts.ui(11.5))
                            .foregroundStyle(SeptemPalette.muted)
                    }
                    Spacer()
                    Text(lesson.kind.displayName)
                        .font(SeptemFonts.ui(11.5, weight: .semibold))
                        .foregroundStyle(subjectColor.deep)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3)
                        .background(subjectColor.tint)
                        .clipShape(Capsule())
                }

                if lessons.count > 1 {
                    HStack(spacing: 8) {
                        ForEach(Array(lessons.enumerated()), id: \.element.id) { idx, item in
                            let active = idx == selectedIndex
                            Button {
                                selectedIndex = idx
                                selectedCheckOption = nil
                                showCheckFeedback = false
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: item.kind.symbolName)
                                        .font(.system(size: 11.5, weight: .medium))
                                    Text("\(item.kind.shortLabel) · \(shortTitle(item.title))")
                                        .font(SeptemFonts.ui(12, weight: active ? .semibold : .medium))
                                        .lineLimit(1)
                                }
                                .foregroundStyle(active ? SeptemPalette.ink : SeptemPalette.ink2)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(active ? subjectColor.main.opacity(0.28) : SeptemPalette.panel2)
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule()
                                        .stroke(active ? subjectColor.main : SeptemPalette.border, lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                        Spacer()
                    }
                }

                // Active visual card
                PaperCard(padding: 18, cornerRadius: 16, background: SeptemPalette.panel, borderColor: subjectColor.main.opacity(0.35)) {
                    VStack(alignment: .leading, spacing: 14) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(lesson.title)
                                .font(SeptemFonts.ui(17, weight: .semibold))
                                .foregroundStyle(SeptemPalette.ink)
                            Text(lesson.subtitle)
                                .font(SeptemFonts.ui(13))
                                .foregroundStyle(SeptemPalette.muted)
                        }

                        visualBody(for: lesson)
                            .id(lesson.id)

                        // Summary & source disclaimer
                        HStack(alignment: .top, spacing: 10) {
                            Text(lesson.summary)
                                .font(SeptemFonts.ui(12.5))
                                .foregroundStyle(SeptemPalette.ink2)
                                .lineSpacing(3)
                            Spacer(minLength: 8)
                            Label(lesson.sourceNote, systemImage: "info.circle")
                                .font(SeptemFonts.ui(10.5))
                                .foregroundStyle(SeptemPalette.muted)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(SeptemPalette.panel2)
                                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                                .lineLimit(2)
                                .frame(maxWidth: 300, alignment: .trailing)
                        }
                    }
                }

                if let check = lesson.check {
                    inlineCheckCard(check)
                }
            } else if let resource {
                // Graceful fallback infographic synthesized from StudyResource
                synthesizedFallbackView(resource)
            }
        }
    }

    @ViewBuilder
    private func visualBody(for lesson: VisualLesson) -> some View {
        switch lesson.kind {
        case .mindMap:
            MindMapView(payload: lesson.payload, subjectColor: subjectColor)
        case .conceptMap:
            ConceptMapView(payload: lesson.payload, subjectColor: subjectColor)
        case .annotatedIllustration:
            AnnotatedIllustrationView(payload: lesson.payload, subjectColor: subjectColor)
        case .processDiagram:
            ProcessDiagramView(payload: lesson.payload, subjectColor: subjectColor)
        case .timeline:
            VisualTimelineView(payload: lesson.payload, subjectColor: subjectColor)
        case .comparison:
            ComparisonVisualView(payload: lesson.payload, subjectColor: subjectColor)
        case .infographic:
            InfographicView(payload: lesson.payload, subjectColor: subjectColor)
        case .animatedLearning:
            AnimatedLearningView(payload: lesson.payload, subjectColor: subjectColor)
        case .interactiveDiagram:
            InteractiveDiagramView(payload: lesson.payload, elements: elements, subjectColor: subjectColor)
        }
    }

    private func inlineCheckCard(_ check: VisualCheckQuestion) -> some View {
        PaperCard(padding: 14, cornerRadius: 12, background: SeptemPalette.paper, borderColor: SeptemPalette.border) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.seal")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(subjectColor.deep)
                    Text("随图小测")
                        .font(SeptemFonts.ui(12, weight: .semibold))
                        .foregroundStyle(subjectColor.deep)
                    Spacer()
                    if showCheckFeedback {
                        Button("重做") {
                            selectedCheckOption = nil
                            showCheckFeedback = false
                        }
                        .font(SeptemFonts.ui(11.5))
                        .foregroundStyle(SeptemPalette.muted)
                        .buttonStyle(.plain)
                    }
                }

                Text(check.prompt)
                    .font(SeptemFonts.ui(13, weight: .medium))
                    .foregroundStyle(SeptemPalette.ink)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    ForEach(check.options, id: \.self) { opt in
                        let isSelected = selectedCheckOption == opt
                        let isAnswer = opt == check.answer
                        let bg: Color = {
                            if !showCheckFeedback {
                                return isSelected ? subjectColor.tint : SeptemPalette.panel
                            }
                            if isAnswer { return SeptemPalette.successTint }
                            if isSelected && !isAnswer { return SeptemPalette.errorTint }
                            return SeptemPalette.panel
                        }()
                        let border: Color = {
                            if !showCheckFeedback {
                                return isSelected ? subjectColor.main : SeptemPalette.border
                            }
                            if isAnswer { return SeptemPalette.success }
                            if isSelected && !isAnswer { return SeptemPalette.error }
                            return SeptemPalette.border
                        }()
                        Button {
                            selectedCheckOption = opt
                            showCheckFeedback = true
                        } label: {
                            HStack(spacing: 6) {
                                Text(opt)
                                    .font(SeptemFonts.ui(12.5))
                                    .foregroundStyle(SeptemPalette.ink)
                                    .multilineTextAlignment(.leading)
                                Spacer()
                                if showCheckFeedback && isAnswer {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(SeptemPalette.success)
                                } else if showCheckFeedback && isSelected && !isAnswer {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(SeptemPalette.error)
                                }
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(bg)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(border, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                if showCheckFeedback {
                    let correct = selectedCheckOption == check.answer
                    HStack(alignment: .top, spacing: 6) {
                        Text(correct ? "回答正确" : "再看一眼图解")
                            .font(SeptemFonts.ui(12, weight: .semibold))
                            .foregroundStyle(correct ? SeptemPalette.success : SeptemPalette.error)
                        Text(check.explanation)
                            .font(SeptemFonts.ui(12))
                            .foregroundStyle(SeptemPalette.ink2)
                            .lineSpacing(3)
                    }
                    .padding(.top, 2)
                }
            }
        }
    }

    private func synthesizedFallbackView(_ res: StudyResource) -> some View {
        let blocks = res.payload.keyPoints.enumerated().map { idx, pt in
            InfographicBlock(title: "要点 \(idx + 1)", metric: "0\(idx + 1)", detail: pt, tag: idx == 0 ? "核心" : nil)
        }
        let payload = VisualPayload(
            headline: res.payload.formula.isEmpty ? kp.title : res.payload.formula,
            blocks: blocks,
            footerNote: res.payload.memoryTip ?? res.payload.summary
        )
        return PaperCard(padding: 18, cornerRadius: 16, background: SeptemPalette.panel, borderColor: subjectColor.main.opacity(0.3)) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("要点信息图（自动生成）", systemImage: "square.grid.2x2")
                        .font(SeptemFonts.ui(13, weight: .semibold))
                        .foregroundStyle(subjectColor.deep)
                    Spacer()
                    Text("结构化速览")
                        .font(SeptemFonts.ui(11))
                        .foregroundStyle(SeptemPalette.muted)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(SeptemPalette.panel2)
                        .clipShape(Capsule())
                }
                InfographicView(payload: payload, subjectColor: subjectColor)
            }
        }
    }

    private func shortTitle(_ full: String) -> String {
        if full.count <= 10 { return full }
        return String(full.prefix(9)) + "…"
    }
}
