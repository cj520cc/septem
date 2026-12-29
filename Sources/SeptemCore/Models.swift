import Foundation

public enum SubjectID: String, CaseIterable, Codable, Identifiable, Sendable {
    case chinese
    case math
    case english
    case history
    case geo
    case physics
    case chem

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .chinese: return "语文"
        case .math: return "数学"
        case .english: return "英语"
        case .history: return "历史"
        case .geo: return "地理"
        case .physics: return "物理"
        case .chem: return "化学"
        }
    }

    public var shortcutIndex: Int {
        switch self {
        case .chinese: return 1
        case .math: return 2
        case .english: return 3
        case .history: return 4
        case .geo: return 5
        case .physics: return 6
        case .chem: return 7
        }
    }
}

public struct ContentManifest: Codable, Sendable {
    public let packId: String
    public let version: String
    public let schemaVersion: Int
    public let contentVersion: String
    public let fileName: String
    public let sha256: String
    public let builtAt: String
    public let subjects: [String]
    public let stats: [String: Int]
}

public struct SubjectInfo: Codable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let accent: String
    public let deep: String
    public let tint: String
    public let sort: Int
}

public struct DomainInfo: Codable, Identifiable, Sendable {
    public let id: String
    public let subjectId: String
    public let name: String
    public let sort: Int
}

public struct UnitInfo: Codable, Identifiable, Sendable {
    public let id: String
    public let subjectId: String
    public let domainId: String
    public let title: String
    public let grade: String
    public let semester: String
    public let sort: Int
}

public struct KnowledgePoint: Codable, Identifiable, Sendable {
    public let id: String
    public let subjectId: String
    public let domainId: String
    public let unitId: String
    public let code: String
    public let title: String
    public let standardRef: String
    public let literacyTags: [String]
    public let contentRequirement: String
    public let academicRequirement: String
    public let difficulty: Int
    public let gradeBand: String
    public let sort: Int
}

public struct KPEdge: Codable, Hashable, Sendable {
    public let fromKP: String
    public let toKP: String
    public let type: String
}

public struct TextbookEdition: Codable, Identifiable, Sendable {
    public let id: String
    public let subjectId: String
    public let name: String
    public let publisher: String
}

public struct TextbookChapter: Codable, Identifiable, Sendable {
    public let id: String
    public let editionId: String
    public let grade: String
    public let semester: String
    public let chapterNo: String
    public let title: String
    public let sort: Int
    public let kpIds: [String]
}

public struct StudySection: Codable, Sendable {
    public let heading: String
    public let body: String
}

public struct StudyTable: Codable, Sendable {
    public let headers: [String]
    public let rows: [[String]]
}

public struct StudyGuidePayload: Codable, Sendable {
    public let summary: String
    public let formula: String
    public let keyPoints: [String]
    public let example: String
    public let pitfall: String
    public let sections: [StudySection]?
    public let table: StudyTable?
    public let memoryTip: String?
}

public struct Flashcard: Codable, Identifiable, Sendable {
    public let id: String
    public let kpId: String
    public let front: String
    public let back: String
    public let hint: String
}

public struct UnitExam: Codable, Identifiable, Sendable {
    public let id: String
    public let subjectId: String
    public let unitId: String
    public let title: String
    public let durationMin: Int
    public let itemIds: [String]
}

public struct StudyResource: Codable, Identifiable, Sendable {
    public let id: String
    public let kpId: String
    public let type: String
    public let title: String
    public let payload: StudyGuidePayload
}

public struct QuizItem: Codable, Identifiable, Sendable {
    public let id: String
    public let kpId: String
    public let type: String
    public let difficulty: Int
    public let stem: String
    public let options: [String]
    public let answer: String
    public let explanation: String
    public let pitfall: String
    public let source: String
    public let year: Int
    public let region: String
    public let examType: String
    public let sourceExam: String

