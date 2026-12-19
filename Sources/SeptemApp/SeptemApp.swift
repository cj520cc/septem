import AppKit
import SeptemAppLib
import SeptemCore
import SeptemDesign
import SwiftUI

final class SeptemAppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }
}

@main
struct SeptemApp: App {
    @NSApplicationDelegateAdaptor(SeptemAppDelegate.self) private var delegate
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup("SEPTEM") {
            MainShellView()
                .environmentObject(appState)
                .frame(minWidth: 1100, minHeight: 720)
        }
        .defaultSize(width: 1280, height: 800)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("导入备份…") { appState.importBackupWithPanel() }
                    .keyboardShortcut("i", modifiers: .command)
                Button("导出全量备份…") { appState.exportFullBackupWithPanel() }
                    .keyboardShortcut("e", modifiers: .command)
                Button("导出当前学科…") { appState.exportSubjectBackupWithPanel(subjectId: appState.activeSubjectId) }
                    .keyboardShortcut("e", modifiers: [.command, .shift])
                Button("导出学习报告 PDF…") { appState.exportReportPDFWithPanel(periodLabel: "周报") }
                    .keyboardShortcut("p", modifiers: [.command, .option])
                Divider()
                Button("在 Finder 中显示数据") { appState.revealDataInFinder() }
                    .keyboardShortcut("r", modifiers: [.command, .option])
            }
            CommandGroup(after: .toolbar) {
                Button("放大内容") { appState.contentZoom = min(1.3, appState.contentZoom + 0.1) }
                    .keyboardShortcut("+", modifiers: .command)
                Button("缩小内容") { appState.contentZoom = max(0.8, appState.contentZoom - 0.1) }
                    .keyboardShortcut("-", modifiers: .command)
                Button("实际大小") { appState.contentZoom = 1.0 }
                    .keyboardShortcut("0", modifiers: .command)
            }
            CommandMenu("学习") {
                Button("首页 · 今日学习") { appState.route = .home }
                    .keyboardShortcut("h", modifiers: [.command, .shift])
                Button("今日复习") { appState.route = .review }
                    .keyboardShortcut("r", modifiers: [.command, .shift])
                Button("错题本") { appState.route = .wrongAnswers }
                    .keyboardShortcut("m", modifiers: [.command, .shift])
                Button("全局搜索…") { appState.showSearchSheet = true }
                    .keyboardShortcut("f", modifiers: .command)
                Divider()
                ForEach(SubjectID.allCases) { subj in
                    Button(subj.displayName) { appState.openSubject(subj) }
                        .keyboardShortcut(KeyEquivalent(Character("\(subj.shortcutIndex)")), modifiers: .command)
                }
                Divider()
                Button("停止朗读") { appState.speech.stopAllAndCleanup() }
                    .keyboardShortcut("l", modifiers: [.command, .shift])
            }
        }
    }
}
