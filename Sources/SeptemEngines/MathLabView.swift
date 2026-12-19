import SeptemCore
import SeptemDesign
import SwiftUI

public struct MathLabView: View {
    public enum MathTab: String, CaseIterable, Hashable {
        case function = "函数画板"
        case geometry = "动态几何"
        case probability = "概率模拟"
    }

    // Function plotter defaults match samples/math-board.html: y = -0.5(x - 1)^2 + 4
    @State private var tab: MathTab = .function
    @State private var a: Double = -0.5
    @State private var h: Double = 1.0
    @State private var k: Double = 4.0
    @State private var isQuadratic: Bool = true
    public var onSaveRecord: ((String, String) -> Void)?
    public var onEnterPractice: (() -> Void)?

    // Geometry triangle vertices in normalized space [0...1]
    @State private var pA: CGPoint = CGPoint(x: 0.50, y: 0.20)
    @State private var pB: CGPoint = CGPoint(x: 0.24, y: 0.78)
    @State private var pC: CGPoint = CGPoint(x: 0.78, y: 0.75)

    // Probability simulation
    @State private var trials: Int = 0
    @State private var heads: Int = 0

    private let math = SubjectColorSet.forSubject("math")

    public init(onSaveRecord: ((String, String) -> Void)? = nil, onEnterPractice: (() -> Void)? = nil) {
        self.onSaveRecord = onSaveRecord
        self.onEnterPractice = onEnterPractice
    }

    public var body: some View {
        VStack(spacing: 16) {
            HStack {
                SegmentedModeBar(items: MathTab.allCases.map { ($0, $0.rawValue) }, selection: $tab, subject: math)
                Spacer()
            }
            switch tab {
            case .function: functionPlotter
            case .geometry: geometryCanvas
            case .probability: probabilitySim
            }
        }
    }

