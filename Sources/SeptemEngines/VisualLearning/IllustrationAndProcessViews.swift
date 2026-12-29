import SwiftUI
import SeptemCore
import SeptemDesign

public struct AnnotatedIllustrationView: View {
    public let payload: VisualPayload
    public let subjectColor: SubjectColorSet

    @State private var selectedPinId: String? = nil
    @State private var hideLabelsForQuiz: Bool = false
    @State private var revealedIds: Set<String> = []
    @State private var isZoomed: Bool = false

    public init(payload: VisualPayload, subjectColor: SubjectColorSet, initialSelectedIndex: Int? = nil) {
        self.payload = payload
        self.subjectColor = subjectColor
        if let idx = initialSelectedIndex, let match = payload.pins?.first(where: { $0.index == idx }) {
            self._selectedPinId = State(initialValue: match.id)
        } else {
            self._selectedPinId = State(initialValue: payload.pins?.first?.id)
        }
    }

    private var pins: [IllustrationPin] { (payload.pins ?? []).sorted { $0.index < $1.index } }

    private var selectedPin: IllustrationPin? {
        if let id = selectedPinId { return pins.first { $0.id == id } }
        return pins.first
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Controls toolbar
            HStack(spacing: 8) {
                Text(payload.sceneCaption ?? "点击图中编号查看对应知识点标注。")
                    .font(SeptemFonts.ui(12))
                    .foregroundStyle(SeptemPalette.muted)
                    .lineLimit(1)
                Spacer()
                Button(hideLabelsForQuiz ? "显示标注" : "隐藏标注自测") {
                    hideLabelsForQuiz.toggle()
                    if !hideLabelsForQuiz { revealedIds.removeAll() }
                }
                .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                .keyboardShortcut("h", modifiers: [])

                Button(isZoomed ? "1× 复原" : "1.3× 放大") {
                    withAnimation(.easeInOut(duration: 0.2)) { isZoomed.toggle() }
                }
                .buttonStyle(PaperSecondaryButtonStyle(compact: true))

                Button("下一标注") {
                    guard !pins.isEmpty else { return }
                    let curIdx = pins.firstIndex { $0.id == selectedPinId } ?? -1
                    let next = pins[(curIdx + 1) % pins.count]
                    selectedPinId = next.id
                    revealedIds.insert(next.id)
                }
                .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                .keyboardShortcut(.rightArrow, modifiers: [])
            }

            // Vector Scene + Interactive Pins
            Group {
                if isZoomed {
                    ScrollView([.horizontal, .vertical], showsIndicators: false) {
                        sceneWithPins(width: 1120, height: 390)
                    }
                } else {
                    sceneWithPins(width: nil, height: 290)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 290)
            .background(SeptemPalette.paper)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(SeptemPalette.border, lineWidth: 1))

            // Active Pin Detail Card
            if let pin = selectedPin {
                HStack(alignment: .top, spacing: 12) {
                    Text("\(pin.index)")
                        .font(SeptemFonts.mono(14, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 28, height: 28)
                        .background(subjectColor.deep)
                        .clipShape(Circle())
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 8) {
                            Text(pin.title)
                                .font(SeptemFonts.ui(13.5, weight: .semibold))
                                .foregroundStyle(SeptemPalette.ink)
                            if let tip = pin.tip {
                                Text(tip)
                                    .font(SeptemFonts.ui(11, weight: .medium))
                                    .foregroundStyle(subjectColor.deep)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2)
                                    .background(subjectColor.tint)
                                    .clipShape(Capsule())
                            }
                        }
                        Text(pin.detail)
                            .font(SeptemFonts.ui(12.5))
                            .foregroundStyle(SeptemPalette.ink2)
                            .lineSpacing(3)
                    }
                    Spacer()
                }
                .padding(12)
                .background(SeptemPalette.paper)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(subjectColor.main.opacity(0.45), lineWidth: 1))
            }
        }
    }

    private func sceneWithPins(width: CGFloat?, height: CGFloat) -> some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                sceneCanvas(payload.sceneId ?? "poem_lushan")
                    .accessibilityLabel(payload.sceneCaption ?? "知识标注示意图")

                // Subtle vector leader lines linking each anchor point to its callout pin
                Canvas { ctx, size in
                    for pin in pins {
                        let anchor = CGPoint(x: pin.x * size.width, y: pin.y * size.height)
                        let active = selectedPin?.id == pin.id
                        let dirX: CGFloat = pin.x > 0.65 ? -16 : 16
                        let dirY: CGFloat = pin.y < 0.30 ? 14 : -14
                        let tip = CGPoint(x: anchor.x + dirX, y: anchor.y + dirY)
                        let color = active ? subjectColor.deep : subjectColor.main.opacity(0.75)

                        var leader = Path()
                        leader.move(to: anchor)
                        leader.addLine(to: tip)
                        ctx.stroke(leader, with: .color(color), style: StrokeStyle(lineWidth: active ? 2.0 : 1.3, lineCap: .round))

                        let dotR: CGFloat = active ? 3.5 : 2.5
                        ctx.fill(
                            Path(ellipseIn: CGRect(x: tip.x - dotR, y: tip.y - dotR, width: dotR * 2, height: dotR * 2)),
                            with: .color(color)
                        )
                        ctx.stroke(
                            Path(ellipseIn: CGRect(x: tip.x - dotR, y: tip.y - dotR, width: dotR * 2, height: dotR * 2)),
                            with: .color(.white),
                            lineWidth: 1
                        )
                    }
                }
                .allowsHitTesting(false)

                ForEach(pins) { pin in
                    let active = selectedPin?.id == pin.id
                    let showLabel = !hideLabelsForQuiz || revealedIds.contains(pin.id)
                    Button {
                        selectedPinId = pin.id
                        revealedIds.insert(pin.id)
                    } label: {
                        HStack(spacing: 5) {
                            Text("\(pin.index)")
                                .font(SeptemFonts.mono(12, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 24, height: 24)
                                .background(active ? subjectColor.deep : subjectColor.main)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(.white, lineWidth: 2))
                            if showLabel {
                                Text(pin.title)
                                    .font(SeptemFonts.ui(11.5, weight: active ? .semibold : .medium))
                                    .foregroundStyle(SeptemPalette.ink)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(SeptemPalette.panel.opacity(0.94))
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(active ? subjectColor.deep : SeptemPalette.border, lineWidth: 1))
                            }
                        }
                        .shadow(color: Color.black.opacity(0.10), radius: 4, y: 2)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("标注 \(pin.index)：\(pin.title)")
                    .position(x: pin.x * w, y: pin.y * h)
                }
            }
        }
        .frame(width: width, height: height)
    }

    @ViewBuilder
    private func sceneCanvas(_ sceneId: String) -> some View {
        switch sceneId {
        case "poem_lushan":
            LushanSceneCanvas()
        case "contour_landforms":
            ContourLandformsCanvas()
        case "convex_lens_bench":
            ConvexBenchCanvas()
        case "lab_oxygen_prep":
            OxygenPrepCanvas()
        case "phy_intro_experiments":
            PhyIntroExperimentsCanvas()
        case "phy_uniform_motion_graphs":
            PhyUniformMotionGraphsCanvas()
        case "phy_sound_world":
            PhySoundWorldCanvas()
        case "phy_pinhole_shadow":
            PhyPinholeShadowCanvas()
        case "phy_reflection_gallery":
            PhyReflectionGalleryCanvas()
        case "phy_plane_mirror_gallery":
            PhyPlaneMirrorGalleryCanvas()
        case "phy_refraction_gallery":
            PhyRefractionGalleryCanvas()
        case "phy_dispersion_prism":
            PhyDispersionPrismCanvas()
        case "phy_eye_correction":
            PhyEyeCorrectionCanvas()
        default:
            ContentUnavailableView("未注册的示意图场景：\(sceneId)", systemImage: "exclamationmark.triangle")
        }
    }
}