    public init(
        id: String, kpId: String, type: String, difficulty: Int, stem: String,
        options: [String], answer: String, explanation: String, pitfall: String,
        source: String, year: Int,
        region: String = "全国课标", examType: String = "课标同步原创", sourceExam: String = ""
    ) {
        self.id = id
        self.kpId = kpId
        self.type = type
        self.difficulty = difficulty
        self.stem = stem
        self.options = options
        self.answer = answer
        self.explanation = explanation
        self.pitfall = pitfall
        self.source = source
        self.year = year
        self.region = region
        self.examType = examType
        self.sourceExam = sourceExam
    }

    public var typeLabel: String {
        switch type {
        case "single": return "单选"
        case "calc": return "计算"
        case "fill": return "填空"
        case "judge": return "判断"
        default: return "练习"
        }
    }

    public var difficultyLabel: String {
        if difficulty >= 4 { return "Lv.\(difficulty) · 拔高" }
        if difficulty == 3 { return "Lv.3 · 中档" }
        return "Lv.\(difficulty) · 基础"
    }

    public var provenanceText: String {
        sourceExam.isEmpty ? "\(year) · \(source)" : sourceExam
    }

    public var isRealExamAdapted: Bool {
        examType.contains("真题")
    }
}

public struct ExperimentConfig: Codable, Identifiable, Sendable {
    public let id: String
    public let kpId: String
    public let engine: String
    public let title: String
    public let kind: String
}

public struct ProjectItem: Codable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let subjectIds: [String]
    public let grade: String
    public let semester: String
    public let drivingQuestion: String
    public let tasks: [String]
    public let rubric: [String]
}

public struct PoemEntry: Codable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let author: String
    public let dynasty: String
    public let lines: String
    public let pinyin: String
    public let translation: String
    public let appreciation: String
    public let imagery: [String]
}

public struct MasterpieceEntry: Codable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let author: String
    public let grade: String
    public let summary: String
    public let characters: [String]
    public let theme: String
}

public struct VocabWord: Codable, Identifiable, Sendable {
    public var id: String { word }
    public let word: String
    public let ipa: String
    public let pos: String
    public let meaning: String
    public let example: String
    public let grade: String

    public init(word: String, ipa: String, pos: String, meaning: String, example: String, grade: String) {
        self.word = word
        self.ipa = ipa
        self.pos = pos
        self.meaning = meaning
        self.example = example
        self.grade = grade
    }
}

public struct IPAGroup: Codable, Identifiable, Sendable {
    public var id: String { group }
    public let group: String
    public let symbols: [String]
}

public struct ShadowSentence: Codable, Identifiable, Sendable {
    public var id: String { en }
    public let en: String
    public let ipa: String
    public let zh: String

    public init(en: String, ipa: String, zh: String) {
        self.en = en
        self.ipa = ipa
        self.zh = zh
    }
}

public struct ChemElement: Codable, Identifiable, Sendable {
    public var id: Int { z }
    public let z: Int
    public let symbol: String
    public let zh: String
    public let en: String
    public let mass: Double
    public let category: String
    public let period: Int
    public let group: Int
    public let shells: [Int]
}

public struct ChemEquationPreset: Codable, Identifiable, Sendable {
    public let id: String
    public let reactants: [String]
    public let products: [String]
    public let condition: String
    public let display: String

    public init(id: String, reactants: [String], products: [String], condition: String, display: String) {
        self.id = id
        self.reactants = reactants
        self.products = products
        self.condition = condition
        self.display = display
    }
}

public struct MoleculeAtom: Codable, Sendable {
    public let el: String
    public let x: Double
    public let y: Double
    public let z: Double
}

public struct MoleculeModel: Codable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let geometry: String
    public let atoms: [MoleculeAtom]
    public let bonds: [[Int]]
}

public struct HistoryEvent: Codable, Identifiable, Sendable {
    public let id: String
    public let year: Int
    public let title: String
    public let era: String
    public let summary: String
    public let sourceQuote: String
    public let impact: String
}

