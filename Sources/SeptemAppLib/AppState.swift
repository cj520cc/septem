import AppKit
import Foundation
import SeptemCore
import SeptemDesign
import SwiftUI

public enum AppRoute: Equatable, Hashable {
    case home
    case report
    case review
    case wrongAnswers
    case projects
    case settings
    case subjectCenter(SubjectID)
    case knowledgeGraph(SubjectID)
    case activity(kpId: String, mode: ActivityMode)
    case exam(subjectId: String, title: String, unitExamId: String? = nil)
}

public enum ActivityMode: String, CaseIterable, Hashable {
    case guide = "精讲"
    case lab = "实验"
    case practice = "练习"
}

@MainActor
public final class AppState: ObservableObject {
    public let content: ContentStore
    public let userStore: UserStore
    public let speech = SpeechService()

    @Published public var route: AppRoute = .home {
        didSet {
            if route != oldValue {
                speech.stopAllAndCleanup()
                if !isFocusMode {
                    isFullScreenFocus = false
                }
            }
        }
    }
    @Published public var isFullScreenFocus: Bool = false
    @Published public var showOnboarding: Bool = false
    @Published public var showSearchSheet: Bool = false
    @Published public var contentZoom: Double = 1.0
    @Published public var activeProfile: UserProfile
    @Published public var profiles: [UserProfile] = []
    @Published public var toastMessage: String?

    // Cached reactive snapshots from UserStore
    @Published public var masteryMap: [String: KPMastery] = [:]
    @Published public var reviewItems: [ReviewItem] = []
    @Published public var mistakes: [MistakeRecord] = []
    @Published public var attempts: [AttemptRecord] = []
    @Published public var sessions: [StudySession] = []
    @Published public var snapshots: [SnapshotMeta] = []
    @Published public var projectProgressMap: [String: ProjectProgress] = [:]
    @Published public var historyDictationMap: [String: HistoryDictationProgress] = [:]
    @Published public var recitationProgressMap: [String: RecitationProgressRecord] = [:]
    @Published public var recitationMistakes: [RecitationMistakeRecord] = []

    public var isFocusMode: Bool {
        switch route {
        case .activity, .exam: return true
        default: return false
        }
    }

    public var activeSubjectId: String {
        switch route {
        case .subjectCenter(let s), .knowledgeGraph(let s): return s.rawValue
        case .activity(let kpId, _): return content.knowledgePoint(id: kpId)?.subjectId ?? "physics"
        case .exam(let sid, _, _): return sid
        default: return "physics"
        }
    }

    public var dueReviewCount: Int {
        let now = Int64(Date().timeIntervalSince1970)
        return reviewItems.filter { $0.dueAt <= now && content.knowledgePoint(id: $0.kpId) != nil }.count
    }

    public var activeMistakeCount: Int {
        mistakes.filter { $0.masteredAt == nil && content.quizItem(id: $0.itemId) != nil }.count
    }

    public var totalHours: Double {
        let totalSec = sessions.reduce(0) { $0 + $1.durationSeconds }
        return Double(totalSec) / 3600.0
    }

    public var streakDays: Int {
        guard !sessions.isEmpty else { return 0 }
        let cal = Calendar.current
        let uniqueDays = Set(sessions.map { cal.startOfDay(for: Date(timeIntervalSince1970: TimeInterval($0.startedAt))) })
        return uniqueDays.count
    }

    public var accuracyPercent: Int? {
        guard !attempts.isEmpty else { return nil }
        let cor = attempts.filter(\.correct).count
        return Int((Double(cor) / Double(attempts.count) * 100.0).rounded())
    }

    public var accuracyText: String {
        accuracyPercent.map { "\($0)%" } ?? "暂无作答"
    }

    public init() {
        let loadedContent = try! ContentStore(verifyChecksum: true)
        let loadedStore = try! UserStore(content: loadedContent, seedDemoIfEmpty: false)
        self.content = loadedContent
        self.userStore = loadedStore
        let allProfiles = (try? loadedStore.listProfiles()) ?? []
        self.profiles = allProfiles
        self.activeProfile = allProfiles.first ?? UserProfile(id: "default", name: "默认档案", grade: "八年级", semester: "上学期", editions: [:], createdAt: 0)
        self.showOnboarding = loadedStore.getSetting(profileId: activeProfile.id, key: "onboardingCompleted") != "true"
        reloadUserData()
    }

    public func loadDemoData() {
        try? userStore.seedSampleProgress(profileId: activeProfile.id, content: content)
        reloadUserData()
        showToast("✓ 已载入体验演示数据")
    }

    public func reloadUserData() {
        let pid = activeProfile.id
        masteryMap = userStore.masteryMap(profileId: pid)
        reviewItems = userStore.reviewItems(profileId: pid)
        mistakes = userStore.listMistakes(profileId: pid)
        attempts = userStore.listAttempts(profileId: pid)
        sessions = userStore.listSessions(profileId: pid)
        snapshots = userStore.listSnapshots(profileId: pid)
        projectProgressMap = userStore.listProjectProgress(profileId: pid)
        historyDictationMap = userStore.historyDictationProgress(profileId: pid)
        recitationProgressMap = userStore.recitationProgress(profileId: pid)
        recitationMistakes = userStore.recitationMistakes(profileId: pid)
    }

