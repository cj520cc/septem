import Foundation

public enum VisualKind: String, CaseIterable, Codable, Identifiable, Sendable {
    case mindMap
    case conceptMap
    case annotatedIllustration
    case processDiagram
    case timeline
    case comparison
    case infographic
    case animatedLearning
    case interactiveDiagram

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .mindMap: return "思维导图"
        case .conceptMap: return "概念图"
        case .annotatedIllustration: return "标注图解"
        case .processDiagram: return "流程图"
        case .timeline: return "时间线"
        case .comparison: return "对比图"
        case .infographic: return "信息图"
        case .animatedLearning: return "动画演示"
        case .interactiveDiagram: return "交互图解"
        }
    }

    public var shortLabel: String {
        switch self {
        case .mindMap: return "导图"
        case .conceptMap: return "概念"
        case .annotatedIllustration: return "标注"
        case .processDiagram: return "流程"
        case .timeline: return "时间线"
        case .comparison: return "对比"
        case .infographic: return "信息图"
        case .animatedLearning: return "动画"
        case .interactiveDiagram: return "交互"
        }
    }

    public var symbolName: String {
        switch self {
        case .mindMap: return "point.3.connected.trianglepath.dotted"
        case .conceptMap: return "network"
        case .annotatedIllustration: return "pin.circle"
        case .processDiagram: return "arrow.right.circle"
        case .timeline: return "clock.arrow.circlepath"
        case .comparison: return "rectangle.split.2x1"
        case .infographic: return "square.grid.2x2"
        case .animatedLearning: return "play.circle"
        case .interactiveDiagram: return "hand.tap"
        }
    }
}

public struct VisualCheckQuestion: Codable, Hashable, Sendable {
    public let prompt: String
    public let options: [String]
    public let answer: String
    public let explanation: String

    public init(prompt: String, options: [String], answer: String, explanation: String) {
        self.prompt = prompt
        self.options = options
        self.answer = answer
        self.explanation = explanation
    }
}

public struct MindMapNode: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let note: String?
    public let badge: String?
    public let children: [MindMapNode]?

    public init(id: String, title: String, note: String? = nil, badge: String? = nil, children: [MindMapNode]? = nil) {
        self.id = id
        self.title = title
        self.note = note
        self.badge = badge
        self.children = children
    }
}

public struct ConceptNode: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let label: String
    public let group: String?
    public let x: Double
    public let y: Double
    public let detail: String

    public init(id: String, label: String, group: String? = nil, x: Double, y: Double, detail: String) {
        self.id = id
        self.label = label
        self.group = group
        self.x = x
        self.y = y
        self.detail = detail
    }
}

public struct ConceptEdge: Codable, Identifiable, Hashable, Sendable {
    public var id: String { "\(from)->\(to):\(relation)" }
    public let from: String
    public let to: String
    public let relation: String
    public let kind: String? // "causal" | "prerequisite" | "contrast" | "compose"
    public let explanation: String

    public init(from: String, to: String, relation: String, kind: String? = nil, explanation: String) {
        self.from = from
        self.to = to
        self.relation = relation
        self.kind = kind
        self.explanation = explanation
    }
}

public struct IllustrationPin: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let index: Int
    public let x: Double
    public let y: Double
    public let title: String
    public let detail: String
    public let tip: String?

    public init(id: String, index: Int, x: Double, y: Double, title: String, detail: String, tip: String? = nil) {
        self.id = id
        self.index = index
        self.x = x
        self.y = y
        self.title = title
        self.detail = detail
        self.tip = tip
    }
}

public struct ProcessStep: Codable, Identifiable, Hashable, Sendable {
    public var id: String { "\(stepNo).\(title)" }
    public let stepNo: Int
    public let title: String
    public let summary: String
    public let detail: String
    public let tag: String?

    public init(stepNo: Int, title: String, summary: String, detail: String, tag: String? = nil) {
        self.stepNo = stepNo
        self.title = title
        self.summary = summary
        self.detail = detail
        self.tag = tag
    }
}

public struct VisualTimelineItem: Codable, Identifiable, Hashable, Sendable {
    public var id: String { "\(label).\(title)" }
    public let label: String
    public let title: String
    public let era: String?
    public let summary: String
    public let impact: String?

    public init(label: String, title: String, era: String? = nil, summary: String, impact: String? = nil) {
        self.label = label
        self.title = title
        self.era = era
        self.summary = summary
        self.impact = impact
    }
}

public struct ComparisonRow: Codable, Identifiable, Hashable, Sendable {
    public var id: String { aspect }
    public let aspect: String
    public let values: [String]
    public let highlight: String?

    public init(aspect: String, values: [String], highlight: String? = nil) {
        self.aspect = aspect
        self.values = values
        self.highlight = highlight
    }
}

