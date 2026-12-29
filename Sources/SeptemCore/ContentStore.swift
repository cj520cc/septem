import CryptoKit
import Foundation

public enum ContentStoreError: Error, LocalizedError {
    case missingContentPack
    case checksumMismatch(expected: String, actual: String)
    case corruptManifest(String)

    public var errorDescription: String? {
        switch self {
        case .missingContentPack:
            return "未找到内置离线内容包 content.septemcontent"
        case .checksumMismatch(let e, let a):
            return "内容包校验失败（期望 \(e.prefix(12))…，实际 \(a.prefix(12))…）"
        case .corruptManifest(let m):
            return "内容包清单解析失败: \(m)"
        }
    }
}

public final class ContentStore {
    public let manifest: ContentManifest
    public let checksumVerified: Bool
    public let subjects: [SubjectInfo]
    public let domains: [DomainInfo]
    public let units: [UnitInfo]
    public let knowledgePoints: [KnowledgePoint]
    public let edges: [KPEdge]
    public let editions: [TextbookEdition]
    public let chapters: [TextbookChapter]
    public let resources: [StudyResource]
    public let items: [QuizItem]
    public let flashcards: [Flashcard]
    public let unitExams: [UnitExam]
    public let visualLessons: [VisualLesson]
    public let experiments: [ExperimentConfig]
    public let projects: [ProjectItem]

    public let poems: [PoemEntry]
    public let masterpieces: [MasterpieceEntry]
    public let elements: [ChemElement]
    public let equations: [ChemEquationPreset]
    public let molecules: [MoleculeModel]
    public let provinces: [ChinaProvince]
    public let climateStations: [ClimateStation]
    public let historyEvents: [HistoryEvent]
    public let historicalSources: [HistoricalSource]
    public let grammarCards: [GrammarCard]
    public let vocab: [VocabWord]
    public let ipaGroups: [IPAGroup]
    public let shadowSentences: [ShadowSentence]
    public let recitationPassages: [RecitationPassage]
    public let recitationPlan: [RecitationDayPlan]
    public let recitationWordlists: [RecitationWordlistGroup]

    public let archivedKPIds: Set<String>
    public let archivedItemIds: Set<String>
    private let kpById: [String: KnowledgePoint]
    private let itemById: [String: QuizItem]
    private let resourceByKP: [String: StudyResource]
    private let visualLessonsByKP: [String: [VisualLesson]]
    private let unitSortById: [String: Int]