private struct LushanSceneCanvas: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            // Soft sky wash
            let sky = Gradient(colors: [Color(hex: "#F6ECEE"), Color(hex: "#F8F6F1")])
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(sky, startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))

            // Sun halo
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.72, y: h * 0.08, width: 52, height: 52)), with: .color(Color(hex: "#EED7C5").opacity(0.65)))

            // Distant mist ridge
            var m1 = Path()
            m1.move(to: CGPoint(x: 0, y: h))
            m1.addLine(to: CGPoint(x: 0, y: h * 0.54))
            m1.addCurve(to: CGPoint(x: w * 0.42, y: h * 0.34), control1: CGPoint(x: w * 0.16, y: h * 0.40), control2: CGPoint(x: w * 0.30, y: h * 0.38))
            m1.addCurve(to: CGPoint(x: w * 0.78, y: h * 0.18), control1: CGPoint(x: w * 0.56, y: h * 0.32), control2: CGPoint(x: w * 0.68, y: h * 0.16))
            m1.addLine(to: CGPoint(x: w, y: h * 0.42))
            m1.addLine(to: CGPoint(x: w, y: h))
            m1.closeSubpath()
            ctx.fill(m1, with: .color(Color(hex: "#D9C3C7").opacity(0.65)))

            // Mid ridge (横看成岭)
            var m2 = Path()
            m2.move(to: CGPoint(x: 0, y: h))
            m2.addLine(to: CGPoint(x: 0, y: h * 0.66))
            m2.addCurve(to: CGPoint(x: w * 0.32, y: h * 0.49), control1: CGPoint(x: w * 0.12, y: h * 0.52), control2: CGPoint(x: w * 0.22, y: h * 0.47))
            m2.addCurve(to: CGPoint(x: w * 0.62, y: h * 0.52), control1: CGPoint(x: w * 0.44, y: h * 0.52), control2: CGPoint(x: w * 0.52, y: h * 0.54))
            m2.addCurve(to: CGPoint(x: w * 0.84, y: h * 0.30), control1: CGPoint(x: w * 0.70, y: h * 0.46), control2: CGPoint(x: w * 0.77, y: h * 0.29))
            m2.addLine(to: CGPoint(x: w, y: h * 0.55))
            m2.addLine(to: CGPoint(x: w, y: h))
            m2.closeSubpath()
            ctx.fill(m2, with: .color(Color(hex: "#C598A0").opacity(0.75)))

            // Foreground valley & mist
            var mist = Path()
            mist.addEllipse(in: CGRect(x: w * 0.08, y: h * 0.68, width: w * 0.68, height: 42))
            ctx.fill(mist, with: .color(Color.white.opacity(0.45)))

            // Sightline arrows representing viewer perspective
            var sight = Path()
            sight.move(to: CGPoint(x: w * 0.52, y: h * 0.72))
            sight.addLine(to: CGPoint(x: w * 0.22, y: h * 0.62))
            sight.move(to: CGPoint(x: w * 0.52, y: h * 0.72))
            sight.addLine(to: CGPoint(x: w * 0.78, y: h * 0.34))
            ctx.stroke(sight, with: .color(Color(hex: "#8A3F4B").opacity(0.5)), style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))

            // Subtle viewer figure marker
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.505, y: h * 0.74, width: 10, height: 10)), with: .color(Color(hex: "#8A3F4B")))
            ctx.draw(Text("观者位置").font(.system(size: 11, weight: .medium)).foregroundStyle(Color(hex: "#8A3F4B")), at: CGPoint(x: w * 0.51, y: h * 0.85))
        }
    }
}

