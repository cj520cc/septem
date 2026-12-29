import SeptemCore
import SeptemDesign
import SwiftUI

// MARK: - Annotated Canvases (Ch.4 Optics & Ch.5 Eye Correction)

struct PhyPinholeShadowCanvas: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))

            // Candle object
            let cx = w * 0.14, baseY = h * 0.72
            ctx.fill(Path(CGRect(x: cx - 7, y: h * 0.44, width: 14, height: h * 0.28)), with: .color(Color(hex: "#D98590")))
            ctx.fill(Path(ellipseIn: CGRect(x: cx - 6, y: h * 0.31, width: 12, height: 22)), with: .color(Color(hex: "#E39B66")))
            ctx.draw(Text("正立烛焰").font(.system(size: 10.5)).foregroundStyle(Color(hex: "#22252B")), at: CGPoint(x: cx, y: baseY + 18))

            // Cardboard with tiny pinhole
            let px = w * 0.44
            ctx.fill(Path(CGRect(x: px - 5, y: h * 0.16, width: 10, height: h * 0.29)), with: .color(Color(hex: "#6B7079")))
            ctx.fill(Path(CGRect(x: px - 5, y: h * 0.51, width: 10, height: h * 0.30)), with: .color(Color(hex: "#6B7079")))
            ctx.draw(Text("小孔(△/□/○均无妨)").font(.system(size: 10)).foregroundStyle(Color(hex: "#4A4E56")), at: CGPoint(x: px, y: h * 0.86))

            // Straight rays crossing through pinhole
            let sx = w * 0.72
            var rTop = Path(); rTop.move(to: CGPoint(x: cx, y: h * 0.33)); rTop.addLine(to: CGPoint(x: sx, y: h * 0.63))
            var rBot = Path(); rBot.move(to: CGPoint(x: cx, y: h * 0.68)); rBot.addLine(to: CGPoint(x: sx, y: h * 0.28))
            ctx.stroke(rTop, with: .color(Color(hex: "#E39B66")), lineWidth: 1.8)
            ctx.stroke(rBot, with: .color(Color(hex: "#99521F").opacity(0.65)), lineWidth: 1.5)

            // Screen with inverted real image
            ctx.fill(Path(CGRect(x: sx - 4, y: h * 0.18, width: 8, height: h * 0.62)), with: .color(Color(hex: "#EFECE6")))
            ctx.stroke(Path(CGRect(x: sx - 4, y: h * 0.18, width: 8, height: h * 0.62)), with: .color(Color(hex: "#4A4E56")), lineWidth: 1.5)
            ctx.fill(Path(ellipseIn: CGRect(x: sx - 16, y: h * 0.52, width: 10, height: 18)), with: .color(Color(hex: "#E39B66").opacity(0.8)))
            ctx.draw(Text("倒立实像").font(.system(size: 10.5, weight: .semibold)).foregroundStyle(Color(hex: "#99521F")), at: CGPoint(x: sx, y: h * 0.86))

            // Shadow comparison mini box
            let shRect = CGRect(x: w * 0.80, y: h * 0.54, width: w * 0.16, height: h * 0.28)
            ctx.fill(Path(roundedRect: shRect, cornerRadius: 8), with: .color(Color(hex: "#E8E4DC")))
            ctx.fill(Path(CGRect(x: shRect.minX + 18, y: shRect.minY + 14, width: 16, height: 34)), with: .color(Color(hex: "#22252B")))
            ctx.fill(Path(ellipseIn: CGRect(x: shRect.minX + 38, y: shRect.maxY - 26, width: 42, height: 12)), with: .color(Color(hex: "#6B7079").opacity(0.65)))
            ctx.draw(Text("影子≠像").font(.system(size: 10, weight: .semibold)).foregroundStyle(Color(hex: "#22252B")), at: CGPoint(x: shRect.midX, y: shRect.maxY - 8))
        }
    }
}

struct PhyReflectionGalleryCanvas: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))

            let ox = w * 0.50, oy = h * 0.72
            // Mirror base
            ctx.stroke(Path { p in p.move(to: CGPoint(x: w * 0.14, y: oy)); p.addLine(to: CGPoint(x: w * 0.86, y: oy)) }, with: .color(Color(hex: "#22252B")), lineWidth: 3)
            for hx in stride(from: w * 0.16, through: w * 0.84, by: 14) {
                ctx.stroke(Path { p in p.move(to: CGPoint(x: hx, y: oy)); p.addLine(to: CGPoint(x: hx - 6, y: oy + 10)) }, with: .color(Color(hex: "#6B7079")), lineWidth: 1)
            }
            // Foldable cardboard E (left) & F (right)
            ctx.fill(Path(CGRect(x: ox - 150, y: oy - 135, width: 150, height: 135)), with: .color(Color(hex: "#FAEADE").opacity(0.6)))
            ctx.fill(Path(CGRect(x: ox, y: oy - 135, width: 150, height: 135)), with: .color(Color(hex: "#E9EFFA").opacity(0.6)))
            ctx.stroke(Path(CGRect(x: ox - 150, y: oy - 135, width: 300, height: 135)), with: .color(Color(hex: "#D5CEC4")), lineWidth: 1.2)
            // Normal ON
            ctx.stroke(Path { p in p.move(to: CGPoint(x: ox, y: oy - 140)); p.addLine(to: CGPoint(x: ox, y: oy)) }, with: .color(Color(hex: "#6B7079")), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
            ctx.draw(Text("法线 N").font(.system(size: 11)).foregroundStyle(Color(hex: "#4A4E56")), at: CGPoint(x: ox, y: oy - 150))

            // Rays AO and OB
            ctx.stroke(Path { p in p.move(to: CGPoint(x: ox - 110, y: oy - 120)); p.addLine(to: CGPoint(x: ox, y: oy)) }, with: .color(Color(hex: "#E39B66")), lineWidth: 2.5)
            ctx.stroke(Path { p in p.move(to: CGPoint(x: ox, y: oy)); p.addLine(to: CGPoint(x: ox + 110, y: oy - 120)) }, with: .color(Color(hex: "#34518F")), lineWidth: 2.5)
            ctx.draw(Text("∠i").font(.system(size: 12, weight: .bold, design: .monospaced)).foregroundStyle(Color(hex: "#99521F")), at: CGPoint(x: ox - 24, y: oy - 44))
            ctx.draw(Text("∠r = ∠i").font(.system(size: 12, weight: .bold, design: .monospaced)).foregroundStyle(Color(hex: "#34518F")), at: CGPoint(x: ox + 36, y: oy - 44))
            ctx.draw(Text("纸板 E").font(.system(size: 11)).foregroundStyle(Color(hex: "#99521F")), at: CGPoint(x: ox - 118, y: oy - 16))
            ctx.draw(Text("纸板 F（可向后折）").font(.system(size: 11)).foregroundStyle(Color(hex: "#34518F")), at: CGPoint(x: ox + 90, y: oy - 16))
        }
    }
}

