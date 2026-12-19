import SwiftUI

public extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r, g, b, a: UInt64
        switch cleaned.count {
        case 6:
            (a, r, g, b) = (255, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

public enum SeptemPalette {
    // Paper base palette (v4.0 light-only)
    public static let paper = Color(hex: "#F8F6F1")
    public static let panel = Color(hex: "#FFFFFF")
    public static let sidebar = Color(hex: "#F1EEE7")
    public static let panel2 = Color(hex: "#F1EDE4")
    public static let hover = Color(hex: "#E8E3D8")
    public static let ink = Color(hex: "#22252B")
    public static let ink2 = Color(hex: "#4A4E56")
    public static let muted = Color(hex: "#6B7079")
    public static let border = Color(hex: "#E8E4DC")
    public static let hairline = Color(hex: "#EFECE6")
    public static let labCanvas = Color(hex: "#15171C")
    public static let labCanvasBorder = Color(hex: "#3A3F4A")
    public static let orbitLine = Color(hex: "#DAD5CA")

    // Semantic status colors (status only)
    public static let success = Color(hex: "#2F7D4F")
    public static let successTint = Color(hex: "#EBF4EE")
    public static let warning = Color(hex: "#B9761B")
    public static let warningTint = Color(hex: "#FBF2E6")
    public static let error = Color(hex: "#B33A3A")
    public static let errorTint = Color(hex: "#F9ECEC")
    public static let info = Color(hex: "#2B6B8A")
}

public struct SubjectColorSet: Sendable {
    public let main: Color
    public let deep: Color
    public let tint: Color
    public let mainHex: String
    public let deepHex: String
    public let tintHex: String

    public init(main: String, deep: String, tint: String) {
        self.mainHex = main
        self.deepHex = deep
        self.tintHex = tint
        self.main = Color(hex: main)
        self.deep = Color(hex: deep)
        self.tint = Color(hex: tint)
    }

    public static func forSubject(_ id: String) -> SubjectColorSet {
        switch id {
        case "chinese", "语文":
            return SubjectColorSet(main: "#D98590", deep: "#8A3F4B", tint: "#F9E9EB")
        case "math", "数学":
            return SubjectColorSet(main: "#6F94D9", deep: "#34518F", tint: "#E9EFFA")
        case "english", "英语":
            return SubjectColorSet(main: "#5FB2BA", deep: "#226A72", tint: "#E4F3F4")
        case "history", "历史":
            return SubjectColorSet(main: "#D6B15E", deep: "#7A5F17", tint: "#F7F0DE")
        case "geo", "地理":
            return SubjectColorSet(main: "#7DB591", deep: "#3A6B4C", tint: "#E8F2EC")
        case "physics", "物理":
            return SubjectColorSet(main: "#E39B66", deep: "#99521F", tint: "#FAEADE")
        case "chem", "化学":
            return SubjectColorSet(main: "#A38CD6", deep: "#5C468F", tint: "#EEE9F8")
        default:
            return SubjectColorSet(main: "#6B7079", deep: "#22252B", tint: "#EFECE6")
        }
    }
}

public enum SeptemRadius {
    public static let control: CGFloat = 6
    public static let button: CGFloat = 10
    public static let card: CGFloat = 16
    public static let panel: CGFloat = 20
    public static let capsule: CGFloat = 999
}

public enum SeptemFonts {
    public static func ui(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    public static func mono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced).monospacedDigit()
    }

    public static func reading(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .custom("Songti SC", size: size).weight(weight)
    }

    public static func latin(_ size: CGFloat, italic: Bool = true) -> Font {
        let f = Font.system(size: size, weight: .regular, design: .serif)
        return italic ? f.italic() : f
    }
}
