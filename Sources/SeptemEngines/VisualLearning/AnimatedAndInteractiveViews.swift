import SwiftUI
import SeptemCore
import SeptemDesign

public enum VisualSceneRegistry {
    public static let annotatedScenes: Set<String> = [
        "poem_lushan", "contour_landforms", "convex_lens_bench", "lab_oxygen_prep",
        "phy_intro_experiments", "phy_uniform_motion_graphs", "phy_sound_world",
        "phy_pinhole_shadow", "phy_reflection_gallery", "phy_plane_mirror_gallery",
        "phy_refraction_gallery", "phy_dispersion_prism", "phy_eye_correction",
    ]
    public static let animationScenes: Set<String> = [
        "lens_dynamic_move", "particle_conservation", "water_cycle",
        "tense_timeline", "quadratic_vertex_trace",
        "phy_speed_graph", "phy_melting_boiling_curves",
    ]
    public static let interactiveScenes: Set<String> = [
        "pythagoras_area_proof", "sentence_syntax_tree", "atom_electron_builder",
        "phy_speed_slope", "phy_sound_wave_lab", "phy_phase_cycle",
        "phy_ray_optics_lab", "phy_lens_four_cases", "phy_density_lab",
    ]
}

public struct AnimatedLearningView: View {
    public let payload: VisualPayload
    public let subjectColor: SubjectColorSet

    @State private var t: Double = 0.0
    @State private var isPlaying: Bool = false

    public init(payload: VisualPayload, subjectColor: SubjectColorSet, initialT: Double = 0.0) {
        self.payload = payload
        self.subjectColor = subjectColor
        self._t = State(initialValue: min(max(initialT, 0.0), 1.0))
    }

    private var frames: [AnimationFrameNote] { payload.frames ?? [] }

    private var activeFrame: AnimationFrameNote? {
        guard !frames.isEmpty else { return nil }
        return frames.min(by: { abs($0.t - t) < abs($1.t - t) })
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Controls row
            HStack(spacing: 8) {
                Button(isPlaying ? "暂停" : "播放动画") { isPlaying.toggle() }
                    .buttonStyle(SubjectPrimaryButtonStyle(subject: subjectColor, compact: true))
                    .keyboardShortcut(.space, modifiers: [])
                Button("上一步") {
                    isPlaying = false
                    t = max(0, (t - 0.25))
                }
                .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                .keyboardShortcut(.leftArrow, modifiers: [])
                Button("下一步") {
                    isPlaying = false
                    t = min(1, (t + 0.25))
                }
                .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                .keyboardShortcut(.rightArrow, modifiers: [])
                Button("重置") {
                    isPlaying = false
                    t = 0
                }
                .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                .keyboardShortcut("r", modifiers: [])

                Spacer()
                if let metric = activeFrame?.metric {
                    Text(metric)
                        .font(SeptemFonts.mono(12, weight: .bold))
                        .foregroundStyle(subjectColor.deep)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(subjectColor.tint)
                        .clipShape(Capsule())
                }
            }

            // Dynamic Canvas scene
            Group {
                switch payload.animationSceneId ?? "lens_dynamic_move" {
                case "lens_dynamic_move":
                    LensDynamicCanvas(t: t)
                case "particle_conservation":
                    ParticleConservationCanvas(t: t)
                case "water_cycle":
                    WaterCycleCanvas(t: t)
                case "tense_timeline":
                    TenseTimelineCanvas(t: t)
                case "quadratic_vertex_trace":
                    QuadraticTraceCanvas(t: t)
                case "phy_speed_graph":
                    PhySpeedGraphCanvas(t: t)
                case "phy_melting_boiling_curves":
                    PhyMeltingBoilingCurvesCanvas(t: t)
                default:
                    ContentUnavailableView("未注册的动画场景：\(payload.animationSceneId ?? "nil")", systemImage: "exclamationmark.triangle")
                }
            }
            .frame(height: 258)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(SeptemPalette.border, lineWidth: 1))
            .accessibilityLabel("动态教学演示画布，当前阶段：\(activeFrame?.label ?? "初始")，进度 \(Int((t * 100).rounded()))%")

            // Scrubber slider + frame jump pills
            VStack(spacing: 8) {
                HStack(spacing: 10) {
                    Text(payload.sliderLabel ?? "进度")
                        .font(SeptemFonts.ui(12, weight: .medium))
                        .foregroundStyle(SeptemPalette.muted)
                    PaperSlider(value: $t, range: 0...1, tint: subjectColor.main)
                    Text("\(Int((t * 100).rounded()))%")
                        .font(SeptemFonts.mono(11.5))
                        .foregroundStyle(SeptemPalette.muted)
                        .frame(width: 38, alignment: .trailing)
                }

                if !frames.isEmpty {
                    HStack(spacing: 6) {
                        ForEach(frames) { fr in
                            let active = activeFrame?.id == fr.id
                            Button {
                                isPlaying = false
                                withAnimation(.easeInOut(duration: 0.2)) { t = fr.t }
                            } label: {
                                Text(fr.label)
                                    .font(SeptemFonts.ui(11.5, weight: active ? .semibold : .regular))
                                    .foregroundStyle(active ? SeptemPalette.ink : SeptemPalette.muted)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(active ? subjectColor.tint : SeptemPalette.panel2)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(active ? subjectColor.main : SeptemPalette.border, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                        Spacer()
                    }
                }
            }

            if let frame = activeFrame {
                HStack(alignment: .top, spacing: 8) {
                    Text("当前阶段 · \(frame.label)")
                        .font(SeptemFonts.ui(12.5, weight: .semibold))
                        .foregroundStyle(subjectColor.deep)
                    Text(frame.caption)
                        .font(SeptemFonts.ui(12.5))
                        .foregroundStyle(SeptemPalette.ink2)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(SeptemPalette.paper)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            }
        }
        .task(id: isPlaying) {
            guard isPlaying else { return }
            while isPlaying {
                try? await Task.sleep(for: .milliseconds(45))
                guard !Task.isCancelled, isPlaying else { break }
                if t >= 1.0 {
                    isPlaying = false
                } else {
                    t = min(1.0, t + 0.012)
                }
            }
        }
    }
}

private struct LensDynamicCanvas: View {
    let t: Double

    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            let cy = h * 0.56
            let lx = w * 0.50
            let fPx = w * 0.13 // f = 10 cm
            let uCm = 30.0 - t * 24.0 // 30 cm -> 6 cm
            let fCm = 10.0
            let uPx = (uCm / fCm) * fPx
            let objX = lx - uPx
            let objH: CGFloat = 52

            // Warm soft lab paper background
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))