struct PhyPlaneMirrorGalleryCanvas: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))

            let mx = w * 0.50
            // Thin glass plate
            ctx.fill(Path(CGRect(x: mx - 4, y: h * 0.16, width: 8, height: h * 0.68)), with: .color(Color(hex: "#CFE4F0").opacity(0.85)))
            ctx.stroke(Path(CGRect(x: mx - 4, y: h * 0.16, width: 8, height: h * 0.68)), with: .color(Color(hex: "#2B6B8A")), lineWidth: 1.8)
            ctx.draw(Text("薄透明玻璃板 ⊥ 桌面").font(.system(size: 10.5, weight: .semibold)).foregroundStyle(Color(hex: "#2B6B8A")), at: CGPoint(x: mx, y: h * 0.11))

            let ax = w * 0.24, bx = w * 0.76
            let baseY = h * 0.72
            // Distance symmetry dashed line
            ctx.stroke(Path { p in p.move(to: CGPoint(x: ax, y: h * 0.44)); p.addLine(to: CGPoint(x: bx, y: h * 0.44)) }, with: .color(Color(hex: "#99521F").opacity(0.6)), style: StrokeStyle(lineWidth: 1.4, dash: [5, 4]))
            ctx.draw(Text("d物 = d像 · 等距垂直").font(.system(size: 10.5, weight: .semibold)).foregroundStyle(Color(hex: "#99521F")), at: CGPoint(x: mx, y: h * 0.39))

            // Candle A (lit)
            ctx.fill(Path(CGRect(x: ax - 8, y: h * 0.44, width: 16, height: baseY - h * 0.44)), with: .color(Color(hex: "#D98590")))
            ctx.fill(Path(ellipseIn: CGRect(x: ax - 6, y: h * 0.30, width: 12, height: 22)), with: .color(Color(hex: "#E39B66")))
            ctx.draw(Text("蜡烛 A（物）").font(.system(size: 11)).foregroundStyle(Color(hex: "#22252B")), at: CGPoint(x: ax, y: baseY + 18))

            // Virtual image / Candle B (dashed outline)
            ctx.fill(Path(CGRect(x: bx - 8, y: h * 0.44, width: 16, height: baseY - h * 0.44)), with: .color(Color(hex: "#D98590").opacity(0.35)))
            ctx.stroke(Path(CGRect(x: bx - 8, y: h * 0.44, width: 16, height: baseY - h * 0.44)), with: .color(Color(hex: "#8A3F4B")), style: StrokeStyle(lineWidth: 1.4, dash: [4, 3]))
            ctx.stroke(Path(ellipseIn: CGRect(x: bx - 6, y: h * 0.30, width: 12, height: 22)), with: .color(Color(hex: "#E39B66")), style: StrokeStyle(lineWidth: 1.4, dash: [4, 3]))
            ctx.draw(Text("正立等大虚像 / 蜡烛 B").font(.system(size: 11)).foregroundStyle(Color(hex: "#8A3F4B")), at: CGPoint(x: bx, y: baseY + 18))
        }
    }
}

struct PhyRefractionGalleryCanvas: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))
            let iy = h * 0.48
            ctx.fill(Path(CGRect(x: 0, y: iy, width: w, height: h - iy)), with: .color(Color(hex: "#CFE4F0").opacity(0.55)))
            ctx.stroke(Path { p in p.move(to: CGPoint(x: 24, y: iy)); p.addLine(to: CGPoint(x: w - 24, y: iy)) }, with: .color(Color(hex: "#2B6B8A")), lineWidth: 1.8)
            ctx.draw(Text("空气（角总是更大！）").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color(hex: "#99521F")), at: CGPoint(x: 92, y: 24))
            ctx.draw(Text("水 / 玻璃（角更小）").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color(hex: "#2B6B8A")), at: CGPoint(x: 92, y: h - 22))

            let ox = w * 0.44
            ctx.stroke(Path { p in p.move(to: CGPoint(x: ox, y: 22)); p.addLine(to: CGPoint(x: ox, y: h - 22)) }, with: .color(Color(hex: "#6B7079")), style: StrokeStyle(lineWidth: 1.4, dash: [5, 4]))

            // Incident ray (air, larger angle)
            ctx.stroke(Path { p in p.move(to: CGPoint(x: ox - 110, y: iy - 95)); p.addLine(to: CGPoint(x: ox, y: iy)) }, with: .color(Color(hex: "#E39B66")), lineWidth: 2.5)
            // Refracted ray (water, smaller angle)
            ctx.stroke(Path { p in p.move(to: CGPoint(x: ox, y: iy)); p.addLine(to: CGPoint(x: ox + 58, y: iy + 102)) }, with: .color(Color(hex: "#2B6B8A")), lineWidth: 2.5)
            // Virtual apparent fish line (dashed)
            ctx.stroke(Path { p in p.move(to: CGPoint(x: ox, y: iy)); p.addLine(to: CGPoint(x: ox + 105, y: iy + 65)) }, with: .color(Color(hex: "#B33A3A").opacity(0.6)), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
            ctx.fill(Path(ellipseIn: CGRect(x: ox + 49, y: iy + 96, width: 18, height: 11)), with: .color(Color(hex: "#2B6B8A")))
            ctx.draw(Text("真鱼").font(.system(size: 10, weight: .semibold)).foregroundStyle(Color(hex: "#2B6B8A")), at: CGPoint(x: ox + 58, y: iy + 120))
            ctx.stroke(Path(ellipseIn: CGRect(x: ox + 96, y: iy + 59, width: 18, height: 11)), with: .color(Color(hex: "#B33A3A")), style: StrokeStyle(lineWidth: 1.4, dash: [3, 2]))
            ctx.draw(Text("看到的虚像（偏高）").font(.system(size: 10, weight: .semibold)).foregroundStyle(Color(hex: "#B33A3A")), at: CGPoint(x: ox + 114, y: iy + 46))
        }
    }
}

