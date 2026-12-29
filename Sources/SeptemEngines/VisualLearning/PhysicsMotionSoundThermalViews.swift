import AppKit
import Foundation
import SeptemCore
import SeptemDesign
import SwiftUI

// MARK: - Annotated Canvases (Preface + Ch.1 + Ch.2)

struct PhyIntroExperimentsCanvas: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))

            let panels: [(CGFloat, String, String, Color)] = [
                (0.04, "热学 · 冷水重沸", "降压→沸点降低", Color(hex: "#E39B66")),
                (0.275, "力学 · 漏斗吹球", "流速快→压强小", Color(hex: "#6F94D9")),
                (0.51, "光学 · 放大镜", "近大虚 · 远倒实", Color(hex: "#5FB2BA")),
                (0.745, "方法 · 伽利略摆", "控制变量测周期", Color(hex: "#7DB591")),
            ]
            let pw = w * 0.215
            for (fx, title, sub, accent) in panels {
                let rect = CGRect(x: w * fx, y: h * 0.14, width: pw, height: h * 0.72)
                ctx.fill(Path(roundedRect: rect, cornerRadius: 10), with: .color(.white))
                ctx.stroke(Path(roundedRect: rect, cornerRadius: 10), with: .color(accent.opacity(0.6)), lineWidth: 1.4)
                ctx.draw(Text(title).font(.system(size: 11, weight: .semibold)).foregroundStyle(accent), at: CGPoint(x: rect.midX, y: rect.minY + 18))
                ctx.draw(Text(sub).font(.system(size: 9.5)).foregroundStyle(Color(hex: "#6B7079")), at: CGPoint(x: rect.midX, y: rect.maxY - 16))
            }

            // 1. Inverted flask + cold water splash
            let c1 = CGPoint(x: w * 0.1475, y: h * 0.50)
            ctx.fill(Path(ellipseIn: CGRect(x: c1.x - 24, y: c1.y - 26, width: 48, height: 42)), with: .color(Color(hex: "#D7EAF6")))
            ctx.stroke(Path(ellipseIn: CGRect(x: c1.x - 24, y: c1.y - 26, width: 48, height: 42)), with: .color(Color(hex: "#2B6B8A")), lineWidth: 1.6)
            ctx.fill(Path(CGRect(x: c1.x - 8, y: c1.y + 14, width: 16, height: 22)), with: .color(Color(hex: "#D7EAF6")))
            for dx in [-14.0, 0.0, 14.0] {
                ctx.fill(Path(ellipseIn: CGRect(x: c1.x + dx - 3, y: c1.y - 38, width: 6, height: 9)), with: .color(Color(hex: "#4A8FC2")))
            }
            for (bx, by) in [(-8.0, 4.0), (5.0, -2.0), (0.0, -10.0)] {
                ctx.stroke(Path(ellipseIn: CGRect(x: c1.x + bx - 3, y: c1.y + by - 3, width: 6, height: 6)), with: .color(Color(hex: "#E39B66")), lineWidth: 1.2)
            }

            // 2. Inverted funnel + ping pong ball
            let c2 = CGPoint(x: w * 0.3825, y: h * 0.50)
            var funnel = Path()
            funnel.move(to: CGPoint(x: c2.x - 6, y: c2.y - 34))
            funnel.addLine(to: CGPoint(x: c2.x + 6, y: c2.y - 34))
            funnel.addLine(to: CGPoint(x: c2.x + 28, y: c2.y + 4))
            funnel.addLine(to: CGPoint(x: c2.x - 28, y: c2.y + 4))
            funnel.closeSubpath()
            ctx.fill(funnel, with: .color(Color(hex: "#E9EFFA")))
            ctx.stroke(funnel, with: .color(Color(hex: "#34518F")), lineWidth: 1.6)
            ctx.fill(Path(ellipseIn: CGRect(x: c2.x - 13, y: c2.y - 2, width: 26, height: 26)), with: .color(Color(hex: "#F4D6B2")))
            ctx.stroke(Path(ellipseIn: CGRect(x: c2.x - 13, y: c2.y - 2, width: 26, height: 26)), with: .color(Color(hex: "#99521F")), lineWidth: 1.5)
            // Upward arrow showing air pressure holding ball
            var up = Path(); up.move(to: CGPoint(x: c2.x, y: c2.y + 38)); up.addLine(to: CGPoint(x: c2.x, y: c2.y + 26))
            ctx.stroke(up, with: .color(Color(hex: "#34518F")), lineWidth: 2)

            // 3. Magnifying glass
            let c3 = CGPoint(x: w * 0.6175, y: h * 0.49)
            ctx.fill(Path(ellipseIn: CGRect(x: c3.x - 22, y: c3.y - 22, width: 44, height: 44)), with: .color(Color(hex: "#CFE4F0").opacity(0.85)))
            ctx.stroke(Path(ellipseIn: CGRect(x: c3.x - 22, y: c3.y - 22, width: 44, height: 44)), with: .color(Color(hex: "#226A72")), lineWidth: 2.2)
            var handle = Path(); handle.move(to: CGPoint(x: c3.x + 15, y: c3.y + 15)); handle.addLine(to: CGPoint(x: c3.x + 32, y: c3.y + 32))
            ctx.stroke(handle, with: .color(Color(hex: "#7A5F17")), style: StrokeStyle(lineWidth: 5, lineCap: .round))
            ctx.draw(Text("A").font(.system(size: 20, weight: .bold)).foregroundStyle(Color(hex: "#226A72")), at: c3)

            // 4. Galileo pendulum
            let c4 = CGPoint(x: w * 0.8525, y: h * 0.30)
            ctx.stroke(Path { p in p.move(to: CGPoint(x: c4.x - 26, y: c4.y)); p.addLine(to: CGPoint(x: c4.x + 26, y: c4.y)) }, with: .color(Color(hex: "#4A4E56")), lineWidth: 2.2)
            ctx.stroke(Path { p in p.move(to: c4); p.addLine(to: CGPoint(x: c4.x + 16, y: c4.y + 58)) }, with: .color(Color(hex: "#3A6B4C")), lineWidth: 1.8)
            ctx.stroke(Path { p in p.move(to: c4); p.addLine(to: CGPoint(x: c4.x - 16, y: c4.y + 58)) }, with: .color(Color(hex: "#3A6B4C").opacity(0.35)), style: StrokeStyle(lineWidth: 1.3, dash: [4, 3]))
            ctx.fill(Path(ellipseIn: CGRect(x: c4.x + 8, y: c4.y + 52, width: 16, height: 16)), with: .color(Color(hex: "#7DB591")))
            ctx.stroke(Path(ellipseIn: CGRect(x: c4.x + 8, y: c4.y + 52, width: 16, height: 16)), with: .color(Color(hex: "#3A6B4C")), lineWidth: 1.4)
        }
    }
}