            // Optical axis
            var axis = Path()
            axis.move(to: CGPoint(x: 20, y: cy))
            axis.addLine(to: CGPoint(x: w - 20, y: cy))
            ctx.stroke(axis, with: .color(Color(hex: "#99521F").opacity(0.45)), style: StrokeStyle(lineWidth: 1.3, dash: [6, 4]))

            // Mark F and 2F
            for (mul, lbl) in [(-2.0, "2F"), (-1.0, "F"), (1.0, "F'"), (2.0, "2F'")] {
                let px = lx + CGFloat(mul) * fPx
                ctx.fill(Path(ellipseIn: CGRect(x: px - 3, y: cy - 3, width: 6, height: 6)), with: .color(Color(hex: "#99521F")))
                ctx.draw(Text(lbl).font(.system(size: 11, weight: .semibold, design: .monospaced)).foregroundStyle(Color(hex: "#99521F")), at: CGPoint(x: px, y: cy + 16))
            }

            // Convex lens
            var lens = Path()
            lens.move(to: CGPoint(x: lx, y: cy - 86))
            lens.addQuadCurve(to: CGPoint(x: lx, y: cy + 86), control: CGPoint(x: lx + 20, y: cy))
            lens.addQuadCurve(to: CGPoint(x: lx, y: cy - 86), control: CGPoint(x: lx - 20, y: cy))
            ctx.fill(lens, with: .color(Color(hex: "#CFE4F0").opacity(0.85)))
            ctx.stroke(lens, with: .color(Color(hex: "#2B6B8A")), lineWidth: 2)

            // Object arrow
            drawArrow(ctx: ctx, x: objX, baseY: cy, topY: cy - objH, color: Color(hex: "#D98590"), label: "物")

            // Thin lens image calculation
            if abs(uCm - fCm) < 0.45 {
                // Parallel rays — no image
                var r1 = Path(); r1.move(to: CGPoint(x: objX, y: cy - objH)); r1.addLine(to: CGPoint(x: lx, y: cy - objH)); r1.addLine(to: CGPoint(x: w - 20, y: cy - objH + (w - 20 - lx) * (objH / fPx)))
                var r2 = Path(); r2.move(to: CGPoint(x: objX, y: cy - objH)); r2.addLine(to: CGPoint(x: w - 20, y: cy + (w - 20 - objX) * (objH / uPx)))
                ctx.stroke(r1, with: .color(Color(hex: "#E39B66")), lineWidth: 1.8)
                ctx.stroke(r2, with: .color(Color(hex: "#99521F").opacity(0.7)), lineWidth: 1.5)
                ctx.draw(Text("折射光平行射出 → 不成像").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color(hex: "#99521F")), at: CGPoint(x: lx + fPx * 1.6, y: h * 0.18))
            } else {
                let vCm = (uCm * fCm) / (uCm - fCm)
                let rawVPx = CGFloat(vCm / fCm) * fPx
                let clampedVPx = min(max(rawVPx, -w * 0.44), w * 0.45)
                let mag = -vCm / uCm
                let imgTopY = min(max(cy - objH * CGFloat(mag), 24), h - 22)
                let imgX = lx + clampedVPx
                let isReal = vCm > 0

                // Ray 1: parallel -> through F'
                var r1 = Path()
                r1.move(to: CGPoint(x: objX, y: cy - objH))
                r1.addLine(to: CGPoint(x: lx, y: cy - objH))
                r1.addLine(to: CGPoint(x: imgX, y: imgTopY))
                ctx.stroke(r1, with: .color(Color(hex: "#E39B66")), style: StrokeStyle(lineWidth: 2, dash: isReal ? [] : [5, 4]))

                // Ray 2: straight through optical center O
                var r2 = Path()
                r2.move(to: CGPoint(x: objX, y: cy - objH))
                r2.addLine(to: CGPoint(x: imgX, y: imgTopY))
                ctx.stroke(r2, with: .color(Color(hex: "#99521F").opacity(0.7)), style: StrokeStyle(lineWidth: 1.5, dash: isReal ? [] : [5, 4]))

                drawArrow(ctx: ctx, x: imgX, baseY: cy, topY: imgTopY, color: isReal ? Color(hex: "#2F7D4F") : Color(hex: "#6F94D9"), label: isReal ? "实像" : "虚像", dashed: !isReal)

                let status = isReal
                    ? String(format: "u = %.1f cm  |  v = %.1f cm  |  倒立%@实像", uCm, vCm, abs(mag) > 1.05 ? "放大" : (abs(mag) < 0.95 ? "缩小" : "等大"))
                    : String(format: "u = %.1f cm  |  v = %.1f cm (同侧)  |  正立放大虚像", uCm, abs(vCm))
                ctx.draw(Text(status).font(.system(size: 12, weight: .semibold, design: .monospaced)).foregroundStyle(Color(hex: "#22252B")), at: CGPoint(x: w * 0.5, y: 20))
            }
        }
    }

    private func drawArrow(ctx: GraphicsContext, x: CGFloat, baseY: CGFloat, topY: CGFloat, color: Color, label: String, dashed: Bool = false) {
        var line = Path()
        line.move(to: CGPoint(x: x, y: baseY))
        line.addLine(to: CGPoint(x: x, y: topY))
        ctx.stroke(line, with: .color(color), style: StrokeStyle(lineWidth: 3.5, lineCap: .round, dash: dashed ? [5, 3] : []))
        let dir: CGFloat = topY < baseY ? -1 : 1
        var head = Path()
        head.move(to: CGPoint(x: x, y: topY + dir * 2))
        head.addLine(to: CGPoint(x: x - 6, y: topY - dir * 8))
        head.addLine(to: CGPoint(x: x + 6, y: topY - dir * 8))
        head.closeSubpath()
        ctx.fill(head, with: .color(color))
        ctx.draw(Text(label).font(.system(size: 11, weight: .semibold)).foregroundStyle(color), at: CGPoint(x: x, y: topY + dir * 13))
    }
}

