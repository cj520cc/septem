import CryptoKit
import Foundation

public enum BackupError: Error, LocalizedError {
    case invalidFormat
    case checksumMismatch
    case unsupportedVersion(Int)

    public var errorDescription: String? {
        switch self {
        case .invalidFormat: return "备份文件格式无效，无法识别。"
        case .checksumMismatch: return "校验和不匹配，文件可能已损坏或被篡改，未写入任何数据。"
        case .unsupportedVersion(let v): return "备份版本 v\(v) 高于当前应用支持版本。"
        }
    }
}

public final class UserStore {
    public let dbURL: URL
    public let appSupportDir: URL
    public let snapshotsDir: URL
    private let db: SQLiteDatabase

    public static func defaultSupportDirectory() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = base.appendingPathComponent("com.veritas.septem", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    public init(directory: URL? = nil, content: ContentStore? = nil, seedDemoIfEmpty: Bool = false) throws {
        let dir = directory ?? Self.defaultSupportDirectory()
        self.appSupportDir = dir
        self.snapshotsDir = dir.appendingPathComponent("Snapshots", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: snapshotsDir, withIntermediateDirectories: true)
        self.dbURL = dir.appendingPathComponent("user.sqlite")
        self.db = try SQLiteDatabase(path: dbURL.path)
        try migrate()
        if try listProfiles().isEmpty {
            let now = Int64(Date().timeIntervalSince1970)
            let defaultEditions: [String: String] = [
                "chinese": "chi.tongbian",
                "math": "math.pep",
                "english": "eng.fltrp",
                "history": "his.tongbian",
                "geo": "geo.xiang",
                "physics": "phy.pep",
                "chem": "chem.pep"
            ]
            try createProfile(UserProfile(
                id: "default",
                name: "默认档案",
                grade: "八年级",
                semester: "上学期",
                editions: defaultEditions,
                createdAt: now
            ))
            if seedDemoIfEmpty, let content {
                try seedSampleProgress(profileId: "default", content: content)
            }
        }
    }

    private func migrate() throws {
        try db.execute("""
        CREATE TABLE IF NOT EXISTS profiles (
            id TEXT PRIMARY KEY, name TEXT, grade TEXT, semester TEXT, editions_json TEXT, created_at INTEGER
        );
        CREATE TABLE IF NOT EXISTS kp_mastery (
            profile_id TEXT, kp_id TEXT, level INTEGER, score REAL, attempts INTEGER, correct INTEGER,
            last_at INTEGER, manual_override INTEGER DEFAULT 0,
            PRIMARY KEY (profile_id, kp_id)
        );
        CREATE TABLE IF NOT EXISTS review_items (
            profile_id TEXT, kp_id TEXT, repetitions INTEGER, ease_factor REAL, interval_days INTEGER,
            due_at INTEGER, lapses INTEGER,
            PRIMARY KEY (profile_id, kp_id)
        );
        CREATE TABLE IF NOT EXISTS attempts (
            id INTEGER PRIMARY KEY AUTOINCREMENT, profile_id TEXT, item_id TEXT, kp_id TEXT,
            answer TEXT, correct INTEGER, score REAL, duration_ms INTEGER, context TEXT, created_at INTEGER
        );
        CREATE TABLE IF NOT EXISTS mistakes (
            profile_id TEXT, item_id TEXT, wrong_count INTEGER, last_answer TEXT,
            last_wrong_at INTEGER, mastered_at INTEGER, note TEXT,
            PRIMARY KEY (profile_id, item_id)
        );
        CREATE TABLE IF NOT EXISTS experiment_runs (
            id INTEGER PRIMARY KEY AUTOINCREMENT, profile_id TEXT, experiment_id TEXT,
            params_summary TEXT, result_summary TEXT, created_at INTEGER
        );
        CREATE TABLE IF NOT EXISTS exam_sessions (
            id TEXT PRIMARY KEY, profile_id TEXT, title TEXT, subject_id TEXT,
            payload_json TEXT, updated_at INTEGER
        );
        CREATE TABLE IF NOT EXISTS project_progress (
            profile_id TEXT, project_id TEXT, completed_json TEXT, note TEXT, updated_at INTEGER,
            PRIMARY KEY (profile_id, project_id)
        );
        CREATE TABLE IF NOT EXISTS sessions (
            id INTEGER PRIMARY KEY AUTOINCREMENT, profile_id TEXT, subject_id TEXT,
            started_at INTEGER, duration_s INTEGER, activity_type TEXT
        );
        CREATE TABLE IF NOT EXISTS settings (
            profile_id TEXT, key TEXT, value TEXT,
            PRIMARY KEY (profile_id, key)
        );
        CREATE TABLE IF NOT EXISTS snapshots (
            id TEXT PRIMARY KEY, profile_id TEXT, created_at INTEGER, reason TEXT,
            file_name TEXT, sha256 TEXT, byte_size INTEGER
        );
        CREATE TABLE IF NOT EXISTS history_dictation_progress (
            profile_id TEXT, lesson_key TEXT, kp_id TEXT, best_accuracy REAL,
            stars INTEGER, passed_at INTEGER, attempts INTEGER,
            PRIMARY KEY (profile_id, lesson_key)
        );
        CREATE TABLE IF NOT EXISTS recitation_progress (
            profile_id TEXT, target_id TEXT,
            recite_passed INTEGER DEFAULT 0, dictation_passed INTEGER DEFAULT 0,
            notes_passed INTEGER DEFAULT 0, theme_passed INTEGER DEFAULT 0,
            best_dictation_accuracy REAL DEFAULT 0, stars INTEGER DEFAULT 0,
            checkin_day_index INTEGER, passed_at INTEGER, next_review_at INTEGER,
            review_count INTEGER DEFAULT 0, bookmarked INTEGER DEFAULT 0,
            PRIMARY KEY (profile_id, target_id)
        );
        CREATE TABLE IF NOT EXISTS recitation_mistakes (
            profile_id TEXT, passage_id TEXT, expected_token TEXT,
            context_text TEXT, wrong_text TEXT, error_count INTEGER DEFAULT 1,
            resolved INTEGER DEFAULT 0, last_seen_at INTEGER,
            PRIMARY KEY (profile_id, passage_id, expected_token)
        );
        """)
    }

    // MARK: - Profiles

    public func listProfiles() throws -> [UserProfile] {
        let rows = try db.query("SELECT * FROM profiles ORDER BY created_at ASC")
        return rows.map { row in
            let edData = (row["editions_json"]?.stringValue ?? "{}").data(using: .utf8) ?? Data()
            let eds = (try? JSONDecoder().decode([String: String].self, from: edData)) ?? [:]
            return UserProfile(
                id: row["id"]?.stringValue ?? "default",
                name: row["name"]?.stringValue ?? "默认档案",
                grade: row["grade"]?.stringValue ?? "八年级",
                semester: row["semester"]?.stringValue ?? "上学期",
                editions: eds,
                createdAt: row["created_at"]?.int64Value ?? 0
            )
        }
    }

    public func createProfile(_ profile: UserProfile) throws {
        let edJson = String(data: (try? JSONEncoder().encode(profile.editions)) ?? Data(), encoding: .utf8) ?? "{}"
        try db.run(
            "INSERT OR REPLACE INTO profiles (id, name, grade, semester, editions_json, created_at) VALUES (?,?,?,?,?,?)",
            bindings: [.text(profile.id), .text(profile.name), .text(profile.grade), .text(profile.semester), .text(edJson), .int(profile.createdAt)]
        )
    }

    public func updateProfile(_ profile: UserProfile) throws {
        try createProfile(profile)
    }

    // MARK: - Settings

    public func getSetting(profileId: String, key: String) -> String? {
        let rows = (try? db.query("SELECT value FROM settings WHERE profile_id = ? AND key = ?", bindings: [.text(profileId), .text(key)])) ?? []
        return rows.first?["value"]?.stringValue
    }

    public func setSetting(profileId: String, key: String, value: String) {
        try? db.run(
            "INSERT OR REPLACE INTO settings (profile_id, key, value) VALUES (?,?,?)",
            bindings: [.text(profileId), .text(key), .text(value)]
        )
    }

    public func allSettings(profileId: String) -> [String: String] {
        let rows = (try? db.query("SELECT key, value FROM settings WHERE profile_id = ?", bindings: [.text(profileId)])) ?? []
        var out: [String: String] = [:]
        for r in rows { out[r["key"]?.stringValue ?? ""] = r["value"]?.stringValue ?? "" }
        return out
    }

    // MARK: - Mastery & Review

    public func masteryMap(profileId: String) -> [String: KPMastery] {
        let rows = (try? db.query("SELECT * FROM kp_mastery WHERE profile_id = ?", bindings: [.text(profileId)])) ?? []
        var out: [String: KPMastery] = [:]
        for r in rows {
            let m = KPMastery(
                kpId: r["kp_id"]?.stringValue ?? "",
                level: r["level"]?.intValue ?? 0,
                score: r["score"]?.doubleValue ?? 0,
                attempts: r["attempts"]?.intValue ?? 0,
                correct: r["correct"]?.intValue ?? 0,
                lastAt: r["last_at"]?.int64Value ?? 0,
                manualOverride: (r["manual_override"]?.intValue ?? 0) != 0
            )
            out[m.kpId] = m
        }
        return out
    }

    public func saveMastery(profileId: String, mastery: KPMastery) throws {
        try db.run(
            "INSERT OR REPLACE INTO kp_mastery (profile_id, kp_id, level, score, attempts, correct, last_at, manual_override) VALUES (?,?,?,?,?,?,?,?)",
            bindings: [
                .text(profileId), .text(mastery.kpId), .int(Int64(mastery.level)), .double(mastery.score),
                .int(Int64(mastery.attempts)), .int(Int64(mastery.correct)), .int(mastery.lastAt), .int(mastery.manualOverride ? 1 : 0)
            ]
        )
    }

    public func reviewItems(profileId: String) -> [ReviewItem] {
        let rows = (try? db.query("SELECT * FROM review_items WHERE profile_id = ? ORDER BY due_at ASC", bindings: [.text(profileId)])) ?? []
        return rows.map {
            ReviewItem(
                kpId: $0["kp_id"]?.stringValue ?? "",
                repetitions: $0["repetitions"]?.intValue ?? 0,
                easeFactor: $0["ease_factor"]?.doubleValue ?? 2.5,
                intervalDays: $0["interval_days"]?.intValue ?? 1,
                dueAt: $0["due_at"]?.int64Value ?? 0,
                lapses: $0["lapses"]?.intValue ?? 0
            )
        }
    }

    public func saveReviewItem(profileId: String, item: ReviewItem) throws {
        try db.run(
            "INSERT OR REPLACE INTO review_items (profile_id, kp_id, repetitions, ease_factor, interval_days, due_at, lapses) VALUES (?,?,?,?,?,?,?)",
            bindings: [
                .text(profileId), .text(item.kpId), .int(Int64(item.repetitions)), .double(item.easeFactor),
                .int(Int64(item.intervalDays)), .int(item.dueAt), .int(Int64(item.lapses))
            ]
        )
    }

    public func recordReviewQuality(profileId: String, kpId: String, quality: Int) throws -> ReviewItem {
        let prev = reviewItems(profileId: profileId).first { $0.kpId == kpId }
        let updated = SM2Scheduler.schedule(previous: prev, kpId: kpId, quality: quality)
        try saveReviewItem(profileId: profileId, item: updated)
        return updated
    }

    // MARK: - Attempts & Mistakes

    public func recordAttempt(
        profileId: String,
        item: QuizItem,
        selectedAnswer: String,
        durationMs: Int = 5000,
        context: String = "practice"
    ) throws -> Bool {
        let now = Int64(Date().timeIntervalSince1970)
        let isCorrect = selectedAnswer == item.answer
        try db.transaction {
            try db.run(
                "INSERT INTO attempts (profile_id, item_id, kp_id, answer, correct, score, duration_ms, context, created_at) VALUES (?,?,?,?,?,?,?,?,?)",
                bindings: [.text(profileId), .text(item.id), .text(item.kpId), .text(selectedAnswer), .int(isCorrect ? 1 : 0), .double(isCorrect ? 1.0 : 0.0), .int(Int64(durationMs)), .text(context), .int(now)]
            )
            if !isCorrect {
                let existing = try db.query("SELECT wrong_count FROM mistakes WHERE profile_id = ? AND item_id = ?", bindings: [.text(profileId), .text(item.id)])
                let wc = (existing.first?["wrong_count"]?.intValue ?? 0) + 1
                try db.run(
                    "INSERT OR REPLACE INTO mistakes (profile_id, item_id, wrong_count, last_answer, last_wrong_at, mastered_at, note) VALUES (?,?,?,?,?,NULL,?)",
                    bindings: [.text(profileId), .text(item.id), .int(Int64(wc)), .text(selectedAnswer), .int(now), .text("")]
                )
            }
            let kpRows = try db.query("SELECT attempts, correct, manual_override, level FROM kp_mastery WHERE profile_id = ? AND kp_id = ?", bindings: [.text(profileId), .text(item.kpId)])
            let att = (kpRows.first?["attempts"]?.intValue ?? 0) + 1
            let cor = (kpRows.first?["correct"]?.intValue ?? 0) + (isCorrect ? 1 : 0)
            let score = Double(cor) / Double(max(att, 1))
            let manual = (kpRows.first?["manual_override"]?.intValue ?? 0) != 0
            let rev = reviewItems(profileId: profileId).first { $0.kpId == item.kpId }
            let level = manual ? (kpRows.first?["level"]?.intValue ?? 1) : MasteryEngine.computeLevel(weightedAccuracy: score, reviewIntervalDays: rev?.intervalDays ?? 1, attempts: att)
            try saveMastery(profileId: profileId, mastery: KPMastery(kpId: item.kpId, level: level, score: score, attempts: att, correct: cor, lastAt: now, manualOverride: manual))
        }
        return isCorrect
    }

    public func listAttempts(profileId: String) -> [AttemptRecord] {
        let rows = (try? db.query("SELECT * FROM attempts WHERE profile_id = ? ORDER BY created_at DESC", bindings: [.text(profileId)])) ?? []
        return rows.map {
            AttemptRecord(
                id: $0["id"]?.int64Value ?? 0,
                itemId: $0["item_id"]?.stringValue ?? "",
                kpId: $0["kp_id"]?.stringValue ?? "",
                answer: $0["answer"]?.stringValue ?? "",
                correct: ($0["correct"]?.intValue ?? 0) != 0,
                score: $0["score"]?.doubleValue ?? 0,
                durationMs: $0["duration_ms"]?.intValue ?? 0,
                context: $0["context"]?.stringValue ?? "",
                createdAt: $0["created_at"]?.int64Value ?? 0
            )
        }
    }

    public func listMistakes(profileId: String) -> [MistakeRecord] {
        let rows = (try? db.query("SELECT * FROM mistakes WHERE profile_id = ? ORDER BY last_wrong_at DESC", bindings: [.text(profileId)])) ?? []
        return rows.map {
            MistakeRecord(
                itemId: $0["item_id"]?.stringValue ?? "",
                wrongCount: $0["wrong_count"]?.intValue ?? 1,
                lastAnswer: $0["last_answer"]?.stringValue ?? "",
                lastWrongAt: $0["last_wrong_at"]?.int64Value ?? 0,
                masteredAt: ($0["mastered_at"]?.isNull ?? true) ? nil : $0["mastered_at"]?.int64Value,
                note: $0["note"]?.stringValue ?? ""
            )
        }
    }

    public func markMistakeMastered(profileId: String, itemId: String, mastered: Bool = true) throws {
        let now = Int64(Date().timeIntervalSince1970)
        try db.run(
            "UPDATE mistakes SET mastered_at = ? WHERE profile_id = ? AND item_id = ?",
            bindings: [mastered ? .int(now) : .null, .text(profileId), .text(itemId)]
        )
    }

    // MARK: - Experiment Runs, Exams, Projects, Sessions

    public func logExperimentRun(profileId: String, experimentId: String, paramsSummary: String, resultSummary: String) throws {
        let now = Int64(Date().timeIntervalSince1970)
        try db.run(
            "INSERT INTO experiment_runs (profile_id, experiment_id, params_summary, result_summary, created_at) VALUES (?,?,?,?,?)",
            bindings: [.text(profileId), .text(experimentId), .text(paramsSummary), .text(resultSummary), .int(now)]
        )
    }

    public func listExperimentRuns(profileId: String) -> [ExperimentRun] {
        let rows = (try? db.query("SELECT * FROM experiment_runs WHERE profile_id = ? ORDER BY created_at DESC LIMIT 100", bindings: [.text(profileId)])) ?? []
        return rows.map {
            ExperimentRun(
                id: $0["id"]?.int64Value ?? 0,
                experimentId: $0["experiment_id"]?.stringValue ?? "",
                paramsSummary: $0["params_summary"]?.stringValue ?? "",
                resultSummary: $0["result_summary"]?.stringValue ?? "",
                createdAt: $0["created_at"]?.int64Value ?? 0
            )
        }
    }

    public func saveExamSession(profileId: String, session: ExamSession) throws {
        let data = try JSONEncoder().encode(session)
        let json = String(data: data, encoding: .utf8) ?? "{}"
        try db.run(
            "INSERT OR REPLACE INTO exam_sessions (id, profile_id, title, subject_id, payload_json, updated_at) VALUES (?,?,?,?,?,?)",
            bindings: [.text(session.id), .text(profileId), .text(session.title), .text(session.subjectId), .text(json), .int(session.updatedAt)]
        )
    }

    public func loadExamSession(profileId: String, id: String) -> ExamSession? {
        let rows = (try? db.query("SELECT payload_json FROM exam_sessions WHERE profile_id = ? AND id = ?", bindings: [.text(profileId), .text(id)])) ?? []
        guard let text = rows.first?["payload_json"]?.stringValue,
              let data = text.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(ExamSession.self, from: data)
    }

    public func saveProjectProgress(profileId: String, progress: ProjectProgress) throws {
        let json = String(data: (try? JSONEncoder().encode(progress.completedTasks)) ?? Data(), encoding: .utf8) ?? "[]"
        try db.run(
            "INSERT OR REPLACE INTO project_progress (profile_id, project_id, completed_json, note, updated_at) VALUES (?,?,?,?,?)",
            bindings: [.text(profileId), .text(progress.projectId), .text(json), .text(progress.note), .int(progress.updatedAt)]
        )
    }

    public func listProjectProgress(profileId: String) -> [String: ProjectProgress] {
        let rows = (try? db.query("SELECT * FROM project_progress WHERE profile_id = ?", bindings: [.text(profileId)])) ?? []
        var out: [String: ProjectProgress] = [:]
        for r in rows {
            let pid = r["project_id"]?.stringValue ?? ""
            let tasks = (try? JSONDecoder().decode([Int].self, from: (r["completed_json"]?.stringValue ?? "[]").data(using: .utf8) ?? Data())) ?? []
            out[pid] = ProjectProgress(projectId: pid, completedTasks: tasks, note: r["note"]?.stringValue ?? "", updatedAt: r["updated_at"]?.int64Value ?? 0)
        }
        return out
    }

    public func historyDictationProgress(profileId: String) -> [String: HistoryDictationProgress] {
        let rows = (try? db.query("SELECT * FROM history_dictation_progress WHERE profile_id = ?", bindings: [.text(profileId)])) ?? []
        var out: [String: HistoryDictationProgress] = [:]
        for r in rows {
            let key = r["lesson_key"]?.stringValue ?? ""
            out[key] = HistoryDictationProgress(
                lessonKey: key,
                kpId: r["kp_id"]?.stringValue ?? "",
                bestAccuracy: r["best_accuracy"]?.doubleValue ?? 0,
                stars: r["stars"]?.intValue ?? 0,
                passedAt: r["passed_at"]?.int64Value,
                attempts: r["attempts"]?.intValue ?? 0
            )
        }
        return out
    }

    public func saveHistoryDictationProgress(profileId: String, record: HistoryDictationProgress) throws {
        try db.run(
            "INSERT OR REPLACE INTO history_dictation_progress (profile_id, lesson_key, kp_id, best_accuracy, stars, passed_at, attempts) VALUES (?,?,?,?,?,?,?)",
            bindings: [
                .text(profileId), .text(record.lessonKey), .text(record.kpId),
                .double(record.bestAccuracy), .int(Int64(record.stars)),
                record.passedAt.map { .int($0) } ?? .null, .int(Int64(record.attempts))
            ]
        )
    }

    public func recitationProgress(profileId: String) -> [String: RecitationProgressRecord] {
        let rows = (try? db.query("SELECT * FROM recitation_progress WHERE profile_id = ?", bindings: [.text(profileId)])) ?? []
        var out: [String: RecitationProgressRecord] = [:]
        for r in rows {
            let tid = r["target_id"]?.stringValue ?? ""
            out[tid] = RecitationProgressRecord(
                targetId: tid,
                recitePassed: (r["recite_passed"]?.intValue ?? 0) != 0,
                dictationPassed: (r["dictation_passed"]?.intValue ?? 0) != 0,
                notesPassed: (r["notes_passed"]?.intValue ?? 0) != 0,
                themePassed: (r["theme_passed"]?.intValue ?? 0) != 0,
                bestDictationAccuracy: r["best_dictation_accuracy"]?.doubleValue ?? 0,
                stars: r["stars"]?.intValue ?? 0,
                checkinDayIndex: r["checkin_day_index"]?.intValue,
                passedAt: r["passed_at"]?.int64Value,
                nextReviewAt: r["next_review_at"]?.int64Value,
                reviewCount: r["review_count"]?.intValue ?? 0,
                bookmarked: (r["bookmarked"]?.intValue ?? 0) != 0
            )
        }
        return out
    }

    public func saveRecitationProgress(profileId: String, record: RecitationProgressRecord) throws {
        try db.run(
            """
            INSERT OR REPLACE INTO recitation_progress (
                profile_id, target_id, recite_passed, dictation_passed, notes_passed, theme_passed,
                best_dictation_accuracy, stars, checkin_day_index, passed_at, next_review_at, review_count, bookmarked
            ) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)
            """,
            bindings: [
                .text(profileId), .text(record.targetId),
                .int(record.recitePassed ? 1 : 0), .int(record.dictationPassed ? 1 : 0),
                .int(record.notesPassed ? 1 : 0), .int(record.themePassed ? 1 : 0),
                .double(record.bestDictationAccuracy), .int(Int64(record.stars)),
                record.checkinDayIndex.map { .int(Int64($0)) } ?? .null,
                record.passedAt.map { .int($0) } ?? .null,
                record.nextReviewAt.map { .int($0) } ?? .null,
                .int(Int64(record.reviewCount)),
                .int(record.bookmarked ? 1 : 0)
            ]
        )
    }

    public func recitationMistakes(profileId: String) -> [RecitationMistakeRecord] {
        let rows = (try? db.query("SELECT * FROM recitation_mistakes WHERE profile_id = ? ORDER BY last_seen_at DESC", bindings: [.text(profileId)])) ?? []
        return rows.map {
            RecitationMistakeRecord(
                passageId: $0["passage_id"]?.stringValue ?? "",
                expectedToken: $0["expected_token"]?.stringValue ?? "",
                contextText: $0["context_text"]?.stringValue ?? "",
                wrongText: $0["wrong_text"]?.stringValue ?? "",
                errorCount: $0["error_count"]?.intValue ?? 1,
                resolved: ($0["resolved"]?.intValue ?? 0) != 0,
                lastSeenAt: $0["last_seen_at"]?.int64Value ?? 0
            )
        }
    }

    public func recordRecitationMistake(profileId: String, passageId: String, expectedToken: String, contextText: String, wrongText: String) throws {
        let now = Int64(Date().timeIntervalSince1970)
        let existing = (try? db.query(
            "SELECT error_count FROM recitation_mistakes WHERE profile_id = ? AND passage_id = ? AND expected_token = ?",
            bindings: [.text(profileId), .text(passageId), .text(expectedToken)]
        ))?.first?["error_count"]?.intValue ?? 0
        try db.run(
            "INSERT OR REPLACE INTO recitation_mistakes (profile_id, passage_id, expected_token, context_text, wrong_text, error_count, resolved, last_seen_at) VALUES (?,?,?,?,?,?,0,?)",
            bindings: [.text(profileId), .text(passageId), .text(expectedToken), .text(contextText), .text(wrongText), .int(Int64(existing + 1)), .int(now)]
        )
    }

    public func resolveRecitationMistake(profileId: String, passageId: String, expectedToken: String, resolved: Bool = true) throws {
        try db.run(
            "UPDATE recitation_mistakes SET resolved = ? WHERE profile_id = ? AND passage_id = ? AND expected_token = ?",
            bindings: [.int(resolved ? 1 : 0), .text(profileId), .text(passageId), .text(expectedToken)]
        )
    }

    public func listSessions(profileId: String) -> [StudySession] {
        let rows = (try? db.query("SELECT * FROM sessions WHERE profile_id = ? ORDER BY started_at DESC", bindings: [.text(profileId)])) ?? []
        return rows.map {
            StudySession(
                id: $0["id"]?.int64Value ?? 0,
                subjectId: $0["subject_id"]?.stringValue ?? "",
                startedAt: $0["started_at"]?.int64Value ?? 0,
                durationSeconds: $0["duration_s"]?.intValue ?? 0,
                activityType: $0["activity_type"]?.stringValue ?? "study"
            )
        }
    }

    public func logStudySession(profileId: String, subjectId: String, durationSeconds: Int, activityType: String) throws {
        let now = Int64(Date().timeIntervalSince1970)
        try db.run(
            "INSERT INTO sessions (profile_id, subject_id, started_at, duration_s, activity_type) VALUES (?,?,?,?,?)",
            bindings: [.text(profileId), .text(subjectId), .int(now), .int(Int64(durationSeconds)), .text(activityType)]
        )
    }

    // MARK: - Backup & Snapshots

    private func canonicalChecksum(for payload: BackupDataPayload) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(payload)
        let hex = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        return "sha256:\(hex)"
    }