    public static func locateContentPackDirectory() -> URL? {
        let fm = FileManager.default
        if let resURL = Bundle.main.resourceURL {
            let candidate = resURL.appendingPathComponent("ContentPack")
            if fm.fileExists(atPath: candidate.appendingPathComponent("manifest.json").path) {
                return candidate
            }
        }
        // Development fallback: current directory or relative to source file
        let devPaths = [
            URL(fileURLWithPath: fm.currentDirectoryPath).appendingPathComponent("Resources/ContentPack"),
            URL(fileURLWithPath: #filePath)
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .appendingPathComponent("Resources/ContentPack"),
        ]
        for url in devPaths {
            if fm.fileExists(atPath: url.appendingPathComponent("manifest.json").path) {
                return url
            }
        }
        return nil
    }

    public init(directory: URL? = nil, verifyChecksum: Bool = true) throws {
        guard let dir = directory ?? Self.locateContentPackDirectory() else {
            throw ContentStoreError.missingContentPack
        }
        let manifestURL = dir.appendingPathComponent("manifest.json")
        let manifestData = try Data(contentsOf: manifestURL)
        let manifest: ContentManifest
        do {
            manifest = try JSONDecoder().decode(ContentManifest.self, from: manifestData)
        } catch {
            throw ContentStoreError.corruptManifest(error.localizedDescription)
        }
        self.manifest = manifest

        let dbURL = dir.appendingPathComponent(manifest.fileName)
        guard FileManager.default.fileExists(atPath: dbURL.path) else {
            throw ContentStoreError.missingContentPack
        }

        if verifyChecksum {
            let fileData = try Data(contentsOf: dbURL)
            let digest = SHA256.hash(data: fileData).map { String(format: "%02x", $0) }.joined()
            if digest != manifest.sha256 {
                throw ContentStoreError.checksumMismatch(expected: manifest.sha256, actual: digest)
            }
            self.checksumVerified = true
        } else {
            self.checksumVerified = false
        }

        let db = try SQLiteDatabase(path: dbURL.path, readOnly: true)
        let decoder = JSONDecoder()

        self.subjects = try db.query("SELECT * FROM subjects ORDER BY sort ASC").map {
            SubjectInfo(
                id: $0["id"]?.stringValue ?? "",
                name: $0["name"]?.stringValue ?? "",
                accent: $0["accent"]?.stringValue ?? "#6B7079",
                deep: $0["deep"]?.stringValue ?? "#22252B",
                tint: $0["tint"]?.stringValue ?? "#EFECE6",
                sort: $0["sort"]?.intValue ?? 0
            )
        }

        self.domains = try db.query("SELECT * FROM domains ORDER BY sort ASC").map {
            DomainInfo(
                id: $0["id"]?.stringValue ?? "",
                subjectId: $0["subject_id"]?.stringValue ?? "",
                name: $0["name"]?.stringValue ?? "",
                sort: $0["sort"]?.intValue ?? 0
            )
        }

        self.units = try db.query("SELECT * FROM units WHERE COALESCE(is_archived, 0) = 0 ORDER BY sort ASC").map {
            UnitInfo(
                id: $0["id"]?.stringValue ?? "",
                subjectId: $0["subject_id"]?.stringValue ?? "",
                domainId: $0["domain_id"]?.stringValue ?? "",
                title: $0["title"]?.stringValue ?? "",
                grade: $0["grade"]?.stringValue ?? "",
                semester: $0["semester"]?.stringValue ?? "",
                sort: $0["sort"]?.intValue ?? 0
            )
        }

        let unitSortMap = Dictionary(uniqueKeysWithValues: units.map { ($0.id, $0.sort) })
        self.unitSortById = unitSortMap

        self.archivedKPIds = Set(
            ((try? db.query("SELECT id FROM knowledge_points WHERE COALESCE(is_archived, 0) = 1")) ?? [])
                .compactMap { $0["id"]?.stringValue }
        )
        self.archivedItemIds = Set(
            ((try? db.query("SELECT id FROM items WHERE COALESCE(is_archived, 0) = 1")) ?? [])
                .compactMap { $0["id"]?.stringValue }
        )

        self.knowledgePoints = try db.query("SELECT * FROM knowledge_points WHERE COALESCE(is_archived, 0) = 0 ORDER BY subject_id, sort ASC").map {
            let tagsRaw = $0["literacy_tags"]?.stringValue ?? ""
            return KnowledgePoint(
                id: $0["id"]?.stringValue ?? "",
                subjectId: $0["subject_id"]?.stringValue ?? "",
                domainId: $0["domain_id"]?.stringValue ?? "",
                unitId: $0["unit_id"]?.stringValue ?? "",
                code: $0["code"]?.stringValue ?? "",
                title: $0["title"]?.stringValue ?? "",
                standardRef: $0["standard_ref"]?.stringValue ?? "",
                literacyTags: tagsRaw.split(separator: ",").map(String.init),
                contentRequirement: $0["content_requirement"]?.stringValue ?? "",
                academicRequirement: $0["academic_requirement"]?.stringValue ?? "",
                difficulty: $0["difficulty"]?.intValue ?? 2,
                gradeBand: $0["grade_band"]?.stringValue ?? "",
                sort: $0["sort"]?.intValue ?? 0
            )
        }.sorted { lhs, rhs in
            if lhs.subjectId != rhs.subjectId { return lhs.subjectId < rhs.subjectId }
            let lu = unitSortMap[lhs.unitId] ?? Int.max
            let ru = unitSortMap[rhs.unitId] ?? Int.max
            if lu != ru { return lu < ru }
            if lhs.sort != rhs.sort { return lhs.sort < rhs.sort }
            return lhs.id < rhs.id
        }

        let activeKPSet = Set(knowledgePoints.map(\.id))
        let kpMapTmp = Dictionary(uniqueKeysWithValues: knowledgePoints.map { ($0.id, $0) })

        self.edges = try db.query("SELECT * FROM kp_edges").map {
            KPEdge(
                fromKP: $0["from_kp"]?.stringValue ?? "",
                toKP: $0["to_kp"]?.stringValue ?? "",
                type: $0["type"]?.stringValue ?? "prerequisite"
            )
        }.filter { activeKPSet.contains($0.fromKP) && activeKPSet.contains($0.toKP) }

        self.editions = try db.query("SELECT * FROM textbook_editions").map {
            TextbookEdition(
                id: $0["id"]?.stringValue ?? "",
                subjectId: $0["subject_id"]?.stringValue ?? "",
                name: $0["name"]?.stringValue ?? "",
                publisher: $0["publisher"]?.stringValue ?? ""
            )
        }

        let mapRows = try db.query("SELECT * FROM chapter_kp_map")
        var kpByChapter: [String: [String]] = [:]
        for r in mapRows {
            let ch = r["chapter_id"]?.stringValue ?? ""
            let kp = r["kp_id"]?.stringValue ?? ""
            guard activeKPSet.contains(kp) else { continue }
            kpByChapter[ch, default: []].append(kp)
        }
        for key in kpByChapter.keys {
            kpByChapter[key]?.sort { lhs, rhs in
                let lk = kpMapTmp[lhs]
                let rk = kpMapTmp[rhs]
                let lu = lk.flatMap { unitSortMap[$0.unitId] } ?? Int.max
                let ru = rk.flatMap { unitSortMap[$0.unitId] } ?? Int.max
                if lu != ru { return lu < ru }
                let ls = lk?.sort ?? Int.max
                let rs = rk?.sort ?? Int.max
                if ls != rs { return ls < rs }
                return lhs < rhs
            }
        }

        self.chapters = try db.query("SELECT * FROM textbook_chapters WHERE COALESCE(is_archived, 0) = 0 ORDER BY edition_id, sort ASC").map {
            let chId = $0["id"]?.stringValue ?? ""
            return TextbookChapter(
                id: chId,
                editionId: $0["edition_id"]?.stringValue ?? "",
                grade: $0["grade"]?.stringValue ?? "",
                semester: $0["semester"]?.stringValue ?? "",
                chapterNo: $0["chapter_no"]?.stringValue ?? "",
                title: $0["title"]?.stringValue ?? "",
                sort: $0["sort"]?.intValue ?? 0,
                kpIds: kpByChapter[chId] ?? []
            )
        }

        self.resources = try db.query("SELECT * FROM resources").compactMap { row in
            guard let kpId = row["kp_id"]?.stringValue, activeKPSet.contains(kpId),
                  let json = row["payload_json"]?.stringValue.data(using: .utf8),
                  let payload = try? decoder.decode(StudyGuidePayload.self, from: json) else {
                return nil
            }
            return StudyResource(
                id: row["id"]?.stringValue ?? "",
                kpId: kpId,
                type: row["type"]?.stringValue ?? "guide",
                title: row["title"]?.stringValue ?? "",
                payload: payload
            )
        }

        self.items = try db.query("SELECT * FROM items WHERE COALESCE(is_archived, 0) = 0").compactMap { row in
            let kpId = row["kp_id"]?.stringValue ?? ""
            guard activeKPSet.contains(kpId) else { return nil }
            let optsData = (row["options_json"]?.stringValue ?? "[]").data(using: .utf8) ?? Data()
            let ansData = (row["answer_json"]?.stringValue ?? "\"\"").data(using: .utf8) ?? Data()
            let opts = (try? decoder.decode([String].self, from: optsData)) ?? []
            let ans = (try? decoder.decode(String.self, from: ansData)) ?? ""
            return QuizItem(
                id: row["id"]?.stringValue ?? "",
                kpId: kpId,
                type: row["type"]?.stringValue ?? "single",
                difficulty: row["difficulty"]?.intValue ?? 2,
                stem: row["stem"]?.stringValue ?? "",
                options: opts,
                answer: ans,
                explanation: row["explanation"]?.stringValue ?? "",
                pitfall: row["pitfall"]?.stringValue ?? "",
                source: row["source"]?.stringValue ?? "",
                year: row["year"]?.intValue ?? 2025,
                region: row["region"]?.stringValue ?? "全国课标",
                examType: row["exam_type"]?.stringValue ?? "课标同步原创",
                sourceExam: row["source_exam"]?.stringValue ?? ""
            )
        }

        self.flashcards = (try? db.query("SELECT * FROM flashcards"))?.compactMap { row in
            let kpId = row["kp_id"]?.stringValue ?? ""
            guard activeKPSet.contains(kpId) else { return nil }
            return Flashcard(
                id: row["id"]?.stringValue ?? "",
                kpId: kpId,
                front: row["front"]?.stringValue ?? "",
                back: row["back"]?.stringValue ?? "",
                hint: row["hint"]?.stringValue ?? ""
            )
        } ?? []

        self.unitExams = (try? db.query("SELECT * FROM unit_exams WHERE COALESCE(is_archived, 0) = 0"))?.map { row in
            let idsData = (row["item_ids_json"]?.stringValue ?? "[]").data(using: .utf8) ?? Data()
            let ids = (try? decoder.decode([String].self, from: idsData)) ?? []
            return UnitExam(
                id: row["id"]?.stringValue ?? "",
                subjectId: row["subject_id"]?.stringValue ?? "",
                unitId: row["unit_id"]?.stringValue ?? "",
                title: row["title"]?.stringValue ?? "",
                durationMin: row["duration_min"]?.intValue ?? 30,
                itemIds: ids
            )
        } ?? []

        self.visualLessons = (try? db.query("SELECT * FROM visual_lessons ORDER BY kp_id ASC, sort ASC"))?.compactMap { row in
            guard let kpId = row["kp_id"]?.stringValue, activeKPSet.contains(kpId),
                  let kindRaw = row["kind"]?.stringValue,
                  let kind = VisualKind(rawValue: kindRaw),
                  let payloadData = row["payload_json"]?.stringValue.data(using: .utf8),
                  let payload = try? decoder.decode(VisualPayload.self, from: payloadData) else {
                return nil
            }
            let check: VisualCheckQuestion?
            if let checkStr = row["check_json"]?.stringValue, !checkStr.isEmpty,
               let checkData = checkStr.data(using: .utf8) {
                check = try? decoder.decode(VisualCheckQuestion.self, from: checkData)
            } else {
                check = nil
            }
            return VisualLesson(
                id: row["id"]?.stringValue ?? "",
                kpId: kpId,
                subjectId: row["subject_id"]?.stringValue ?? "",
                kind: kind,
                title: row["title"]?.stringValue ?? "",
                subtitle: row["subtitle"]?.stringValue ?? "",
                summary: row["summary"]?.stringValue ?? "",
                sort: row["sort"]?.intValue ?? 0,
                sourceNote: row["source_note"]?.stringValue ?? "",
                payload: payload,
                check: check
            )
        } ?? []

        self.experiments = try db.query("SELECT * FROM experiments WHERE COALESCE(is_archived, 0) = 0").compactMap { row in
            let kpId = row["kp_id"]?.stringValue ?? ""
            guard activeKPSet.contains(kpId) else { return nil }
            let cfgData = (row["config_json"]?.stringValue ?? "{}").data(using: .utf8) ?? Data()
            let cfg = (try? JSONSerialization.jsonObject(with: cfgData) as? [String: Any]) ?? [:]
            return ExperimentConfig(
                id: row["id"]?.stringValue ?? "",
                kpId: kpId,
                engine: row["engine"]?.stringValue ?? "",
                title: row["title"]?.stringValue ?? "",
                kind: cfg["kind"] as? String ?? ""
            )
        }

        self.projects = try db.query("SELECT * FROM projects").map { row in
            let sids = (try? decoder.decode([String].self, from: (row["subject_ids"]?.stringValue ?? "[]").data(using: .utf8) ?? Data())) ?? []
            let tasks = (try? decoder.decode([String].self, from: (row["tasks_json"]?.stringValue ?? "[]").data(using: .utf8) ?? Data())) ?? []
            let rubric = (try? decoder.decode([String].self, from: (row["rubric_json"]?.stringValue ?? "[]").data(using: .utf8) ?? Data())) ?? []
            return ProjectItem(
                id: row["id"]?.stringValue ?? "",
                title: row["title"]?.stringValue ?? "",
                subjectIds: sids,
                grade: row["grade"]?.stringValue ?? "",
                semester: row["semester"]?.stringValue ?? "",
                drivingQuestion: row["driving_question"]?.stringValue ?? "",
                tasks: tasks,
                rubric: rubric
            )
        }

        func decodeDataset<T: Decodable>(_ key: String, as type: T.Type) -> T {
            let rows = (try? db.query("SELECT payload_json FROM datasets WHERE key = ?", bindings: [.text(key)])) ?? []
            guard let text = rows.first?["payload_json"]?.stringValue,
                  let data = text.data(using: .utf8),
                  let decoded = try? decoder.decode(T.self, from: data) else {
                fatalError("Missing dataset key: \(key)")
            }
            return decoded
        }

        func decodeDataset<T: Decodable>(_ key: String, as type: T.Type, default defaultValue: T) -> T {
            let rows = (try? db.query("SELECT payload_json FROM datasets WHERE key = ?", bindings: [.text(key)])) ?? []
            guard let text = rows.first?["payload_json"]?.stringValue,
                  let data = text.data(using: .utf8),
                  let decoded = try? decoder.decode(T.self, from: data) else {
                return defaultValue
            }
            return decoded
        }

        self.poems = decodeDataset("poems", as: [PoemEntry].self)
        self.masterpieces = decodeDataset("masterpieces", as: [MasterpieceEntry].self)
        self.elements = decodeDataset("elements", as: [ChemElement].self)
        self.equations = decodeDataset("equations", as: [ChemEquationPreset].self)
        self.molecules = decodeDataset("molecules", as: [MoleculeModel].self)
        self.provinces = decodeDataset("provinces", as: [ChinaProvince].self)
        self.climateStations = decodeDataset("climate_stations", as: [ClimateStation].self)
        self.historyEvents = decodeDataset("history_events", as: [HistoryEvent].self)
        self.historicalSources = decodeDataset("historical_sources", as: [HistoricalSource].self)
        self.grammarCards = decodeDataset("grammar_cards", as: [GrammarCard].self)
        self.vocab = decodeDataset("vocab", as: [VocabWord].self)
        self.ipaGroups = decodeDataset("ipa", as: [IPAGroup].self)
        self.shadowSentences = decodeDataset("shadow_sentences", as: [ShadowSentence].self)
        self.recitationPassages = decodeDataset("recitation_passages", as: [RecitationPassage].self, default: [])
        self.recitationPlan = decodeDataset("recitation_plan", as: [RecitationDayPlan].self, default: [])
        self.recitationWordlists = decodeDataset("recitation_wordlists", as: [RecitationWordlistGroup].self, default: [])

        self.kpById = Dictionary(uniqueKeysWithValues: knowledgePoints.map { ($0.id, $0) })
        self.itemById = Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) })
        self.resourceByKP = Dictionary(uniqueKeysWithValues: resources.map { ($0.kpId, $0) })
        self.visualLessonsByKP = Dictionary(grouping: visualLessons, by: \.kpId)
            .mapValues { $0.sorted { $0.sort < $1.sort } }
    }

    public func knowledgePoint(id: String) -> KnowledgePoint? { kpById[id] }
    public func quizItem(id: String) -> QuizItem? { itemById[id] }
    public func studyResource(forKP kpId: String) -> StudyResource? { resourceByKP[kpId] }
    public func subject(id: String) -> SubjectInfo? { subjects.first { $0.id == id } }

    public func knowledgePoints(forSubject subjectId: String) -> [KnowledgePoint] {
        knowledgePoints.filter { $0.subjectId == subjectId }.sorted { lhs, rhs in
            let lu = unitSortById[lhs.unitId] ?? Int.max
            let ru = unitSortById[rhs.unitId] ?? Int.max
            if lu != ru { return lu < ru }
            if lhs.sort != rhs.sort { return lhs.sort < rhs.sort }
            return lhs.id < rhs.id
        }
    }

    public func items(forSubject subjectId: String) -> [QuizItem] {
        items.filter { kpById[$0.kpId]?.subjectId == subjectId }
    }

    public func items(forKP kpId: String) -> [QuizItem] {
        items.filter { $0.kpId == kpId }
    }

    public func unitExams(forSubject subjectId: String) -> [UnitExam] {
        unitExams.filter { $0.subjectId == subjectId }
    }

    public func unitExam(id: String) -> UnitExam? {
        unitExams.first { $0.id == id }
    }

    public func flashcard(forKP kpId: String) -> Flashcard? {
        flashcards.first { $0.kpId == kpId }
    }

    public func visualLessons(forKP kpId: String) -> [VisualLesson] {
        visualLessonsByKP[kpId] ?? []
    }

    public func hasVisualLessons(forKP kpId: String) -> Bool {
        !(visualLessonsByKP[kpId]?.isEmpty ?? true)
    }

    public func visualKinds(forKP kpId: String) -> [VisualKind] {
        (visualLessonsByKP[kpId] ?? []).map(\.kind)
    }

    public func editions(forSubject subjectId: String) -> [TextbookEdition] {
        editions.filter { $0.subjectId == subjectId }
    }

    public func chapters(forEdition editionId: String) -> [TextbookChapter] {
        chapters.filter { $0.editionId == editionId }
    }

    public func prerequisites(forKP kpId: String) -> [KnowledgePoint] {
        edges.filter { $0.toKP == kpId && $0.type == "prerequisite" }
            .compactMap { kpById[$0.fromKP] }
    }

    /// Returns a human-readable version diff note if a KP appears in a different volume in another edition.
    public func editionDiffNote(forKP kpId: String, currentEditionId: String) -> String? {
        guard let kp = kpById[kpId] else { return nil }
        let otherEditions = editions.filter { $0.subjectId == kp.subjectId && $0.id != currentEditionId }
        guard let currentCh = chapters.first(where: { $0.editionId == currentEditionId && $0.kpIds.contains(kpId) }) else {
            return nil
        }
        for other in otherEditions {
            if let otherCh = chapters.first(where: { $0.editionId == other.id && $0.kpIds.contains(kpId) }) {
                if otherCh.grade != currentCh.grade || otherCh.semester != currentCh.semester {
                    return "当前版本：\(currentCh.grade)\(currentCh.semester) · \(other.name)：\(otherCh.grade)\(otherCh.semester)"
                }
            }
        }
        return nil
    }

    public func search(query raw: String) -> [SearchResultItem] {
        let q = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return [] }
        var out: [SearchResultItem] = []

        for kp in knowledgePoints {
            if kp.title.lowercased().contains(q) || kp.contentRequirement.lowercased().contains(q) || kp.code.lowercased().contains(q) {
                out.append(SearchResultItem(id: "kp.\(kp.id)", subjectId: kp.subjectId, kind: "知识点", title: kp.title, subtitle: kp.contentRequirement, targetId: kp.id))
            }
        }
        for item in items where item.stem.lowercased().contains(q) || item.explanation.lowercased().contains(q) {
            let sid = kpById[item.kpId]?.subjectId ?? "math"
            out.append(SearchResultItem(id: "item.\(item.id)", subjectId: sid, kind: "题目", title: item.stem, subtitle: item.typeLabel, targetId: item.kpId))
        }
        for p in poems where p.title.lowercased().contains(q) || p.lines.lowercased().contains(q) || p.author.lowercased().contains(q) {
            out.append(SearchResultItem(id: "poem.\(p.id)", subjectId: "chinese", kind: "古诗文", title: "\(p.title) · \(p.author)", subtitle: p.lines, targetId: "chi.kp.poetry_recite"))
        }
        for v in vocab where v.word.lowercased().contains(q) || v.meaning.lowercased().contains(q) {
            out.append(SearchResultItem(id: "vocab.\(v.word)", subjectId: "english", kind: "词汇", title: "\(v.word) \(v.ipa)", subtitle: v.meaning, targetId: "eng.kp.vocab_core"))
        }
        for ev in historyEvents where ev.title.lowercased().contains(q) || ev.summary.lowercased().contains(q) {
            let yr = ev.year < 0 ? "公元前\(-ev.year)年" : "\(ev.year)年"
            out.append(SearchResultItem(id: "his.\(ev.id)", subjectId: "history", kind: "历史事件", title: "\(yr) · \(ev.title)", subtitle: ev.summary, targetId: "his.kp.ancient_line"))
        }
        for pr in provinces where pr.name.lowercased().contains(q) || pr.capital.lowercased().contains(q) || pr.shortName.lowercased().contains(q) {
            out.append(SearchResultItem(id: "geo.\(pr.name)", subjectId: "geo", kind: "省级行政区", title: "\(pr.name)（\(pr.shortName)）", subtitle: "行政中心：\(pr.capital) · \(pr.region)", targetId: "geo.kp.provinces"))
        }
        return Array(out.prefix(40))
    }
}