struct PhyUniformMotionGraphsCanvas: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))

            let pw = w * 0.215
            let gap = w * 0.02
            let startX = w * 0.04
            let topY = h * 0.14
            let ph = h * 0.72

            let titles = ["s–t 图", "v–t 图", "v–s 陷阱!", "频闪照片"]
            for i in 0..<4 {
                let x = startX + CGFloat(i) * (pw + gap)
                let rect = CGRect(x: x, y: topY, width: pw, height: ph)
                let isTrap = i == 2
                ctx.fill(Path(roundedRect: rect, cornerRadius: 10), with: .color(isTrap ? Color(hex: "#FFF4F2") : .white))
                ctx.stroke(Path(roundedRect: rect, cornerRadius: 10), with: .color(isTrap ? Color(hex: "#B33A3A").opacity(0.55) : Color(hex: "#E39B66").opacity(0.5)), lineWidth: 1.4)
                ctx.draw(Text(titles[i]).font(.system(size: 11, weight: .semibold)).foregroundStyle(isTrap ? Color(hex: "#B33A3A") : Color(hex: "#99521F")), at: CGPoint(x: rect.midX, y: rect.minY + 18))

                let ax = rect.minX + 24
                let ay = rect.maxY - 34
                let aw = rect.width - 42
                let ah = rect.height - 86

                if i < 3 {
                    var axes = Path()
                    axes.move(to: CGPoint(x: ax, y: ay - ah))
                    axes.addLine(to: CGPoint(x: ax, y: ay))
                    axes.addLine(to: CGPoint(x: ax + aw, y: ay))
                    ctx.stroke(axes, with: .color(Color(hex: "#4A4E56")), lineWidth: 1.4)
                }

                if i == 0 {
                    // s-t: uniform (slope) + rest (flat)
                    var p = Path()
                    p.move(to: CGPoint(x: ax, y: ay))
                    p.addLine(to: CGPoint(x: ax + aw * 0.6, y: ay - ah * 0.8))
                    p.addLine(to: CGPoint(x: ax + aw, y: ay - ah * 0.8))
                    ctx.stroke(p, with: .color(Color(hex: "#2F7D4F")), lineWidth: 2.4)
                    ctx.draw(Text("s").font(.system(size: 10, design: .monospaced)).foregroundStyle(Color(hex: "#22252B")), at: CGPoint(x: ax - 9, y: ay - ah + 4))
                    ctx.draw(Text("t").font(.system(size: 10, design: .monospaced)).foregroundStyle(Color(hex: "#22252B")), at: CGPoint(x: ax + aw + 6, y: ay))
                    ctx.draw(Text("斜=匀速 · 平=静止").font(.system(size: 9.5)).foregroundStyle(Color(hex: "#2F7D4F")), at: CGPoint(x: rect.midX, y: rect.maxY - 14))
                } else if i == 1 {
                    // v-t: horizontal constant + drop to zero
                    var p = Path()
                    p.move(to: CGPoint(x: ax, y: ay - ah * 0.58))
                    p.addLine(to: CGPoint(x: ax + aw * 0.65, y: ay - ah * 0.58))
                    ctx.stroke(p, with: .color(Color(hex: "#34518F")), lineWidth: 2.4)
                    ctx.draw(Text("v").font(.system(size: 10, design: .monospaced)).foregroundStyle(Color(hex: "#22252B")), at: CGPoint(x: ax - 9, y: ay - ah + 4))
                    ctx.draw(Text("t").font(.system(size: 10, design: .monospaced)).foregroundStyle(Color(hex: "#22252B")), at: CGPoint(x: ax + aw + 6, y: ay))
                    ctx.draw(Text("水平=匀速直线").font(.system(size: 9.5)).foregroundStyle(Color(hex: "#34518F")), at: CGPoint(x: rect.midX, y: rect.maxY - 14))
                } else if i == 2 {
                    // v-s trap
                    var p = Path()
                    p.move(to: CGPoint(x: ax, y: ay - ah * 0.45))
                    p.addLine(to: CGPoint(x: ax + aw * 0.9, y: ay - ah * 0.45))
                    ctx.stroke(p, with: .color(Color(hex: "#B33A3A")), style: StrokeStyle(lineWidth: 2.2, dash: [5, 3]))
                    ctx.draw(Text("v").font(.system(size: 10, design: .monospaced)).foregroundStyle(Color(hex: "#B33A3A")), at: CGPoint(x: ax - 9, y: ay - ah + 4))
                    ctx.draw(Text("s").font(.system(size: 10, design: .monospaced)).foregroundStyle(Color(hex: "#B33A3A")), at: CGPoint(x: ax + aw + 6, y: ay))
                    ctx.draw(Text("先看坐标轴名称！").font(.system(size: 9.5, weight: .semibold)).foregroundStyle(Color(hex: "#B33A3A")), at: CGPoint(x: rect.midX, y: rect.maxY - 14))
                } else {
                    // Stroboscopic dots: uniform row vs accelerating row
                    let r1y = rect.minY + ph * 0.40
                    let r2y = rect.minY + ph * 0.65
                    ctx.draw(Text("匀速").font(.system(size: 9)).foregroundStyle(Color(hex: "#2F7D4F")), at: CGPoint(x: rect.minX + 22, y: r1y))
                    for d in 0..<5 {
                        let dx = rect.minX + 46 + CGFloat(d) * ((rect.width - 66) / 4.0)
                        ctx.fill(Path(ellipseIn: CGRect(x: dx - 4, y: r1y - 4, width: 8, height: 8)), with: .color(Color(hex: "#2F7D4F")))
                    }
                    ctx.draw(Text("加速").font(.system(size: 9)).foregroundStyle(Color(hex: "#99521F")), at: CGPoint(x: rect.minX + 22, y: r2y))
                    let accelFracs: [CGFloat] = [0.0, 0.10, 0.27, 0.56, 1.0]
                    for f in accelFracs {
                        let dx = rect.minX + 46 + f * (rect.width - 66)
                        ctx.fill(Path(ellipseIn: CGRect(x: dx - 4, y: r2y - 4, width: 8, height: 8)), with: .color(Color(hex: "#E39B66")))
                    }
                    ctx.draw(Text("等时点距判快慢").font(.system(size: 9.5)).foregroundStyle(Color(hex: "#99521F")), at: CGPoint(x: rect.midX, y: rect.maxY - 14))
                }
            }
        }
    }
}