struct PhyDispersionPrismCanvas: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#1E222A")))

            // White light beam
            ctx.stroke(Path { p in p.move(to: CGPoint(x: w * 0.06, y: h * 0.48)); p.addLine(to: CGPoint(x: w * 0.41, y: h * 0.48)) }, with: .color(.white), lineWidth: 5)
            // Glass prism triangle
            let pTop = CGPoint(x: w * 0.46, y: h * 0.22)
            let pLeft = CGPoint(x: w * 0.36, y: h * 0.72)
            let pRight = CGPoint(x: w * 0.56, y: h * 0.72)
            var prism = Path(); prism.move(to: pTop); prism.addLine(to: pLeft); prism.addLine(to: pRight); prism.closeSubpath()
            ctx.fill(prism, with: .color(Color(hex: "#CFE4F0").opacity(0.26)))
            ctx.stroke(prism, with: .color(Color(hex: "#B5C9E8")), lineWidth: 2)

            // 7 rainbow rays
            let rainbow: [(String, String)] = [
                ("红", "#E05A4F"), ("橙", "#E8924F"), ("黄", "#E8CE5F"),
                ("绿", "#5FB37A"), ("蓝", "#5C98D9"), ("靛", "#5B6DC9"), ("紫", "#9B6FD6")
            ]
            for (idx, item) in rainbow.enumerated() {
                let endY = h * 0.24 + CGFloat(idx) * (h * 0.085)
                var ray = Path()
                ray.move(to: CGPoint(x: w * 0.41, y: h * 0.48))
                ray.addLine(to: CGPoint(x: w * 0.505, y: h * 0.45 + CGFloat(idx) * 3.5))
                ray.addLine(to: CGPoint(x: w * 0.80, y: endY))
                ctx.stroke(ray, with: .color(Color(hex: item.1)), lineWidth: 3.5)
                ctx.draw(Text(item.0).font(.system(size: 10, weight: .bold)).foregroundStyle(Color(hex: item.1)), at: CGPoint(x: w * 0.83, y: endY))
            }
            ctx.draw(Text("RGB 三原色: 红 · 绿 · 蓝").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.white.opacity(0.8)), at: CGPoint(x: w * 0.74, y: h * 0.88))
        }
    }
}

struct PhyEyeCorrectionCanvas: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))

            let rows: [(CGFloat, String, Bool, Bool)] = [
                (0.24, "近视眼（像在视网膜前）", true, false),
                (0.56, "近视矫正（配凹透镜发散）", true, true),
            ]
            // Side-by-side layout: left myopia, right hyperopia
            for (colX, label, isMyopia) in [(w * 0.25, "近视眼 · 凹透镜矫正", true), (w * 0.75, "远视眼 · 凸透镜矫正", false)] {
                // Top: uncorrected
                let y1 = h * 0.34
                drawEye(ctx: ctx, cx: colX, cy: y1, isMyopia: isMyopia, corrected: false)
                ctx.draw(Text(isMyopia ? "未矫正：像在视网膜前" : "未矫正：像在视网膜后").font(.system(size: 10.5, weight: .semibold)).foregroundStyle(Color(hex: "#B33A3A")), at: CGPoint(x: colX, y: y1 + 38))
                // Bottom: corrected
                let y2 = h * 0.70
                drawEye(ctx: ctx, cx: colX, cy: y2, isMyopia: isMyopia, corrected: true)
                ctx.draw(Text(isMyopia ? "凹透镜发散 → 落回视网膜" : "凸透镜会聚 → 落回视网膜").font(.system(size: 10.5, weight: .semibold)).foregroundStyle(Color(hex: "#2F7D4F")), at: CGPoint(x: colX, y: y2 + 38))
                ctx.draw(Text(label).font(.system(size: 12, weight: .bold)).foregroundStyle(Color(hex: "#22252B")), at: CGPoint(x: colX, y: 20))
            }
            _ = rows
        }
    }

    private func drawEye(ctx: GraphicsContext, cx: CGFloat, cy: CGFloat, isMyopia: Bool, corrected: Bool) {
        let eyeRect = CGRect(x: cx - 34, y: cy - 26, width: 88, height: 52)
        ctx.fill(Path(ellipseIn: eyeRect), with: .color(.white))
        ctx.stroke(Path(ellipseIn: eyeRect), with: .color(Color(hex: "#4A4E56")), lineWidth: 1.8)
        // Retina marker
        let rx = eyeRect.maxX - 3
        let focusX = corrected ? rx : (isMyopia ? rx - 18 : rx + 16)
        let lensX = eyeRect.minX + 10
        let specX = lensX - 24

        // Corrective glasses lens
        if corrected {
            var g = Path()
            if isMyopia {
                g.move(to: CGPoint(x: specX - 4, y: cy - 22)); g.addLine(to: CGPoint(x: specX + 4, y: cy - 22))
                g.addQuadCurve(to: CGPoint(x: specX + 4, y: cy + 22), control: CGPoint(x: specX + 1, y: cy))
                g.addLine(to: CGPoint(x: specX - 4, y: cy + 22))
                g.addQuadCurve(to: CGPoint(x: specX - 4, y: cy - 22), control: CGPoint(x: specX - 1, y: cy))
            } else {
                g.move(to: CGPoint(x: specX, y: cy - 22))
                g.addQuadCurve(to: CGPoint(x: specX, y: cy + 22), control: CGPoint(x: specX + 9, y: cy))
                g.addQuadCurve(to: CGPoint(x: specX, y: cy - 22), control: CGPoint(x: specX - 9, y: cy))
            }
            ctx.fill(g, with: .color(Color(hex: "#CFE4F0")))
            ctx.stroke(g, with: .color(Color(hex: "#2B6B8A")), lineWidth: 1.5)
        }

        // Parallel incoming rays converging
        let rayColor = corrected ? Color(hex: "#2F7D4F") : Color(hex: "#E39B66")
        for dy in [-12.0, 12.0] {
            var p = Path()
            p.move(to: CGPoint(x: specX - 32, y: cy + dy))
            if corrected {
                let midY = cy + (isMyopia ? dy * 1.25 : dy * 0.78)
                p.addLine(to: CGPoint(x: specX, y: cy + dy))
                p.addLine(to: CGPoint(x: lensX, y: midY))
            } else {
                p.addLine(to: CGPoint(x: lensX, y: cy + dy))
            }
            p.addLine(to: CGPoint(x: focusX, y: cy))
            ctx.stroke(p, with: .color(rayColor), lineWidth: 1.8)
        }
        ctx.fill(Path(ellipseIn: CGRect(x: focusX - 3.5, y: cy - 3.5, width: 7, height: 7)), with: .color(corrected ? Color(hex: "#2F7D4F") : Color(hex: "#B33A3A")))
    }
}

