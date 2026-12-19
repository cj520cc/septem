import SwiftUI

/// Native Canvas rendering of the Septem 7-dot orbital emblem from septem-icon.svg.
public struct SeptemIconView: View {
    public var size: CGFloat = 32
    public var showShadow: Bool = false

    public init(size: CGFloat = 32, showShadow: Bool = false) {
        self.size = size
        self.showShadow = showShadow
    }

    public var body: some View {
        Canvas { ctx, canvasSize in
            let s = min(canvasSize.width, canvasSize.height)
            let scale = s / 512.0
            func p(_ v: CGFloat) -> CGFloat { v * scale }

            // Rounded square background (#FFFFFF -> #EDE9E0)
            let rect = CGRect(x: p(16), y: p(16), width: p(480), height: p(480))
            let bgPath = Path(roundedRect: rect, cornerRadius: p(108))
            ctx.fill(
                bgPath,
                with: .linearGradient(
                    Gradient(colors: [.white, Color(hex: "#EDE9E0")]),
                    startPoint: CGPoint(x: p(256), y: p(16)),
                    endPoint: CGPoint(x: p(256), y: p(496))
                )
            )
            ctx.stroke(bgPath, with: .color(Color(hex: "#E8E4DC").opacity(0.8)), lineWidth: max(0.5, p(2)))

            // Orbit ring (omitted at <=16pt per spec)
            if size > 18 {
                let orbit = Path(ellipseIn: CGRect(x: p(106), y: p(106), width: p(300), height: p(300)))
                ctx.stroke(orbit, with: .color(SeptemPalette.orbitLine), lineWidth: max(0.75, p(2)))
            }

            // 7 subject circles clockwise from top: 语文 -> 物理 -> 历史 -> 地理 -> 英语 -> 数学 -> 化学
            let dots: [(CGFloat, CGFloat, String)] = [
                (256, 106, "#D98590"), // 语文
                (373, 162, "#E39B66"), // 物理
                (402, 289, "#D6B15E"), // 历史
                (321, 391, "#7DB591"), // 地理
                (191, 391, "#5FB2BA"), // 英语
                (110, 289, "#6F94D9"), // 数学
                (139, 162, "#A38CD6"), // 化学
            ]

            var dotLayer = ctx
            dotLayer.blendMode = .multiply
            dotLayer.opacity = 0.95
            for (cx, cy, hex) in dots {
                let r: CGFloat = 70
                let circle = Path(ellipseIn: CGRect(x: p(cx - r), y: p(cy - r), width: p(r * 2), height: p(r * 2)))
                dotLayer.fill(circle, with: .color(Color(hex: hex)))
            }

            // Center ink dot
            let cr: CGFloat = 20
            let centerDot = Path(ellipseIn: CGRect(x: p(256 - cr), y: p(256 - cr), width: p(cr * 2), height: p(cr * 2)))
            ctx.fill(centerDot, with: .color(SeptemPalette.ink))
        }
        .frame(width: size, height: size)
        .shadow(color: showShadow ? Color(hex: "#3C3426").opacity(0.20) : .clear, radius: showShadow ? 14 : 0, x: 0, y: showShadow ? 8 : 0)
        .accessibilityLabel("SEPTEM 图标")
    }
}
