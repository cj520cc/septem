import Foundation

// MARK: - Physics Solvers (PRD 7.5 Invariants)

public struct LensResult: Equatable, Sendable {
    public let imageDistance: Double? // nil when u == f (no image)
    public let magnification: Double?
    public let isReal: Bool
    public let nature: String
}

public enum PhysicsSolvers {
    /// Convex thin lens formula: 1/f = 1/u + 1/v, m = -v/u.
    public static func convexLens(u: Double, f: Double) -> LensResult {
        if abs(u - f) < 0.05 {
            return LensResult(imageDistance: nil, magnification: nil, isReal: false, nature: "不成像（平行光）")
        }
        let v = 1.0 / (1.0 / f - 1.0 / u)
        let m = -v / u
        if u > 2 * f + 0.05 {
            return LensResult(imageDistance: v, magnification: m, isReal: true, nature: "倒立 · 缩小 · 实像")
        } else if abs(u - 2 * f) <= 0.05 {
            return LensResult(imageDistance: v, magnification: m, isReal: true, nature: "倒立 · 等大 · 实像")
        } else if u > f {
            return LensResult(imageDistance: v, magnification: m, isReal: true, nature: "倒立 · 放大 · 实像")
        } else {
            return LensResult(imageDistance: v, magnification: m, isReal: false, nature: "正立 · 放大 · 虚像")
        }
    }

    /// Snell's law: n1 * sin(theta1) = n2 * sin(theta2). Returns nil on total internal reflection.
    public static func snellRefraction(incidenceDeg: Double, n1: Double, n2: Double) -> (reflectionDeg: Double, refractionDeg: Double?, isTIR: Bool) {
        let clamped = min(max(incidenceDeg, 0), 89.9)
        let rad1 = clamped * .pi / 180.0
        let sin2 = (n1 / n2) * sin(rad1)
        if abs(sin2) > 1.0 {
            return (clamped, nil, true)
        }
        let deg2 = asin(sin2) * 180.0 / .pi
        return (clamped, deg2, false)
    }

    public static func criticalAngleDeg(n1: Double, n2: Double) -> Double? {
        guard n1 > n2 else { return nil }
        return asin(n2 / n1) * 180.0 / .pi
    }

    public static func liquidPressure(densityKgM3: Double, depthM: Double, g: Double = 10.0) -> Double {
        densityKgM3 * g * depthM
    }

    public static func buoyancy(liquidDensity: Double, displacedVolumeM3: Double, g: Double = 10.0) -> Double {
        liquidDensity * g * displacedVolumeM3
    }

    public static func leverEffort(resistanceForce: Double, resistanceArm: Double, effortArm: Double) -> Double {
        guard effortArm > 0 else { return 0 }
        return resistanceForce * resistanceArm / effortArm
    }

    public static func pulleyEfficiency(loadWeight: Double, ropeCount: Int, pullForce: Double) -> Double {
        guard ropeCount > 0, pullForce > 0 else { return 0 }
        return loadWeight / (Double(ropeCount) * pullForce)
    }

    public static func ohmCircuit(voltage: Double, r1: Double, r2: Double, parallel: Bool) -> (totalR: Double, current: Double, power: Double) {
        let totalR = parallel ? (r1 * r2) / max(r1 + r2, 0.001) : (r1 + r2)
        let current = voltage / max(totalR, 0.001)
        let power = voltage * current
        return (totalR, current, power)
    }

    public struct RheostatCircuitResult: Equatable, Sendable {
        public let current: Double
        public let u1: Double
        public let u2: Double
        public let p1: Double
        public let p2: Double
    }

    /// Series circuit with fixed resistor R1 and sliding rheostat R2 (samples/circuit.html).
    public static func rheostatSeriesCircuit(voltage: Double, r1: Double, r2: Double, switchClosed: Bool) -> RheostatCircuitResult {
        guard switchClosed else {
            return RheostatCircuitResult(current: 0, u1: 0, u2: 0, p1: 0, p2: 0)
        }
        let totalR = max(r1 + r2, 0.001)
        let i = voltage / totalR
        let u1 = i * r1
        let u2 = i * r2
        return RheostatCircuitResult(current: i, u1: u1, u2: u2, p1: i * i * r1, p2: i * i * r2)
    }
}

// MARK: - Math Solvers