    private var functionPlotter: some View {
        let stdB = -2 * a * h
        let stdC = a * h * h + k
        let yInt = isQuadratic ? stdC : k
        let xInts = isQuadratic ? MathSolvers.quadraticRoots(a: a, b: stdB, c: stdC) : (abs(h) > 1e-6 ? [-k / h] : [])

        return VStack(spacing: 16) {
            HStack(alignment: .top, spacing: 20) {
                Canvas { ctx, size in
                    let cx = size.width / 2
                    let cy = size.height / 2 + 24
                    let step: CGFloat = 34
                    // Grid
                    for i in -12...12 {
                        let x = cx + CGFloat(i) * step
                        let y = cy + CGFloat(i) * step
                        var gv = Path(); gv.move(to: CGPoint(x: x, y: 0)); gv.addLine(to: CGPoint(x: x, y: size.height))
                        var gh = Path(); gh.move(to: CGPoint(x: 0, y: y)); gh.addLine(to: CGPoint(x: size.width, y: y))
                        ctx.stroke(gv, with: .color(SeptemPalette.hairline), lineWidth: 1)
                        ctx.stroke(gh, with: .color(SeptemPalette.hairline), lineWidth: 1)
                    }
                    // Axes
                    var ax = Path(); ax.move(to: CGPoint(x: 0, y: cy)); ax.addLine(to: CGPoint(x: size.width, y: cy))
                    var ay = Path(); ay.move(to: CGPoint(x: cx, y: 0)); ay.addLine(to: CGPoint(x: cx, y: size.height))
                    ctx.stroke(ax, with: .color(SeptemPalette.ink.opacity(0.45)), lineWidth: 1.5)
                    ctx.stroke(ay, with: .color(SeptemPalette.ink.opacity(0.45)), lineWidth: 1.5)

                    // Tick labels
                    for i in stride(from: -6, through: 6, by: 2) where i != 0 {
                        ctx.draw(Text("\(i)").font(SeptemFonts.mono(9.5)).foregroundStyle(SeptemPalette.muted), at: CGPoint(x: cx + CGFloat(i) * step, y: cy + 12))
                    }

                    // Symmetry axis for quadratic
                    if isQuadratic {
                        let sx = cx + CGFloat(h) * step
                        var sym = Path(); sym.move(to: CGPoint(x: sx, y: 12)); sym.addLine(to: CGPoint(x: sx, y: size.height - 12))
                        ctx.stroke(sym, with: .color(math.main.opacity(0.7)), style: StrokeStyle(lineWidth: 1.2, dash: [5, 4]))
                    }

                    // Curve
                    var curve = Path()
                    var started = false
                    for px in stride(from: 0.0, through: Double(size.width), by: 2.0) {
                        let x = (px - Double(cx)) / Double(step)
                        let y = isQuadratic ? (a * (x - h) * (x - h) + k) : (h * x + k)
                        let py = Double(cy) - y * Double(step)
                        if py > -120 && py < Double(size.height) + 120 {
                            if !started { curve.move(to: CGPoint(x: px, y: py)); started = true }
                            else { curve.addLine(to: CGPoint(x: px, y: py)) }
                        }
                    }
                    ctx.stroke(curve, with: .color(math.deep), lineWidth: 2.5)

                    // Vertex dot
                    if isQuadratic {
                        let vx = cx + CGFloat(h) * step, vy = cy - CGFloat(k) * step
                        ctx.fill(Path(ellipseIn: CGRect(x: vx - 6, y: vy - 6, width: 12, height: 12)), with: .color(math.main))
                        ctx.stroke(Path(ellipseIn: CGRect(x: vx - 6, y: vy - 6, width: 12, height: 12)), with: .color(.white), lineWidth: 2)
                    }

                    // Y-intercept dot
                    let iy = cy - CGFloat(yInt) * step
                    ctx.fill(Path(ellipseIn: CGRect(x: cx - 4.5, y: iy - 4.5, width: 9, height: 9)), with: .color(SeptemPalette.ink))

                    // X-intercept dots
                    for root in xInts {
                        let rx = cx + CGFloat(root) * step
                        ctx.fill(Path(ellipseIn: CGRect(x: rx - 4.5, y: cy - 4.5, width: 9, height: 9)), with: .color(SeptemPalette.error))
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 390)
                .background(SeptemPalette.panel)
                .clipShape(RoundedRectangle(cornerRadius: SeptemRadius.card, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: SeptemRadius.card, style: .continuous).stroke(SeptemPalette.border, lineWidth: 1))

                VStack(spacing: 16) {
                    PaperCard(padding: 18) {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionLabel(isQuadratic ? "函数 · y = a(x − h)² + k" : "函数 · y = kx + b")
                            Toggle("二次函数顶点式", isOn: $isQuadratic).font(SeptemFonts.ui(13))
                            if isQuadratic {
                                slider("a", $a, -2.5...2.5)
                                slider("h", $h, -5...5)
                                slider("k", $k, -5...5)
                            } else {
                                slider("斜率 k", $h, -5...5)
                                slider("截距 b", $k, -5...5)
                            }
                        }
                    }
                    PaperCard(padding: 18, background: SeptemPalette.panel2, borderColor: SeptemPalette.border) {
                        VStack(alignment: .leading, spacing: 8) {
                            SectionLabel("读数")
                            Text(isQuadratic
                                 ? String(format: "y = %.1f(x − %.1f)² + %.1f", a, h, k)
                                 : String(format: "y = %.1fx + %.1f", h, k))
                                .font(SeptemFonts.mono(13, weight: .semibold)).foregroundStyle(math.deep)
                            if isQuadratic {
                                row("开口方向", a > 0 ? "向上" : (a < 0 ? "向下" : "退化为直线"))
                                row("顶点", String(format: "(%.1f, %.1f)", h, k))
                                row("对称轴", String(format: "x = %.1f", h))
                            }
                            row("与 y 轴交点", String(format: "(0, %.1f)", yInt))
                            row("与 x 轴交点", xInts.isEmpty ? "无实根" : xInts.map { String(format: "%.2f", $0) }.joined(separator: ", "))
                        }
                    }
                }
                .frame(width: 280)
            }

            HStack(spacing: 10) {
                Button("重置") { a = -0.5; h = 1.0; k = 4.0; isQuadratic = true }
                    .buttonStyle(PaperSecondaryButtonStyle())
                Button("保存为实验记录") {
                    onSaveRecord?(isQuadratic ? "a=\(String(format: "%.1f", a)), h=\(String(format: "%.1f", h)), k=\(String(format: "%.1f", k))" : "k=\(String(format: "%.1f", h)), b=\(String(format: "%.1f", k))", "y轴交点 (0, \(String(format: "%.1f", yInt)))")
                }.buttonStyle(PaperSecondaryButtonStyle())
                Spacer()
                if let onEnterPractice {
                    Button("进入练习", action: onEnterPractice)
                        .buttonStyle(SubjectPrimaryButtonStyle(subject: math))
                }
            }
        }
    }

