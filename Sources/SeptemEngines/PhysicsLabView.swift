import SeptemCore
import SeptemDesign
import SwiftUI

public struct PhysicsLabView: View {
    public enum LabTab: String, CaseIterable, Hashable {
        case lens = "凸透镜成像"
        case snell = "光的反射与折射"
        case mechanics = "力学实验"
        case circuit = "电学电路"
    }

    @State private var tab: LabTab = .lens
    // Lens state (matches PDF p.3 default u=20, f=10)
    @State private var u: Double = 20.0
    @State private var f: Double = 10.0
    @State private var showLensExtension: Bool = false
    @State private var showSnellExtension: Bool = false
    // Snell state
    @State private var incidence: Double = 60.0
    @State private var n1: Double = 1.0
    @State private var n2: Double = 1.333
    // Mechanics & Measurement state (Ch.1 speed, Ch.6 density, Ch.9 pressure/pulley)
    @State private var depthCm: Double = 50.0
    @State private var density: Double = 1000.0
    @State private var loadN: Double = 60.0
    @State private var ropeN: Int = 2
    @State private var pullN: Double = 36.0
    @State private var sampleMassG: Double = 89.0
    @State private var sampleVolCm3: Double = 10.0
    @State private var distanceM: Double = 120.0
    @State private var elapsedS: Double = 15.0
    // Circuit state (matches samples/circuit.html: U=6V, R1=10Ω, R2=20Ω)
    @State private var voltage: Double = 6.0
    @State private var r1: Double = 10.0
    @State private var r2: Double = 20.0
    @State private var switchClosed: Bool = true
    @State private var parallel: Bool = false

    public var onSaveRecord: ((String, String) -> Void)?
    public var onEnterPractice: (() -> Void)?

    private let phy = SubjectColorSet.forSubject("physics")

    public init(onSaveRecord: ((String, String) -> Void)? = nil, onEnterPractice: (() -> Void)? = nil) {
        self.onSaveRecord = onSaveRecord
        self.onEnterPractice = onEnterPractice
    }

    public var body: some View {
        VStack(spacing: 16) {
            HStack {
                SegmentedModeBar(items: LabTab.allCases.map { ($0, $0.rawValue) }, selection: $tab, subject: phy)
                Spacer()
            }

            switch tab {
            case .lens: lensContent
            case .snell: snellContent
            case .mechanics: mechanicsContent
            case .circuit: circuitContent
            }
        }
    }

    // MARK: - Convex Lens (matches physics-lab.html / PDF p.3)