private struct ContourLandformsCanvas: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#EFF5F0")))

            // Left peak concentric contours
            for (i, r) in [0.22, 0.17, 0.12, 0.07].enumerated() {
                let rect = CGRect(x: w * 0.30 - w * r, y: h * 0.38 - h * r * 1.15, width: w * r * 2, height: h * r * 2.3)
                ctx.stroke(Path(ellipseIn: rect), with: .color(Color(hex: "#4E8261").opacity(0.45 + Double(i) * 0.12)), lineWidth: 1.6)
            }
            // Right peak concentric contours
            for (i, r) in [0.18, 0.13, 0.08].enumerated() {
                let rect = CGRect(x: w * 0.68 - w * r * 0.85, y: h * 0.36 - h * r * 1.1, width: w * r * 1.7, height: h * r * 2.2)
                ctx.stroke(Path(ellipseIn: rect), with: .color(Color(hex: "#4E8261").opacity(0.45 + Double(i) * 0.12)), lineWidth: 1.6)
            }
            // Saddle dashed line
            var saddle = Path()
            saddle.move(to: CGPoint(x: w * 0.42, y: h * 0.42))
            saddle.addLine(to: CGPoint(x: w * 0.58, y: h * 0.42))
            ctx.stroke(saddle, with: .color(Color(hex: "#3A6B4C").opacity(0.6)), style: StrokeStyle(lineWidth: 1.4, dash: [4, 3]))

            // Valley blue stream (凸高为谷)
            var stream = Path()
            stream.move(to: CGPoint(x: w * 0.50, y: h * 0.52))
            stream.addCurve(to: CGPoint(x: w * 0.62, y: h * 0.96), control1: CGPoint(x: w * 0.54, y: h * 0.68), control2: CGPoint(x: w * 0.58, y: h * 0.82))
            ctx.stroke(stream, with: .color(Color(hex: "#4A8FC2")), style: StrokeStyle(lineWidth: 3, lineCap: .round))

            // Cliff overlapping contour arcs
            for k in 0..<4 {
                var cliff = Path()
                let dx = CGFloat(k) * 2.2
                cliff.move(to: CGPoint(x: w * 0.78 + dx, y: h * 0.28))
                cliff.addCurve(to: CGPoint(x: w * 0.82 + dx, y: h * 0.66), control1: CGPoint(x: w * 0.84 + dx, y: h * 0.40), control2: CGPoint(x: w * 0.84 + dx, y: h * 0.54))
                ctx.stroke(cliff, with: .color(Color(hex: "#7A5F17")), lineWidth: 2)
            }

            // Ridge contour bumps
            for k in 0..<3 {
                var ridge = Path()
                let oy = CGFloat(k) * 18
                ridge.move(to: CGPoint(x: w * 0.14, y: h * 0.58 + oy))
                ridge.addQuadCurve(to: CGPoint(x: w * 0.36, y: h * 0.66 + oy), control: CGPoint(x: w * 0.22, y: h * 0.76 + oy))
                ctx.stroke(ridge, with: .color(Color(hex: "#8A6F32").opacity(0.6)), lineWidth: 1.5)
            }

            // Elevation labels
            ctx.draw(Text("500m").font(.system(size: 10, design: .monospaced)).foregroundStyle(Color(hex: "#3A6B4C")), at: CGPoint(x: w * 0.30, y: h * 0.26))
            ctx.draw(Text("300m").font(.system(size: 10, design: .monospaced)).foregroundStyle(Color(hex: "#3A6B4C")), at: CGPoint(x: w * 0.16, y: h * 0.46))
            ctx.draw(Text("溪流").font(.system(size: 10, weight: .medium)).foregroundStyle(Color(hex: "#2B6B8A")), at: CGPoint(x: w * 0.64, y: h * 0.86))
        }
    }
}