private struct ParticleConservationCanvas: View {
    let t: Double

    var body: some View {
        let h2Count = t >= 0.65 ? 2 : 1
        let h2oCount = t >= 0.30 ? 2 : 1
        let leftH = h2Count * 2
        let leftO = 2
        let rightH = h2oCount * 2
        let rightO = h2oCount
        let balanced = leftH == rightH && leftO == rightO

        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#F6F3FC")))

            // Equation header
            let eq = "\(h2Count == 2 ? "2" : "")H₂  +  O₂  →  \(h2oCount == 2 ? "2" : "")H₂O\(t > 0.9 ? "  (点燃)" : "")"
            ctx.draw(Text(eq).font(.system(size: 19, weight: .bold, design: .monospaced)).foregroundStyle(Color(hex: "#22252B")), at: CGPoint(x: w * 0.5, y: 30))

            // Draw H2 molecules on left
            for i in 0..<h2Count {
                let cx = w * 0.16
                let cy = h * (h2Count == 1 ? 0.48 : (i == 0 ? 0.36 : 0.60))
                drawAtom(ctx: ctx, x: cx - 15, y: cy, r: 12, color: Color(hex: "#6F94D9"), label: "H")
                drawAtom(ctx: ctx, x: cx + 15, y: cy, r: 12, color: Color(hex: "#6F94D9"), label: "H")
            }

            ctx.draw(Text("+").font(.system(size: 20, weight: .bold)).foregroundStyle(Color(hex: "#6B7079")), at: CGPoint(x: w * 0.28, y: h * 0.48))

            // O2 molecule
            drawAtom(ctx: ctx, x: w * 0.36, y: h * 0.48, r: 17, color: Color(hex: "#D98590"), label: "O")
            drawAtom(ctx: ctx, x: w * 0.415, y: h * 0.48, r: 17, color: Color(hex: "#D98590"), label: "O")

            // Arrow
            var arr = Path()
            arr.move(to: CGPoint(x: w * 0.49, y: h * 0.48))
            arr.addLine(to: CGPoint(x: w * 0.56, y: h * 0.48))
            ctx.stroke(arr, with: .color(Color(hex: "#5C468F")), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))

            // H2O molecules on right
            for i in 0..<h2oCount {
                let cx = w * 0.72
                let cy = h * (h2oCount == 1 ? 0.48 : (i == 0 ? 0.34 : 0.62))
                drawAtom(ctx: ctx, x: cx, y: cy, r: 17, color: Color(hex: "#D98590"), label: "O")
                drawAtom(ctx: ctx, x: cx - 22, y: cy + 12, r: 11, color: Color(hex: "#6F94D9"), label: "H")
                drawAtom(ctx: ctx, x: cx + 22, y: cy + 12, r: 11, color: Color(hex: "#6F94D9"), label: "H")
            }

            // Atom count bars at bottom
            let statusColor = balanced ? Color(hex: "#2F7D4F") : Color(hex: "#B33A3A")
            let barText = "左：H=\(leftH), O=\(leftO)   |   右：H=\(rightH), O=\(rightO)   ·   \(balanced ? "原子个数守恒 ✓" : "尚未配平 ✗")"
            ctx.fill(Path(roundedRect: CGRect(x: w * 0.14, y: h - 46, width: w * 0.72, height: 30), cornerRadius: 8), with: .color(statusColor.opacity(0.12)))
            ctx.draw(Text(barText).font(.system(size: 12.5, weight: .semibold, design: .monospaced)).foregroundStyle(statusColor), at: CGPoint(x: w * 0.5, y: h - 31))
        }
    }

    private func drawAtom(ctx: GraphicsContext, x: CGFloat, y: CGFloat, r: CGFloat, color: Color, label: String) {
        let rect = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
        ctx.fill(Path(ellipseIn: rect), with: .color(color))
        ctx.stroke(Path(ellipseIn: rect), with: .color(.white), lineWidth: 1.5)
        ctx.draw(Text(label).font(.system(size: 10.5, weight: .bold, design: .monospaced)).foregroundStyle(.white), at: CGPoint(x: x, y: y))
    }
}

private struct WaterCycleCanvas: View {
    let t: Double

    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#EEF6F2")))