public enum MathSolvers {
    public static func triangleAngles(a: (Double, Double), b: (Double, Double), c: (Double, Double)) -> (Double, Double, Double) {
        func dist(_ p: (Double, Double), _ q: (Double, Double)) -> Double {
            hypot(p.0 - q.0, p.1 - q.1)
        }
        let sideA = dist(b, c)
        let sideB = dist(a, c)
        let sideC = dist(a, b)
        func angle(opp: Double, s1: Double, s2: Double) -> Double {
            let denom = max(2 * s1 * s2, 1e-9)
            let cosVal = min(max((s1 * s1 + s2 * s2 - opp * opp) / denom, -1), 1)
            return acos(cosVal) * 180.0 / .pi
        }
        return (
            angle(opp: sideA, s1: sideB, s2: sideC),
            angle(opp: sideB, s1: sideA, s2: sideC),
            angle(opp: sideC, s1: sideA, s2: sideB)
        )
    }

    public static func pythagoreanHypotenuse(a: Double, b: Double) -> Double {
        hypot(a, b)
    }

    public static func quadraticVertex(a: Double, b: Double, c: Double) -> (h: Double, k: Double)? {
        guard abs(a) > 1e-9 else { return nil }
        let h = -b / (2 * a)
        let k = a * h * h + b * h + c
        return (h, k)
    }

    public static func quadraticRoots(a: Double, b: Double, c: Double) -> [Double] {
        guard abs(a) > 1e-9 else {
            return abs(b) > 1e-9 ? [-c / b] : []
        }
        let disc = b * b - 4 * a * c
        if disc < -1e-9 { return [] }
        if abs(disc) <= 1e-9 { return [-b / (2 * a)] }
        let sq = sqrt(disc)
        return [(-b - sq) / (2 * a), (-b + sq) / (2 * a)].sorted()
    }
}

// MARK: - Chemistry Formula Parser & Rational Gaussian Elimination Balancer

public struct BalanceRow: Equatable, Sendable {
    public let element: String
    public let left: Int
    public let right: Int
}

public struct BalanceCheckResult: Equatable, Sendable {
    public let rows: [BalanceRow]
    public let isBalanced: Bool
    public let isMinimal: Bool
}

public enum ChemBalancer {
    public static func gcd(_ a: Int, _ b: Int) -> Int {
        var x = abs(a), y = abs(b)
        while y != 0 { let t = x % y; x = y; y = t }
        return max(x, 1)
    }

    public static func lcm(_ a: Int, _ b: Int) -> Int {
        abs(a / gcd(a, b) * b)
    }

    /// Parses a chemical formula (supports nested parentheses like Cu(OH)2).
    public static func parseFormula(_ formula: String) -> [String: Int] {
        let chars = Array(formula)
        var idx = 0

        func parseGroup() -> [String: Int] {
            var counts: [String: Int] = [:]
            while idx < chars.count {
                let ch = chars[idx]
                if ch == "(" {
                    idx += 1
                    let inner = parseGroup()
                    if idx < chars.count && chars[idx] == ")" { idx += 1 }
                    let mult = readNumber()
                    for (el, cnt) in inner {
                        counts[el, default: 0] += cnt * mult
                    }
                } else if ch == ")" {
                    break
                } else if ch.isUppercase {
                    var el = String(ch)
                    idx += 1
                    while idx < chars.count && chars[idx].isLowercase {
                        el.append(chars[idx])
                        idx += 1
                    }
                    let num = readNumber()
                    counts[el, default: 0] += num
                } else {
                    idx += 1
                }
            }
            return counts
        }

        func readNumber() -> Int {
            var numStr = ""
            while idx < chars.count && chars[idx].isNumber {
                numStr.append(chars[idx])
                idx += 1
            }
            return Int(numStr) ?? 1
        }

        return parseGroup()
    }

    public static func checkBalance(reactants: [String], products: [String], coeffs: [Int]) -> BalanceCheckResult {
        let rCount = reactants.count
        var left: [String: Int] = [:]
        var right: [String: Int] = [:]
        var allEls = Set<String>()

        for (i, f) in reactants.enumerated() {
            let mult = i < coeffs.count ? coeffs[i] : 1
            for (el, cnt) in parseFormula(f) {
                left[el, default: 0] += cnt * mult
                allEls.insert(el)
            }
        }
        for (i, f) in products.enumerated() {
            let mult = (rCount + i) < coeffs.count ? coeffs[rCount + i] : 1
            for (el, cnt) in parseFormula(f) {
                right[el, default: 0] += cnt * mult
                allEls.insert(el)
            }
        }

        let sortedEls = allEls.sorted()
        let rows = sortedEls.map { BalanceRow(element: $0, left: left[$0] ?? 0, right: right[$0] ?? 0) }
        let balanced = coeffs.allSatisfy { $0 > 0 } && rows.allSatisfy { $0.left == $0.right }
        let overallGCD = coeffs.reduce(0) { gcd($0, $1) }
        return BalanceCheckResult(rows: rows, isBalanced: balanced, isMinimal: balanced && overallGCD == 1)
    }