struct PhySoundWorldCanvas: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))

            let cards: [(CGFloat, String, String, Color)] = [
                (0.04, "真空罩闹钟", "理想推理: 真空不传声", Color(hex: "#6F94D9")),
                (0.275, "钢尺/音叉振动", "转换法放大微小振动", Color(hex: "#E39B66")),
                (0.51, "回声测距", "s = v·t / 2", Color(hex: "#5FB2BA")),
                (0.745, "隔音材料", "多孔软质吸声强", Color(hex: "#7DB591")),
            ]
            let pw = w * 0.215
            for (fx, title, sub, accent) in cards {
                let rect = CGRect(x: w * fx, y: h * 0.14, width: pw, height: h * 0.72)
                ctx.fill(Path(roundedRect: rect, cornerRadius: 10), with: .color(.white))
                ctx.stroke(Path(roundedRect: rect, cornerRadius: 10), with: .color(accent.opacity(0.6)), lineWidth: 1.4)
                ctx.draw(Text(title).font(.system(size: 11, weight: .semibold)).foregroundStyle(accent), at: CGPoint(x: rect.midX, y: rect.minY + 18))
                ctx.draw(Text(sub).font(.system(size: 9.5)).foregroundStyle(Color(hex: "#6B7079")), at: CGPoint(x: rect.midX, y: rect.maxY - 16))
            }

            // 1. Vacuum jar bell
            let c1 = CGPoint(x: w * 0.1475, y: h * 0.52)
            var dome = Path()
            dome.addArc(center: CGPoint(x: c1.x, y: c1.y + 10), radius: 30, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
            dome.addLine(to: CGPoint(x: c1.x + 30, y: c1.y + 24))
            dome.addLine(to: CGPoint(x: c1.x - 30, y: c1.y + 24))
            dome.closeSubpath()
            ctx.fill(dome, with: .color(Color(hex: "#E9EFFA").opacity(0.7)))
            ctx.stroke(dome, with: .color(Color(hex: "#34518F")), lineWidth: 1.6)
            ctx.fill(Path(ellipseIn: CGRect(x: c1.x - 12, y: c1.y - 6, width: 24, height: 24)), with: .color(Color(hex: "#E39B66")))
            ctx.draw(Text("铃").font(.system(size: 10, weight: .bold)).foregroundStyle(.white), at: CGPoint(x: c1.x, y: c1.y + 6))

            // 2. Tuning fork + ping pong ball
            let c2 = CGPoint(x: w * 0.3825, y: h * 0.52)
            var fork = Path()
            fork.move(to: CGPoint(x: c2.x - 14, y: c2.y - 26))
            fork.addLine(to: CGPoint(x: c2.x - 14, y: c2.y + 6))
            fork.addQuadCurve(to: CGPoint(x: c2.x + 6, y: c2.y + 6), control: CGPoint(x: c2.x - 4, y: c2.y + 20))
            fork.addLine(to: CGPoint(x: c2.x + 6, y: c2.y - 26))
            fork.move(to: CGPoint(x: c2.x - 4, y: c2.y + 14))
            fork.addLine(to: CGPoint(x: c2.x - 4, y: c2.y + 30))
            ctx.stroke(fork, with: .color(Color(hex: "#99521F")), lineWidth: 2.8)
            ctx.stroke(Path { p in p.move(to: CGPoint(x: c2.x + 24, y: c2.y - 30)); p.addLine(to: CGPoint(x: c2.x + 24, y: c2.y - 2)) }, with: .color(Color(hex: "#6B7079")), lineWidth: 1)
            ctx.fill(Path(ellipseIn: CGRect(x: c2.x + 17, y: c2.y - 2, width: 14, height: 14)), with: .color(Color(hex: "#F4D6B2")))
            ctx.stroke(Path(ellipseIn: CGRect(x: c2.x + 17, y: c2.y - 2, width: 14, height: 14)), with: .color(Color(hex: "#99521F")), lineWidth: 1.4)

            // 3. Echo reflection
            let c3 = CGPoint(x: w * 0.6175, y: h * 0.50)
            ctx.fill(Path(CGRect(x: c3.x + 24, y: c3.y - 30, width: 14, height: 60)), with: .color(Color(hex: "#D5CEC4")))
            ctx.stroke(Path { p in p.move(to: CGPoint(x: c3.x - 32, y: c3.y - 10)); p.addLine(to: CGPoint(x: c3.x + 22, y: c3.y - 10)) }, with: .color(Color(hex: "#226A72")), lineWidth: 2)
            ctx.stroke(Path { p in p.move(to: CGPoint(x: c3.x + 22, y: c3.y + 10)); p.addLine(to: CGPoint(x: c3.x - 32, y: c3.y + 10)) }, with: .color(Color(hex: "#E39B66")), style: StrokeStyle(lineWidth: 2, dash: [5, 3]))
            ctx.draw(Text("去 t/2").font(.system(size: 9, design: .monospaced)).foregroundStyle(Color(hex: "#226A72")), at: CGPoint(x: c3.x - 6, y: c3.y - 20))
            ctx.draw(Text("回 t/2").font(.system(size: 9, design: .monospaced)).foregroundStyle(Color(hex: "#99521F")), at: CGPoint(x: c3.x - 6, y: c3.y + 22))

            // 4. Porous foam vs hard panel
            let c4 = CGPoint(x: w * 0.8525, y: h * 0.50)
            ctx.fill(Path(roundedRect: CGRect(x: c4.x - 28, y: c4.y - 24, width: 56, height: 48), cornerRadius: 6), with: .color(Color(hex: "#E8F2EC")))
            ctx.stroke(Path(roundedRect: CGRect(x: c4.x - 28, y: c4.y - 24, width: 56, height: 48), cornerRadius: 6), with: .color(Color(hex: "#3A6B4C")), lineWidth: 1.5)
            for row in 0..<3 {
                for col in 0..<4 {
                    ctx.fill(Path(ellipseIn: CGRect(x: c4.x - 20 + CGFloat(col) * 12, y: c4.y - 16 + CGFloat(row) * 13, width: 6, height: 6)), with: .color(Color(hex: "#7DB591")))
                }
            }
        }
    }
}

// MARK: - Animated Canvases (Ch.1 Speed Graph + Ch.3 Melting/Boiling Curves)

struct PhySpeedGraphCanvas: View {
    let t: Double