            // Sun
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.12, y: h * 0.10, width: 46, height: 46)), with: .color(Color(hex: "#E6C16E")))

            // Ocean
            ctx.fill(Path(CGRect(x: 0, y: h * 0.70, width: w * 0.44, height: h * 0.30)), with: .color(Color(hex: "#78B2CC").opacity(0.72)))
            ctx.draw(Text("海洋").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color(hex: "#1E5168")), at: CGPoint(x: w * 0.22, y: h * 0.85))

            // Land & mountain
            var land = Path()
            land.move(to: CGPoint(x: w * 0.44, y: h))
            land.addLine(to: CGPoint(x: w * 0.44, y: h * 0.68))
            land.addLine(to: CGPoint(x: w * 0.66, y: h * 0.66))
            land.addLine(to: CGPoint(x: w * 0.80, y: h * 0.36))
            land.addLine(to: CGPoint(x: w, y: h * 0.62))
            land.addLine(to: CGPoint(x: w, y: h))
            land.closeSubpath()
            ctx.fill(land, with: .color(Color(hex: "#95C0A2").opacity(0.8)))
            ctx.draw(Text("陆地与山地").font(.system(size: 12.5, weight: .semibold)).foregroundStyle(Color(hex: "#2B563A")), at: CGPoint(x: w * 0.78, y: h * 0.84))

            // Clouds
            for (cx, cy) in [(0.24, 0.24), (0.70, 0.22)] {
                ctx.fill(Path(ellipseIn: CGRect(x: w * cx - 34, y: h * cy - 16, width: 68, height: 32)), with: .color(.white))
                ctx.stroke(Path(ellipseIn: CGRect(x: w * cx - 34, y: h * cy - 16, width: 68, height: 32)), with: .color(Color(hex: "#78B2CC").opacity(0.5)), lineWidth: 1)
            }

            // Stage arrows
            let stage = Int(min(t * 4, 3))
            drawCycleArrow(ctx: ctx, from: CGPoint(x: w * 0.22, y: h * 0.66), to: CGPoint(x: w * 0.22, y: h * 0.32), label: "1. 蒸发", active: stage == 0)
            drawCycleArrow(ctx: ctx, from: CGPoint(x: w * 0.30, y: h * 0.22), to: CGPoint(x: w * 0.64, y: h * 0.22), label: "2. 水汽输送", active: stage == 1)
            drawCycleArrow(ctx: ctx, from: CGPoint(x: w * 0.72, y: h * 0.30), to: CGPoint(x: w * 0.72, y: h * 0.56), label: "3. 降水", active: stage == 2)
            drawCycleArrow(ctx: ctx, from: CGPoint(x: w * 0.66, y: h * 0.69), to: CGPoint(x: w * 0.38, y: h * 0.72), label: "4. 径流", active: stage == 3)

            // Moving droplet marker along the cycle
            let dropPos: CGPoint
            if t < 0.33 {
                let p = t / 0.33
                dropPos = CGPoint(x: w * 0.22, y: h * (0.68 - p * 0.44))
            } else if t < 0.66 {
                let p = (t - 0.33) / 0.33
                dropPos = CGPoint(x: w * (0.24 + p * 0.46), y: h * 0.22)
            } else {
                let p = (t - 0.66) / 0.34
                dropPos = p < 0.5
                    ? CGPoint(x: w * 0.72, y: h * (0.26 + p * 0.80))
                    : CGPoint(x: w * (0.72 - (p - 0.5) * 1.0), y: h * 0.68)
            }
            ctx.fill(Path(ellipseIn: CGRect(x: dropPos.x - 9, y: dropPos.y - 9, width: 18, height: 18)), with: .color(Color(hex: "#2B6B8A")))
            ctx.stroke(Path(ellipseIn: CGRect(x: dropPos.x - 9, y: dropPos.y - 9, width: 18, height: 18)), with: .color(.white), lineWidth: 2)
        }
    }

    private func drawCycleArrow(ctx: GraphicsContext, from: CGPoint, to: CGPoint, label: String, active: Bool) {
        let color = active ? Color(hex: "#2B6B8A") : Color(hex: "#6B7079").opacity(0.45)
        var p = Path()
        p.move(to: from); p.addLine(to: to)
        ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: active ? 3.2 : 1.8, dash: active ? [] : [5, 4]))
        ctx.draw(Text(label).font(.system(size: 11.5, weight: active ? .bold : .medium)).foregroundStyle(color), at: CGPoint(x: (from.x + to.x) * 0.5 + (from.x == to.x ? 38 : 0), y: (from.y + to.y) * 0.5 + (from.y == to.y ? -14 : 0)))
    }
}

private struct TenseTimelineCanvas: View {
    let t: Double

    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#F1F9F9")))

            let ay = h * 0.54
            let pastX = w * 0.16
            let startX = w * 0.36
            let nowX = w * 0.78

            // Main horizontal timeline arrow
            var axis = Path()
            axis.move(to: CGPoint(x: 34, y: ay))
            axis.addLine(to: CGPoint(x: w - 34, y: ay))
            ctx.stroke(axis, with: .color(Color(hex: "#226A72").opacity(0.55)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))

            // Past point (一般过去时)
            ctx.fill(Path(ellipseIn: CGRect(x: pastX - 8, y: ay - 8, width: 16, height: 16)), with: .color(Color(hex: "#D98590")))
            ctx.draw(Text("一般过去时（点）").font(.system(size: 12, weight: .semibold)).foregroundStyle(Color(hex: "#8A3F4B")), at: CGPoint(x: pastX, y: ay - 26))
            ctx.draw(Text("in 2023").font(.system(size: 11, design: .monospaced)).foregroundStyle(Color(hex: "#6B7079")), at: CGPoint(x: pastX, y: ay + 24))