public struct ChinaProvince: Codable, Identifiable, Sendable {
    public var id: String { name }
    public let name: String
    public let shortName: String
    public let capital: String
    public let region: String
    public let x: Double
    public let y: Double
    public let note: String
}

public struct ClimateStation: Codable, Identifiable, Sendable {
    public var id: String { name }
    public let name: String
    public let temps: [Double]
    public let rain: [Double]
}

public struct SourceNote: Codable, Identifiable, Sendable {
    public var id: String { marker }
    public let marker: String
    public let label: String
    public let detail: String
}

public struct HistoricalSource: Codable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let sourceType: String
    public let citation: String
    public let excerpt: String
    public let notes: [SourceNote]
    public let steps: [String]
    public let hint: String
}

public struct GrammarCard: Codable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let formula: String
    public let usage: String
    public let examples: [String]
}

// MARK: - User Data Models

public struct UserProfile: Codable, Identifiable, Sendable {
    public var id: String
    public var name: String
    public var grade: String
    public var semester: String
    public var editions: [String: String]
    public var createdAt: Int64

    public init(id: String, name: String, grade: String, semester: String, editions: [String: String], createdAt: Int64) {
        self.id = id
        self.name = name
        self.grade = grade
        self.semester = semester
        self.editions = editions
        self.createdAt = createdAt
    }
}

public struct KPMastery: Codable, Identifiable, Sendable {
    public var id: String { kpId }
    public var kpId: String
    public var level: Int
    public var score: Double
    public var attempts: Int
    public var correct: Int
    public var lastAt: Int64
    public var manualOverride: Bool

    public init(kpId: String, level: Int, score: Double, attempts: Int, correct: Int, lastAt: Int64, manualOverride: Bool) {
        self.kpId = kpId
        self.level = level
        self.score = score
        self.attempts = attempts
        self.correct = correct
        self.lastAt = lastAt
        self.manualOverride = manualOverride
    }
}

public struct ReviewItem: Codable, Identifiable, Sendable {
    public var id: String { kpId }
    public var kpId: String
    public var repetitions: Int
    public var easeFactor: Double
    public var intervalDays: Int
    public var dueAt: Int64
    public var lapses: Int

    public init(kpId: String, repetitions: Int, easeFactor: Double, intervalDays: Int, dueAt: Int64, lapses: Int) {
        self.kpId = kpId
        self.repetitions = repetitions
        self.easeFactor = easeFactor
        self.intervalDays = intervalDays
        self.dueAt = dueAt
        self.lapses = lapses
    }
}

public struct AttemptRecord: Codable, Identifiable, Sendable {
    public var id: Int64
    public var itemId: String
    public var kpId: String
    public var answer: String
    public var correct: Bool
    public var score: Double
    public var durationMs: Int
    public var context: String
    public var createdAt: Int64
}

public struct MistakeRecord: Codable, Identifiable, Sendable {
    public var id: String { itemId }
    public var itemId: String
    public var wrongCount: Int
    public var lastAnswer: String
    public var lastWrongAt: Int64
    public var masteredAt: Int64?
    public var note: String
}

public struct ExperimentRun: Codable, Identifiable, Sendable {
    public var id: Int64
    public var experimentId: String
    public var paramsSummary: String
    public var resultSummary: String
    public var createdAt: Int64
}

public struct ExamSession: Codable, Identifiable, Sendable {
    public var id: String
    public var title: String
    public var subjectId: String
    public var itemIds: [String]
    public var answers: [String: String]
    public var flaggedIds: [String]
    public var currentIndex: Int
    public var remainingSeconds: Int
    public var submitted: Bool
    public var score: Int
    public var totalScore: Int
    public var updatedAt: Int64

    public init(id: String, title: String, subjectId: String, itemIds: [String], answers: [String: String], flaggedIds: [String], currentIndex: Int, remainingSeconds: Int, submitted: Bool, score: Int, totalScore: Int, updatedAt: Int64) {
        self.id = id
        self.title = title
        self.subjectId = subjectId
        self.itemIds = itemIds
        self.answers = answers
        self.flaggedIds = flaggedIds
        self.currentIndex = currentIndex
        self.remainingSeconds = remainingSeconds
        self.submitted = submitted
        self.score = score
        self.totalScore = totalScore
        self.updatedAt = updatedAt
    }
}