    var body: some View {
        // 0..8s piecewise motion: 0-4s v=4 (s=0->16), 4-6s v=0 (s=16), 6-8s accel v=4*(t-6) -> s=16->28
        let sec = t * 8.0
        let posAndV: (Double, Double, String) = {
            if sec <= 4.0 {
                return (4.0 * sec, 4.0, "匀速直线运动")
            } else if sec <= 6.0 {
                return (16.0, 0.0, "静止等待（s 水平, v=0）")
            } else {
                let dt = sec - 6.0
                return (16.0 + 3.0 * dt * dt, 6.0 * dt, "加速运动（s–t 越来越陡）")
            }
        }()

        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))

            // Top track with car
            let tx0: CGFloat = 34, tx1 = w - 34, trackY: CGFloat = 52
            ctx.stroke(Path { p in p.move(to: CGPoint(x: tx0, y: trackY)); p.addLine(to: CGPoint(x: tx1, y: trackY)) }, with: .color(Color(hex: "#D5CEC4")), lineWidth: 4)
            let carX = tx0 + CGFloat(min(posAndV.0 / 28.0, 1.0)) * (tx1 - tx0)
            ctx.fill(Path(roundedRect: CGRect(x: carX - 18, y: trackY - 22, width: 36, height: 18), cornerRadius: 5), with: .color(Color(hex: "#E39B66")))
            ctx.fill(Path(ellipseIn: CGRect(x: carX - 12, y: trackY - 6, width: 8, height: 8)), with: .color(Color(hex: "#22252B")))
            ctx.fill(Path(ellipseIn: CGRect(x: carX + 4, y: trackY - 6, width: 8, height: 8)), with: .color(Color(hex: "#22252B")))
            ctx.draw(Text(String(format: "t=%.1fs · s=%.1fm · v=%.1fm/s · %@", sec, posAndV.0, posAndV.1, posAndV.2)).font(.system(size: 11.5, weight: .semibold, design: .monospaced)).foregroundStyle(Color(hex: "#99521F")), at: CGPoint(x: w * 0.5, y: 18))

            // Left s-t graph
            let gY = h - 30, gH: CGFloat = h - 110, gW = (w - 116) * 0.5
            let sX0: CGFloat = 44
            let vX0 = sX0 + gW + 46

            // Axes
            for (gx, yLbl) in [(sX0, "s/m"), (vX0, "v/(m/s)")] {
                var ax = Path()
                ax.move(to: CGPoint(x: gx, y: gY - gH))
                ax.addLine(to: CGPoint(x: gx, y: gY))
                ax.addLine(to: CGPoint(x: gx + gW, y: gY))
                ctx.stroke(ax, with: .color(Color(hex: "#4A4E56")), lineWidth: 1.4)
                ctx.draw(Text(yLbl).font(.system(size: 10, design: .monospaced)).foregroundStyle(Color(hex: "#4A4E56")), at: CGPoint(x: gx + 14, y: gY - gH - 8))
                ctx.draw(Text("t/s").font(.system(size: 10, design: .monospaced)).foregroundStyle(Color(hex: "#4A4E56")), at: CGPoint(x: gx + gW - 6, y: gY + 14))
            }

            // s-t curve
            var sPath = Path()
            for step in 0...Int(t * 80) {
                let st = Double(step) / 10.0
                let sv: Double = st <= 4 ? 4 * st : (st <= 6 ? 16 : 16 + 3 * (st - 6) * (st - 6))
                let pt = CGPoint(x: sX0 + CGFloat(st / 8.0) * gW, y: gY - CGFloat(sv / 30.0) * gH)
                if step == 0 { sPath.move(to: pt) } else { sPath.addLine(to: pt) }
            }
            ctx.stroke(sPath, with: .color(Color(hex: "#2F7D4F")), lineWidth: 2.5)
            let sDot = CGPoint(x: sX0 + CGFloat(t) * gW, y: gY - CGFloat(posAndV.0 / 30.0) * gH)
            ctx.fill(Path(ellipseIn: CGRect(x: sDot.x - 5, y: sDot.y - 5, width: 10, height: 10)), with: .color(Color(hex: "#2F7D4F")))

            // v-t curve
            var vPath = Path()
            for step in 0...Int(t * 80) {
                let vt = Double(step) / 10.0
                let vv: Double = vt <= 4 ? 4 : (vt <= 6 ? 0 : 6 * (vt - 6))
                let pt = CGPoint(x: vX0 + CGFloat(vt / 8.0) * gW, y: gY - CGFloat(vv / 14.0) * gH)
                if step == 0 { vPath.move(to: pt) } else { vPath.addLine(to: pt) }
            }
            ctx.stroke(vPath, with: .color(Color(hex: "#34518F")), lineWidth: 2.5)
            let vDot = CGPoint(x: vX0 + CGFloat(t) * gW, y: gY - CGFloat(posAndV.1 / 14.0) * gH)
            ctx.fill(Path(ellipseIn: CGRect(x: vDot.x - 5, y: vDot.y - 5, width: 10, height: 10)), with: .color(Color(hex: "#34518F")))
        }
    }
}