    public func buildBackupData(profileId: String, content: ContentStore? = nil, subjectScope: String? = nil) -> BackupDataPayload {
        let validKPs: Set<String>? = {
            guard let subjectScope, let content else { return nil }
            return Set(content.knowledgePoints(forSubject: subjectScope).map(\.id))
        }()
        let validItems: Set<String>? = {
            guard let subjectScope, let content else { return nil }
            return Set(content.items(forSubject: subjectScope).map(\.id))
        }()

        let m = Array(masteryMap(profileId: profileId).values).filter { validKPs?.contains($0.kpId) ?? true }
        let r = reviewItems(profileId: profileId).filter { validKPs?.contains($0.kpId) ?? true }
        let a = listAttempts(profileId: profileId).filter { validKPs?.contains($0.kpId) ?? true }
        let mk = listMistakes(profileId: profileId).filter { validItems?.contains($0.itemId) ?? true }
        let exp = listExperimentRuns(profileId: profileId)
        let proj = Array(listProjectProgress(profileId: profileId).values)
        let sess = listSessions(profileId: profileId).filter { subjectScope == nil || $0.subjectId == subjectScope }
        let set = allSettings(profileId: profileId)
        let hd = Array(historyDictationProgress(profileId: profileId).values).filter { validKPs?.contains($0.kpId) ?? true }
        let rp = (subjectScope == nil || subjectScope == "chinese") ? Array(recitationProgress(profileId: profileId).values) : []
        let rm = (subjectScope == nil || subjectScope == "chinese") ? recitationMistakes(profileId: profileId) : []
        return BackupDataPayload(
            kpMastery: m, reviewItems: r, attempts: a, mistakes: mk,
            experimentRuns: exp, projectProgress: proj, sessions: sess, settings: set,
            historyDictationProgress: hd, recitationProgress: rp, recitationMistakes: rm
        )
    }