            // Present perfect bridge growing with t
            let bridgeEnd = startX + (nowX - startX) * CGFloat(min(max((t - 0.15) / 0.85, 0.08), 1.0))
            var bridge = Path()
            bridge.move(to: CGPoint(x: startX, y: ay))
            bridge.addLine(to: CGPoint(x: bridgeEnd, y: ay))
            ctx.stroke(bridge, with: .color(Color(hex: "#226A72")), style: StrokeStyle(lineWidth: 8, lineCap: .round))

            // Since marker
            ctx.fill(Path(ellipseIn: CGRect(x: startX - 7, y: ay - 7, width: 14, height: 14)), with: .color(Color(hex: "#226A72")))
            ctx.draw(Text("since 2023").font(.system(size: 11.5, weight: .semibold, design: .monospaced)).foregroundStyle(Color(hex: "#226A72")), at: CGPoint(x: startX, y: ay + 26))

            // Now marker
            ctx.fill(Path(ellipseIn: CGRect(x: nowX - 9, y: ay - 9, width: 18, height: 18)), with: .color(Color(hex: "#5FB2BA")))
            ctx.stroke(Path(ellipseIn: CGRect(x: nowX - 9, y: ay - 9, width: 18, height: 18)), with: .color(Color(hex: "#226A72")), lineWidth: 2)
            ctx.draw(Text("NOW 现在").font(.system(size: 12.5, weight: .bold)).foregroundStyle(Color(hex: "#226A72")), at: CGPoint(x: nowX, y: ay + 26))

            // Arc bracket for "for 2 years"
            if t >= 0.45 {
                var arc = Path()
                arc.move(to: CGPoint(x: startX, y: ay - 14))
                arc.addQuadCurve(to: CGPoint(x: bridgeEnd, y: ay - 14), control: CGPoint(x: (startX + bridgeEnd) * 0.5, y: ay - 56))
                ctx.stroke(arc, with: .color(Color(hex: "#226A72")), style: StrokeStyle(lineWidth: 2, dash: [5, 3]))
                ctx.draw(Text("for two years（持续至今）").font(.system(size: 12.5, weight: .semibold)).foregroundStyle(Color(hex: "#226A72")), at: CGPoint(x: (startX + bridgeEnd) * 0.5, y: ay - 56))
            }
        }
    }
}

private struct QuadraticTraceCanvas: View {
    let t: Double

    var body: some View {
        let a = -1.5 + t * 3.0 // -1.5 -> +1.5
        let hVal = 1.0
        let kVal = a >= 0 ? -2.0 : 3.0

        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#F2F5FC")))
            let ox = w * 0.46, oy = h * 0.54
            let scale: CGFloat = 28

            // Axes
            var axes = Path()
            axes.move(to: CGPoint(x: 24, y: oy)); axes.addLine(to: CGPoint(x: w - 24, y: oy))
            axes.move(to: CGPoint(x: ox, y: 18)); axes.addLine(to: CGPoint(x: ox, y: h - 18))
            ctx.stroke(axes, with: .color(Color(hex: "#9BA4B5")), lineWidth: 1.2)

            // Axis of symmetry x = 1
            let sx = ox + CGFloat(hVal) * scale
            var sym = Path()
            sym.move(to: CGPoint(x: sx, y: 18)); sym.addLine(to: CGPoint(x: sx, y: h - 18))
            ctx.stroke(sym, with: .color(Color(hex: "#34518F").opacity(0.45)), style: StrokeStyle(lineWidth: 1.4, dash: [5, 4]))

            // Parabola curve
            var curve = Path()
            var started = false
            for x in stride(from: -5.0, through: 6.5, by: 0.08) {
                let y = a * (x - hVal) * (x - hVal) + kVal
                let pt = CGPoint(x: ox + CGFloat(x) * scale, y: oy - CGFloat(y) * scale)
                if !started { curve.move(to: pt); started = true } else { curve.addLine(to: pt) }
            }
            ctx.stroke(curve, with: .color(Color(hex: "#34518F")), style: StrokeStyle(lineWidth: 3, lineCap: .round))

            // Vertex marker
            let vx = ox + CGFloat(hVal) * scale
            let vy = oy - CGFloat(kVal) * scale
            ctx.fill(Path(ellipseIn: CGRect(x: vx - 6, y: vy - 6, width: 12, height: 12)), with: .color(Color(hex: "#D98590")))
            ctx.stroke(Path(ellipseIn: CGRect(x: vx - 6, y: vy - 6, width: 12, height: 12)), with: .color(.white), lineWidth: 2)

            let formula = String(format: "y = %.2f(x - 1)² %@ %.0f", a, kVal >= 0 ? "+" : "-", abs(kVal))
            ctx.draw(Text(formula).font(.system(size: 13.5, weight: .bold, design: .monospaced)).foregroundStyle(Color(hex: "#34518F")), at: CGPoint(x: w * 0.24, y: 24))
            ctx.draw(Text(String(format: "顶点 (1, %.0f)", kVal)).font(.system(size: 11.5, weight: .semibold)).foregroundStyle(Color(hex: "#8A3F4B")), at: CGPoint(x: vx + 44, y: vy + (a >= 0 ? 16 : -16)))
        }
    }
}

public struct InteractiveDiagramView: View {
    public let payload: VisualPayload
    public let elements: [ChemElement]
    public let subjectColor: SubjectColorSet

    @State private var paramA: Double
    @State private var paramB: Double
    @State private var selectedSyntaxIdx: Int = 0