struct PhyMeltingBoilingCurvesCanvas: View {
    let t: Double

    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))

            let gx: CGFloat = 54, gy = h - 36, gw = w - 90, gh = h - 76
            // Grid
            for deg in [0, 48, 100] {
                let y = gy - CGFloat(deg) / 112.0 * gh
                var grid = Path(); grid.move(to: CGPoint(x: gx, y: y)); grid.addLine(to: CGPoint(x: gx + gw, y: y))
                ctx.stroke(grid, with: .color(Color(hex: "#DDD6CC")), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                ctx.draw(Text("\(deg)℃").font(.system(size: 10, design: .monospaced)).foregroundStyle(Color(hex: "#6B7079")), at: CGPoint(x: gx - 24, y: y))
            }
            var ax = Path()
            ax.move(to: CGPoint(x: gx, y: gy - gh)); ax.addLine(to: CGPoint(x: gx, y: gy)); ax.addLine(to: CGPoint(x: gx + gw, y: gy))
            ctx.stroke(ax, with: .color(Color(hex: "#4A4E56")), lineWidth: 1.5)
            ctx.draw(Text("加热时间 t").font(.system(size: 10.5)).foregroundStyle(Color(hex: "#4A4E56")), at: CGPoint(x: gx + gw - 34, y: gy + 18))

            func pt(_ u: Double, _ temp: Double) -> CGPoint {
                CGPoint(x: gx + CGFloat(u) * gw, y: gy - CGFloat(temp / 112.0) * gh)
            }

            // 1. 海波晶体熔化 + 升温 + 水沸腾对比曲线 (normalized 0..1)
            let crystPts: [(Double, Double)] = [(0.0, 20), (0.20, 48), (0.46, 48), (0.72, 100), (1.0, 100)]
            let waxPts: [(Double, Double)] = [(0.0, 20), (0.25, 38), (0.50, 56), (0.75, 78), (1.0, 96)]

            // Background faint full curves
            func drawCurve(_ pts: [(Double, Double)], upTo limit: Double, color: Color, width: CGFloat, dash: [CGFloat] = []) {
                var p = Path()
                var started = false
                for step in 0...Int(limit * 100) {
                    let u = Double(step) / 100.0
                    var temp = pts.last!.1
                    for i in 0..<(pts.count - 1) {
                        if u >= pts[i].0 && u <= pts[i + 1].0 {
                            let frac = (u - pts[i].0) / max(pts[i + 1].0 - pts[i].0, 1e-6)
                            temp = pts[i].1 + frac * (pts[i + 1].1 - pts[i].1)
                            break
                        }
                    }
                    let cg = pt(u, temp)
                    if !started { p.move(to: cg); started = true } else { p.addLine(to: cg) }
                }
                ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round, dash: dash))
            }

            drawCurve(crystPts, upTo: 1.0, color: Color(hex: "#E39B66").opacity(0.25), width: 2)
            drawCurve(waxPts, upTo: 1.0, color: Color(hex: "#6F94D9").opacity(0.25), width: 2, dash: [5, 4])
            drawCurve(crystPts, upTo: t, color: Color(hex: "#99521F"), width: 3)
            drawCurve(waxPts, upTo: t, color: Color(hex: "#34518F"), width: 2.5, dash: [6, 4])

            ctx.draw(Text("晶体海波/水：有水平恒温平台（固液共存 48℃ / 沸腾 100℃）").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color(hex: "#99521F")), at: CGPoint(x: gx + gw * 0.44, y: 18))
            ctx.draw(Text("虚线：非晶体石蜡（无熔点，持续升温）").font(.system(size: 10.5)).foregroundStyle(Color(hex: "#34518F")), at: CGPoint(x: gx + gw * 0.68, y: gy - 12))
            ctx.draw(Text("熔化平台 48℃").font(.system(size: 10, weight: .semibold)).foregroundStyle(Color(hex: "#99521F")), at: pt(0.33, 55))
            ctx.draw(Text("沸腾平台 100℃").font(.system(size: 10, weight: .semibold)).foregroundStyle(Color(hex: "#99521F")), at: pt(0.86, 106))
        }
    }
}

// MARK: - Interactive View 1: Ch.1.4 Ramp Average Speed Lab

struct PhySpeedSlopeLabView: View {
    let subjectColor: SubjectColorSet
    @State private var angleDeg: Double = 12.0
    @State private var baffleMode: Int = 0 // 0=全程AB, 1=上半程AC, 2=下半程CB(错误示范对照)
    @State private var isRunning: Bool = false
    @State private var elapsed: Double = 0.0
    @State private var carPosFrac: Double = 0.0 // 0..1 along ramp
    @State private var stopwatchRecord: Double? = nil

    private let rampLengthM: Double = 1.20 // 120 cm
    private var accel: Double { 9.8 * sin(angleDeg * .pi / 180.0) * 0.35 }
    private var tFull: Double { sqrt(2 * rampLengthM / max(accel, 0.05)) }
    private var tHalf: Double { sqrt(2 * (rampLengthM * 0.5) / max(accel, 0.05)) }
    private var vFull: Double { rampLengthM / tFull }
    private var vUpper: Double { (rampLengthM * 0.5) / tHalf }
    private var vLower: Double { (rampLengthM * 0.5) / max(tFull - tHalf, 0.01) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                ForEach([(0, "A→B 全程"), (1, "A→C 上半程"), (2, "C→B 下半程(易错对照)")], id: \.0) { idx, lbl in
                    FilterCapsuleButton(title: lbl, isSelected: baffleMode == idx, subject: subjectColor) {
                        baffleMode = idx; resetRun()
                    }
                }
                Spacer()
                Button(isRunning ? "停表记录" : "放车计时") {
                    if isRunning {
                        isRunning = false
                        stopwatchRecord = elapsed
                    } else {
                        resetRun()
                        isRunning = true
                    }
                }
                .buttonStyle(SubjectPrimaryButtonStyle(subject: subjectColor, compact: true))
                Button("重置") { resetRun() }
                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
            }

            if baffleMode == 2 {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(SeptemPalette.warning)
                    Text("易错警示：测下半程平均速度必须让小车仍从顶端 A 静止释放，不能从 C 点静止释放！正确计算是 v下 = (s全/2) ÷ (t全 − t上)。")
                        .font(SeptemFonts.ui(12, weight: .medium))
                        .foregroundStyle(SeptemPalette.ink)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(SeptemPalette.warning.opacity(0.14))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }

