import SeptemCore
import SeptemDesign
import SwiftUI

public struct PhysicsLabView: View {
    public enum LabTab: String, CaseIterable, Hashable {
        case slopeSpeed = "斜面测平均速度"
        case soundWave = "声波示波器"
        case rayOptics = "光的反射与折射"
        case lens = "凸透镜成像"
        case densityLab = "质量与密度实验台"
    }

    @State private var tab: LabTab
    // Lens state (pure G8A qualitative + real ray bench)
    @State private var u: Double = 20.0
    @State private var f: Double = 10.0
    @State private var coverHalfLens: Bool = false
    @State private var candleLow: Bool = false

    public var onSaveRecord: ((String, String) -> Void)?
    public var onEnterPractice: (() -> Void)?

    private let phy = SubjectColorSet.forSubject("physics")

    public init(
        initialTab: LabTab = .lens,
        onSaveRecord: ((String, String) -> Void)? = nil,
        onEnterPractice: (() -> Void)? = nil
    ) {
        self._tab = State(initialValue: initialTab)
        self.onSaveRecord = onSaveRecord
        self.onEnterPractice = onEnterPractice
    }

    public static func route(forKP kpId: String) -> (tab: LabTab, experimentId: String) {
        switch kpId {
        case "phy.kp.science_intro", "phy.kp.length_time", "phy.kp.motion_desc", "phy.kp.speed", "phy.kp.avg_speed_exp":
            return (.slopeSpeed, "exp.phy.avg_speed_slope")
        case "phy.kp.sound_prod_prop", "phy.kp.sound_traits", "phy.kp.sound_use", "phy.kp.noise_ctrl", "phy.kp.soundproof_practice":
            return (.soundWave, "exp.phy.sound_wave")
        case "phy.kp.temperature", "phy.kp.melting", "phy.kp.vaporization", "phy.kp.sublimation", "phy.kp.phase_practice",
             "phy.kp.mass", "phy.kp.density", "phy.kp.density_measure", "phy.kp.density_app":
            return (.densityLab, "exp.phy.density")
        case "phy.kp.light_straight", "phy.kp.reflection", "phy.kp.plane_mirror", "phy.kp.refraction", "phy.kp.dispersion":
            return (.rayOptics, "exp.phy.ray_optics")
        default:
            return (.lens, "exp.phy.lens")
        }
    }

    public var body: some View {
        VStack(spacing: 16) {
            HStack {
                SegmentedModeBar(items: LabTab.allCases.map { ($0, $0.rawValue) }, selection: $tab, subject: phy)
                Spacer()
            }

            switch tab {
            case .slopeSpeed:
                PaperCard(padding: 20) {
                    VStack(alignment: .leading, spacing: 14) {
                        SectionLabel("八上第一章 1.4 必做实验 · 测量平均速度")
                        PhySpeedSlopeLabView(subjectColor: phy)
                        actionFooter(experimentLabel: "斜面平均速度实验", params: "坡度缓坡测平均速度", result: "已验证 v上 < v全 < v下")
                    }
                }
            case .soundWave:
                PaperCard(padding: 20) {
                    VStack(alignment: .leading, spacing: 14) {
                        SectionLabel("八上第二章 2.2 · 双通道声波示波器（默认静音）")
                        PhySoundWaveLabView(subjectColor: phy)
                        actionFooter(experimentLabel: "声波示波器实验", params: "对比音调/响度/音色波形", result: "已观察频率、振幅、音色波形特征")
                    }
                }
            case .rayOptics:
                PaperCard(padding: 20) {
                    VStack(alignment: .leading, spacing: 14) {
                        SectionLabel("八上第四章 · 光路定性探究台（反射 · 平面镜对称 · 折射 · 作图）")
                        PhyRayOpticsLabView(subjectColor: phy)
                        actionFooter(experimentLabel: "光路探究实验", params: "反射定律 / 平面镜 / 定性折射", result: "已验证空气角大、像完整等距对称")
                    }
                }
            case .lens:
                lensContent
            case .densityLab:
                PaperCard(padding: 20) {
                    VStack(alignment: .leading, spacing: 14) {
                        SectionLabel("八上第六章 · 天平·量筒·密度与误差实验台")
                        PhyDensityLabView(subjectColor: phy)
                        actionFooter(experimentLabel: "密度实验", params: "m-V图像 / 凹液面平视 / 空心球", result: "已验证 ρ=m/V 与防残留误差顺序")
                    }
                }
            }
        }
    }

    private func actionFooter(experimentLabel: String, params: String, result: String) -> some View {
        HStack(spacing: 10) {
            Button("保存\(experimentLabel)记录") {
                onSaveRecord?(params, result)
            }
            .buttonStyle(PaperSecondaryButtonStyle())
            Spacer()
            if let onEnterPractice {
                Button("进入练习", action: onEnterPractice)
                    .buttonStyle(SubjectPrimaryButtonStyle(subject: phy))
            }
        }
    }