    private struct Frac: Equatable {
        var num: Int
        var den: Int

        init(_ n: Int, _ d: Int = 1) {
            if n == 0 {
                self.num = 0; self.den = 1
            } else {
                let sign = d < 0 ? -1 : 1
                let g = ChemBalancer.gcd(n, d)
                self.num = sign * n / g
                self.den = sign * d / g
            }
        }

        static func + (a: Frac, b: Frac) -> Frac { Frac(a.num * b.den + b.num * a.den, a.den * b.den) }
        static func - (a: Frac, b: Frac) -> Frac { Frac(a.num * b.den - b.num * a.den, a.den * b.den) }
        static func * (a: Frac, b: Frac) -> Frac { Frac(a.num * b.num, a.den * b.den) }
        static func / (a: Frac, b: Frac) -> Frac { Frac(a.num * b.den, a.den * b.num) }
        var isZero: Bool { num == 0 }
    }

    /// Solves minimal positive integer stoichiometric coefficients using exact rational Gaussian elimination.
    public static func solve(reactants: [String], products: [String]) -> [Int]? {
        let species = reactants + products
        let nCols = species.count
        let parsed = species.map { parseFormula($0) }
        let elements = Array(Set(parsed.flatMap { $0.keys })).sorted()
        let nRows = elements.count
        guard nCols >= 2, nRows >= 1 else { return nil }

        var mat: [[Frac]] = elements.map { el in
            (0..<nCols).map { j in
                let sign = j < reactants.count ? 1 : -1
                return Frac(sign * (parsed[j][el] ?? 0))
            }
        }

        // Row echelon reduction
        var pivotCols: [Int] = []
        var r = 0
        for col in 0..<nCols where r < nRows {
            guard let pivot = (r..<nRows).first(where: { !mat[$0][col].isZero }) else { continue }
            mat.swapAt(r, pivot)
            let pv = mat[r][col]
            mat[r] = mat[r].map { $0 / pv }
            for i in 0..<nRows where i != r && !mat[i][col].isZero {
                let factor = mat[i][col]
                for k in col..<nCols {
                    mat[i][k] = mat[i][k] - factor * mat[r][k]
                }
            }
            pivotCols.append(col)
            r += 1
        }

        let freeCols = (0..<nCols).filter { !pivotCols.contains($0) }
        guard let freeCol = freeCols.last else { return nil }

        var sol = Array(repeating: Frac(0), count: nCols)
        sol[freeCol] = Frac(1)
        for (rowIdx, pCol) in pivotCols.enumerated() {
            sol[pCol] = Frac(0) - mat[rowIdx][freeCol]
        }

        let commonDen = sol.reduce(1) { lcm($0, $1.den) }
        var ints = sol.map { $0.num * (commonDen / $0.den) }
        if ints.allSatisfy({ $0 <= 0 }) { ints = ints.map { -$0 } }
        guard ints.allSatisfy({ $0 > 0 }) else { return nil }
        let g = ints.reduce(0) { gcd($0, $1) }
        return ints.map { $0 / g }
    }
}

// MARK: - Chinese Dictation Diff

public enum DictationTokenKind: Equatable, Sendable {
    case match
    case missing
    case wrong
    case extra
}

public struct DictationToken: Equatable, Identifiable, Sendable {
    public let id = UUID()
    public let char: String
    public let expected: String?
    public let kind: DictationTokenKind
}