    public func showToast(_ msg: String) {
        toastMessage = msg
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) { [weak self] in
            if self?.toastMessage == msg { self?.toastMessage = nil }
        }
    }

    public func subjectAverageMastery(_ subjectId: String) -> Double {
        let kps = content.knowledgePoints(forSubject: subjectId)
        guard !kps.isEmpty else { return 0 }
        let sum = kps.reduce(0.0) { $0 + Double(masteryMap[$1.id]?.level ?? 0) }
        return sum / Double(kps.count)
    }

    public func dueReviewCount(forSubject subjectId: String) -> Int {
        let now = Int64(Date().timeIntervalSince1970)
        let ids = Set(content.knowledgePoints(forSubject: subjectId).map(\.id))
        return reviewItems.filter { $0.dueAt <= now && ids.contains($0.kpId) }.count
    }

    public func currentEditionId(forSubject subjectId: String) -> String {
        activeProfile.editions[subjectId] ?? content.editions(forSubject: subjectId).first?.id ?? ""
    }

    public func setEdition(_ editionId: String, forSubject subjectId: String) {
        activeProfile.editions[subjectId] = editionId
        try? userStore.updateProfile(activeProfile)
        objectWillChange.send()
        showToast("已切换教材版本，学习记录保持不变")
    }

    public func completeOnboarding(grade: String, semester: String, editions: [String: String]) {
        activeProfile.grade = grade
        activeProfile.semester = semester
        activeProfile.editions = editions
        try? userStore.updateProfile(activeProfile)
        userStore.setSetting(profileId: activeProfile.id, key: "onboardingCompleted", value: "true")
        showOnboarding = false
        route = .home
    }

    public func recordAnswer(item: QuizItem, answer: String, context: String = "practice") -> Bool {
        let ok = (try? userStore.recordAttempt(profileId: activeProfile.id, item: item, selectedAnswer: answer, context: context)) ?? false
        reloadUserData()
        return ok
    }

    public func openSubject(_ subject: SubjectID) {
        route = .subjectCenter(subject)
    }

    public func openKP(_ kpId: String, mode: ActivityMode = .guide) {
        route = .activity(kpId: kpId, mode: mode)
    }

    public func exportFullBackupWithPanel() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "septem_backup.septembackup"
        panel.canCreateDirectories = true
        if panel.runModal() == .OK, let url = panel.url {
            do {
                let data = try userStore.exportBackupData(profileId: activeProfile.id, profileName: activeProfile.name, contentVersion: content.manifest.contentVersion, content: content)
                try data.write(to: url, options: .atomic)
                showToast("✓ 已导出全量备份")
            } catch {
                showToast("导出失败：\(error.localizedDescription)")
            }
        }
    }

    public func exportSubjectBackupWithPanel(subjectId: String) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "\(subjectId)_backup.json"
        if panel.runModal() == .OK, let url = panel.url {
            do {
                let data = try userStore.exportBackupData(profileId: activeProfile.id, profileName: activeProfile.name, contentVersion: content.manifest.contentVersion, content: content, subjectScope: subjectId)
                try data.write(to: url, options: .atomic)
                showToast("✓ 已导出单科备份")
            } catch {
                showToast("导出失败：\(error.localizedDescription)")
            }
        }
    }

    public func importBackupWithPanel() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        if panel.runModal() == .OK, let url = panel.url {
            do {
                let raw = try Data(contentsOf: url)
                _ = try userStore.importBackupData(raw, into: activeProfile.id, createPreSnapshot: true)
                reloadUserData()
                showToast("✓ 备份已校验并恢复")
            } catch {
                showToast(error.localizedDescription)
            }
        }
    }

    public func exportReportPDFWithPanel(periodLabel: String) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "Septem_学习报告.pdf"
        if panel.runModal() == .OK, let url = panel.url {
            let subjBars = SubjectID.allCases.map { s in
                (s.displayName, subjectAverageMastery(s.rawValue), SubjectColorSet.forSubject(s.rawValue).mainHex)
            }
            let weak = masteryMap.values.sorted { $0.level < $1.level }.prefix(6).compactMap { m -> (String, String, Int)? in
                guard let kp = content.knowledgePoint(id: m.kpId),
                      let sub = SubjectID(rawValue: kp.subjectId) else { return nil }
                return (sub.displayName, kp.title, m.level)
            }
            let reportData = ReportSummaryData(
                periodLabel: periodLabel,
                totalHours: totalHours,
                streakDays: streakDays,
                accuracyPercent: accuracyPercent ?? 0,
                completedTasks: attempts.count,
                subjectMastery: subjBars,
                weakPoints: weak
            )
            do {
                try ReportExporter.renderPDF(data: reportData, to: url)
                showToast("✓ PDF 学习报告已导出")
            } catch {
                showToast("PDF 导出失败：\(error.localizedDescription)")
            }
        }
    }

    public func revealDataInFinder() {
        NSWorkspace.shared.activateFileViewerSelecting([userStore.appSupportDir])
    }
}
