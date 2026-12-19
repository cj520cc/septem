import Foundation
import SQLite3

public enum SQLiteError: Error, LocalizedError {
    case openFailed(String)
    case prepareFailed(String)
    case stepFailed(String)

    public var errorDescription: String? {
        switch self {
        case .openFailed(let m): return "SQLite 打开失败: \(m)"
        case .prepareFailed(let m): return "SQLite 语句失败: \(m)"
        case .stepFailed(let m): return "SQLite 执行失败: \(m)"
        }
    }
}

public final class SQLiteDatabase {
    private var db: OpaquePointer?

    public init(path: String, readOnly: Bool = false) throws {
        var handle: OpaquePointer?
        let flags = readOnly ? SQLITE_OPEN_READONLY : (SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE | SQLITE_OPEN_FULLMUTEX)
        let rc = sqlite3_open_v2(path, &handle, flags, nil)
        guard rc == SQLITE_OK, let h = handle else {
            let msg = handle.map { String(cString: sqlite3_errmsg($0)) } ?? "code \(rc)"
            if let handle { sqlite3_close(handle) }
            throw SQLiteError.openFailed(msg)
        }
        self.db = h
        if !readOnly {
            try? execute("PRAGMA journal_mode=WAL;")
            try? execute("PRAGMA foreign_keys=ON;")
        }
    }

    deinit {
        if let db { sqlite3_close(db) }
    }

    public func execute(_ sql: String) throws {
        var err: UnsafeMutablePointer<CChar>?
        let rc = sqlite3_exec(db, sql, nil, nil, &err)
        if rc != SQLITE_OK {
            let msg = err.map { String(cString: $0) } ?? String(cString: sqlite3_errmsg(db))
            sqlite3_free(err)
            throw SQLiteError.stepFailed(msg)
        }
    }

    public func transaction(_ body: () throws -> Void) throws {
        try execute("BEGIN IMMEDIATE TRANSACTION;")
        do {
            try body()
            try execute("COMMIT;")
        } catch {
            try? execute("ROLLBACK;")
            throw error
        }
    }

    public func run(_ sql: String, bindings: [SQLiteValue] = []) throws {
        let stmt = try prepare(sql, bindings: bindings)
        defer { sqlite3_finalize(stmt) }
        let rc = sqlite3_step(stmt)
        if rc != SQLITE_DONE && rc != SQLITE_ROW {
            throw SQLiteError.stepFailed(String(cString: sqlite3_errmsg(db)))
        }
    }

    public func query(_ sql: String, bindings: [SQLiteValue] = []) throws -> [[String: SQLiteValue]] {
        let stmt = try prepare(sql, bindings: bindings)
        defer { sqlite3_finalize(stmt) }
        var rows: [[String: SQLiteValue]] = []
        let colCount = sqlite3_column_count(stmt)
        while true {
            let rc = sqlite3_step(stmt)
            if rc == SQLITE_DONE { break }
            if rc != SQLITE_ROW {
                throw SQLiteError.stepFailed(String(cString: sqlite3_errmsg(db)))
            }
            var row: [String: SQLiteValue] = [:]
            for i in 0..<colCount {
                let name = String(cString: sqlite3_column_name(stmt, i))
                switch sqlite3_column_type(stmt, i) {
                case SQLITE_INTEGER:
                    row[name] = .int(sqlite3_column_int64(stmt, i))
                case SQLITE_FLOAT:
                    row[name] = .double(sqlite3_column_double(stmt, i))
                case SQLITE_TEXT:
                    if let c = sqlite3_column_text(stmt, i) {
                        row[name] = .text(String(cString: c))
                    } else {
                        row[name] = .null
                    }
                default:
                    row[name] = .null
                }
            }
            rows.append(row)
        }
        return rows
    }

    public func lastInsertRowID() -> Int64 {
        sqlite3_last_insert_rowid(db)
    }

    private func prepare(_ sql: String, bindings: [SQLiteValue]) throws -> OpaquePointer {
        var stmt: OpaquePointer?
        let rc = sqlite3_prepare_v2(db, sql, -1, &stmt, nil)
        guard rc == SQLITE_OK, let s = stmt else {
            throw SQLiteError.prepareFailed(String(cString: sqlite3_errmsg(db)))
        }
        for (idx, val) in bindings.enumerated() {
            let pos = Int32(idx + 1)
            switch val {
            case .int(let v):
                sqlite3_bind_int64(s, pos, v)
            case .double(let v):
                sqlite3_bind_double(s, pos, v)
            case .text(let v):
                let SQLITE_TRANSIENT = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
                sqlite3_bind_text(s, pos, v, -1, SQLITE_TRANSIENT)
            case .null:
                sqlite3_bind_null(s, pos)
            }
        }
        return s
    }
}

public enum SQLiteValue: Sendable {
    case int(Int64)
    case double(Double)
    case text(String)
    case null

    public var stringValue: String {
        switch self {
        case .text(let s): return s
        case .int(let i): return String(i)
        case .double(let d): return String(d)
        case .null: return ""
        }
    }

    public var intValue: Int {
        switch self {
        case .int(let i): return Int(i)
        case .double(let d): return Int(d)
        case .text(let s): return Int(s) ?? 0
        case .null: return 0
        }
    }

    public var int64Value: Int64 {
        switch self {
        case .int(let i): return i
        case .double(let d): return Int64(d)
        case .text(let s): return Int64(s) ?? 0
        case .null: return 0
        }
    }

    public var doubleValue: Double {
        switch self {
        case .double(let d): return d
        case .int(let i): return Double(i)
        case .text(let s): return Double(s) ?? 0
        case .null: return 0
        }
    }

    public var isNull: Bool {
        if case .null = self { return true }
        return false
    }
}