private struct ConvexBenchCanvas: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))

            let axisY = h * 0.50
            // Optical axis (三心一线)
            var axis = Path()
            axis.move(to: CGPoint(x: w * 0.08, y: axisY))
            axis.addLine(to: CGPoint(x: w * 0.92, y: axisY))
            ctx.stroke(axis, with: .color(Color(hex: "#99521F").opacity(0.55)), style: StrokeStyle(lineWidth: 1.5, dash: [7, 5]))

            // Bench rail
            let rail = CGRect(x: w * 0.10, y: h * 0.76, width: w * 0.80, height: 14)
            ctx.fill(Path(roundedRect: rail, cornerRadius: 4), with: .color(Color(hex: "#D5CEC4")))
            for tick in stride(from: 0.14, through: 0.86, by: 0.06) {
                var t = Path()
                t.move(to: CGPoint(x: w * tick, y: h * 0.76))
                t.addLine(to: CGPoint(x: w * tick, y: h * 0.80))
                ctx.stroke(t, with: .color(Color(hex: "#6B7079")), lineWidth: 1)
            }

            // Candle
            let cx = w * 0.18
            ctx.fill(Path(CGRect(x: cx - 7, y: h * 0.56, width: 14, height: h * 0.20)), with: .color(Color(hex: "#D98590")))
            var flame = Path()
            flame.move(to: CGPoint(x: cx, y: h * 0.42))
            flame.addQuadCurve(to: CGPoint(x: cx, y: h * 0.56), control: CGPoint(x: cx + 11, y: h * 0.50))
            flame.addQuadCurve(to: CGPoint(x: cx, y: h * 0.42), control: CGPoint(x: cx - 11, y: h * 0.50))
            ctx.fill(flame, with: .color(Color(hex: "#E39B66")))

            // Convex Lens
            let lx = w * 0.50
            var lens = Path()
            lens.move(to: CGPoint(x: lx, y: h * 0.20))
            lens.addQuadCurve(to: CGPoint(x: lx, y: h * 0.74), control: CGPoint(x: lx + 26, y: h * 0.47))
            lens.addQuadCurve(to: CGPoint(x: lx, y: h * 0.20), control: CGPoint(x: lx - 26, y: h * 0.47))
            ctx.fill(lens, with: .color(Color(hex: "#CFE4F0").opacity(0.85)))
            ctx.stroke(lens, with: .color(Color(hex: "#2B6B8A")), lineWidth: 2)

            // Rays
            var r1 = Path()
            r1.move(to: CGPoint(x: cx, y: h * 0.43))
            r1.addLine(to: CGPoint(x: lx, y: h * 0.43))
            r1.addLine(to: CGPoint(x: w * 0.80, y: h * 0.57))
            var r2 = Path()
            r2.move(to: CGPoint(x: cx, y: h * 0.43))
            r2.addLine(to: CGPoint(x: w * 0.80, y: h * 0.57))
            ctx.stroke(r1, with: .color(Color(hex: "#E39B66")), lineWidth: 1.8)
            ctx.stroke(r2, with: .color(Color(hex: "#99521F").opacity(0.7)), lineWidth: 1.4)

            // Screen
            let sx = w * 0.80
            ctx.fill(Path(roundedRect: CGRect(x: sx - 5, y: h * 0.28, width: 10, height: h * 0.48), cornerRadius: 3), with: .color(Color(hex: "#EFECE6")))
            ctx.stroke(Path(roundedRect: CGRect(x: sx - 5, y: h * 0.28, width: 10, height: h * 0.48), cornerRadius: 3), with: .color(Color(hex: "#4A4E56")), lineWidth: 1.8)
        }
    }
}