// MARK: - Interactive View 4: Ch.4 Qualitative Ray Optics Lab (Zero n / sin)

struct PhyRayOpticsLabView: View {
    let subjectColor: SubjectColorSet
    @State private var mode: Int = 0 // 0=反射纸板 1=平面镜对称 2=定性折射 3=反射作图批改
    @State private var incidenceDeg: Double = 40.0
    @State private var foldPaper: Bool = false
    @State private var coverHalfMirror: Bool = false
    @State private var waterToAir: Bool = false
    @State private var studentAngleDeg: Double = 25.0
    @State private var checkedDrawing: Bool = false

    private let modes = ["反射（可折纸板）", "平面镜对称", "定性折射（无公式）", "反射作图自检"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                ForEach(Array(modes.enumerated()), id: \.offset) { idx, lbl in
                    FilterCapsuleButton(title: lbl, isSelected: mode == idx, subject: subjectColor) {
                        mode = idx; checkedDrawing = false
                    }
                }
            }

            switch mode {
            case 0: reflectionMode
            case 1: mirrorMode
            case 2: refractionMode
            default: drawGraderMode
            }
        }
    }

    private var reflectionMode: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(String(format: "入射角 ∠i = %.0f°  →  反射角 ∠r = %.0f°", incidenceDeg, incidenceDeg))
                    .font(SeptemFonts.mono(13, weight: .semibold)).foregroundStyle(subjectColor.deep)
                Spacer()
                Toggle("向后折转纸板 F", isOn: $foldPaper).toggleStyle(.switch).font(SeptemFonts.ui(12))
            }
            Canvas { ctx, size in
                let ox = size.width * 0.5, oy = size.height * 0.80
                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))
                ctx.fill(Path(CGRect(x: ox - 150, y: oy - 140, width: 150, height: 140)), with: .color(Color(hex: "#FAEADE").opacity(0.6)))
                if !foldPaper {
                    ctx.fill(Path(CGRect(x: ox, y: oy - 140, width: 150, height: 140)), with: .color(Color(hex: "#E9EFFA").opacity(0.6)))
                } else {
                    var folded = Path()
                    folded.move(to: CGPoint(x: ox, y: oy)); folded.addLine(to: CGPoint(x: ox + 100, y: oy - 30))
                    folded.addLine(to: CGPoint(x: ox + 100, y: oy - 165)); folded.addLine(to: CGPoint(x: ox, y: oy - 140)); folded.closeSubpath()
                    ctx.fill(folded, with: .color(Color(hex: "#E9EFFA").opacity(0.45)))
                    ctx.draw(Text("纸板折转后看不到反射光\n但光线仍存在 → 三线共面！").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color(hex: "#99521F")), at: CGPoint(x: ox + 170, y: oy - 95))
                }
                ctx.stroke(Path { p in p.move(to: CGPoint(x: ox - 160, y: oy)); p.addLine(to: CGPoint(x: ox + 160, y: oy)) }, with: .color(Color(hex: "#22252B")), lineWidth: 3)
                ctx.stroke(Path { p in p.move(to: CGPoint(x: ox, y: oy - 150)); p.addLine(to: CGPoint(x: ox, y: oy)) }, with: .color(Color(hex: "#6B7079")), style: StrokeStyle(lineWidth: 1.4, dash: [5, 4]))
                let rad = incidenceDeg * .pi / 180
                let len: CGFloat = 128
                ctx.stroke(Path { p in p.move(to: CGPoint(x: ox - sin(rad) * len, y: oy - cos(rad) * len)); p.addLine(to: CGPoint(x: ox, y: oy)) }, with: .color(Color(hex: "#E39B66")), lineWidth: 2.6)
                ctx.stroke(Path { p in p.move(to: CGPoint(x: ox, y: oy)); p.addLine(to: CGPoint(x: ox + sin(rad) * len, y: oy - cos(rad) * len)) }, with: .color(foldPaper ? Color(hex: "#34518F").opacity(0.22) : Color(hex: "#34518F")), style: StrokeStyle(lineWidth: 2.6, dash: foldPaper ? [4, 4] : []))
            }
            .frame(height: 210)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(SeptemPalette.border, lineWidth: 1))
            HStack(spacing: 10) {
                Text("调整入射角 ∠i").font(SeptemFonts.ui(12))
                PaperSlider(value: $incidenceDeg, range: 0...75, step: 5, tint: subjectColor.main)
            }
        }
    }

    private var mirrorMode: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("物距 = 像距 · 等大 · 正立虚像")
                    .font(SeptemFonts.mono(13, weight: .semibold)).foregroundStyle(subjectColor.deep)
                Spacer()
                Toggle("遮住平面镜上半部分", isOn: $coverHalfMirror).toggleStyle(.switch).font(SeptemFonts.ui(12))
            }
            Canvas { ctx, size in
                let mx = size.width * 0.5, baseY = size.height * 0.78
                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))
                ctx.fill(Path(CGRect(x: mx - 4, y: 24, width: 8, height: baseY - 24)), with: .color(Color(hex: "#CFE4F0")))
                ctx.stroke(Path(CGRect(x: mx - 4, y: 24, width: 8, height: baseY - 24)), with: .color(Color(hex: "#2B6B8A")), lineWidth: 1.8)
                if coverHalfMirror {
                    ctx.fill(Path(CGRect(x: mx - 8, y: 24, width: 16, height: (baseY - 24) * 0.5)), with: .color(Color(hex: "#22252B")))
                    ctx.draw(Text("遮挡上半镜：虚像依然完整！").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color(hex: "#2F7D4F")), at: CGPoint(x: mx, y: 14))
                }
                let dist = CGFloat(45 + incidenceDeg * 1.6)
                let ax = mx - dist, bx = mx + dist
                ctx.fill(Path(CGRect(x: ax - 7, y: baseY - 72, width: 14, height: 72)), with: .color(Color(hex: "#D98590")))
                ctx.stroke(Path(CGRect(x: bx - 7, y: baseY - 72, width: 14, height: 72)), with: .color(Color(hex: "#8A3F4B")), style: StrokeStyle(lineWidth: 1.6, dash: [4, 3]))
                ctx.draw(Text("物").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color(hex: "#22252B")), at: CGPoint(x: ax, y: baseY + 16))
                ctx.draw(Text("完整虚像").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color(hex: "#8A3F4B")), at: CGPoint(x: bx, y: baseY + 16))
                ctx.stroke(Path { p in p.move(to: CGPoint(x: ax, y: baseY - 56)); p.addLine(to: CGPoint(x: bx, y: baseY - 56)) }, with: .color(Color(hex: "#99521F").opacity(0.6)), style: StrokeStyle(lineWidth: 1.4, dash: [4, 3]))
            }
            .frame(height: 210)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(SeptemPalette.border, lineWidth: 1))
            HStack(spacing: 10) {
                Text("移动物距").font(SeptemFonts.ui(12))
                PaperSlider(value: $incidenceDeg, range: 10...70, step: 5, tint: subjectColor.main)
            }
        }
    }

    private var refractionMode: some View {
        let qualRefract = waterToAir ? min(incidenceDeg * 1.32, 78) : incidenceDeg * 0.72
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(waterToAir ? "水 → 空气：远离法线（空气角更大）" : "空气 → 水：向法线偏折（空气角更大）")
                    .font(SeptemFonts.mono(12.5, weight: .semibold)).foregroundStyle(subjectColor.deep)
                Spacer()
                Button(waterToAir ? "切换为：空气→水" : "光路可逆：水→空气") { waterToAir.toggle() }
                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
            }
            Canvas { ctx, size in
                let ox = size.width * 0.5, oy = size.height * 0.5
                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))
                ctx.fill(Path(CGRect(x: 0, y: oy, width: size.width, height: oy)), with: .color(Color(hex: "#CFE4F0").opacity(0.55)))
                ctx.stroke(Path { p in p.move(to: CGPoint(x: 20, y: oy)); p.addLine(to: CGPoint(x: size.width - 20, y: oy)) }, with: .color(Color(hex: "#2B6B8A")), lineWidth: 1.8)
                ctx.stroke(Path { p in p.move(to: CGPoint(x: ox, y: 14)); p.addLine(to: CGPoint(x: ox, y: size.height - 14)) }, with: .color(Color(hex: "#6B7079")), style: StrokeStyle(lineWidth: 1.4, dash: [4, 4]))

                let len: CGFloat = 95
                let r1 = incidenceDeg * .pi / 180
                let r2 = qualRefract * .pi / 180
                let pAir = CGPoint(x: ox - sin(waterToAir ? r2 : r1) * len, y: oy - cos(waterToAir ? r2 : r1) * len)
                let pWater = CGPoint(x: ox + sin(waterToAir ? r1 : r2) * len, y: oy + cos(waterToAir ? r1 : r2) * len)

                ctx.stroke(Path { p in p.move(to: pAir); p.addLine(to: CGPoint(x: ox, y: oy)) }, with: .color(Color(hex: "#E39B66")), lineWidth: 2.8)
                ctx.stroke(Path { p in p.move(to: CGPoint(x: ox, y: oy)); p.addLine(to: pWater) }, with: .color(Color(hex: "#2B6B8A")), lineWidth: 2.8)
                ctx.draw(Text("空气侧（大角）").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color(hex: "#99521F")), at: CGPoint(x: 68, y: 24))
                ctx.draw(Text("水侧（小角）").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color(hex: "#2B6B8A")), at: CGPoint(x: 62, y: size.height - 22))
                ctx.draw(Text(incidenceDeg < 1 ? "垂直入射：方向不变！" : "口诀：空气中的角总是大角").font(.system(size: 11.5, weight: .semibold)).foregroundStyle(Color(hex: "#22252B")), at: CGPoint(x: size.width - 110, y: 24))
            }
            .frame(height: 210)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(SeptemPalette.border, lineWidth: 1))
            HStack(spacing: 10) {
                Text("调整入射角").font(SeptemFonts.ui(12))
                PaperSlider(value: $incidenceDeg, range: 0...60, step: 5, tint: subjectColor.main)
            }
        }
    }

    private var drawGraderMode: some View {
        let diff = abs(studentAngleDeg - incidenceDeg)
        let passed = diff <= 4.0
        return VStack(alignment: .leading, spacing: 10) {
            Text(String(format: "作图挑战：已知入射角 ∠i = %.0f°，拖动调节你画的反射光线方向，再点批改！", incidenceDeg))
                .font(SeptemFonts.ui(12.5, weight: .medium)).foregroundStyle(SeptemPalette.ink)
            Canvas { ctx, size in
                let ox = size.width * 0.5, oy = size.height * 0.80
                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))
                ctx.stroke(Path { p in p.move(to: CGPoint(x: 40, y: oy)); p.addLine(to: CGPoint(x: size.width - 40, y: oy)) }, with: .color(Color(hex: "#22252B")), lineWidth: 3)
                ctx.stroke(Path { p in p.move(to: CGPoint(x: ox, y: 20)); p.addLine(to: CGPoint(x: ox, y: oy)) }, with: .color(Color(hex: "#6B7079")), style: StrokeStyle(lineWidth: 1.4, dash: [5, 4]))
                let len: CGFloat = 130
                let ri = incidenceDeg * .pi / 180
                let rs = studentAngleDeg * .pi / 180
                ctx.stroke(Path { p in p.move(to: CGPoint(x: ox - sin(ri) * len, y: oy - cos(ri) * len)); p.addLine(to: CGPoint(x: ox, y: oy)) }, with: .color(Color(hex: "#E39B66")), lineWidth: 2.6)
                ctx.stroke(Path { p in p.move(to: CGPoint(x: ox, y: oy)); p.addLine(to: CGPoint(x: ox + sin(rs) * len, y: oy - cos(rs) * len)) }, with: .color(checkedDrawing ? (passed ? Color(hex: "#2F7D4F") : Color(hex: "#B33A3A")) : Color(hex: "#34518F")), lineWidth: 2.6)
                if checkedDrawing && !passed {
                    ctx.stroke(Path { p in p.move(to: CGPoint(x: ox, y: oy)); p.addLine(to: CGPoint(x: ox + sin(ri) * len, y: oy - cos(ri) * len)) }, with: .color(Color(hex: "#2F7D4F").opacity(0.75)), style: StrokeStyle(lineWidth: 2, dash: [5, 3]))
                }
            }
            .frame(height: 195)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(SeptemPalette.border, lineWidth: 1))
            HStack(spacing: 12) {
                Text(String(format: "你的反射角 %.0f°", studentAngleDeg)).font(SeptemFonts.mono(12, weight: .semibold)).frame(width: 98, alignment: .leading)
                PaperSlider(value: $studentAngleDeg, range: 5...75, step: 1, tint: Color(hex: "#34518F"))
                Button("批改作图") { checkedDrawing = true }.buttonStyle(SubjectPrimaryButtonStyle(subject: subjectColor, compact: true))
            }
            if checkedDrawing {
                Text(passed ? "✓ 作图准确！反射角等于入射角（∠r = ∠i）。" : String(format: "差了 %.0f°：绿色虚线为标准方向，记得先量法线夹角再等角作出！", diff))
                    .font(SeptemFonts.ui(12.5, weight: .semibold))
                    .foregroundStyle(passed ? SeptemPalette.success : SeptemPalette.error)
            }
        }
    }
}