            Canvas { ctx, size in
                let w = size.width, h = size.height
                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))
                let pB = CGPoint(x: w - 60, y: h - 38)
                let rise = CGFloat(min(max(angleDeg * 4.5, 40), 135))
                let pA = CGPoint(x: 70, y: pB.y - rise)
                let pC = CGPoint(x: (pA.x + pB.x) * 0.5, y: (pA.y + pB.y) * 0.5)

                // Support wood block
                ctx.fill(Path(CGRect(x: pA.x - 14, y: pA.y, width: 28, height: pB.y - pA.y)), with: .color(Color(hex: "#DEC3A0")))
                // Ramp line
                var ramp = Path(); ramp.move(to: pA); ramp.addLine(to: pB)
                ctx.stroke(ramp, with: .color(Color(hex: "#4A4E56")), lineWidth: 6)
                var floor = Path(); floor.move(to: CGPoint(x: 30, y: pB.y)); floor.addLine(to: CGPoint(x: w - 24, y: pB.y))
                ctx.stroke(floor, with: .color(Color(hex: "#D5CEC4")), lineWidth: 2)

                // Markers A, C, B
                for (pt, lbl, col) in [(pA, "A 起点", Color(hex: "#2F7D4F")), (pC, "C 中点", Color(hex: "#34518F")), (pB, "B 挡板", Color(hex: "#99521F"))] {
                    ctx.fill(Path(ellipseIn: CGRect(x: pt.x - 5, y: pt.y - 5, width: 10, height: 10)), with: .color(col))
                    ctx.draw(Text(lbl).font(.system(size: 11, weight: .semibold)).foregroundStyle(col), at: CGPoint(x: pt.x, y: pt.y + 18))
                }

                // Active baffle highlight
                let bafflePt = baffleMode == 1 ? pC : pB
                ctx.fill(Path(CGRect(x: bafflePt.x - 3, y: bafflePt.y - 32, width: 6, height: 32)), with: .color(Color(hex: "#B33A3A")))

                // Moving car
                let cx = pA.x + (pB.x - pA.x) * CGFloat(carPosFrac)
                let cy = pA.y + (pB.y - pA.y) * CGFloat(carPosFrac)
                ctx.withCGContext { cg in
                    cg.saveGState()
                    cg.translateBy(x: cx, y: cy)
                    cg.rotate(by: atan2(pB.y - pA.y, pB.x - pA.x))
                    cg.setFillColor(NSColor(Color(hex: "#E39B66")).cgColor)
                    cg.fill(CGRect(x: -18, y: -20, width: 36, height: 15))
                    cg.restoreGState()
                }
                ctx.draw(Text(String(format: "停表: %.2f s", elapsed)).font(.system(size: 14, weight: .bold, design: .monospaced)).foregroundStyle(Color(hex: "#22252B")), at: CGPoint(x: w - 110, y: 26))
                if let rec = stopwatchRecord {
                    ctx.draw(Text(String(format: "你记录: %.2f s", rec)).font(.system(size: 11.5, design: .monospaced)).foregroundStyle(Color(hex: "#2F7D4F")), at: CGPoint(x: w - 110, y: 46))
                }
            }
            .frame(height: 215)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(SeptemPalette.border, lineWidth: 1))

            HStack(spacing: 12) {
                Text(String(format: "斜面坡度 %.0f°%@", angleDeg, angleDeg > 18 ? "（过陡，误差大！）" : "（缓坡，推荐）"))
                    .font(SeptemFonts.ui(12, weight: .medium))
                    .foregroundStyle(angleDeg > 18 ? SeptemPalette.error : SeptemPalette.ink2)
                PaperSlider(value: $angleDeg, range: 6...28, step: 1, tint: angleDeg > 18 ? SeptemPalette.error : subjectColor.main)
            }

            // Summary table confirming v上 < v全 < v下
            HStack(spacing: 10) {
                metricBox("上半程 v上", String(format: "%.2f m/s", vUpper), String(format: "t上 = %.2f s", tHalf), Color(hex: "#34518F"))
                metricBox("全程 v全", String(format: "%.2f m/s", vFull), String(format: "t全 = %.2f s", tFull), Color(hex: "#99521F"))
                metricBox("下半程 v下", String(format: "%.2f m/s", vLower), String(format: "t下 = %.2f s", tFull - tHalf), Color(hex: "#2F7D4F"))
            }
            Text("实测结论：v上 < v全 < v下（小车沿斜面下滑做加速直线运动）")
                .font(SeptemFonts.mono(12, weight: .semibold))
                .foregroundStyle(subjectColor.deep)
        }
        .task(id: isRunning) {
            guard isRunning else { return }
            let targetT = baffleMode == 1 ? tHalf : tFull
            while isRunning {
                try? await Task.sleep(for: .milliseconds(30))
                guard !Task.isCancelled, isRunning else { break }
                elapsed += 0.03
                let dist = 0.5 * accel * elapsed * elapsed
                carPosFrac = min(dist / rampLengthM, baffleMode == 1 ? 0.5 : 1.0)
                if elapsed >= targetT {
                    elapsed = targetT
                    isRunning = false
                }
            }
        }
    }

    private func resetRun() {
        isRunning = false
        elapsed = 0
        carPosFrac = 0
        stopwatchRecord = nil
    }

    private func metricBox(_ title: String, _ val: String, _ sub: String, _ col: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(SeptemFonts.ui(11.5)).foregroundStyle(SeptemPalette.muted)
            Text(val).font(SeptemFonts.mono(15, weight: .bold)).foregroundStyle(col)
            Text(sub).font(SeptemFonts.mono(10.5)).foregroundStyle(SeptemPalette.muted)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SeptemPalette.paper)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(SeptemPalette.border, lineWidth: 1))
    }
}

// MARK: - Interactive View 2: Ch.2.2 Dual-Channel Oscilloscope (Default Muted)

struct PhySoundWaveLabView: View {
    let subjectColor: SubjectColorSet
    @State private var freqA: Double = 440
    @State private var ampA: Double = 0.70
    @State private var timbreA: Int = 0 // 0=音叉(正弦), 1=钢琴, 2=小提琴, 3=噪声
    @State private var freqB: Double = 880
    @State private var ampB: Double = 0.45
    @State private var audioEnabled: Bool = false
    @State private var activeSound: NSSound?

    private let timbres = ["音叉（纯净）", "钢琴（泛音）", "小提琴（锯齿）", "噪声（杂乱）"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                ForEach(Array(timbres.enumerated()), id: \.offset) { idx, lbl in
                    FilterCapsuleButton(title: lbl, isSelected: timbreA == idx, subject: subjectColor) {
                        timbreA = idx
                        if audioEnabled { playShortTone() }
                    }
                }
                Spacer()
                Button(audioEnabled ? "🔊 试听（已开）" : "🔇 默认静音") {
                    audioEnabled.toggle()
                    if audioEnabled { playShortTone() } else { activeSound?.stop() }
                }
                .buttonStyle(PaperSecondaryButtonStyle(compact: true))
            }