private struct OxygenPrepCanvas: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#F6F3FC")))

            // Test tube tilted slightly downward
            ctx.withCGContext { cg in
                cg.saveGState()
                cg.translateBy(x: w * 0.30, y: h * 0.36)
                cg.rotate(by: 0.16)
                let rect = CGRect(x: -90, y: -16, width: 180, height: 32)
                cg.setFillColor(NSColor(Color.white).cgColor)
                cg.setStrokeColor(NSColor(Color(hex: "#5C468F")).cgColor)
                cg.setLineWidth(2.2)
                let path = CGPath(roundedRect: rect, cornerWidth: 14, cornerHeight: 14, transform: nil)
                cg.addPath(path)
                cg.drawPath(using: .fillStroke)
                // KMnO4 powder
                cg.setFillColor(NSColor(Color(hex: "#6B4C8A").opacity(0.75)).cgColor)
                cg.fill(CGRect(x: -74, y: -2, width: 64, height: 15))
                // Cotton plug
                cg.setFillColor(NSColor(Color(hex: "#E8E4DC")).cgColor)
                cg.fill(CGRect(x: 60, y: -11, width: 16, height: 22))
                cg.restoreGState()
            }

            // Alcohol lamp
            ctx.fill(Path(roundedRect: CGRect(x: w * 0.20, y: h * 0.64, width: 52, height: 34), cornerRadius: 8), with: .color(Color(hex: "#DCE9F2")))
            ctx.stroke(Path(roundedRect: CGRect(x: w * 0.20, y: h * 0.64, width: 52, height: 34), cornerRadius: 8), with: .color(Color(hex: "#4A4E56")), lineWidth: 1.8)
            var flame = Path()
            flame.move(to: CGPoint(x: w * 0.236, y: h * 0.49))
            flame.addQuadCurve(to: CGPoint(x: w * 0.236, y: h * 0.64), control: CGPoint(x: w * 0.26, y: h * 0.56))
            flame.addQuadCurve(to: CGPoint(x: w * 0.236, y: h * 0.49), control: CGPoint(x: w * 0.21, y: h * 0.56))
            ctx.fill(flame, with: .color(Color(hex: "#E39B66")))

            // Delivery tube
            var tube = Path()
            tube.move(to: CGPoint(x: w * 0.42, y: h * 0.41))
            tube.addLine(to: CGPoint(x: w * 0.56, y: h * 0.41))
            tube.addLine(to: CGPoint(x: w * 0.56, y: h * 0.72))
            tube.addLine(to: CGPoint(x: w * 0.74, y: h * 0.72))
            tube.addLine(to: CGPoint(x: w * 0.74, y: h * 0.62))
            ctx.stroke(tube, with: .color(Color(hex: "#5C468F")), style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round))

            // Water trough
            ctx.fill(Path(CGRect(x: w * 0.64, y: h * 0.62, width: w * 0.26, height: h * 0.22)), with: .color(Color(hex: "#CBE4F2").opacity(0.65)))
            ctx.stroke(Path(CGRect(x: w * 0.64, y: h * 0.56, width: w * 0.26, height: h * 0.28)), with: .color(Color(hex: "#2B6B8A")), lineWidth: 2)

            // Inverted collection bottle
            ctx.fill(Path(roundedRect: CGRect(x: w * 0.72, y: h * 0.30, width: 62, height: h * 0.42), cornerRadius: 8), with: .color(Color.white.opacity(0.8)))
            ctx.stroke(Path(roundedRect: CGRect(x: w * 0.72, y: h * 0.30, width: 62, height: h * 0.42), cornerRadius: 8), with: .color(Color(hex: "#5C468F")), lineWidth: 1.8)
            // Bubbles
            for (bx, by) in [(0.75, 0.56), (0.76, 0.49), (0.74, 0.42)] {
                ctx.fill(Path(ellipseIn: CGRect(x: w * bx, y: h * by, width: 7, height: 7)), with: .color(Color(hex: "#A38CD6").opacity(0.75)))
            }
            ctx.draw(Text("O₂").font(.system(size: 13, weight: .bold, design: .monospaced)).foregroundStyle(Color(hex: "#5C468F")), at: CGPoint(x: w * 0.763, y: h * 0.36))
        }
    }
}