// MARK: - Interactive View 5: Ch.5.3 Convex Lens Four Cases + Cover & 3-Center Switches

struct PhyLensFourCasesView: View {
    let subjectColor: SubjectColorSet
    @State private var u: Double = 28.0
    @State private var coverHalfLens: Bool = false
    @State private var candleLow: Bool = false
    private let f: Double = 10.0

    private let presets: [(String, Double, String)] = [
        ("u > 2f 照相机", 28.0, "倒立·缩小·实像"),
        ("u = 2f 分界测焦", 20.0, "倒立·等大·实像"),
        ("f < u < 2f 投影仪", 15.0, "倒立·放大·实像"),
        ("u < f 放大镜", 6.0, "正立·放大·虚像"),
    ]

    var body: some View {
        let res = PhysicsSolvers.convexLens(u: u, f: f)
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                ForEach(presets, id: \.0) { title, val, desc in
                    let active = abs(u - val) < 0.8
                    Button { u = val } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(title).font(SeptemFonts.ui(11.5, weight: .semibold)).foregroundStyle(active ? .white : SeptemPalette.ink)
                            Text(desc).font(SeptemFonts.ui(10)).foregroundStyle(active ? .white.opacity(0.88) : SeptemPalette.muted)
                        }
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(active ? subjectColor.deep : SeptemPalette.paper)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(active ? subjectColor.deep : SeptemPalette.border, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 16) {
                Toggle("半遮挡透镜上半部", isOn: $coverHalfLens).toggleStyle(.switch).font(SeptemFonts.ui(12))
                Toggle("蜡烛烧短（偏离三心一线）", isOn: $candleLow).toggleStyle(.switch).font(SeptemFonts.ui(12))
                Spacer()
                Text(res.nature).font(SeptemFonts.mono(12, weight: .bold)).foregroundStyle(subjectColor.deep)
            }

            Canvas { ctx, size in
                let w = size.width, h = size.height
                let cy = h * 0.50, lx = w * 0.48
                let scale = min(w / 72.0, 7.6)
                let fPx = CGFloat(f) * scale
                let objBaseY = candleLow ? cy + 20 : cy
                let objH: CGFloat = 52
                let objX = lx - CGFloat(u) * scale

                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))
                ctx.stroke(Path { p in p.move(to: CGPoint(x: 20, y: cy)); p.addLine(to: CGPoint(x: w - 20, y: cy)) }, with: .color(Color(hex: "#99521F").opacity(0.45)), style: StrokeStyle(lineWidth: 1.2, dash: [6, 4]))