    private var geometryCanvas: some View {
        let angles = MathSolvers.triangleAngles(a: (pA.x, pA.y), b: (pB.x, pB.y), c: (pC.x, pC.y))
        return HStack(alignment: .top, spacing: 20) {
            GeometryReader { geo in
                let w = geo.size.width, h = geo.size.height
                ZStack {
                    Canvas { ctx, size in
                        let aPt = CGPoint(x: pA.x * size.width, y: pA.y * size.height)
                        let bPt = CGPoint(x: pB.x * size.width, y: pB.y * size.height)
                        let cPt = CGPoint(x: pC.x * size.width, y: pC.y * size.height)
                        var tri = Path()
                        tri.move(to: aPt); tri.addLine(to: bPt); tri.addLine(to: cPt); tri.closeSubpath()
                        ctx.fill(tri, with: .color(math.tint.opacity(0.65)))
                        ctx.stroke(tri, with: .color(math.deep), lineWidth: 2)
                    }
                    draggableVertex("A", pos: $pA, width: w, height: h)
                    draggableVertex("B", pos: $pB, width: w, height: h)
                    draggableVertex("C", pos: $pC, width: w, height: h)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 380)
            .background(SeptemPalette.panel)
            .clipShape(RoundedRectangle(cornerRadius: SeptemRadius.card, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: SeptemRadius.card, style: .continuous).stroke(SeptemPalette.border, lineWidth: 1))

            PaperCard(padding: 18, background: math.tint, borderColor: math.main.opacity(0.35)) {
                VStack(alignment: .leading, spacing: 10) {
                    SectionLabel("三角形内角和验证")
                    Text("拖动左侧 A、B、C 顶点观察：").font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.ink2)
                    row("∠A", String(format: "%.1f°", angles.0))
                    row("∠B", String(format: "%.1f°", angles.1))
                    row("∠C", String(format: "%.1f°", angles.2))
                    Divider()
                    row("内角和", String(format: "%.1f°", angles.0 + angles.1 + angles.2))
                }
            }
            .frame(width: 260)
        }
    }

    private func draggableVertex(_ label: String, pos: Binding<CGPoint>, width: CGFloat, height: CGFloat) -> some View {
        Text(label)
            .font(SeptemFonts.mono(12, weight: .bold))
            .foregroundStyle(SeptemPalette.ink)
            .frame(width: 28, height: 28)
            .background(math.main)
            .clipShape(Circle())
            .position(x: pos.wrappedValue.x * width, y: pos.wrappedValue.y * height)
            .gesture(
                DragGesture().onChanged { g in
                    pos.wrappedValue = CGPoint(
                        x: min(max(g.location.x / max(width, 1), 0.08), 0.92),
                        y: min(max(g.location.y / max(height, 1), 0.08), 0.92)
                    )
                }
            )
    }

    private var probabilitySim: some View {
        let freq = trials > 0 ? Double(heads) / Double(trials) : 0
        return PaperCard {
            VStack(alignment: .leading, spacing: 16) {
                SectionLabel("抛硬币频率收敛模拟")
                HStack(spacing: 12) {
                    Button("+10 次") { runTrials(10) }.buttonStyle(PaperSecondaryButtonStyle())
                    Button("+100 次") { runTrials(100) }.buttonStyle(PaperSecondaryButtonStyle())
                    Button("+1000 次") { runTrials(1000) }.buttonStyle(SubjectPrimaryButtonStyle(subject: math))
                    Button("重置") { trials = 0; heads = 0 }.buttonStyle(PaperSecondaryButtonStyle())
                }
                HStack(spacing: 28) {
                    row("总试验次数", "\(trials)")
                    row("正面次数", "\(heads)")
                    row("正面频率", String(format: "%.2f%%", freq * 100))
                    row("理论概率", "50.00%")
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6).fill(SeptemPalette.hairline)
                        RoundedRectangle(cornerRadius: 6).fill(math.main)
                            .frame(width: geo.size.width * CGFloat(freq))
                        Rectangle().fill(SeptemPalette.ink.opacity(0.6))
                            .frame(width: 2)
                            .offset(x: geo.size.width * 0.5)
                    }
                }
                .frame(height: 22)
            }
        }
    }

    private func runTrials(_ n: Int) {
        trials += n
        for _ in 0..<n {
            if Bool.random() { heads += 1 }
        }
    }

    private func slider(_ label: String, _ val: Binding<Double>, _ range: ClosedRange<Double>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(label).font(SeptemFonts.ui(12.5))
                Spacer()
                Text(String(format: "%.1f", val.wrappedValue)).font(SeptemFonts.mono(12.5, weight: .semibold))
            }
            Slider(value: val, in: range).tint(math.main)
        }
    }

    private func row(_ l: String, _ v: String) -> some View {
        HStack {
            Text(l).font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.ink2)
            Spacer()
            Text(v).font(SeptemFonts.mono(13.5, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
        }
    }
}