public struct ProcessDiagramView: View {
    public let payload: VisualPayload
    public let subjectColor: SubjectColorSet

    @State private var activeIndex: Int = 0
    @State private var isPlaying: Bool = false

    public init(payload: VisualPayload, subjectColor: SubjectColorSet) {
        self.payload = payload
        self.subjectColor = subjectColor
    }

    private var steps: [ProcessStep] { payload.steps ?? [] }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Button(isPlaying ? "暂停" : "自动播放") { isPlaying.toggle() }
                    .buttonStyle(SubjectPrimaryButtonStyle(subject: subjectColor, compact: true))
                    .keyboardShortcut(.space, modifiers: [])
                Button("上一步") {
                    guard !steps.isEmpty else { return }
                    activeIndex = max(0, activeIndex - 1)
                }
                .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                .keyboardShortcut(.leftArrow, modifiers: [])
                Button("下一步") {
                    guard !steps.isEmpty else { return }
                    activeIndex = min(steps.count - 1, activeIndex + 1)
                }
                .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                .keyboardShortcut(.rightArrow, modifiers: [])
                Button("重置") {
                    isPlaying = false
                    activeIndex = 0
                }
                .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                .keyboardShortcut("r", modifiers: [])
                Spacer()
                Text("步骤 \(min(activeIndex + 1, max(steps.count, 1)))/\(steps.count)")
                    .font(SeptemFonts.mono(12))
                    .foregroundStyle(SeptemPalette.muted)
            }

            HStack(spacing: 8) {
                ForEach(Array(steps.enumerated()), id: \.element.id) { idx, step in
                    let active = idx == activeIndex
                    Button {
                        activeIndex = idx
                        isPlaying = false
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("0\(step.stepNo)")
                                    .font(SeptemFonts.mono(11.5, weight: .bold))
                                    .foregroundStyle(active ? .white : subjectColor.deep)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2)
                                    .background(active ? subjectColor.deep : subjectColor.tint)
                                    .clipShape(Capsule())
                                Spacer()
                                if let tag = step.tag {
                                    Text(tag)
                                        .font(SeptemFonts.ui(10, weight: .medium))
                                        .foregroundStyle(subjectColor.deep)
                                }
                            }
                            Text(step.title)
                                .font(SeptemFonts.ui(13.5, weight: .semibold))
                                .foregroundStyle(SeptemPalette.ink)
                                .lineLimit(1)
                            Text(step.summary)
                                .font(SeptemFonts.ui(11.5))
                                .foregroundStyle(SeptemPalette.muted)
                                .lineLimit(2)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(active ? subjectColor.tint.opacity(0.8) : SeptemPalette.paper)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(active ? subjectColor.deep : SeptemPalette.border, lineWidth: active ? 1.8 : 1)
                        )
                    }
                    .buttonStyle(.plain)

                    if idx < steps.count - 1 {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(idx < activeIndex ? subjectColor.deep : SeptemPalette.orbitLine)
                    }
                }
            }

            if activeIndex < steps.count {
                let current = steps[activeIndex]
                VStack(alignment: .leading, spacing: 4) {
                    Text("第 \(current.stepNo) 步 · \(current.title)")
                        .font(SeptemFonts.ui(13, weight: .semibold))
                        .foregroundStyle(subjectColor.deep)
                    Text(current.detail)
                        .font(SeptemFonts.ui(13))
                        .foregroundStyle(SeptemPalette.ink2)
                        .lineSpacing(3)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(SeptemPalette.paper)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
        .task(id: isPlaying) {
            guard isPlaying, !steps.isEmpty else { return }
            while isPlaying {
                try? await Task.sleep(for: .seconds(1.8))
                guard !Task.isCancelled, isPlaying else { break }
                if activeIndex < steps.count - 1 {
                    activeIndex += 1
                } else {
                    isPlaying = false
                }
            }
        }
    }
}