                for (mul, lbl) in [(-2.0, "2F"), (-1.0, "F"), (1.0, "F'"), (2.0, "2F'")] {
                    let px = lx + CGFloat(mul) * fPx
                    ctx.fill(Path(ellipseIn: CGRect(x: px - 3, y: cy - 3, width: 6, height: 6)), with: .color(Color(hex: "#99521F")))
                    ctx.draw(Text(lbl).font(.system(size: 10, design: .monospaced)).foregroundStyle(Color(hex: "#99521F")), at: CGPoint(x: px, y: cy + 16))
                }

                // Lens
                var lens = Path()
                lens.move(to: CGPoint(x: lx, y: cy - 82))
                lens.addQuadCurve(to: CGPoint(x: lx, y: cy + 82), control: CGPoint(x: lx + 18, y: cy))
                lens.addQuadCurve(to: CGPoint(x: lx, y: cy - 82), control: CGPoint(x: lx - 18, y: cy))
                ctx.fill(lens, with: .color(Color(hex: "#CFE4F0").opacity(0.8)))
                ctx.stroke(lens, with: .color(Color(hex: "#2B6B8A")), lineWidth: 2)
                if coverHalfLens {
                    ctx.fill(Path(CGRect(x: lx - 14, y: cy - 84, width: 28, height: 84)), with: .color(Color(hex: "#22252B").opacity(0.88)))
                    ctx.draw(Text("遮半镜：像仍完整但变暗").font(.system(size: 10.5, weight: .semibold)).foregroundStyle(Color(hex: "#2F7D4F")), at: CGPoint(x: lx, y: 16))
                }

                // Object
                let objTopY = objBaseY - objH
                ctx.stroke(Path { p in p.move(to: CGPoint(x: objX, y: objBaseY)); p.addLine(to: CGPoint(x: objX, y: objTopY)) }, with: .color(Color(hex: "#D98590")), lineWidth: 3.5)
                ctx.draw(Text("物").font(.system(size: 10.5, weight: .semibold)).foregroundStyle(Color(hex: "#8A3F4B")), at: CGPoint(x: objX, y: objBaseY + 14))