    public func exportBackupData(profileId: String, profileName: String, contentVersion: String = "2026.12.1", content: ContentStore? = nil, subjectScope: String? = nil) throws -> Data {
        let payload = buildBackupData(profileId: profileId, content: content, subjectScope: subjectScope)
        let checksum = try canonicalChecksum(for: payload)
        let env = BackupEnvelope(
            format: "septem-backup",
            formatVersion: 1,
            appVersion: "1.0.0",
            contentVersion: contentVersion,
            exportedAt: ISO8601DateFormatter().string(from: Date()),
            profileName: profileName,
            subjectScope: subjectScope,
            data: payload,
            checksum: checksum
        )
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try enc.encode(env)
    }

    public func importBackupData(_ rawData: Data, into profileId: String, createPreSnapshot: Bool = true) throws -> BackupEnvelope {
        let env: BackupEnvelope
        do {
            env = try JSONDecoder().decode(BackupEnvelope.self, from: rawData)
        } catch {
            throw BackupError.invalidFormat
        }
        guard env.format == "septem-backup" else { throw BackupError.invalidFormat }
        guard env.formatVersion <= 1 else { throw BackupError.unsupportedVersion(env.formatVersion) }
        let computed = try canonicalChecksum(for: env.data)
        guard computed == env.checksum else { throw BackupError.checksumMismatch }

        if createPreSnapshot {
            _ = try createSnapshot(profileId: profileId, reason: "导入前自动快照")
        }

        try db.transaction {
            if env.subjectScope == nil {
                try clearProfileDataInternal(profileId: profileId)
            }
            for m in env.data.kpMastery { try saveMastery(profileId: profileId, mastery: m) }
            for r in env.data.reviewItems { try saveReviewItem(profileId: profileId, item: r) }
            for a in env.data.attempts {
                try db.run(
                    "INSERT INTO attempts (profile_id, item_id, kp_id, answer, correct, score, duration_ms, context, created_at) VALUES (?,?,?,?,?,?,?,?,?)",
                    bindings: [.text(profileId), .text(a.itemId), .text(a.kpId), .text(a.answer), .int(a.correct ? 1 : 0), .double(a.score), .int(Int64(a.durationMs)), .text(a.context), .int(a.createdAt)]
                )
            }
            for mk in env.data.mistakes {
                try db.run(
                    "INSERT OR REPLACE INTO mistakes (profile_id, item_id, wrong_count, last_answer, last_wrong_at, mastered_at, note) VALUES (?,?,?,?,?,?,?)",
                    bindings: [.text(profileId), .text(mk.itemId), .int(Int64(mk.wrongCount)), .text(mk.lastAnswer), .int(mk.lastWrongAt), mk.masteredAt.map { .int($0) } ?? .null, .text(mk.note)]
                )
            }
            for e in env.data.experimentRuns {
                try db.run(
                    "INSERT INTO experiment_runs (profile_id, experiment_id, params_summary, result_summary, created_at) VALUES (?,?,?,?,?)",
                    bindings: [.text(profileId), .text(e.experimentId), .text(e.paramsSummary), .text(e.resultSummary), .int(e.createdAt)]
                )
            }
            for p in env.data.projectProgress { try saveProjectProgress(profileId: profileId, progress: p) }
            for s in env.data.sessions {
                try db.run(
                    "INSERT INTO sessions (profile_id, subject_id, started_at, duration_s, activity_type) VALUES (?,?,?,?,?)",
                    bindings: [.text(profileId), .text(s.subjectId), .int(s.startedAt), .int(Int64(s.durationSeconds)), .text(s.activityType)]
                )
            }
            for (k, v) in env.data.settings {
                try db.run("INSERT OR REPLACE INTO settings (profile_id, key, value) VALUES (?,?,?)", bindings: [.text(profileId), .text(k), .text(v)])
            }
            for rec in env.data.historyDictationProgress ?? [] {
                try saveHistoryDictationProgress(profileId: profileId, record: rec)
            }
            for rec in env.data.recitationProgress ?? [] {
                try saveRecitationProgress(profileId: profileId, record: rec)
            }
            for mk in env.data.recitationMistakes ?? [] {
                try db.run(
                    "INSERT OR REPLACE INTO recitation_mistakes (profile_id, passage_id, expected_token, context_text, wrong_text, error_count, resolved, last_seen_at) VALUES (?,?,?,?,?,?,?,?)",
                    bindings: [.text(profileId), .text(mk.passageId), .text(mk.expectedToken), .text(mk.contextText), .text(mk.wrongText), .int(Int64(mk.errorCount)), .int(mk.resolved ? 1 : 0), .int(mk.lastSeenAt)]
                )
            }
        }
        return env
    }