            Canvas { ctx, size in
                let w = size.width, h = size.height
                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#1E222A")))
                // Grid lines
                for i in 1..<8 {
                    let x = w * CGFloat(i) / 8.0
                    ctx.stroke(Path { p in p.move(to: CGPoint(x: x, y: 0)); p.addLine(to: CGPoint(x: x, y: h)) }, with: .color(Color.white.opacity(0.08)), lineWidth: 1)
                }
                for j in 1..<4 {
                    let y = h * CGFloat(j) / 4.0
                    ctx.stroke(Path { p in p.move(to: CGPoint(x: 0, y: y)); p.addLine(to: CGPoint(x: w, y: y)) }, with: .color(Color.white.opacity(0.08)), lineWidth: 1)
                }

                // Channel A (top)
                drawWave(ctx: ctx, w: w, midY: h * 0.32, freq: freqA, amp: ampA * (h * 0.22), timbre: timbreA, color: Color(hex: "#E39B66"))
                // Channel B reference (bottom)
                drawWave(ctx: ctx, w: w, midY: h * 0.74, freq: freqB, amp: ampB * (h * 0.20), timbre: 0, color: Color(hex: "#6FC7BD"))

                ctx.draw(Text(String(format: "CH1 主波: %.0f Hz · 振幅 %.0f%% · %@", freqA, ampA * 100, timbres[timbreA])).font(.system(size: 11, weight: .semibold, design: .monospaced)).foregroundStyle(Color(hex: "#E39B66")), at: CGPoint(x: 195, y: 18))
                ctx.draw(Text(String(format: "CH2 对照: %.0f Hz · 振幅 %.0f%% · 音叉", freqB, ampB * 100)).font(.system(size: 11, design: .monospaced)).foregroundStyle(Color(hex: "#6FC7BD")), at: CGPoint(x: 155, y: h * 0.56))
            }
            .frame(height: 215)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(String(format: "音调（频率） %.0f Hz", freqA)).font(SeptemFonts.mono(11.5, weight: .semibold))
                    PaperSlider(value: $freqA, range: 220...1320, step: 10, tint: subjectColor.main)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(String(format: "响度（振幅） %.0f%%", ampA * 100)).font(SeptemFonts.mono(11.5, weight: .semibold))
                    PaperSlider(value: $ampA, range: 0.15...1.0, step: 0.05, tint: Color(hex: "#E8C56B"))
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(String(format: "对照频率 %.0f Hz", freqB)).font(SeptemFonts.mono(11.5, weight: .semibold))
                    PaperSlider(value: $freqB, range: 220...1320, step: 10, tint: Color(hex: "#6FC7BD"))
                }
            }
            Text("口诀：波形越密音调越高（频率大）；波峰越高响度越大（振幅大）；形状不同音色不同。")
                .font(SeptemFonts.ui(12))
                .foregroundStyle(SeptemPalette.muted)
        }
        .onDisappear { activeSound?.stop() }
    }

    private func drawWave(ctx: GraphicsContext, w: CGFloat, midY: CGFloat, freq: Double, amp: CGFloat, timbre: Int, color: Color) {
        var path = Path()
        let cycles = freq / 110.0
        let steps = Int(w)
        for i in 0...steps {
            let x = CGFloat(i)
            let phase = Double(x / w) * cycles * 2 * .pi
            let sample: Double
            switch timbre {
            case 1: sample = 0.72 * sin(phase) + 0.22 * sin(2 * phase) + 0.10 * sin(3 * phase)
            case 2: sample = 0.65 * sin(phase) + 0.28 * sin(2 * phase) - 0.14 * sin(4 * phase)
            case 3: sample = sin(phase * 1.7) * 0.45 + cos(phase * 5.3) * 0.35 + sin(phase * 11.1) * 0.25
            default: sample = sin(phase)
            }
            let y = midY - CGFloat(sample) * amp
            if i == 0 { path.move(to: CGPoint(x: x, y: y)) } else { path.addLine(to: CGPoint(x: x, y: y)) }
        }
        ctx.stroke(path, with: .color(color), lineWidth: 2.2)
    }

    // Safe, low-gain (<=0.12) in-memory PCM WAV playback only when explicitly toggled ON
    private func playShortTone() {
        activeSound?.stop()
        let sampleRate = 22050
        let duration = 0.28
        let count = Int(Double(sampleRate) * duration)
        var pcm = Data(capacity: count * 2)
        let gain = min(0.12 * ampA, 0.12)
        for i in 0..<count {
            let t = Double(i) / Double(sampleRate)
            let env = min(t / 0.02, 1.0) * min((duration - t) / 0.05, 1.0)
            let ph = 2.0 * .pi * freqA * t
            let raw: Double = timbreA == 3 ? (sin(ph * 1.7) + cos(ph * 3.9)) * 0.5 : (timbreA == 1 ? 0.75 * sin(ph) + 0.25 * sin(2 * ph) : sin(ph))
            let s = Int16(max(-1.0, min(1.0, raw * gain * env)) * Double(Int16.max))
            var le = s.littleEndian
            pcm.append(Data(bytes: &le, count: 2))
        }
        var wav = Data()
        let byteRate = UInt32(sampleRate * 2)
        let dataSize = UInt32(pcm.count)
        let riffSize = dataSize + 36
        wav.append("RIFF".data(using: .ascii)!)
        withUnsafeBytes(of: riffSize.littleEndian) { wav.append(contentsOf: $0) }
        wav.append("WAVEfmt ".data(using: .ascii)!)
        let fmtLen: UInt32 = 16, audioFmt: UInt16 = 1, ch: UInt16 = 1, sr = UInt32(sampleRate), br = byteRate, ba: UInt16 = 2, bps: UInt16 = 16
        withUnsafeBytes(of: fmtLen.littleEndian) { wav.append(contentsOf: $0) }
        withUnsafeBytes(of: audioFmt.littleEndian) { wav.append(contentsOf: $0) }
        withUnsafeBytes(of: ch.littleEndian) { wav.append(contentsOf: $0) }
        withUnsafeBytes(of: sr.littleEndian) { wav.append(contentsOf: $0) }
        withUnsafeBytes(of: br.littleEndian) { wav.append(contentsOf: $0) }
        withUnsafeBytes(of: ba.littleEndian) { wav.append(contentsOf: $0) }
        withUnsafeBytes(of: bps.littleEndian) { wav.append(contentsOf: $0) }
        wav.append("data".data(using: .ascii)!)
        withUnsafeBytes(of: dataSize.littleEndian) { wav.append(contentsOf: $0) }
        wav.append(pcm)
        if let snd = NSSound(data: wav) {
            activeSound = snd
            snd.play()
        }
    }
}

// MARK: - Interactive View 3: Ch.3.4 Six-Arrow Triangular Phase Cycle (Zero Overlap)

struct PhyPhaseCycleView: View {
    let subjectColor: SubjectColorSet
    @State private var selectedIdx: Int = 0
    @State private var hideLabels: Bool = false