                if let v = res.imageDistance, let m = res.magnification {
                    let rawIX = lx + CGFloat(v) * scale
                    let imgX = max(28, min(w - 28, rawIX))
                    let imgTopY = max(24, min(h - 24, cy + (cy - objTopY) * CGFloat(-m)))
                    let imgAlpha = coverHalfLens ? 0.45 : 1.0
                    let imgCol = (res.isReal ? Color(hex: "#2F7D4F") : Color(hex: "#6F94D9")).opacity(imgAlpha)
                    ctx.stroke(Path { p in p.move(to: CGPoint(x: objX, y: objTopY)); p.addLine(to: CGPoint(x: lx, y: objTopY)); p.addLine(to: CGPoint(x: imgX, y: imgTopY)) }, with: .color(Color(hex: "#E39B66").opacity(coverHalfLens ? 0.25 : 0.9)), lineWidth: 1.6)
                    ctx.stroke(Path { p in p.move(to: CGPoint(x: objX, y: objTopY)); p.addLine(to: CGPoint(x: imgX, y: imgTopY)) }, with: .color(Color(hex: "#99521F").opacity(0.65)), style: StrokeStyle(lineWidth: 1.4, dash: res.isReal ? [] : [4, 3]))
                    ctx.stroke(Path { p in p.move(to: CGPoint(x: imgX, y: cy + (candleLow ? -20 : 0))); p.addLine(to: CGPoint(x: imgX, y: imgTopY)) }, with: .color(imgCol), style: StrokeStyle(lineWidth: 3.5, dash: res.isReal ? [] : [4, 3]))
                    ctx.draw(Text(res.isReal ? (candleLow ? "实像(上移!)" : "实像") : "虚像").font(.system(size: 10.5, weight: .semibold)).foregroundStyle(imgCol), at: CGPoint(x: imgX, y: imgTopY > cy ? imgTopY + 12 : imgTopY - 12))
                } else {
                    ctx.draw(Text("u = f：折射光平行射出，不成像！").font(.system(size: 12, weight: .semibold)).foregroundStyle(Color(hex: "#99521F")), at: CGPoint(x: lx + 120, y: cy - 30))
                }
            }
            .frame(height: 225)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(SeptemPalette.border, lineWidth: 1))

            HStack(spacing: 10) {
                Text(String(format: "物距 u = %.0f cm（f = 10 cm）", u)).font(SeptemFonts.mono(12, weight: .semibold))
                PaperSlider(value: $u, range: 5...32, step: 1, tint: subjectColor.main)
            }
        }
    }
}

// MARK: - Interactive View 6: Ch.6 Density Lab (Modules A / B / C)

struct PhyDensityLabView: View {
    let subjectColor: SubjectColorSet
    @State private var module: Int = 0 // 0=A:m-V特性 1=B:天平量筒与误差 2=C:鉴别/空心/4℃
    @State private var selectedMat: Int = 1 // 铝
    @State private var sampleVol: Double = 20.0
    @State private var eyeView: Int = 1 // 0=俯视(V偏大) 1=平视 2=仰视(V偏小)
    @State private var ballMassG: Double = 158.0
    @State private var ballVolCm3: Double = 30.0
    @State private var waterTemp: Double = 4.0

    private let materials: [(name: String, rho: Double, color: String)] = [
        ("水", 1.0, "#4A8FC2"), ("铝", 2.7, "#8C9AA8"), ("铁", 7.9, "#5E626B"),
        ("铜", 8.9, "#C67E48"), ("冰", 0.9, "#95CBE2"), ("酒精", 0.8, "#B89DD6"), ("食用油", 0.92, "#D6B15E"),
    ]