public enum ChineseDictationDiff {
    public static func compare(expected rawExpected: String, input rawInput: String) -> (tokens: [DictationToken], accuracy: Double) {
        let strip: Set<Character> = [" ", "，", "。", "！", "？", "；", "：", "、", ",", ".", "!", "?", "“", "”", "—"]
        let exp = Array(rawExpected).filter { !strip.contains($0) }
        let inp = Array(rawInput).filter { !strip.contains($0) }
        guard !exp.isEmpty else { return ([], 1.0) }

        // LCS DP table
        let m = exp.count, n = inp.count
        var dp = Array(repeating: Array(repeating: 0, count: n + 1), count: m + 1)
        if m > 0 && n > 0 {
            for i in (0..<m).reversed() {
                for j in (0..<n).reversed() {
                    if exp[i] == inp[j] {
                        dp[i][j] = 1 + dp[i + 1][j + 1]
                    } else {
                        dp[i][j] = max(dp[i + 1][j], dp[i][j + 1])
                    }
                }
            }
        }

        var tokens: [DictationToken] = []
        var i = 0, j = 0, matched = 0
        while i < m && j < n {
            if exp[i] == inp[j] {
                tokens.append(DictationToken(char: String(exp[i]), expected: String(exp[i]), kind: .match))
                matched += 1; i += 1; j += 1
            } else if dp[i + 1][j] == dp[i][j + 1] {
                tokens.append(DictationToken(char: String(inp[j]), expected: String(exp[i]), kind: .wrong))
                i += 1; j += 1
            } else if dp[i + 1][j] > dp[i][j + 1] {
                tokens.append(DictationToken(char: String(exp[i]), expected: String(exp[i]), kind: .missing))
                i += 1
            } else {
                tokens.append(DictationToken(char: String(inp[j]), expected: nil, kind: .extra))
                j += 1
            }
        }
        while i < m {
            tokens.append(DictationToken(char: String(exp[i]), expected: String(exp[i]), kind: .missing))
            i += 1
        }
        while j < n {
            tokens.append(DictationToken(char: String(inp[j]), expected: nil, kind: .extra))
            j += 1
        }
        let acc = Double(matched) / Double(m)
        return (tokens, acc)
    }
}

// MARK: - English Writing Analyzer (Rule-based, zero cloud AI)

public struct WritingAnalysis: Equatable, Sendable {
    public let wordCount: Int
    public let sentenceCount: Int
    public let foundConnectors: [String]
    public let hasOpening: Bool
    public let hasClosing: Bool
}

public enum EnglishWritingAnalyzer {
    private static let connectors = ["first", "second", "besides", "however", "therefore", "moreover", "finally", "although", "because", "in addition", "for example", "in conclusion", "as a result"]

    public static func analyze(_ text: String) -> WritingAnalysis {
        let lower = text.lowercased()
        let words = text.split { $0.isWhitespace || $0.isNewline }.map(String.init)
        let sentences = text.split { ".!?".contains($0) }.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        let found = connectors.filter { lower.contains($0) }
        return WritingAnalysis(
            wordCount: words.count,
            sentenceCount: sentences.count,
            foundConnectors: found,
            hasOpening: sentences.count >= 1 && words.count >= 10,
            hasClosing: lower.contains("finally") || lower.contains("in conclusion") || lower.contains("all in all") || lower.contains("in a word") || sentences.count >= 4
        )
    }
}

// MARK: - Geography Solvers (Globe, Climate, Rainwater)

public struct GlobeReading: Equatable, Sendable {
    public let hemisphere: String
    public let latitudeBand: String
    public let climateZone: String
}

public struct ClimateStats: Equatable, Sendable {
    public let meanTemp: Double
    public let tempRange: Double
    public let annualRain: Double
    public let summerRainSharePct: Double
}

public enum GeoSolvers {
    public static func globeInfo(lat: Double, lon: Double) -> GlobeReading {
        let ns = lat > 0 ? "北半球" : (lat < 0 ? "南半球" : "赤道")
        let ew = lon > 0 ? "东半球" : (lon < 0 ? "西半球" : "本初子午线")
        let absLat = abs(lat)
        let band: String
        if absLat <= 30.0 {
            band = "低纬度（0°–30°）"
        } else if absLat <= 60.0 {
            band = "中纬度（30°–60°）"
        } else {
            band = "高纬度（60°–90°）"
        }
        let zone: String
        if absLat <= 23.5 {
            zone = "热带"
        } else if absLat <= 66.5 {
            zone = lat >= 0 ? "北温带" : "南温带"
        } else {
            zone = lat >= 0 ? "北寒带" : "南寒带"
        }
        return GlobeReading(hemisphere: "\(ns) · \(ew)", latitudeBand: band, climateZone: zone)
    }

    public static func climateStats(temps: [Double], rain: [Double]) -> ClimateStats {
        let meanT = temps.isEmpty ? 0 : temps.reduce(0, +) / Double(temps.count)
        let rangeT = (temps.max() ?? 0) - (temps.min() ?? 0)
        let totalR = rain.reduce(0, +)
        let summerR = rain.count >= 9 ? rain[5...8].reduce(0, +) : 0
        let share = totalR > 0 ? (summerR / totalR) * 100.0 : 0
        return ClimateStats(meanTemp: meanT, tempRange: rangeT, annualRain: totalR, summerRainSharePct: share)
    }

    public static func rainwaterVolumeLiters(areaM2: Double, rainfallMm: Double) -> (m3: Double, liters: Double) {
        let m3 = areaM2 * rainfallMm / 1000.0
        return (m3, m3 * 1000.0)
    }
}