public struct VisualTimelineView: View {
    public let payload: VisualPayload
    public let subjectColor: SubjectColorSet

    @State private var selectedIndex: Int = 0
    @State private var zoomScale: CGFloat = 1.0

    public init(payload: VisualPayload, subjectColor: SubjectColorSet) {
        self.payload = payload
        self.subjectColor = subjectColor
    }

    private var items: [VisualTimelineItem] { payload.timelineItems ?? [] }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text("缩放跨度")
                    .font(SeptemFonts.ui(12, weight: .medium))
                    .foregroundStyle(SeptemPalette.muted)
                ForEach([("0.8× 全览", CGFloat(0.8)), ("1.0× 标准", CGFloat(1.0)), ("1.4× 展开", CGFloat(1.4))], id: \.0) { label, scale in
                    FilterCapsuleButton(title: label, isSelected: abs(zoomScale - scale) < 0.01, subject: subjectColor) {
                        withAnimation(.easeInOut(duration: 0.2)) { zoomScale = scale }
                    }
                }
                Spacer()
                Text("共 \(items.count) 个节点")
                    .font(SeptemFonts.mono(11.5))
                    .foregroundStyle(SeptemPalette.muted)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                        let active = idx == selectedIndex
                        Button {
                            selectedIndex = idx
                        } label: {
                            VStack(spacing: 8) {
                                Text(item.label)
                                    .font(SeptemFonts.mono(12, weight: .bold))
                                    .foregroundStyle(active ? subjectColor.deep : SeptemPalette.muted)
                                ZStack {
                                    Rectangle()
                                        .fill(subjectColor.main.opacity(0.4))
                                        .frame(height: 3)
                                    Circle()
                                        .fill(active ? subjectColor.deep : SeptemPalette.panel)
                                        .frame(width: active ? 18 : 13, height: active ? 18 : 13)
                                        .overlay(Circle().stroke(subjectColor.deep, lineWidth: 2))
                                }
                                .frame(width: 122 * zoomScale)
                                Text(item.title)
                                    .font(SeptemFonts.ui(12.5, weight: active ? .semibold : .medium))
                                    .foregroundStyle(SeptemPalette.ink)
                                    .lineLimit(1)
                                if let era = item.era {
                                    Text(era)
                                        .font(SeptemFonts.ui(10.5))
                                        .foregroundStyle(subjectColor.deep)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 2)
                                        .background(subjectColor.tint)
                                        .clipShape(Capsule())
                                }
                            }
                            .padding(.vertical, 10)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(item.label)，\(item.title)\(item.era.map { "，\($0)" } ?? "")")
                    }
                }
                .padding(.horizontal, 8)
            }
            .background(SeptemPalette.paper)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(SeptemPalette.border, lineWidth: 1))

            if selectedIndex < items.count {
                let it = items[selectedIndex]
                HStack(alignment: .top, spacing: 14) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("\(it.label) · \(it.title)")
                            .font(SeptemFonts.ui(14, weight: .semibold))
                            .foregroundStyle(SeptemPalette.ink)
                        Text(it.summary)
                            .font(SeptemFonts.ui(13))
                            .foregroundStyle(SeptemPalette.ink2)
                    }
                    Spacer()
                    if let impact = it.impact {
                        Text(impact)
                            .font(SeptemFonts.ui(11.5, weight: .semibold))
                            .foregroundStyle(subjectColor.deep)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(subjectColor.tint)
                            .clipShape(Capsule())
                    }
                }
                .padding(12)
                .background(SeptemPalette.paper)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
    }
}