    // MARK: - Convex Lens (Pure G8A Light Bench with Cover & 3-Center Switches)

    private var lensContent: some View {
        let result = PhysicsSolvers.convexLens(u: u, f: f)
        let regionLabel: String = {
            if u > 2 * f + 0.05 { return "u > 2f（照相机）" }
            if abs(u - 2 * f) <= 0.05 { return "u = 2f（等大分界）" }
            if u > f + 0.05 { return "f < u < 2f（投影仪）" }
            if abs(u - f) <= 0.05 { return "u = f（不成像，平行光）" }
            return "u < f（放大镜）"
        }()

        return VStack(spacing: 16) {
            HStack(alignment: .top, spacing: 20) {
                Canvas { ctx, size in
                    drawLens(ctx: ctx, size: size, u: u, f: f, result: result)
                }
                .frame(maxWidth: .infinity, minHeight: 400)
                .background(SeptemPalette.labCanvas)
                .clipShape(RoundedRectangle(cornerRadius: SeptemRadius.card, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: SeptemRadius.card, style: .continuous)
                        .stroke(SeptemPalette.labCanvasBorder, lineWidth: 1)
                )

                VStack(spacing: 16) {
                    PaperCard(padding: 18) {
                        VStack(alignment: .leading, spacing: 14) {
                            SectionLabel("光具座参数")
                            sliderRow("物距 u", value: $u, range: 5...50, unit: "cm")
                            sliderRow("焦距 f", value: $f, range: 5...20, unit: "cm")
                            HStack(spacing: 6) {
                                FilterCapsuleButton(title: "u>2f", isSelected: abs(u - 2.8 * f) < 2, subject: phy) { u = min(2.8 * f, 50) }
                                FilterCapsuleButton(title: "u=2f", isSelected: abs(u - 2 * f) < 0.8, subject: phy) { u = min(2 * f, 50) }
                                FilterCapsuleButton(title: "f~2f", isSelected: abs(u - 1.5 * f) < 1, subject: phy) { u = min(1.5 * f, 50) }
                                FilterCapsuleButton(title: "u<f", isSelected: u < f - 0.5, subject: phy) { u = max(0.6 * f, 5) }
                            }
                            Divider()
                            Toggle("半遮挡透镜上半部", isOn: $coverHalfLens)
                                .toggleStyle(.switch)
                                .font(SeptemFonts.ui(12.5))
                                .tint(phy.main)
                            Toggle("蜡烛烧短（偏离三心一线）", isOn: $candleLow)
                                .toggleStyle(.switch)
                                .font(SeptemFonts.ui(12.5))
                                .tint(phy.main)
                        }
                    }

                    PaperCard(padding: 18, background: phy.tint, borderColor: phy.main.opacity(0.35)) {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionLabel("成像判断（八上核心）")
                            readoutRow("像的性质", result.nature)
                            readoutRow("物距区间", regionLabel)
                            readoutRow("光屏承接", result.imageDistance == nil ? "平行光无实像" : (result.isReal ? "可呈现在光屏" : "虚像仅眼可看"))
                            if coverHalfLens {
                                Text("半遮挡结论：光屏上仍成完整的像，只是光线减少而变暗。")
                                    .font(SeptemFonts.ui(11.5, weight: .medium)).foregroundStyle(SeptemPalette.success)
                            }
                            if candleLow {
                                Text("三心偏置结论：烛焰变低，过光心光线使像向上移。")
                                    .font(SeptemFonts.ui(11.5, weight: .medium)).foregroundStyle(phy.deep)
                            }
                            Text("口诀：一倍焦距分虚实，二倍焦距分大小；物近像远像变大。")
                                .font(SeptemFonts.ui(11.5)).foregroundStyle(phy.deep)
                        }
                    }
                }
                .frame(width: 295)
            }

            HStack(spacing: 10) {
                Button("重置") { u = 20.0; f = 10.0; coverHalfLens = false; candleLow = false }
                    .buttonStyle(PaperSecondaryButtonStyle())
                Button("保存为实验记录") {
                    onSaveRecord?("u=\(String(format: "%.1f", u))cm, f=\(String(format: "%.1f", f))cm, 遮挡=\(coverHalfLens ? "是" : "否")", "\(regionLabel), \(result.nature)")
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
        let scale = min(size.width / 78.0, 9.0)
        let objH: CGFloat = 76
        let objBaseY = candleLow ? cy + 28 : cy

        var axis = Path()
        axis.move(to: CGPoint(x: 28, y: cy))
        axis.addLine(to: CGPoint(x: size.width - 28, y: cy))
        ctx.stroke(axis, with: .color(Color.white.opacity(0.25)), lineWidth: 1)

        let lensH: CGFloat = 115
        var lensPath = Path()
        lensPath.move(to: CGPoint(x: cx, y: cy - lensH))
        lensPath.addQuadCurve(to: CGPoint(x: cx, y: cy + lensH), control: CGPoint(x: cx + 22, y: cy))
        lensPath.addQuadCurve(to: CGPoint(x: cx, y: cy - lensH), control: CGPoint(x: cx - 22, y: cy))
        ctx.fill(lensPath, with: .color(Color(hex: "#8AA9D8").opacity(0.22)))
        ctx.stroke(lensPath, with: .color(Color(hex: "#B5C9E8")), lineWidth: 1.5)
        if coverHalfLens {
            ctx.fill(Path(CGRect(x: cx - 18, y: cy - lensH, width: 36, height: lensH)), with: .color(Color.black.opacity(0.82)))
            ctx.draw(Text("遮挡上半部").font(SeptemFonts.ui(10.5)).foregroundStyle(Color(hex: "#E8C56B")), at: CGPoint(x: cx, y: cy - lensH - 14))
        }

        let fPx = CGFloat(f) * scale
        for (fx, lbl, major) in [(cx - fPx, "F", true), (cx + fPx, "F′", true), (cx - 2 * fPx, "2F", false), (cx + 2 * fPx, "2F′", false)] {
            guard fx > 16 && fx < size.width - 16 else { continue }
            let r: CGFloat = major ? 4 : 3
            ctx.fill(Path(ellipseIn: CGRect(x: fx - r, y: cy - r, width: r * 2, height: r * 2)), with: .color(major ? phy.main : Color.white.opacity(0.55)))
            ctx.draw(Text(lbl).font(SeptemFonts.mono(11)).foregroundStyle(Color.white.opacity(major ? 0.85 : 0.6)), at: CGPoint(x: fx, y: cy + 20))
        }

        let ox = cx - CGFloat(u) * scale
        let oy = objBaseY - objH
        drawArrow(ctx: ctx, from: CGPoint(x: ox, y: objBaseY), to: CGPoint(x: ox, y: oy), color: .white, dashed: false)
        ctx.draw(Text("物").font(SeptemFonts.ui(12)).foregroundStyle(Color.white.opacity(0.8)), at: CGPoint(x: ox, y: objBaseY + 18))

        let rayYellow = Color(hex: "#E8C56B").opacity(coverHalfLens ? 0.25 : 0.95)
        let rayCoral = Color(hex: "#E8927C")

        var r1 = Path()
        r1.move(to: CGPoint(x: ox, y: oy))
        r1.addLine(to: CGPoint(x: cx, y: oy))
        r1.addLine(to: CGPoint(x: cx + fPx * 2.8, y: oy + (cy - oy) * 2.8))
        ctx.stroke(r1, with: .color(rayYellow), lineWidth: 1.6)

        var r2 = Path()
        r2.move(to: CGPoint(x: ox, y: oy))
        let slope2 = (cy - oy) / max(cx - ox, 1)
        r2.addLine(to: CGPoint(x: cx + (size.width - cx - 30), y: cy + slope2 * (size.width - cx - 30)))
        ctx.stroke(r2, with: .color(rayCoral), lineWidth: 1.6)

        if let v = result.imageDistance, let m = result.magnification {
            let ix = cx + CGFloat(v) * scale
            let clampedIX = max(32, min(size.width - 32, ix))
            let ih = max(-145, min(145, objH * CGFloat(m)))
            let imgBaseY = cy + (cy - objBaseY) * CGFloat(m)
            let iy = max(30, min(size.height - 24, imgBaseY - ih))
            let alpha = coverHalfLens ? 0.48 : 1.0
            let iCol = (result.isReal ? Color.white : Color(hex: "#6FC7BD")).opacity(alpha)
            drawArrow(ctx: ctx, from: CGPoint(x: clampedIX, y: max(30, min(size.height - 24, imgBaseY))), to: CGPoint(x: clampedIX, y: iy), color: iCol, dashed: !result.isReal)
            ctx.draw(Text(coverHalfLens ? "像(变暗·完整)" : (candleLow ? "像(上移)" : "像")).font(SeptemFonts.ui(11.5)).foregroundStyle(iCol), at: CGPoint(x: clampedIX, y: iy > cy ? iy + 16 : iy - 16))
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

    private func sliderRow(_ title: String, value: Binding<Double>, range: ClosedRange<Double>, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title).font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.ink)
                Spacer()
                Text(unit.isEmpty ? String(format: "%.2f", value.wrappedValue) : String(format: "%.1f %@", value.wrappedValue, unit))
                    .font(SeptemFonts.mono(13, weight: .semibold))
                    .foregroundStyle(SeptemPalette.ink)
            }
            PaperSlider(value: value, range: range, tint: phy.main)
        }
    }

    private func readoutRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.ink2)
            Spacer()
            Text(value).font(SeptemFonts.mono(13, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
        }
    }
}