    public init(payload: VisualPayload, elements: [ChemElement] = [], subjectColor: SubjectColorSet) {
        self.payload = payload
        self.elements = elements
        self.subjectColor = subjectColor
        self._paramA = State(initialValue: payload.interactive?.defaultA ?? 3.0)
        self._paramB = State(initialValue: payload.interactive?.defaultB ?? 4.0)
    }

    public var body: some View {
        let spec = payload.interactive
        VStack(alignment: .leading, spacing: 12) {
            if let instructions = spec?.instructions {
                Text(instructions)
                    .font(SeptemFonts.ui(12))
                    .foregroundStyle(SeptemPalette.muted)
            }

            switch spec?.sceneId ?? "pythagoras_area_proof" {
            case "pythagoras_area_proof":
                pythagorasView
            case "sentence_syntax_tree":
                syntaxTreeView
            case "atom_electron_builder":
                atomBuilderView
            case "phy_speed_slope":
                PhySpeedSlopeLabView(subjectColor: subjectColor)
            case "phy_sound_wave_lab":
                PhySoundWaveLabView(subjectColor: subjectColor)
            case "phy_phase_cycle":
                PhyPhaseCycleView(subjectColor: subjectColor)
            case "phy_ray_optics_lab":
                PhyRayOpticsLabView(subjectColor: subjectColor)
            case "phy_lens_four_cases":
                PhyLensFourCasesView(subjectColor: subjectColor)
            case "phy_density_lab":
                PhyDensityLabView(subjectColor: subjectColor, initialModule: Int(spec?.defaultA ?? 0))
            default:
                ContentUnavailableView("未注册的交互场景：\(spec?.sceneId ?? "nil")", systemImage: "exclamationmark.triangle")
            }
        }
    }

    // 1. Pythagoras Area Proof
    private var pythagorasView: some View {
        let a = max(2.0, min(paramA, 9.0))
        let b = max(2.0, min(paramB, 12.0))
        let c = sqrt(a * a + b * b)
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ForEach([("3-4-5", 3.0, 4.0), ("5-12-13", 5.0, 12.0), ("6-8-10", 6.0, 8.0)], id: \.0) { label, pa, pb in
                    Button(label) { paramA = pa; paramB = pb }
                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                }
                Spacer()
                Button("重置") { paramA = 3.0; paramB = 4.0 }
                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
            }