    public func createSnapshot(profileId: String, reason: String) throws -> SnapshotMeta {
        let data = try exportBackupData(profileId: profileId, profileName: "快照")
        let id = UUID().uuidString
        let now = Int64(Date().timeIntervalSince1970)
        let fileName = "snapshot_\(now)_\(id.prefix(6)).septembackup"
        let url = snapshotsDir.appendingPathComponent(fileName)
        try data.write(to: url, options: .atomic)
        let sha = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        let meta = SnapshotMeta(id: id, createdAt: now, reason: reason, fileName: fileName, sha256: sha, byteSize: Int64(data.count))
        try db.run(
            "INSERT INTO snapshots (id, profile_id, created_at, reason, file_name, sha256, byte_size) VALUES (?,?,?,?,?,?,?)",
            bindings: [.text(id), .text(profileId), .int(now), .text(reason), .text(fileName), .text(sha), .int(meta.byteSize)]
        )
        return meta
    }

    public func listSnapshots(profileId: String) -> [SnapshotMeta] {
        let rows = (try? db.query("SELECT * FROM snapshots WHERE profile_id = ? ORDER BY created_at DESC LIMIT 20", bindings: [.text(profileId)])) ?? []
        return rows.map {
            SnapshotMeta(
                id: $0["id"]?.stringValue ?? "",
                createdAt: $0["created_at"]?.int64Value ?? 0,
                reason: $0["reason"]?.stringValue ?? "",
                fileName: $0["file_name"]?.stringValue ?? "",
                sha256: $0["sha256"]?.stringValue ?? "",
                byteSize: $0["byte_size"]?.int64Value ?? 0
            )
        }
    }

