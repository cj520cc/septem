import SwiftUI

public struct PaperCard<Content: View>: View {
    public var padding: CGFloat
    public var cornerRadius: CGFloat
    public var background: Color
    public var borderColor: Color
    @ViewBuilder public var content: () -> Content

    public init(
        padding: CGFloat = 20,
        cornerRadius: CGFloat = SeptemRadius.card,
        background: Color = SeptemPalette.panel,
        borderColor: Color = SeptemPalette.border,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.background = background
        self.borderColor = borderColor
        self.content = content
    }

    public var body: some View {
        content()
            .padding(padding)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(borderColor, lineWidth: 1)
            )
    }
}

public struct SubjectPrimaryButtonStyle: ButtonStyle {
    public var subject: SubjectColorSet
    public var compact: Bool

    public init(subject: SubjectColorSet, compact: Bool = false) {
        self.subject = subject
        self.compact = compact
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(SeptemFonts.ui(compact ? 12.5 : 13.5, weight: .semibold))
            .foregroundStyle(SeptemPalette.ink) // Always ink on subject main per v4.0 spec
            .padding(.horizontal, compact ? 12 : 16)
            .frame(height: compact ? 30 : 36)
            .background(subject.main.opacity(configuration.isPressed ? 0.85 : 1.0))
            .clipShape(RoundedRectangle(cornerRadius: SeptemRadius.button, style: .continuous))
    }
}

public struct PaperSecondaryButtonStyle: ButtonStyle {
    public var compact: Bool

    public init(compact: Bool = false) {
        self.compact = compact
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(SeptemFonts.ui(compact ? 12.5 : 13.5, weight: .medium))
            .foregroundStyle(SeptemPalette.ink)
            .padding(.horizontal, compact ? 12 : 14)
            .frame(height: compact ? 30 : 34)
            .background(configuration.isPressed ? SeptemPalette.hover : SeptemPalette.panel)
            .clipShape(RoundedRectangle(cornerRadius: SeptemRadius.button, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: SeptemRadius.button, style: .continuous)
                    .stroke(SeptemPalette.border, lineWidth: 1)
            )
    }
}

public struct ProgressRingView: View {
    public var progress: Double // 0...1
    public var color: Color
    public var size: CGFloat
    public var lineWidth: CGFloat

    public init(progress: Double, color: Color, size: CGFloat = 40, lineWidth: CGFloat = 5) {
        self.progress = min(max(progress, 0), 1)
        self.color = color
        self.size = size
        self.lineWidth = lineWidth
    }

    public var body: some View {
        ZStack {
            Circle()
                .stroke(SeptemPalette.hairline, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(progress))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: size, height: size)
        .accessibilityLabel("掌握进度 \(Int((progress * 100).rounded()))%")
    }
}

public struct MasteryDotsView: View {
    public var level: Int // 0...5
    public var color: Color

    public init(level: Int, color: Color) {
        self.level = min(max(level, 0), 5)
        self.color = color
    }

    public var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<5, id: \.self) { idx in
                Circle()
                    .fill(idx < level ? color : SeptemPalette.border)
                    .frame(width: 6, height: 6)
            }
        }
        .accessibilityLabel("掌握度 \(level)/5")
    }
}

public struct SubjectCapsule: View {
    public var title: String
    public var subject: SubjectColorSet

    public init(title: String, subject: SubjectColorSet) {
        self.title = title
        self.subject = subject
    }

    public var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(subject.main)
                .frame(width: 7, height: 7)
            Text(title)
                .font(SeptemFonts.ui(12, weight: .medium))
                .foregroundStyle(subject.deep)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(subject.tint)
        .clipShape(Capsule())
    }
}

public struct FilterCapsuleButton: View {
    public var title: String
    public var isSelected: Bool
    public var subject: SubjectColorSet
    public var action: () -> Void

    public init(title: String, isSelected: Bool, subject: SubjectColorSet = .forSubject("math"), action: @escaping () -> Void) {
        self.title = title
        self.isSelected = isSelected
        self.subject = subject
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(title)
                .font(SeptemFonts.ui(12.5, weight: isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? subject.deep : SeptemPalette.ink2)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(isSelected ? subject.tint : SeptemPalette.panel)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? subject.main.opacity(0.6) : SeptemPalette.border, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

public struct SegmentedModeBar<T: Hashable>: View {
    public var items: [(T, String)]
    @Binding public var selection: T
    public var subject: SubjectColorSet

    public init(items: [(T, String)], selection: Binding<T>, subject: SubjectColorSet) {
        self.items = items
        self._selection = selection
        self.subject = subject
    }

    public var body: some View {
        HStack(spacing: 3) {
            ForEach(items, id: \.0) { value, label in
                let active = selection == value
                Button {
                    selection = value
                } label: {
                    Text(label)
                        .font(SeptemFonts.ui(13, weight: active ? .semibold : .medium))
                        .foregroundStyle(active ? subject.deep : SeptemPalette.muted)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(active ? subject.tint : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(SeptemPalette.panel2)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(SeptemPalette.border, lineWidth: 1)
        )
    }
}

public struct EmptyStateView: View {
    public var message: String
    public var actionTitle: String?
    public var subject: SubjectColorSet
    public var action: (() -> Void)?

    public init(
        message: String,
        actionTitle: String? = nil,
        subject: SubjectColorSet = .forSubject("physics"),
        action: (() -> Void)? = nil
    ) {
        self.message = message
        self.actionTitle = actionTitle
        self.subject = subject
        self.action = action
    }

    public var body: some View {
        VStack(spacing: 14) {
            Text(message)
                .font(SeptemFonts.ui(14))
                .foregroundStyle(SeptemPalette.muted)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(SubjectPrimaryButtonStyle(subject: subject))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(32)
    }
}

public struct SectionLabel: View {
    public var text: String
    public init(_ text: String) { self.text = text }
    public var body: some View {
        Text(text)
            .font(SeptemFonts.ui(12, weight: .medium))
            .tracking(1.1)
            .foregroundStyle(SeptemPalette.muted)
    }
}