public struct ProjectProgress: Codable, Identifiable, Sendable {
    public var id: String { projectId }
    public var projectId: String
    public var completedTasks: [Int]
    public var note: String
    public var updatedAt: Int64

    public init(projectId: String, completedTasks: [Int], note: String, updatedAt: Int64) {
        self.projectId = projectId
        self.completedTasks = completedTasks
        self.note = note
        self.updatedAt = updatedAt
    }
}

public struct StudySession: Codable, Identifiable, Sendable {
    public var id: Int64
    public var subjectId: String
    public var startedAt: Int64
    public var durationSeconds: Int
    public var activityType: String
}

public struct SnapshotMeta: Codable, Identifiable, Sendable {
    public var id: String
    public var createdAt: Int64
    public var reason: String
    public var fileName: String
    public var sha256: String
    public var byteSize: Int64
}

public struct RecitationLine: Codable, Hashable, Sendable {
    public let text: String
    public let pinyin: String
    public let translation: String
}

public struct RecitationSegment: Codable, Hashable, Sendable {
    public let index: Int
    public let label: String
    public let lines: [RecitationLine]
}

public struct RecitationNote: Codable, Hashable, Sendable {
    public let term: String
    public let pinyin: String
    public let meaning: String
    public let tag: String?
}

public struct RecitationTypoTrap: Codable, Hashable, Sendable {
    public let correctLine: String
    public let wrongLine: String
    public let wrongChar: String
    public let correctChar: String
    public let explanation: String
}

public struct RecitationClassicLine: Codable, Hashable, Sendable {
    public let prompt: String
    public let answer: String
}

public struct RecitationPassage: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let poemId: String?
    public let title: String
    public let fullTitle: String
    public let author: String
    public let dynasty: String
    public let source: String
    public let category: String
    public let requirement: String
    public let requirementLabel: String
    public let totalSegments: Int
    public let segments: [RecitationSegment]
    public let notes: [RecitationNote]
    public let themeKeywords: [String]
    public let themeSummary: String
    public let pitfallChars: [String]
    public let typoTraps: [RecitationTypoTrap]
    public let classicLines: [RecitationClassicLine]

    public func fullText(fromSegment: Int = 1, toSegment: Int? = nil) -> String {
        let upper = toSegment ?? totalSegments
        return segments
            .filter { $0.index >= fromSegment && $0.index <= upper }
            .flatMap(\.lines)
            .map(\.text)
            .joined()
    }
}

public struct RecitationWordItem: Codable, Hashable, Sendable {
    public let word: String
    public let pinyin: String

    public init(word: String, pinyin: String) {
        self.word = word
        self.pinyin = pinyin
    }
}

public struct RecitationWordlistGroup: Codable, Identifiable, Hashable, Sendable {
    public var id: String { lessonTitle }
    public let unitLabel: String
    public let lessonTitle: String
    public let words: [RecitationWordItem]
}

public struct RecitationTaskRef: Codable, Hashable, Sendable {
    public let passageId: String?
    public let wordlistRef: String?
    public let fromSegment: Int?
    public let toSegment: Int?
    public let requiredModes: [String]
    public let isOptionalOriginal: Bool?
}

public struct RecitationDayPlan: Codable, Identifiable, Hashable, Sendable {
    public var id: Int { dayIndex }
    public let dayIndex: Int
    public let defaultDate: String
    public let sourceText: String
    public let tasks: [RecitationTaskRef]
}