            Canvas { ctx, size in
                let w = size.width, h = size.height
                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#F2F5FC")))
                let maxLeg = max(a, b)
                let unit: CGFloat = min(92 / CGFloat(maxLeg), 18)
                let baseX = w * 0.42
                let baseY = h * 0.62
                let A = CGPoint(x: baseX, y: baseY)
                let B = CGPoint(x: baseX + CGFloat(b) * unit, y: baseY)
                let C = CGPoint(x: baseX, y: baseY - CGFloat(a) * unit)

                // Square on b (bottom)
                let sqB = CGRect(x: A.x, y: A.y, width: CGFloat(b) * unit, height: CGFloat(b) * unit)
                ctx.fill(Path(sqB), with: .color(Color(hex: "#6F94D9").opacity(0.28)))
                ctx.stroke(Path(sqB), with: .color(Color(hex: "#34518F")), lineWidth: 1.5)
                ctx.draw(Text(String(format: "b² = %.0f", b * b)).font(.system(size: 11.5, weight: .bold, design: .monospaced)).foregroundStyle(Color(hex: "#34518F")), at: CGPoint(x: sqB.midX, y: sqB.midY))

                // Square on a (left)
                let sqA = CGRect(x: A.x - CGFloat(a) * unit, y: C.y, width: CGFloat(a) * unit, height: CGFloat(a) * unit)
                ctx.fill(Path(sqA), with: .color(Color(hex: "#7DB591").opacity(0.32)))
                ctx.stroke(Path(sqA), with: .color(Color(hex: "#3A6B4C")), lineWidth: 1.5)
                ctx.draw(Text(String(format: "a² = %.0f", a * a)).font(.system(size: 11.5, weight: .bold, design: .monospaced)).foregroundStyle(Color(hex: "#3A6B4C")), at: CGPoint(x: sqA.midX, y: sqA.midY))

                // Square on c (hypotenuse tilted outward)
                let dx = B.x - C.x
                let dy = B.y - C.y
                let nx = dy // outward normal perpendicular to CB
                let ny = -dx
                var sqC = Path()
                sqC.move(to: C)
                sqC.addLine(to: B)
                sqC.addLine(to: CGPoint(x: B.x + nx, y: B.y + ny))
                sqC.addLine(to: CGPoint(x: C.x + nx, y: C.y + ny))
                sqC.closeSubpath()
                ctx.fill(sqC, with: .color(Color(hex: "#E39B66").opacity(0.28)))
                ctx.stroke(sqC, with: .color(Color(hex: "#99521F")), lineWidth: 1.5)
                let cMid = CGPoint(x: (C.x + B.x + nx) * 0.5, y: (C.y + B.y + ny) * 0.5)
                ctx.draw(Text(String(format: "c² = %.1f", c * c)).font(.system(size: 11.5, weight: .bold, design: .monospaced)).foregroundStyle(Color(hex: "#99521F")), at: cMid)

                // Right triangle itself
                var tri = Path()
                tri.move(to: A); tri.addLine(to: B); tri.addLine(to: C); tri.closeSubpath()
                ctx.fill(tri, with: .color(.white))
                ctx.stroke(tri, with: .color(Color(hex: "#22252B")), lineWidth: 2.2)

                // Live equation readout
                let readout = String(format: "a² (%.0f) + b² (%.0f) = %.0f = c² (c ≈ %.2f)", a * a, b * b, a * a + b * b, c)
                ctx.draw(Text(readout).font(.system(size: 13, weight: .bold, design: .monospaced)).foregroundStyle(Color(hex: "#22252B")), at: CGPoint(x: w * 0.72, y: 24))
            }
            .frame(height: 240)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(SeptemPalette.border, lineWidth: 1))

            HStack(spacing: 16) {
                HStack(spacing: 8) {
                    Text(String(format: "a = %.0f", a)).font(SeptemFonts.mono(12, weight: .semibold)).frame(width: 44, alignment: .leading)
                    PaperSlider(value: $paramA, range: 2...9, step: 1, tint: Color(hex: "#7DB591"))
                }
                HStack(spacing: 8) {
                    Text(String(format: "b = %.0f", b)).font(SeptemFonts.mono(12, weight: .semibold)).frame(width: 44, alignment: .leading)
                    PaperSlider(value: $paramB, range: 2...12, step: 1, tint: Color(hex: "#6F94D9"))
                }
            }
        }
    }

    // 2. English Sentence Syntax Tree
    private struct SyntaxToken: Identifiable {
        let id = UUID()
        let text: String
        let role: String
        let tip: String
        let tint: Color
    }

    private var syntaxPresets: [(String, [SyntaxToken])] {
        [
            ("SVO 主谓宾", [
                SyntaxToken(text: "We", role: "主语 S", tip: "动作发出者，决定谓语动词人称与单复数。", tint: Color(hex: "#D98590")),
                SyntaxToken(text: "have learned", role: "谓语 V", tip: "现在完成时谓语：have + 过去分词。", tint: Color(hex: "#5FB2BA")),
                SyntaxToken(text: "many useful skills", role: "宾语 O", tip: "动作承受者，可由形容词修饰增强表达。", tint: Color(hex: "#6F94D9")),
                SyntaxToken(text: "since 2024.", role: "时间状语", tip: "since + 时间点，是现在完成时黄金标志词。", tint: Color(hex: "#D6B15E"))
            ]),
            ("Although 让步", [
                SyntaxToken(text: "Although", role: "让步连词", tip: "注意！英语中 although 绝对不能再与 but 连用。", tint: Color(hex: "#E39B66")),
                SyntaxToken(text: "it rained heavily,", role: "让步状语从句", tip: "从句描述先决困难，句末加逗号。", tint: Color(hex: "#A38CD6")),
                SyntaxToken(text: "we", role: "主语 S", tip: "主句独立完整，不必重复加 but。", tint: Color(hex: "#D98590")),
                SyntaxToken(text: "kept practicing.", role: "谓语+宾语", tip: "keep doing sth. 表示持续做某事。", tint: Color(hex: "#5FB2BA"))
            ]),
            ("Because 因果", [
                SyntaxToken(text: "Because", role: "原因连词", tip: "注意！because 不能与 so 同时出现在一句话里。", tint: Color(hex: "#E39B66")),
                SyntaxToken(text: "she practiced daily,", role: "原因状语从句", tip: "说明原因的完整小句。", tint: Color(hex: "#A38CD6")),
                SyntaxToken(text: "her English", role: "主语 S", tip: "名词短语作主语，单数概念。", tint: Color(hex: "#D98590")),
                SyntaxToken(text: "improved quickly.", role: "谓语+状语", tip: "副词 quickly 修饰动词 improved。", tint: Color(hex: "#7DB591"))
            ])
        ]
    }

    private var syntaxTreeView: some View {
        let idx = min(max(Int(paramA.rounded()), 0), syntaxPresets.count - 1)
        let tokens = syntaxPresets[idx].1
        let activeTok = tokens[min(selectedSyntaxIdx, tokens.count - 1)]
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                ForEach(Array(syntaxPresets.enumerated()), id: \.offset) { pIdx, preset in
                    FilterCapsuleButton(title: preset.0, isSelected: pIdx == idx, subject: subjectColor) {
                        paramA = Double(pIdx)
                        selectedSyntaxIdx = 0
                    }
                }
                Spacer()
                Button("重置") { paramA = 0; selectedSyntaxIdx = 0 }
                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
            }

            HStack(spacing: 10) {
                ForEach(Array(tokens.enumerated()), id: \.offset) { tIdx, tok in
                    let active = tIdx == selectedSyntaxIdx
                    Button {
                        selectedSyntaxIdx = tIdx
                    } label: {
                        VStack(spacing: 6) {
                            Text(tok.role)
                                .font(SeptemFonts.ui(11, weight: .semibold))
                                .foregroundStyle(active ? .white : SeptemPalette.ink2)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(active ? tok.tint : tok.tint.opacity(0.22))
                                .clipShape(Capsule())
                            Text(tok.text)
                                .font(SeptemFonts.ui(15, weight: .semibold))
                                .foregroundStyle(SeptemPalette.ink)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 14)
                        .frame(maxWidth: .infinity)
                        .background(active ? tok.tint.opacity(0.18) : SeptemPalette.paper)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(active ? tok.tint : SeptemPalette.border, lineWidth: active ? 2 : 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(alignment: .top, spacing: 10) {
                Circle().fill(activeTok.tint).frame(width: 10, height: 10).padding(.top, 5)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(activeTok.role) — \(activeTok.text)")
                        .font(SeptemFonts.ui(13, weight: .semibold))
                        .foregroundStyle(SeptemPalette.ink)
                    Text(activeTok.tip)
                        .font(SeptemFonts.ui(12.5))
                        .foregroundStyle(SeptemPalette.ink2)
                }
                Spacer()
            }
            .padding(12)
            .background(SeptemPalette.paper)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }

    // 3. Chemistry Atom Electron Builder (Z = 1...20)
    private var atomBuilderView: some View {
        let z = min(max(Int(paramA.rounded()), 1), 20)
        let el = elements.first { $0.z == z }
        let shells = el?.shells ?? Self.fallbackShells(for: z)
        let valence = shells.last ?? 1
        let trait: String = {
            if z == 2 || valence == 8 { return "稀有气体稳定结构（不易得失电子）" }
            if valence <= 3 { return "易失去 \(valence) 个电子形成阳离子（金属特征）" }
            if valence == 4 { return "常通过共用电子对形成共价键" }
            return "易得到 \(8 - valence) 个电子形成阴离子（非金属特征）"
        }()

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ForEach([("O (8)", 8.0), ("Na (11)", 11.0), ("Cl (17)", 17.0), ("Ca (20)", 20.0)], id: \.0) { label, pz in
                    FilterCapsuleButton(title: label, isSelected: Int(pz) == z, subject: subjectColor) {
                        paramA = pz
                    }
                }
                Spacer()
                Button("重置") { paramA = 11.0 }
                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
            }

            HStack(spacing: 16) {
                Canvas { ctx, size in
                    let c = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                    ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#F6F3FC")))

                    // Electron shell rings
                    for (sIdx, count) in shells.enumerated() {
                        let r = CGFloat(38 + sIdx * 24)
                        let ring = CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)
                        ctx.stroke(Path(ellipseIn: ring), with: .color(Color(hex: "#A38CD6").opacity(0.65)), lineWidth: 1.5)
                        for eIdx in 0..<count {
                            let angle = -Double.pi / 2 + Double(eIdx) * (2 * Double.pi / Double(max(count, 1)))
                            let ex = c.x + r * CGFloat(cos(angle))
                            let ey = c.y + r * CGFloat(sin(angle))
                            ctx.fill(Path(ellipseIn: CGRect(x: ex - 4.5, y: ey - 4.5, width: 9, height: 9)), with: .color(Color(hex: "#5C468F")))
                        }
                    }

                    // Nucleus
                    let nr: CGFloat = 20
                    ctx.fill(Path(ellipseIn: CGRect(x: c.x - nr, y: c.y - nr, width: nr * 2, height: nr * 2)), with: .color(Color(hex: "#A38CD6")))
                    ctx.draw(Text("+\(z)").font(.system(size: 13, weight: .bold, design: .monospaced)).foregroundStyle(.white), at: c)
                }
                .frame(width: 280, height: 220)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(SeptemPalette.border, lineWidth: 1))

                VStack(alignment: .leading, spacing: 10) {
                    Text("\(el?.zh ?? "元素") \(el?.symbol ?? "Z=\(z)")")
                        .font(SeptemFonts.ui(20, weight: .bold))
                        .foregroundStyle(SeptemPalette.ink)
                    Text("原子序数 Z = \(z)  ·  核内质子 +\(z)")
                        .font(SeptemFonts.mono(13))
                        .foregroundStyle(subjectColor.deep)
                    Text("核外电子排布：\(shells.map(String.init).joined(separator: " , "))")
                        .font(SeptemFonts.mono(14, weight: .bold))
                        .foregroundStyle(SeptemPalette.ink)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(subjectColor.tint)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    Text("最外层电子数：\(valence) 个")
                        .font(SeptemFonts.ui(13, weight: .semibold))
                        .foregroundStyle(SeptemPalette.ink2)
                    Text(trait)
                        .font(SeptemFonts.ui(12.5))
                        .foregroundStyle(SeptemPalette.muted)
                        .lineSpacing(3)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack(spacing: 10) {
                Text("原子序数 Z").font(SeptemFonts.ui(12, weight: .medium)).foregroundStyle(SeptemPalette.muted)
                PaperSlider(value: $paramA, range: 1...20, step: 1, tint: subjectColor.main)
                Text("\(z)").font(SeptemFonts.mono(12, weight: .bold)).frame(width: 28)
            }
        }
    }

    private static func fallbackShells(for z: Int) -> [Int] {
        if z <= 2 { return [z] }
        if z <= 10 { return [2, z - 2] }
        if z <= 18 { return [2, 8, z - 10] }
        return [2, 8, 8, z - 18]
    }
}

struct PaperSlider: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    var step: Double? = nil
    let tint: Color

    var body: some View {
        GeometryReader { geo in
            let w = max(geo.size.width, 1)
            let span = max(range.upperBound - range.lowerBound, 1e-6)
            let ratio = min(max((value - range.lowerBound) / span, 0), 1)
            let thumbX = w * ratio
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(SeptemPalette.border)
                    .frame(height: 6)
                Capsule()
                    .fill(tint)
                    .frame(width: max(6, thumbX), height: 6)
                Circle()
                    .fill(.white)
                    .frame(width: 16, height: 16)
                    .overlay(Circle().stroke(tint, lineWidth: 2))
                    .shadow(color: Color.black.opacity(0.12), radius: 2, y: 1)
                    .position(x: min(max(thumbX, 8), w - 8), y: geo.size.height * 0.5)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { g in
                        let frac = min(max(g.location.x / w, 0), 1)
                        var next = range.lowerBound + Double(frac) * span
                        if let step, step > 0 {
                            next = (next / step).rounded() * step
                        }
                        value = min(max(next, range.lowerBound), range.upperBound)
                    }
            )
        }
        .frame(height: 20)
    }
}