    public func rollback(to snapshot: SnapshotMeta, profileId: String) throws {
        let url = snapshotsDir.appendingPathComponent(snapshot.fileName)
        let data = try Data(contentsOf: url)
        _ = try importBackupData(data, into: profileId, createPreSnapshot: true)
    }

    public func clearProfileData(profileId: String) throws {
        _ = try createSnapshot(profileId: profileId, reason: "清除前自动快照")
        try db.transaction {
            try clearProfileDataInternal(profileId: profileId)
        }
    }

    private func clearProfileDataInternal(profileId: String) throws {
        for tbl in ["kp_mastery", "review_items", "attempts", "mistakes", "experiment_runs", "exam_sessions", "project_progress", "sessions", "settings", "history_dictation_progress", "recitation_progress", "recitation_mistakes"] {
            try db.run("DELETE FROM \(tbl) WHERE profile_id = ?", bindings: [.text(profileId)])
        }
    }

    // MARK: - Initial Demo Data (matches design mockups)

    public func seedSampleProgress(profileId: String, content: ContentStore) throws {
        let now = Int64(Date().timeIntervalSince1970)
        let day = SM2Scheduler.daySeconds

        let masterySeeds: [(String, Int, Double, Int, Int)] = [
            ("chi.kp.poetry_recite", 3, 0.85, 8, 7),
            ("chi.kp.imagery", 3, 0.80, 5, 4),
            ("math.kp.coord", 5, 0.96, 12, 12),
            ("math.kp.func_def", 4, 0.90, 10, 9),
            ("math.kp.direct_prop", 4, 0.88, 9, 8),
            ("math.kp.linear_graph", 2, 0.58, 12, 7),
            ("math.kp.linear_sys", 3, 0.82, 8, 7),
            ("eng.kp.present_perf", 4, 0.89, 14, 12),
            ("eng.kp.unit6_listen", 4, 0.86, 10, 9),
            ("his.kp.ancient_line", 2, 0.65, 6, 4),
            ("geo.kp.contour", 3, 0.83, 6, 5),
            ("geo.kp.provinces", 4, 0.91, 11, 10),
            ("phy.kp.lens", 3, 0.84, 8, 7),
            ("phy.kp.density", 2, 0.56, 9, 5),
            ("chem.kp.balancing", 1, 0.45, 6, 3),
        ]
        for (kp, lvl, sc, att, cor) in masterySeeds {
            try saveMastery(profileId: profileId, mastery: KPMastery(kpId: kp, level: lvl, score: sc, attempts: att, correct: cor, lastAt: now - day, manualOverride: false))
        }

        // Due review queue matching Home screenshot (18 total conceptual items -> seed real due KPs)
        let dueKPs = ["phy.kp.density", "math.kp.linear_graph", "chi.kp.poetry_recite", "geo.kp.contour", "eng.kp.present_perf", "chem.kp.balancing"]
        for (idx, kp) in dueKPs.enumerated() {
            try saveReviewItem(profileId: profileId, item: ReviewItem(kpId: kp, repetitions: 1, easeFactor: 2.5, intervalDays: 1, dueAt: now - Int64((idx + 1) * 3600), lapses: idx % 2))
        }

        // Wrong answers matching samples/wrong-answers.html
        let mistakeSeeds: [(String, Int, String, Bool)] = [
            ("q.phy.de.1", 2, "密度变小", false),
            ("q.math.1", 3, "(0, 3)", false),
            ("q.chem.1", 2, "2, 3, 1", false),
            ("q.eng.1", 1, "lived", true),
            ("q.chi.1", 1, "只因身在此山中", true),
            ("q.geo.1", 1, "坡度较缓", true),
            ("q.his.1", 1, "公元前 202 年", true),
        ]
        for (iid, wc, ans, mastered) in mistakeSeeds {
            try db.run(
                "INSERT OR REPLACE INTO mistakes (profile_id, item_id, wrong_count, last_answer, last_wrong_at, mastered_at, note) VALUES (?,?,?,?,?,?,?)",
                bindings: [.text(profileId), .text(iid), .int(Int64(wc)), .text(ans), .int(now - day), mastered ? .int(now - 3600) : .null, .text("")]
            )
        }

        // Study sessions for Report & streak (12 days)
        let subjects = ["chinese", "math", "english", "history", "geo", "physics", "chem"]
        for d in 0..<12 {
            let sid = subjects[d % subjects.count]
            try db.run(
                "INSERT INTO sessions (profile_id, subject_id, started_at, duration_s, activity_type) VALUES (?,?,?,?,?)",
                bindings: [.text(profileId), .text(sid), .int(now - Int64(d) * day), .int(Int64(1800 + (d % 3) * 600)), .text(d % 2 == 0 ? "practice" : "lab")]
            )
        }

        // Default auto snapshot
        _ = try? createSnapshot(profileId: profileId, reason: "自动快照")
        setSetting(profileId: profileId, key: "onboardingCompleted", value: "true")
    }
}