public struct ComparisonVisualView: View {
    public let payload: VisualPayload
    public let subjectColor: SubjectColorSet

    public init(payload: VisualPayload, subjectColor: SubjectColorSet) {
        self.payload = payload
        self.subjectColor = subjectColor
    }

    public var body: some View {
        let cols = payload.columns ?? []
        let rows = payload.comparisonRows ?? []
        VStack(alignment: .leading, spacing: 10) {
            VStack(spacing: 0) {
                if !cols.isEmpty {
                    HStack(spacing: 0) {
                        ForEach(Array(cols.enumerated()), id: \.offset) { i, col in
                            Text(col)
                                .font(SeptemFonts.ui(12.5, weight: .semibold))
                                .foregroundStyle(i == 0 ? SeptemPalette.muted : subjectColor.deep)
                                .frame(maxWidth: i == 0 ? 110 : .infinity, alignment: .leading)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 9)
                        }
                    }
                    .background(subjectColor.tint.opacity(0.75))
                }
                ForEach(Array(rows.enumerated()), id: \.element.id) { rIdx, row in
                    Divider().overlay(SeptemPalette.hairline)
                    HStack(alignment: .top, spacing: 0) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(row.aspect)
                                .font(SeptemFonts.ui(12.5, weight: .semibold))
                                .foregroundStyle(SeptemPalette.ink)
                            if let hl = row.highlight {
                                Text(hl)
                                    .font(SeptemFonts.ui(10, weight: .medium))
                                    .foregroundStyle(subjectColor.deep)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 1.5)
                                    .background(subjectColor.tint)
                                    .clipShape(Capsule())
                            }
                        }
                        .frame(maxWidth: 110, alignment: .leading)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)

                        ForEach(Array(row.values.enumerated()), id: \.offset) { _, val in
                            Text(val)
                                .font(SeptemFonts.ui(12.5))
                                .foregroundStyle(SeptemPalette.ink2)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                        }
                    }
                    .background(rIdx.isMultiple(of: 2) ? SeptemPalette.panel : SeptemPalette.paper)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(SeptemPalette.border, lineWidth: 1))

            if let takeaway = payload.takeaway, !takeaway.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "lightbulb")
                        .foregroundStyle(subjectColor.deep)
                    Text(takeaway)
                        .font(SeptemFonts.ui(12.5, weight: .medium))
                        .foregroundStyle(SeptemPalette.ink)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(subjectColor.tint.opacity(0.55))
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            }
        }
    }
}

public struct InfographicView: View {
    public let payload: VisualPayload
    public let subjectColor: SubjectColorSet

    public init(payload: VisualPayload, subjectColor: SubjectColorSet) {
        self.payload = payload
        self.subjectColor = subjectColor
    }

    public var body: some View {
        let blocks = payload.blocks ?? []
        VStack(alignment: .leading, spacing: 12) {
            if let headline = payload.headline, !headline.isEmpty {
                Text(headline)
                    .font(SeptemFonts.ui(15, weight: .semibold))
                    .foregroundStyle(subjectColor.deep)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(subjectColor.tint)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                ForEach(blocks) { blk in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(blk.title)
                                .font(SeptemFonts.ui(12.5, weight: .semibold))
                                .foregroundStyle(SeptemPalette.ink2)
                            Spacer()
                            if let tag = blk.tag {
                                Text(tag)
                                    .font(SeptemFonts.ui(10, weight: .semibold))
                                    .foregroundStyle(subjectColor.deep)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2)
                                    .background(subjectColor.tint)
                                    .clipShape(Capsule())
                            }
                        }
                        Text(blk.metric)
                            .font(SeptemFonts.mono(20, weight: .bold))
                            .foregroundStyle(SeptemPalette.ink)
                        Text(blk.detail)
                            .font(SeptemFonts.ui(12.5))
                            .foregroundStyle(SeptemPalette.muted)
                            .lineSpacing(3)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, minHeight: 106, alignment: .topLeading)
                    .background(SeptemPalette.paper)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(SeptemPalette.border, lineWidth: 1))
                }
            }

            if let footer = payload.footerNote, !footer.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "bookmark.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(subjectColor.deep)
                    Text(footer)
                        .font(SeptemFonts.ui(12.5))
                        .foregroundStyle(SeptemPalette.ink2)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(SeptemPalette.panel2)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            }
        }
    }
}