    private let arrows: [(name: String, from: String, to: String, heat: String, tip: String)] = [
        ("熔化", "固态", "液态", "吸热", "冰化成水、海波熔化（48℃ 恒温）"),
        ("凝固", "液态", "固态", "放热", "水结冰、铁水铸造"),
        ("汽化", "液态", "气态", "吸热", "蒸发与沸腾；水蒸气看不见！"),
        ("液化", "气态", "液态", "放热", "易错：“白气”、露水、眼镜起雾都是液化小水滴！"),
        ("升华", "固态", "气态", "吸热", "干冰升华制冷、樟脑丸变小、冬天冻衣服晾干"),
        ("凝华", "气态", "固态", "放热", "易错：窗户“冰花”、霜、雾凇都是凝华小冰晶！"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("红箭头 = 吸热（能量升高） · 蓝箭头 = 放热（能量降低）")
                    .font(SeptemFonts.ui(12))
                    .foregroundStyle(SeptemPalette.muted)
                Spacer()
                Button(hideLabels ? "显示名称" : "隐藏名称自测") {
                    hideLabels.toggle()
                }
                .buttonStyle(PaperSecondaryButtonStyle(compact: true))
            }

            Canvas { ctx, size in
                let w = size.width, h = size.height
                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#FCF7F2")))

                let solid = CGPoint(x: w * 0.20, y: h * 0.74)
                let liquid = CGPoint(x: w * 0.80, y: h * 0.74)
                let gas = CGPoint(x: w * 0.50, y: h * 0.18)

                // 6 non-overlapping curved Bezier arrows (inner vs outer lane offsets)
                let curves: [(CGPoint, CGPoint, CGPoint, Bool, CGPoint)] = [
                    // 0. 熔化 (solid -> liquid, upper arc)
                    (CGPoint(x: solid.x + 36, y: solid.y - 6), CGPoint(x: liquid.x - 36, y: liquid.y - 6), CGPoint(x: w * 0.50, y: h * 0.58), true, CGPoint(x: w * 0.50, y: h * 0.65)),
                    // 1. 凝固 (liquid -> solid, lower arc)
                    (CGPoint(x: liquid.x - 36, y: liquid.y + 8), CGPoint(x: solid.x + 36, y: solid.y + 8), CGPoint(x: w * 0.50, y: h * 0.96), false, CGPoint(x: w * 0.50, y: h * 0.86)),
                    // 2. 汽化 (liquid -> gas, outer right)
                    (CGPoint(x: liquid.x + 12, y: liquid.y - 26), CGPoint(x: gas.x + 34, y: gas.y + 10), CGPoint(x: w * 0.82, y: h * 0.30), true, CGPoint(x: w * 0.76, y: h * 0.36)),
                    // 3. 液化 (gas -> liquid, inner right)
                    (CGPoint(x: gas.x + 14, y: gas.y + 28), CGPoint(x: liquid.x - 16, y: liquid.y - 26), CGPoint(x: w * 0.61, y: h * 0.50), false, CGPoint(x: w * 0.62, y: h * 0.46)),
                    // 4. 升华 (solid -> gas, outer left)
                    (CGPoint(x: solid.x - 12, y: solid.y - 26), CGPoint(x: gas.x - 34, y: gas.y + 10), CGPoint(x: w * 0.18, y: h * 0.30), true, CGPoint(x: w * 0.24, y: h * 0.36)),
                    // 5. 凝华 (gas -> solid, inner left)
                    (CGPoint(x: gas.x - 14, y: gas.y + 28), CGPoint(x: solid.x + 16, y: solid.y - 26), CGPoint(x: w * 0.39, y: h * 0.50), false, CGPoint(x: w * 0.38, y: h * 0.46)),
                ]

                for (idx, c) in curves.enumerated() {
                    let active = idx == selectedIdx
                    let baseColor = c.3 ? Color(hex: "#C85A32") : Color(hex: "#2B6B8A")
                    var p = Path()
                    p.move(to: c.0)
                    p.addQuadCurve(to: c.1, control: c.2)
                    ctx.stroke(p, with: .color(baseColor.opacity(active ? 1.0 : 0.62)), style: StrokeStyle(lineWidth: active ? 3.2 : 2.0, lineCap: .round))

                    // Arrowhead along tangent at t=1
                    let dx = c.1.x - c.2.x, dy = c.1.y - c.2.y
                    let ang = atan2(dy, dx)
                    var head = Path()
                    head.move(to: c.1)
                    head.addLine(to: CGPoint(x: c.1.x - 9 * cos(ang - 0.45), y: c.1.y - 9 * sin(ang - 0.45)))
                    head.addLine(to: CGPoint(x: c.1.x - 9 * cos(ang + 0.45), y: c.1.y - 9 * sin(ang + 0.45)))
                    head.closeSubpath()
                    ctx.fill(head, with: .color(baseColor.opacity(active ? 1.0 : 0.72)))

                    let labelText = hideLabels ? "？(\(arrows[idx].heat))" : "\(arrows[idx].name)·\(arrows[idx].heat)"
                    let pill = CGRect(x: c.4.x - 32, y: c.4.y - 10, width: 64, height: 20)
                    ctx.fill(Path(roundedRect: pill, cornerRadius: 10), with: .color(active ? baseColor : .white))
                    ctx.stroke(Path(roundedRect: pill, cornerRadius: 10), with: .color(baseColor), lineWidth: 1.2)
                    ctx.draw(Text(labelText).font(.system(size: 10, weight: .semibold)).foregroundStyle(active ? .white : baseColor), at: c.4)
                }

                for (pt, title, tint) in [(solid, "固态", Color(hex: "#D5CEC4")), (liquid, "液态", Color(hex: "#B8DCEB")), (gas, "气态", Color(hex: "#FAEADE"))] {
                    let rect = CGRect(x: pt.x - 36, y: pt.y - 22, width: 72, height: 44)
                    ctx.fill(Path(roundedRect: rect, cornerRadius: 14), with: .color(tint))
                    ctx.stroke(Path(roundedRect: rect, cornerRadius: 14), with: .color(Color(hex: "#22252B").opacity(0.6)), lineWidth: 1.6)
                    ctx.draw(Text(title).font(.system(size: 14, weight: .bold)).foregroundStyle(Color(hex: "#22252B")), at: pt)
                }
            }
            .frame(height: 245)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(SeptemPalette.border, lineWidth: 1))

            HStack(spacing: 6) {
                ForEach(Array(arrows.enumerated()), id: \.offset) { idx, item in
                    FilterCapsuleButton(title: hideLabels ? "箭头 \(idx + 1)" : item.name, isSelected: idx == selectedIdx, subject: subjectColor) {
                        selectedIdx = idx
                    }
                }
            }

            let cur = arrows[selectedIdx]
            HStack(spacing: 10) {
                Text("\(cur.from) → \(cur.to)（\(cur.heat)）")
                    .font(SeptemFonts.ui(13, weight: .semibold))
                    .foregroundStyle(cur.heat == "吸热" ? Color(hex: "#C85A32") : Color(hex: "#2B6B8A"))
                Text(cur.tip)
                    .font(SeptemFonts.ui(12.5))
                    .foregroundStyle(SeptemPalette.ink2)
                Spacer()
            }
            .padding(10)
            .background(SeptemPalette.paper)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}