    private var lensContent: some View {
        let result = PhysicsSolvers.convexLens(u: u, f: f)
        return VStack(spacing: 16) {
            HStack(alignment: .top, spacing: 20) {
                Canvas { ctx, size in
                    drawLens(ctx: ctx, size: size, u: u, f: f, result: result)
                }
                .frame(maxWidth: .infinity, minHeight: 420)
                .background(SeptemPalette.labCanvas)
                .clipShape(RoundedRectangle(cornerRadius: SeptemRadius.card, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: SeptemRadius.card, style: .continuous)
                        .stroke(SeptemPalette.labCanvasBorder, lineWidth: 1)
                )

                VStack(spacing: 16) {
                    PaperCard(padding: 18) {
                        VStack(alignment: .leading, spacing: 14) {
                            SectionLabel("参数")
                            sliderRow("物距 u", value: $u, range: 5...50, unit: "cm")
                            sliderRow("焦距 f", value: $f, range: 5...20, unit: "cm")
                        }
                    }

                    PaperCard(padding: 18, background: phy.tint, borderColor: phy.main.opacity(0.35)) {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionLabel("成像判断（初中核心）")
                            readoutRow("像的性质", result.nature)
                            readoutRow("物距范围", u > 2 * f + 0.05 ? "u > 2f（照相机）" : (abs(u - 2 * f) <= 0.05 ? "u = 2f（等大分界）" : (u > f ? "f < u < 2f（投影仪）" : (abs(u - f) < 0.05 ? "u = f（不成像）" : "u < f（放大镜）"))))
                            Text("口诀：一倍焦距分虚实，二倍焦距分大小；物近像远像变大。")
                                .font(SeptemFonts.ui(11.5)).foregroundStyle(phy.deep)
                            Divider().background(phy.main.opacity(0.25))
                            DisclosureGroup("拓展读数（高中延伸）", isExpanded: $showLensExtension) {
                                VStack(alignment: .leading, spacing: 6) {
                                    readoutRow("像距 v", result.imageDistance.map { String(format: "%.1f cm", $0) } ?? "∞")
                                    readoutRow("放大率 m", result.magnification.map { String(format: "%.1f", $0) } ?? "—")
                                    Text("1/f = 1/u + 1/v").font(SeptemFonts.mono(12)).foregroundStyle(phy.deep)
                                }
                                .padding(.top, 6)
                            }
                            .font(SeptemFonts.ui(12, weight: .medium))
                            .foregroundStyle(SeptemPalette.muted)
                        }
                    }
                }
                .frame(width: 280)
            }

            HStack(spacing: 10) {
                Button("重置") { u = 20.0; f = 10.0 }
                    .buttonStyle(PaperSecondaryButtonStyle())
                Button("保存为实验记录") {
                    let vStr = result.imageDistance.map { String(format: "%.1fcm", $0) } ?? "∞"
                    onSaveRecord?("u=\(String(format: "%.1f", u))cm, f=\(String(format: "%.1f", f))cm", "v=\(vStr), \(result.nature)")
                }
                .buttonStyle(PaperSecondaryButtonStyle())
                Spacer()
                if let onEnterPractice {
                    Button("进入练习", action: onEnterPractice)
                        .buttonStyle(SubjectPrimaryButtonStyle(subject: phy))
                }
            }
        }
    }

    private func drawLens(ctx: GraphicsContext, size: CGSize, u: Double, f: Double, result: LensResult) {
        let cx = size.width * 0.44
        let cy = size.height * 0.50
        let scale = min(size.width / 78.0, 9.2)
        let objH: CGFloat = 78

        // Principal axis
        var axis = Path()
        axis.move(to: CGPoint(x: 28, y: cy))
        axis.addLine(to: CGPoint(x: size.width - 28, y: cy))
        ctx.stroke(axis, with: .color(Color.white.opacity(0.25)), lineWidth: 1)

        // Lens shape
        let lensH: CGFloat = 115
        var lensPath = Path()
        lensPath.move(to: CGPoint(x: cx, y: cy - lensH))
        lensPath.addQuadCurve(to: CGPoint(x: cx, y: cy + lensH), control: CGPoint(x: cx + 22, y: cy))
        lensPath.addQuadCurve(to: CGPoint(x: cx, y: cy - lensH), control: CGPoint(x: cx - 22, y: cy))
        ctx.fill(lensPath, with: .color(Color(hex: "#8AA9D8").opacity(0.22)))
        ctx.stroke(lensPath, with: .color(Color(hex: "#B5C9E8")), lineWidth: 1.5)

        // Focal points F, F', 2F, 2F'
        let fPx = CGFloat(f) * scale
        for (fx, lbl, major) in [(cx - fPx, "F", true), (cx + fPx, "F′", true), (cx - 2 * fPx, "2F", false), (cx + 2 * fPx, "2F′", false)] {
            guard fx > 16 && fx < size.width - 16 else { continue }
            let r: CGFloat = major ? 4 : 3
            ctx.fill(Path(ellipseIn: CGRect(x: fx - r, y: cy - r, width: r * 2, height: r * 2)), with: .color(major ? phy.main : Color.white.opacity(0.55)))
            ctx.draw(Text(lbl).font(SeptemFonts.mono(11)).foregroundStyle(Color.white.opacity(major ? 0.85 : 0.6)), at: CGPoint(x: fx, y: cy + 20))
        }

        // Object arrow
        let ox = cx - CGFloat(u) * scale
        let oy = cy - objH
        drawArrow(ctx: ctx, from: CGPoint(x: ox, y: cy), to: CGPoint(x: ox, y: oy), color: .white, dashed: false)
        ctx.draw(Text("物").font(SeptemFonts.ui(12)).foregroundStyle(Color.white.opacity(0.8)), at: CGPoint(x: ox, y: cy + 20))

        // 3 principal rays
        let rayYellow = Color(hex: "#E8C56B")
        let rayCoral = Color(hex: "#E8927C")
        let rayTeal = Color(hex: "#6FC7BD")

        // Parallel ray -> through F'
        var r1 = Path()
        r1.move(to: CGPoint(x: ox, y: oy))
        r1.addLine(to: CGPoint(x: cx, y: oy))
        let dx1 = fPx
        let dy1 = cy - oy
        r1.addLine(to: CGPoint(x: cx + dx1 * 2.8, y: oy + dy1 * 2.8))
        ctx.stroke(r1, with: .color(rayYellow), lineWidth: 1.6)

        // Center ray -> straight through optical center
        var r2 = Path()
        r2.move(to: CGPoint(x: ox, y: oy))
        let slope2 = (cy - oy) / max(cx - ox, 1)
        r2.addLine(to: CGPoint(x: cx + (size.width - cx - 30), y: cy + slope2 * (size.width - cx - 30)))
        ctx.stroke(r2, with: .color(rayCoral), lineWidth: 1.6)

        // Through F -> parallel after lens
        var r3 = Path()
        r3.move(to: CGPoint(x: ox, y: oy))
        if abs(u - f) > 0.2 {
            let slope3 = (cy - oy) / ((cx - fPx) - ox)
            let hitY = max(cy - lensH + 6, min(cy + lensH - 6, oy + slope3 * (cx - ox)))
            r3.addLine(to: CGPoint(x: cx, y: hitY))
            r3.addLine(to: CGPoint(x: size.width - 28, y: hitY))
            ctx.stroke(r3, with: .color(rayTeal), lineWidth: 1.6)
        }

        // Image arrow
        if let v = result.imageDistance, let m = result.magnification {
            let ix = cx + CGFloat(v) * scale
            let clampedIX = max(32, min(size.width - 32, ix))
            let ih = max(-145, min(145, objH * CGFloat(m)))
            let iy = cy - ih
            drawArrow(ctx: ctx, from: CGPoint(x: clampedIX, y: cy), to: CGPoint(x: clampedIX, y: iy), color: result.isReal ? .white : Color(hex: "#6FC7BD"), dashed: true)
            ctx.draw(Text("像").font(SeptemFonts.ui(12)).foregroundStyle(Color.white.opacity(0.8)), at: CGPoint(x: clampedIX, y: iy > cy ? iy - 16 : iy - 16))
        }
    }

    private func drawArrow(ctx: GraphicsContext, from: CGPoint, to: CGPoint, color: Color, dashed: Bool) {
        var line = Path()
        line.move(to: from)
        line.addLine(to: to)
        let style = dashed ? StrokeStyle(lineWidth: 2.2, dash: [5, 4]) : StrokeStyle(lineWidth: 2.5)
        ctx.stroke(line, with: .color(color), style: style)
        let dir: CGFloat = to.y < from.y ? 1 : -1
        var head = Path()
        head.move(to: to)
        head.addLine(to: CGPoint(x: to.x - 6, y: to.y + dir * 10))
        head.addLine(to: CGPoint(x: to.x + 6, y: to.y + dir * 10))
        head.closeSubpath()
        ctx.fill(head, with: .color(color))
    }

    // MARK: - Snell Laser Optics Challenge

    private var snellContent: some View {
        let res = PhysicsSolvers.snellRefraction(incidenceDeg: incidence, n1: n1, n2: n2)
        let crit = PhysicsSolvers.criticalAngleDeg(n1: n1, n2: n2)
        return HStack(alignment: .top, spacing: 20) {
            Canvas { ctx, size in
                let cx = size.width / 2
                let cy = size.height / 2
                // Lower medium tint
                ctx.fill(Path(CGRect(x: 0, y: cy, width: size.width, height: cy)), with: .color(Color(hex: "#5FB2BA").opacity(0.14)))
                // Normal line
                var normal = Path()
                normal.move(to: CGPoint(x: cx, y: 24)); normal.addLine(to: CGPoint(x: cx, y: size.height - 24))
                ctx.stroke(normal, with: .color(Color.white.opacity(0.28)), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                // Interface
                var iface = Path()
                iface.move(to: CGPoint(x: 20, y: cy)); iface.addLine(to: CGPoint(x: size.width - 20, y: cy))
                ctx.stroke(iface, with: .color(Color.white.opacity(0.5)), lineWidth: 1.5)

                let len: CGFloat = 175
                let rad1 = incidence * .pi / 180
                let src = CGPoint(x: cx - sin(rad1) * len, y: cy - cos(rad1) * len)
                var incPath = Path(); incPath.move(to: src); incPath.addLine(to: CGPoint(x: cx, y: cy))
                ctx.stroke(incPath, with: .color(Color(hex: "#E8C56B")), lineWidth: 2.5)

                // Reflected ray
                let refPt = CGPoint(x: cx + sin(rad1) * len, y: cy - cos(rad1) * len)
                var refPath = Path(); refPath.move(to: CGPoint(x: cx, y: cy)); refPath.addLine(to: refPt)
                ctx.stroke(refPath, with: .color(res.isTIR ? Color(hex: "#E8927C") : Color(hex: "#E8927C").opacity(0.6)), lineWidth: res.isTIR ? 2.5 : 1.5)

                // Refracted ray
                if let rDeg = res.refractionDeg {
                    let rad2 = rDeg * .pi / 180
                    let dst = CGPoint(x: cx + sin(rad2) * len, y: cy + cos(rad2) * len)
                    var rPath = Path(); rPath.move(to: CGPoint(x: cx, y: cy)); rPath.addLine(to: dst)
                    ctx.stroke(rPath, with: .color(Color(hex: "#6FC7BD")), lineWidth: 2.5)
                }

                ctx.draw(Text(String(format: "介质 1  n₁ = %.3f", n1)).font(SeptemFonts.mono(12)).foregroundStyle(.white.opacity(0.75)), at: CGPoint(x: 92, y: 28))
                ctx.draw(Text(String(format: "介质 2  n₂ = %.3f", n2)).font(SeptemFonts.mono(12)).foregroundStyle(.white.opacity(0.75)), at: CGPoint(x: 92, y: size.height - 28))
                if res.isTIR {
                    ctx.draw(Text("全反射！").font(SeptemFonts.ui(15, weight: .semibold)).foregroundStyle(Color(hex: "#E8927C")), at: CGPoint(x: cx, y: size.height - 56))
                }
            }
            .frame(maxWidth: .infinity, minHeight: 420)
            .background(SeptemPalette.labCanvas)
            .clipShape(RoundedRectangle(cornerRadius: SeptemRadius.card, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: SeptemRadius.card, style: .continuous).stroke(SeptemPalette.labCanvasBorder, lineWidth: 1))

            VStack(spacing: 16) {
                PaperCard(padding: 18) {
                    VStack(alignment: .leading, spacing: 14) {
                        SectionLabel("Snell 光学参数")
                        sliderRow("入射角 i", value: $incidence, range: 0...85, unit: "°")
                        sliderRow("入射介质 n₁", value: $n1, range: 1.0...2.42, unit: "")
                        sliderRow("折射介质 n₂", value: $n2, range: 1.0...2.42, unit: "")
                        HStack(spacing: 6) {
                            FilterCapsuleButton(title: "空气→水", isSelected: abs(n1 - 1.0) < 0.01 && abs(n2 - 1.333) < 0.01, subject: phy) { n1 = 1.0; n2 = 1.333; incidence = 60 }
                            FilterCapsuleButton(title: "玻璃→空气", isSelected: abs(n1 - 1.5) < 0.01 && abs(n2 - 1.0) < 0.01, subject: phy) { n1 = 1.5; n2 = 1.0; incidence = 45 }
                        }
                    }
                }
                PaperCard(padding: 18, background: phy.tint, borderColor: phy.main.opacity(0.35)) {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionLabel("实时观察（初中核心）")
                        readoutRow("反射角 = 入射角", String(format: "%.1f°", res.reflectionDeg))
                        if let rDeg = res.refractionDeg {
                            let cmp = abs(n1 - n2) < 0.01 ? "方向不变" : (n1 < n2 ? "折射角 < 入射角（向法线偏折）" : "折射角 > 入射角（远离法线）")
                            Text(cmp).font(SeptemFonts.ui(12.5, weight: .medium)).foregroundStyle(phy.deep)
                            Text("口诀：空气中的角总是大角。").font(SeptemFonts.ui(11.5)).foregroundStyle(SeptemPalette.ink2)
                            DisclosureGroup("拓展读数（高中定量）", isExpanded: $showSnellExtension) {
                                VStack(alignment: .leading, spacing: 4) {
                                    readoutRow("折射角 r", String(format: "%.1f°", rDeg))
                                    if let crit { readoutRow("临界角", String(format: "%.1f°", crit)) }
                                    Text("n₁ sin i = n₂ sin r").font(SeptemFonts.mono(11.5)).foregroundStyle(phy.deep)
                                }
                                .padding(.top, 4)
                            }
                            .font(SeptemFonts.ui(12)).foregroundStyle(SeptemPalette.muted)
                        } else {
                            Text("拓展现象：入射角大于临界角，发生全反射。")
                                .font(SeptemFonts.ui(12.5)).foregroundStyle(phy.deep)
                        }
                    }
                }
            }
            .frame(width: 280)
        }
    }

    // MARK: - Mechanics

    private var mechanicsContent: some View {
        let p = PhysicsSolvers.liquidPressure(densityKgM3: density, depthM: depthCm / 100.0)
        let eta = PhysicsSolvers.pulleyEfficiency(loadWeight: loadN, ropeCount: ropeN, pullForce: pullN)
        let rho = sampleMassG / max(sampleVolCm3, 0.1)
        let speedMs = distanceM / max(elapsedS, 0.1)
        return VStack(spacing: 16) {
            HStack(spacing: 20) {
                PaperCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel("密度天平与量筒  ρ = m / V（八上·第六章）")
                        sliderRow("质量 m", value: $sampleMassG, range: 10...300, unit: "g")
                        sliderRow("体积 V", value: $sampleVolCm3, range: 2...100, unit: "cm³")
                        Divider()
                        readoutRow("密度 ρ", String(format: "%.2f g/cm³ (%.0f kg/m³)", rho, rho * 1000))
                    }
                }
                PaperCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel("速度与运动  v = s / t（八上·第一章）")
                        sliderRow("路程 s", value: $distanceM, range: 10...1000, unit: "m")
                        sliderRow("时间 t", value: $elapsedS, range: 1...120, unit: "s")
                        Divider()
                        readoutRow("平均速度 v", String(format: "%.2f m/s (%.1f km/h)", speedMs, speedMs * 3.6))
                    }
                }
            }
            HStack(spacing: 20) {
                PaperCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel("液体压强  p = ρgh（八下·第九章）")
                        sliderRow("液体密度 ρ", value: $density, range: 700...1400, unit: "kg/m³")
                        sliderRow("深度 h", value: $depthCm, range: 10...200, unit: "cm")
                        Divider()
                        readoutRow("计算压强 p", String(format: "%.0f Pa", p))
                    }
                }
                PaperCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel("滑轮组机械效率  η = G / (nF)（八下·第十二章）")
                        sliderRow("物重 G", value: $loadN, range: 10...200, unit: "N")
                        sliderRow("拉力 F", value: $pullN, range: 10...150, unit: "N")
                        Stepper("承重绳股数 n = \(ropeN)", value: $ropeN, in: 1...5)
                            .font(SeptemFonts.ui(13))
                        Divider()
                        readoutRow("机械效率 η", String(format: "%.1f%%", min(eta * 100, 100)))
                    }
                }
            }
        }
    }

    // MARK: - Circuit (matches samples/circuit.html)

    private var circuitContent: some View {
        let seriesRes = PhysicsSolvers.rheostatSeriesCircuit(voltage: voltage, r1: r1, r2: r2, switchClosed: switchClosed)
        let res = PhysicsSolvers.ohmCircuit(voltage: voltage, r1: r1, r2: r2, parallel: parallel)
        let equipment = ["电源", "开关", "定值电阻", "滑动变阻器", "小灯泡", "电流表", "电压表", "导线"]

        return VStack(spacing: 16) {
            // Equipment strip
            PaperCard(padding: 12) {
                HStack(spacing: 8) {
                    SectionLabel("器材")
                    ForEach(equipment, id: \.self) { eq in
                        Text(eq)
                            .font(SeptemFonts.ui(12, weight: .medium))
                            .foregroundStyle(SeptemPalette.ink2)
                            .padding(.horizontal, 10).padding(.vertical, 5)
                            .background(SeptemPalette.paper)
                            .clipShape(RoundedRectangle(cornerRadius: 7))
                            .overlay(RoundedRectangle(cornerRadius: 7).stroke(SeptemPalette.border, lineWidth: 1))
                    }
                    Spacer()
                    Toggle("开关\(switchClosed ? "闭合" : "断开")", isOn: $switchClosed)
                        .font(SeptemFonts.ui(12.5, weight: .medium))
                        .toggleStyle(.switch)
                        .tint(phy.main)
                }
            }

            HStack(alignment: .top, spacing: 20) {
                Canvas { ctx, size in
                    drawCircuitSchematic(ctx: ctx, size: size, u: voltage, r1: r1, r2: r2, closed: switchClosed, current: seriesRes.current, u1: seriesRes.u1)
                }
                .frame(maxWidth: .infinity, minHeight: 350)
                .background(SeptemPalette.panel)
                .clipShape(RoundedRectangle(cornerRadius: SeptemRadius.card, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: SeptemRadius.card, style: .continuous).stroke(SeptemPalette.border, lineWidth: 1))

                VStack(spacing: 16) {
                    PaperCard(padding: 18) {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionLabel("参数")
                            Toggle("并联计算对比", isOn: $parallel).font(SeptemFonts.ui(12.5))
                            sliderRow("电源电压 U", value: $voltage, range: 1...24, unit: "V")
                            sliderRow("定值电阻 R₁", value: $r1, range: 2...30, unit: "Ω")
                            sliderRow("滑动变阻器 R₂", value: $r2, range: 0...50, unit: "Ω")
                        }
                    }

                    PaperCard(padding: 18, background: SeptemPalette.panel2, borderColor: SeptemPalette.border) {
                        VStack(alignment: .leading, spacing: 9) {
                            SectionLabel("读数")
                            if parallel {
                                readoutRow("总电阻 R", String(format: "%.2f Ω", res.totalR))
                                readoutRow("总电流 I", String(format: "%.2f A", res.current))
                                readoutRow("总功率 P", String(format: "%.2f W", res.power))
                            } else {
                                readoutRow("电流 I", String(format: "%.2f A", seriesRes.current))
                                readoutRow("R₁ 两端 U₁", String(format: "%.1f V", seriesRes.u1))
                                readoutRow("R₂ 两端 U₂", String(format: "%.1f V", seriesRes.u2))
                                readoutRow("R₁ 功率 P₁", String(format: "%.2f W", seriesRes.p1))
                            }
                            Divider()
                            Text("I = U / (R₁ + R₂)  ·  P = I²R")
                                .font(SeptemFonts.mono(11.5, weight: .medium))
                                .foregroundStyle(phy.deep)
                        }
                    }
                }
                .frame(width: 280)
            }

            HStack(spacing: 10) {
                Button("重置") { voltage = 6.0; r1 = 10.0; r2 = 20.0; switchClosed = true; parallel = false }
                    .buttonStyle(PaperSecondaryButtonStyle())
                Button("保存为实验记录") {
                    onSaveRecord?("U=\(String(format: "%.1f", voltage))V, R₁=\(String(format: "%.0f", r1))Ω, R₂=\(String(format: "%.0f", r2))Ω", "I=\(String(format: "%.2f", seriesRes.current))A, U₁=\(String(format: "%.1f", seriesRes.u1))V, P₁=\(String(format: "%.2f", seriesRes.p1))W")
                }.buttonStyle(PaperSecondaryButtonStyle())
                Spacer()
                if let onEnterPractice {
                    Button("进入练习", action: onEnterPractice)
                        .buttonStyle(SubjectPrimaryButtonStyle(subject: phy))
                }
            }
        }
    }

    private func drawCircuitSchematic(ctx: GraphicsContext, size: CGSize, u: Double, r1: Double, r2: Double, closed: Bool, current: Double, u1: Double) {
        let left: CGFloat = 76
        let right = size.width - 76
        let top: CGFloat = 95
        let bottom = size.height - 82
        let midX = (left + right) / 2
        let wireColor = closed ? SeptemPalette.ink : SeptemPalette.muted

        // Main loop wire
        var loop = Path()
        loop.move(to: CGPoint(x: left, y: bottom))
        loop.addLine(to: CGPoint(x: left, y: top))
        loop.addLine(to: CGPoint(x: right, y: top))
        loop.addLine(to: CGPoint(x: right, y: bottom))
        loop.addLine(to: CGPoint(x: left, y: bottom))
        ctx.stroke(loop, with: .color(wireColor), lineWidth: 2)

        // Battery symbol on bottom-left
        let bx = left + (right - left) * 0.28
        ctx.fill(Path(CGRect(x: bx - 18, y: bottom - 18, width: 36, height: 36)), with: .color(SeptemPalette.panel))
        var bLong = Path(); bLong.move(to: CGPoint(x: bx - 6, y: bottom - 20)); bLong.addLine(to: CGPoint(x: bx - 6, y: bottom + 20))
        var bShort = Path(); bShort.move(to: CGPoint(x: bx + 6, y: bottom - 11)); bShort.addLine(to: CGPoint(x: bx + 6, y: bottom + 11))
        ctx.stroke(bLong, with: .color(SeptemPalette.ink), lineWidth: 2.5)
        ctx.stroke(bShort, with: .color(SeptemPalette.ink), lineWidth: 4)
        ctx.draw(Text(String(format: "%.1f V", u)).font(SeptemFonts.mono(11.5, weight: .semibold)).foregroundStyle(SeptemPalette.ink), at: CGPoint(x: bx, y: bottom + 34))

        // Switch symbol on bottom-right
        let sx = left + (right - left) * 0.72
        ctx.fill(Path(CGRect(x: sx - 28, y: bottom - 18, width: 56, height: 36)), with: .color(SeptemPalette.panel))
        var sw = Path()
        sw.move(to: CGPoint(x: sx - 22, y: bottom))
        sw.addLine(to: CGPoint(x: sx + 22, y: closed ? bottom : bottom - 22))
        ctx.stroke(sw, with: .color(closed ? SeptemPalette.success : SeptemPalette.error), lineWidth: 2.6)
        ctx.fill(Path(ellipseIn: CGRect(x: sx - 26, y: bottom - 4, width: 8, height: 8)), with: .color(SeptemPalette.ink))
        ctx.fill(Path(ellipseIn: CGRect(x: sx + 18, y: bottom - 4, width: 8, height: 8)), with: .color(SeptemPalette.ink))
        ctx.draw(Text(closed ? "开关 S（闭合）" : "开关 S（断开）").font(SeptemFonts.ui(11)).foregroundStyle(SeptemPalette.muted), at: CGPoint(x: sx, y: bottom + 28))

        // Resistor R1 on top-left
        let r1x = left + (right - left) * 0.30
        let r1Rect = CGRect(x: r1x - 42, y: top - 16, width: 84, height: 32)
        ctx.fill(Path(r1Rect), with: .color(phy.tint))
        ctx.stroke(Path(r1Rect), with: .color(phy.deep), lineWidth: 1.8)
        ctx.draw(Text(String(format: "R₁ %.0fΩ", r1)).font(SeptemFonts.mono(12, weight: .semibold)).foregroundStyle(phy.deep), at: CGPoint(x: r1x, y: top))

        // Voltmeter V across R1
        let vy = top - 52
        var vWire = Path()
        vWire.move(to: CGPoint(x: r1x - 52, y: top)); vWire.addLine(to: CGPoint(x: r1x - 52, y: vy))
        vWire.addLine(to: CGPoint(x: r1x + 52, y: vy)); vWire.addLine(to: CGPoint(x: r1x + 52, y: top))
        ctx.stroke(vWire, with: .color(SeptemPalette.info), lineWidth: 1.4)
        let vCircle = Path(ellipseIn: CGRect(x: r1x - 16, y: vy - 16, width: 32, height: 32))
        ctx.fill(vCircle, with: .color(SeptemPalette.panel))
        ctx.stroke(vCircle, with: .color(SeptemPalette.info), lineWidth: 1.8)
        ctx.draw(Text("V").font(SeptemFonts.mono(12, weight: .bold)).foregroundStyle(SeptemPalette.info), at: CGPoint(x: r1x, y: vy))
        ctx.draw(Text(String(format: "%.1fV", u1)).font(SeptemFonts.mono(10.5)).foregroundStyle(SeptemPalette.info), at: CGPoint(x: r1x + 42, y: vy - 14))

        // Sliding Rheostat R2 on top-right
        let r2x = left + (right - left) * 0.72
        let r2Rect = CGRect(x: r2x - 48, y: top - 16, width: 96, height: 32)
        ctx.fill(Path(r2Rect), with: .color(SeptemPalette.panel2))
        ctx.stroke(Path(r2Rect), with: .color(SeptemPalette.ink), lineWidth: 1.8)
        ctx.draw(Text(String(format: "R₂ %.0fΩ", r2)).font(SeptemFonts.mono(12, weight: .semibold)).foregroundStyle(SeptemPalette.ink), at: CGPoint(x: r2x, y: top))
        // Wiper arrow positioned by r2 / 50
        let frac = CGFloat(min(max(r2 / 50.0, 0), 1))
        let wx = r2Rect.minX + 10 + frac * (r2Rect.width - 20)
        var wiper = Path(); wiper.move(to: CGPoint(x: wx, y: top - 34)); wiper.addLine(to: CGPoint(x: wx, y: top - 16))
        ctx.stroke(wiper, with: .color(phy.deep), lineWidth: 2)
        ctx.fill(Path(ellipseIn: CGRect(x: wx - 3.5, y: top - 37, width: 7, height: 7)), with: .color(phy.deep))

        // Ammeter A on left branch
        let ay = (top + bottom) / 2
        let aCircle = Path(ellipseIn: CGRect(x: left - 18, y: ay - 18, width: 36, height: 36))
        ctx.fill(aCircle, with: .color(SeptemPalette.panel))
        ctx.stroke(aCircle, with: .color(phy.deep), lineWidth: 2)
        ctx.draw(Text("A").font(SeptemFonts.mono(13, weight: .bold)).foregroundStyle(phy.deep), at: CGPoint(x: left, y: ay))
        ctx.draw(Text(String(format: "%.2fA", current)).font(SeptemFonts.mono(11)).foregroundStyle(phy.deep), at: CGPoint(x: left - 40, y: ay))

        // Current flow label on top wire
        if closed {
            ctx.draw(Text("→ I = \(String(format: "%.2f A", current)) →").font(SeptemFonts.mono(11)).foregroundStyle(phy.deep), at: CGPoint(x: midX, y: top + 30))
        }
    }

    private func sliderRow(_ title: String, value: Binding<Double>, range: ClosedRange<Double>, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title).font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.ink)
                Spacer()
                Text(unit.isEmpty ? String(format: "%.3f", value.wrappedValue) : String(format: "%.1f %@", value.wrappedValue, unit))
                    .font(SeptemFonts.mono(13, weight: .semibold))
                    .foregroundStyle(SeptemPalette.ink)
            }
            Slider(value: value, in: range)
                .tint(phy.main)
        }
    }

    private func readoutRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.ink2)
            Spacer()
            Text(value).font(SeptemFonts.mono(13.5, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
        }
    }
}
