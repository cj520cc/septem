import AppKit
import CoreGraphics
import CoreText
import Foundation

public struct ReportSummaryData: Sendable {
    public let periodLabel: String
    public let totalHours: Double
    public let streakDays: Int
    public let accuracyPercent: Int
    public let completedTasks: Int
    public let subjectMastery: [(name: String, level: Double, hex: String)]
    public let weakPoints: [(subject: String, title: String, level: Int)]

    public init(
        periodLabel: String,
        totalHours: Double,
        streakDays: Int,
        accuracyPercent: Int,
        completedTasks: Int,
        subjectMastery: [(name: String, level: Double, hex: String)],
        weakPoints: [(subject: String, title: String, level: Int)]
    ) {
        self.periodLabel = periodLabel
        self.totalHours = totalHours
        self.streakDays = streakDays
        self.accuracyPercent = accuracyPercent
        self.completedTasks = completedTasks
        self.subjectMastery = subjectMastery
        self.weakPoints = weakPoints
    }
}

/// Pure CoreGraphics local PDF report generator (zero network, offline).
public enum ReportExporter {
    public static func renderPDF(data: ReportSummaryData, to url: URL) throws {
        var mediaBox = CGRect(x: 0, y: 0, width: 595, height: 842) // A4
        guard let ctx = CGContext(url as CFURL, mediaBox: &mediaBox, nil) else {
            throw NSError(domain: "SeptemPDF", code: 1, userInfo: [NSLocalizedDescriptionKey: "无法创建 PDF 上下文"])
        }
        ctx.beginPDFPage(nil)

        // Paper background
        ctx.setFillColor(NSColor(red: 0.973, green: 0.965, blue: 0.945, alpha: 1).cgColor)
        ctx.fill(mediaBox)

        func drawText(_ text: String, x: CGFloat, y: CGFloat, size: CGFloat, bold: Bool = false, color: NSColor = NSColor(red: 0.133, green: 0.145, blue: 0.169, alpha: 1)) {
            let font = bold ? NSFont.boldSystemFont(ofSize: size) : NSFont.systemFont(ofSize: size)
            let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
            let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attrs))
            ctx.textPosition = CGPoint(x: x, y: y)
            CTLineDraw(line, ctx)
        }

        // Header
        drawText("SEPTEM · 学习报告", x: 48, y: 780, size: 22, bold: true)
        drawText("Studium Septem Disciplinarum · \(data.periodLabel)", x: 48, y: 758, size: 11, color: .secondaryLabelColor)

        // Divider
        ctx.setStrokeColor(NSColor(red: 0.91, green: 0.89, blue: 0.86, alpha: 1).cgColor)
        ctx.setLineWidth(1)
        ctx.move(to: CGPoint(x: 48, y: 744))
        ctx.addLine(to: CGPoint(x: 547, y: 744))
        ctx.strokePath()

        // 4 KPI boxes
        let kpis = [
            ("学习时长", String(format: "%.1f 小时", data.totalHours)),
            ("连续学习", "\(data.streakDays) 天"),
            ("正确率", "\(data.accuracyPercent)%"),
            ("完成任务", "\(data.completedTasks) 项"),
        ]
        let boxW: CGFloat = 114
        for (i, k) in kpis.enumerated() {
            let bx = 48 + CGFloat(i) * (boxW + 14)
            let rect = CGRect(x: bx, y: 656, width: boxW, height: 64)
            ctx.setFillColor(NSColor.white.cgColor)
            ctx.fill(rect)
            ctx.setStrokeColor(NSColor(red: 0.91, green: 0.89, blue: 0.86, alpha: 1).cgColor)
            ctx.stroke(rect)
            drawText(k.0, x: bx + 12, y: 696, size: 10, color: .secondaryLabelColor)
            drawText(k.1, x: bx + 12, y: 672, size: 16, bold: true)
        }

        // 7-subject mastery bars
        drawText("七科掌握度（0–5 级）", x: 48, y: 620, size: 14, bold: true)
        var y: CGFloat = 588
        for subj in data.subjectMastery {
            drawText(subj.name, x: 48, y: y, size: 12)
            let barBg = CGRect(x: 100, y: y - 1, width: 380, height: 12)
            ctx.setFillColor(NSColor(red: 0.94, green: 0.93, blue: 0.90, alpha: 1).cgColor)
            ctx.fill(barBg)
            let barFill = CGRect(x: 100, y: y - 1, width: 380 * CGFloat(min(max(subj.level / 5.0, 0), 1)), height: 12)
            ctx.setFillColor(nsColor(hex: subj.hex).cgColor)
            ctx.fill(barFill)
            drawText(String(format: "%.1f", subj.level), x: 496, y: y, size: 12, bold: true)
            y -= 28
        }

        // Weak knowledge points
        drawText("薄弱知识点", x: 48, y: y - 24, size: 14, bold: true)
        var wy = y - 52
        for wp in data.weakPoints.prefix(6) {
            drawText("• \(wp.subject) · \(wp.title)", x: 52, y: wy, size: 12)
            drawText("\(wp.level)/5", x: 496, y: wy, size: 12, color: .secondaryLabelColor)
            wy -= 22
        }

        // Footer
        drawText("本报告由 Septem 本地离线生成，所有学习数据仅保存于这台 Mac。", x: 48, y: 40, size: 9.5, color: .secondaryLabelColor)

        ctx.endPDFPage()
        ctx.closePDF()
    }

    private static func nsColor(hex: String) -> NSColor {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var val: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&val)
        return NSColor(
            red: CGFloat((val >> 16) & 0xFF) / 255,
            green: CGFloat((val >> 8) & 0xFF) / 255,
            blue: CGFloat(val & 0xFF) / 255,
            alpha: 1
        )
    }
}