public struct InfographicBlock: Codable, Identifiable, Hashable, Sendable {
    public var id: String { "\(metric).\(title)" }
    public let title: String
    public let metric: String
    public let detail: String
    public let tag: String?

    public init(title: String, metric: String, detail: String, tag: String? = nil) {
        self.title = title
        self.metric = metric
        self.detail = detail
        self.tag = tag
    }
}

public struct AnimationFrameNote: Codable, Identifiable, Hashable, Sendable {
    public var id: String { "\(index).\(label)" }
    public let index: Int
    public let label: String
    public let t: Double
    public let caption: String
    public let metric: String?

    public init(index: Int, label: String, t: Double, caption: String, metric: String? = nil) {
        self.index = index
        self.label = label
        self.t = t
        self.caption = caption
        self.metric = metric
    }
}

public struct InteractiveSpec: Codable, Hashable, Sendable {
    public let sceneId: String
    public let instructions: String
    public let defaultA: Double?
    public let defaultB: Double?
    public let defaultLabel: String?
    public let presets: [String]?

    public init(
        sceneId: String,
        instructions: String,
        defaultA: Double? = nil,
        defaultB: Double? = nil,
        defaultLabel: String? = nil,
        presets: [String]? = nil
    ) {
        self.sceneId = sceneId
        self.instructions = instructions
        self.defaultA = defaultA
        self.defaultB = defaultB
        self.defaultLabel = defaultLabel
        self.presets = presets
    }
}

public struct VisualPayload: Codable, Hashable, Sendable {
    // MindMap
    public let rootNode: MindMapNode?
    // ConceptMap
    public let nodes: [ConceptNode]?
    public let edges: [ConceptEdge]?
    // AnnotatedIllustration
    public let sceneId: String?
    public let sceneCaption: String?
    public let pins: [IllustrationPin]?
    // ProcessDiagram
    public let steps: [ProcessStep]?
    public let direction: String? // "horizontal" | "vertical"
    // Timeline
    public let timelineItems: [VisualTimelineItem]?
    // Comparison
    public let columns: [String]?
    public let comparisonRows: [ComparisonRow]?
    public let takeaway: String?
    // Infographic
    public let headline: String?
    public let blocks: [InfographicBlock]?
    public let footerNote: String?
    // AnimatedLearning
    public let animationSceneId: String?
    public let frames: [AnimationFrameNote]?
    public let sliderLabel: String?
    public let sliderUnit: String?
    // InteractiveDiagram
    public let interactive: InteractiveSpec?

    public init(
        rootNode: MindMapNode? = nil,
        nodes: [ConceptNode]? = nil,
        edges: [ConceptEdge]? = nil,
        sceneId: String? = nil,
        sceneCaption: String? = nil,
        pins: [IllustrationPin]? = nil,
        steps: [ProcessStep]? = nil,
        direction: String? = nil,
        timelineItems: [VisualTimelineItem]? = nil,
        columns: [String]? = nil,
        comparisonRows: [ComparisonRow]? = nil,
        takeaway: String? = nil,
        headline: String? = nil,
        blocks: [InfographicBlock]? = nil,
        footerNote: String? = nil,
        animationSceneId: String? = nil,
        frames: [AnimationFrameNote]? = nil,
        sliderLabel: String? = nil,
        sliderUnit: String? = nil,
        interactive: InteractiveSpec? = nil
    ) {
        self.rootNode = rootNode
        self.nodes = nodes
        self.edges = edges
        self.sceneId = sceneId
        self.sceneCaption = sceneCaption
        self.pins = pins
        self.steps = steps
        self.direction = direction
        self.timelineItems = timelineItems
        self.columns = columns
        self.comparisonRows = comparisonRows
        self.takeaway = takeaway
        self.headline = headline
        self.blocks = blocks
        self.footerNote = footerNote
        self.animationSceneId = animationSceneId
        self.frames = frames
        self.sliderLabel = sliderLabel
        self.sliderUnit = sliderUnit
        self.interactive = interactive
    }
}

public struct VisualLesson: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let kpId: String
    public let subjectId: String
    public let kind: VisualKind
    public let title: String
    public let subtitle: String
    public let summary: String
    public let sort: Int
    public let sourceNote: String
    public let payload: VisualPayload
    public let check: VisualCheckQuestion?

    public init(
        id: String,
        kpId: String,
        subjectId: String,
        kind: VisualKind,
        title: String,
        subtitle: String,
        summary: String,
        sort: Int,
        sourceNote: String,
        payload: VisualPayload,
        check: VisualCheckQuestion? = nil
    ) {
        self.id = id
        self.kpId = kpId
        self.subjectId = subjectId
        self.kind = kind
        self.title = title
        self.subtitle = subtitle
        self.summary = summary
        self.sort = sort
        self.sourceNote = sourceNote
        self.payload = payload
        self.check = check
    }
}