    init(subjectColor: SubjectColorSet, initialModule: Int = 0) {
        self.subjectColor = subjectColor
        self._module = State(initialValue: min(max(initialModule, 0), 2))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                FilterCapsuleButton(title: "模块 A：m–V 图像与特性", isSelected: module == 0, subject: subjectColor) { module = 0 }
                FilterCapsuleButton(title: "模块 B：量筒俯仰视与误差", isSelected: module == 1, subject: subjectColor) { module = 1 }
                FilterCapsuleButton(title: "模块 C：空心球与 4℃ 水", isSelected: module == 2, subject: subjectColor) { module = 2 }
            }
            switch module {
            case 0: moduleA
            case 1: moduleB
            default: moduleC
            }
        }
    }

    private var moduleA: some View {
        let mat = materials[selectedMat]
        let mass = mat.rho * sampleVol
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                ForEach(Array(materials.enumerated()), id: \.offset) { idx, m in
                    FilterCapsuleButton(title: "\(m.name)", isSelected: idx == selectedMat, subject: subjectColor) { selectedMat = idx }
                }
            }
            Canvas { ctx, size in
                let gx: CGFloat = 46, gy = size.height - 28, gw = size.width - 78, gh = size.height - 54
                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))
                ctx.stroke(Path { p in p.move(to: CGPoint(x: gx, y: gy - gh)); p.addLine(to: CGPoint(x: gx, y: gy)); p.addLine(to: CGPoint(x: gx + gw, y: gy)) }, with: .color(Color(hex: "#4A4E56")), lineWidth: 1.5)
                ctx.draw(Text("m/g").font(.system(size: 10, design: .monospaced)).foregroundStyle(Color(hex: "#4A4E56")), at: CGPoint(x: gx - 20, y: gy - gh))
                ctx.draw(Text("V/cm³").font(.system(size: 10, design: .monospaced)).foregroundStyle(Color(hex: "#4A4E56")), at: CGPoint(x: gx + gw - 16, y: gy + 14))

                for (idx, m) in materials.enumerated() {
                    let isSel = idx == selectedMat
                    let maxV: Double = 30.0
                    let maxM: Double = 270.0
                    let endV = min(maxV, maxM / m.rho)
                    let endM = endV * m.rho
                    var line = Path()
                    line.move(to: CGPoint(x: gx, y: gy))
                    line.addLine(to: CGPoint(x: gx + CGFloat(endV / maxV) * gw, y: gy - CGFloat(endM / maxM) * gh))
                    ctx.stroke(line, with: .color(Color(hex: m.color).opacity(isSel ? 1.0 : 0.35)), lineWidth: isSel ? 3.2 : 1.3)
                }
                let pt = CGPoint(x: gx + CGFloat(sampleVol / 30.0) * gw, y: gy - CGFloat(min(mass, 270) / 270.0) * gh)
                ctx.fill(Path(ellipseIn: CGRect(x: pt.x - 5.5, y: pt.y - 5.5, width: 11, height: 11)), with: .color(Color(hex: mat.color)))
                ctx.draw(Text(String(format: "%@: ρ=%.2f g/cm³（切半密度不变）", mat.name, mat.rho)).font(.system(size: 12, weight: .bold, design: .monospaced)).foregroundStyle(Color(hex: "#22252B")), at: CGPoint(x: size.width * 0.62, y: 18))
            }
            .frame(height: 195)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(SeptemPalette.border, lineWidth: 1))
            HStack(spacing: 12) {
                Text(String(format: "体积 V = %.0f cm³ → 质量 m = %.1f g", sampleVol, mass)).font(SeptemFonts.mono(12, weight: .semibold))
                PaperSlider(value: $sampleVol, range: 5...30, step: 1, tint: subjectColor.main)
            }
        }
    }

    private var moduleB: some View {
        let eyeLbl = eyeView == 0 ? "俯视：读数偏大 → 若算 ρ=m/V 则偏小" : (eyeView == 1 ? "平视凹液面最低处：读数准确！" : "仰视：读数偏小 → 若算 ρ=m/V 则偏大")
        let readV = eyeView == 0 ? 52.0 : (eyeView == 1 ? 50.0 : 48.0)
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                FilterCapsuleButton(title: "俯视（偏大）", isSelected: eyeView == 0, subject: subjectColor) { eyeView = 0 }
                FilterCapsuleButton(title: "平视凹液面（正确）", isSelected: eyeView == 1, subject: subjectColor) { eyeView = 1 }
                FilterCapsuleButton(title: "仰视（偏小）", isSelected: eyeView == 2, subject: subjectColor) { eyeView = 2 }
            }
            HStack(spacing: 16) {
                Canvas { ctx, size in
                    let w = size.width, h = size.height
                    ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))
                    let cx = w * 0.42
                    ctx.fill(Path(CGRect(x: cx - 28, y: h * 0.48, width: 56, height: h * 0.42)), with: .color(Color(hex: "#CFE4F0")))
                    // Concave meniscus
                    var men = Path(); men.move(to: CGPoint(x: cx - 28, y: h * 0.48)); men.addQuadCurve(to: CGPoint(x: cx + 28, y: h * 0.48), control: CGPoint(x: cx, y: h * 0.56))
                    ctx.stroke(men, with: .color(Color(hex: "#2B6B8A")), lineWidth: 2.2)
                    ctx.stroke(Path(CGRect(x: cx - 28, y: 20, width: 56, height: h - 38)), with: .color(Color(hex: "#4A4E56")), lineWidth: 2)
                    let eyeY = eyeView == 0 ? h * 0.22 : (eyeView == 1 ? h * 0.52 : h * 0.78)
                    ctx.stroke(Path { p in p.move(to: CGPoint(x: w * 0.78, y: eyeY)); p.addLine(to: CGPoint(x: cx + 28, y: h * 0.52)) }, with: .color(eyeView == 1 ? Color(hex: "#2F7D4F") : Color(hex: "#B33A3A")), style: StrokeStyle(lineWidth: 2, dash: [5, 3]))
                    ctx.fill(Path(ellipseIn: CGRect(x: w * 0.78 - 7, y: eyeY - 7, width: 14, height: 14)), with: .color(eyeView == 1 ? Color(hex: "#2F7D4F") : Color(hex: "#B33A3A")))
                    ctx.draw(Text(String(format: "读数: %.0f mL", readV)).font(.system(size: 12, weight: .bold, design: .monospaced)).foregroundStyle(Color(hex: "#22252B")), at: CGPoint(x: cx, y: 14))
                }
                .frame(height: 175)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(SeptemPalette.border, lineWidth: 1))

                VStack(alignment: .leading, spacing: 8) {
                    Text(eyeLbl).font(SeptemFonts.ui(12.5, weight: .semibold)).foregroundStyle(eyeView == 1 ? SeptemPalette.success : SeptemPalette.error)
                    Text("防残留误差黄金顺序（测液体密度）：\n1. 先测烧杯+液体总质量 m₁\n2. 倒入量筒测体积 V\n3. 再测烧杯+剩余液体 m₂\n→ m = m₁ − m₂，彻底避开挂壁残留！")
                        .font(SeptemFonts.ui(12)).lineSpacing(3).foregroundStyle(SeptemPalette.ink2)
                }
                .padding(12)
                .frame(width: 245, alignment: .leading)
                .background(SeptemPalette.paper)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }

    private var moduleC: some View {
        let ironRho = 7.9
        let appRho = ballMassG / max(ballVolCm3, 1.0)
        let solidVol = ballMassG / ironRho
        let solidMass = ironRho * ballVolCm3
        let isHollow = ballVolCm3 > solidVol + 0.5
        let waterRho: Double = 1.0 - 0.00012 * abs(waterTemp - 4.0) * abs(waterTemp - 4.0)
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("空心铁球三法鉴别（ρ铁 = 7.9 g/cm³）").font(SeptemFonts.ui(12.5, weight: .semibold))
                    Text(String(format: "质量 m = %.0f g · 体积 V = %.0f cm³", ballMassG, ballVolCm3)).font(SeptemFonts.mono(11.5))
                    PaperSlider(value: $ballVolCm3, range: 15...45, step: 1, tint: subjectColor.main)
                    Text(String(format: "① 比密度：ρ球=%.2f < 7.9 | ② 比体积：V实=%.1f < %.0f | ③ 比质量：m实=%.0f > %.0f → %@", appRho, solidVol, ballVolCm3, solidMass, ballMassG, isHollow ? "空心！" : "实心"))
                        .font(SeptemFonts.mono(11, weight: .semibold))
                        .foregroundStyle(isHollow ? subjectColor.deep : SeptemPalette.success)
                }
                .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                .background(SeptemPalette.paper).clipShape(RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 6) {
                    Text("4℃ 水反常膨胀（湖底不冻底）").font(SeptemFonts.ui(12.5, weight: .semibold))
                    Text(String(format: "水温 %.1f℃ → 密度 %.4f g/cm³", waterTemp, waterRho)).font(SeptemFonts.mono(11.5))
                    PaperSlider(value: $waterTemp, range: 0...10, step: 0.5, tint: Color(hex: "#4A8FC2"))
                    Text(abs(waterTemp - 4.0) < 0.6 ? "★ 4℃ 时水的密度最大，沉在湖底！" : (waterTemp < 4.0 ? "0–4℃ 热缩冷胀，冰浮于水面" : "高于 4℃ 恢复热胀冷缩"))
                        .font(SeptemFonts.ui(11.5, weight: .semibold))
                        .foregroundStyle(Color(hex: "#2B6B8A"))
                }
                .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                .background(SeptemPalette.paper).clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }
}