public struct RecitationProgressRecord: Codable, Identifiable, Sendable {
    public var id: String { targetId }
    public var targetId: String
    public var recitePassed: Bool
    public var dictationPassed: Bool
    public var notesPassed: Bool
    public var themePassed: Bool
    public var bestDictationAccuracy: Double
    public var stars: Int
    public var checkinDayIndex: Int?
    public var passedAt: Int64?
    public var nextReviewAt: Int64?
    public var reviewCount: Int
    public var bookmarked: Bool

    public init(
        targetId: String,
        recitePassed: Bool = false,
        dictationPassed: Bool = false,
        notesPassed: Bool = false,
        themePassed: Bool = false,
        bestDictationAccuracy: Double = 0,
        stars: Int = 0,
        checkinDayIndex: Int? = nil,
        passedAt: Int64? = nil,
        nextReviewAt: Int64? = nil,
        reviewCount: Int = 0,
        bookmarked: Bool = false
    ) {
        self.targetId = targetId
        self.recitePassed = recitePassed
        self.dictationPassed = dictationPassed
        self.notesPassed = notesPassed
        self.themePassed = themePassed
        self.bestDictationAccuracy = bestDictationAccuracy
        self.stars = stars
        self.checkinDayIndex = checkinDayIndex
        self.passedAt = passedAt
        self.nextReviewAt = nextReviewAt
        self.reviewCount = reviewCount
        self.bookmarked = bookmarked
    }
}

public struct RecitationMistakeRecord: Codable, Identifiable, Sendable {
    public var id: String { "\(passageId)::\(expectedToken)" }
    public var passageId: String
    public var expectedToken: String
    public var contextText: String
    public var wrongText: String
    public var errorCount: Int
    public var resolved: Bool
    public var lastSeenAt: Int64

    public init(passageId: String, expectedToken: String, contextText: String, wrongText: String, errorCount: Int = 1, resolved: Bool = false, lastSeenAt: Int64) {
        self.passageId = passageId
        self.expectedToken = expectedToken
        self.contextText = contextText
        self.wrongText = wrongText
        self.errorCount = errorCount
        self.resolved = resolved
        self.lastSeenAt = lastSeenAt
    }
}

public struct HistoryDictationProgress: Codable, Identifiable, Sendable {
    public var id: String { lessonKey }
    public var lessonKey: String
    public var kpId: String
    public var bestAccuracy: Double
    public var stars: Int
    public var passedAt: Int64?
    public var attempts: Int

    public init(lessonKey: String, kpId: String, bestAccuracy: Double, stars: Int, passedAt: Int64?, attempts: Int) {
        self.lessonKey = lessonKey
        self.kpId = kpId
        self.bestAccuracy = bestAccuracy
        self.stars = stars
        self.passedAt = passedAt
        self.attempts = attempts
    }
}

public struct BackupDataPayload: Codable, Sendable {
    public var kpMastery: [KPMastery]
    public var reviewItems: [ReviewItem]
    public var attempts: [AttemptRecord]
    public var mistakes: [MistakeRecord]
    public var experimentRuns: [ExperimentRun]
    public var projectProgress: [ProjectProgress]
    public var sessions: [StudySession]
    public var settings: [String: String]
    public var historyDictationProgress: [HistoryDictationProgress]?
    public var recitationProgress: [RecitationProgressRecord]?
    public var recitationMistakes: [RecitationMistakeRecord]?
}

public struct BackupEnvelope: Codable, Sendable {
    public var format: String
    public var formatVersion: Int
    public var appVersion: String
    public var contentVersion: String
    public var exportedAt: String
    public var profileName: String
    public var subjectScope: String?
    public var data: BackupDataPayload
    public var checksum: String
}

public struct SearchResultItem: Identifiable, Sendable {
    public let id: String
    public let subjectId: String
    public let kind: String
    public let title: String
    public let subtitle: String
    public let targetId: String
}

public struct HomeTaskRecommendation: Identifiable, Sendable {
    public let id: String
    public let subjectId: String
    public let title: String
    public let reason: String
    public let estimatedMinutes: Int
    public let kpId: String
    public let targetMode: String // "review", "guide", "lab", "practice"
}
