import SeptemCore
import SeptemDesign
import SwiftUI

public struct MainShellView: View {
    @EnvironmentObject private var app: AppState

    public init() {}

    public var body: some View {
        ZStack(alignment: .bottom) {
            HStack(spacing: 0) {
                if !app.isFullScreenFocus {
                    if app.isFocusMode {
                        focusIconRail
                    } else {
                        fullSidebar
                    }
                    Divider().overlay(SeptemPalette.border)
                }

                ZStack {
                    SeptemPalette.paper.ignoresSafeArea()
                    routeContent
                        .scaleEffect(app.contentZoom, anchor: .topLeading)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .background(SeptemPalette.paper)

            if let toast = app.toastMessage {
                Text(toast)
                    .font(SeptemFonts.ui(13, weight: .medium))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16).padding(.vertical, 9)
                    .background(SeptemPalette.ink.opacity(0.92))
                    .clipShape(Capsule())
                    .padding(.bottom, 18)
                    .transition(.opacity)
            }
        }
        .preferredColorScheme(.light) // v4.0 spec: light paper theme only
        .sheet(isPresented: $app.showOnboarding) {
            OnboardingView()
                .environmentObject(app)
                .frame(width: 720, height: 540)
        }
        .sheet(isPresented: $app.showSearchSheet) {
            SearchSheetView()
                .environmentObject(app)
                .frame(width: 600, height: 460)
        }
    }

    // MARK: - 232pt Full Sidebar (matches home.html / PDF p.2)

    private var fullSidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                SeptemIconView(size: 32)
                Text("SEPTEM")
                    .font(SeptemFonts.ui(15, weight: .bold))
                    .tracking(1.6)
                    .foregroundStyle(SeptemPalette.ink)
            }
            .padding(.horizontal, 18)
            .padding(.top, 20)
            .padding(.bottom, 22)

            VStack(spacing: 2) {
                navRow("首页 · 今日学习", active: app.route == .home) { app.route = .home }
                navRow("学习记录", active: app.route == .report) { app.route = .report }
                navRow("今日复习", badge: app.dueReviewCount, active: app.route == .review) { app.route = .review }
                navRow("错题本", active: app.route == .wrongAnswers) { app.route = .wrongAnswers }
                navRow("跨学科项目", active: app.route == .projects) { app.route = .projects }
            }
            .padding(.horizontal, 10)

            SectionLabel("学科")
                .padding(.horizontal, 20)
                .padding(.top, 22)
                .padding(.bottom, 8)

            VStack(spacing: 2) {
                ForEach(SubjectID.allCases) { subj in
                    let colors = SubjectColorSet.forSubject(subj.rawValue)
                    let active = isSubjectActive(subj)
                    Button { app.openSubject(subj) } label: {
                        HStack(spacing: 10) {
                            Circle().fill(colors.main).frame(width: 10, height: 10)
                            Text(subj.displayName)
                                .font(SeptemFonts.ui(13.5, weight: active ? .semibold : .regular))
                                .foregroundStyle(SeptemPalette.ink)
                            Spacer()
                        }
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(active ? SeptemPalette.panel : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .shadow(color: active ? Color.black.opacity(0.06) : .clear, radius: 2, x: 0, y: 1)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10)

            Spacer()

            navRow("设置", active: app.route == .settings) { app.route = .settings }
                .padding(.horizontal, 10)
                .padding(.bottom, 16)
        }
        .frame(width: 232)
        .background(SeptemPalette.sidebar)
    }

    // MARK: - 72pt Focus Icon Rail (matches physics-lab.html / PDF p.3)

    private var focusIconRail: some View {
        VStack(spacing: 16) {
            Button { app.route = .home } label: {
                SeptemIconView(size: 32)
            }
            .buttonStyle(.plain)
            .help("返回首页")
            .padding(.top, 18)

            Divider().padding(.horizontal, 14)

            VStack(spacing: 10) {
                ForEach(SubjectID.allCases) { subj in
                    let colors = SubjectColorSet.forSubject(subj.rawValue)
                    let active = app.activeSubjectId == subj.rawValue
                    Button { app.openSubject(subj) } label: {
                        ZStack {
                            if active {
                                Circle().fill(colors.tint).frame(width: 30, height: 30)
                            }
                            Circle().fill(colors.main).frame(width: 10, height: 10)
                        }
                        .frame(width: 32, height: 32)
                    }
                    .buttonStyle(.plain)
                    .help(subj.displayName)
                }
            }
            Spacer()
        }
        .frame(width: 72)
        .background(SeptemPalette.sidebar)
    }

    private func navRow(_ title: String, badge: Int = 0, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(SeptemFonts.ui(13.5, weight: active ? .semibold : .regular))
                    .foregroundStyle(SeptemPalette.ink)
                Spacer()
                if badge > 0 {
                    Text("\(badge)")
                        .font(SeptemFonts.mono(11.5, weight: .semibold))
                        .foregroundStyle(SeptemPalette.muted)
                }
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(active ? SeptemPalette.panel : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .shadow(color: active ? Color.black.opacity(0.06) : .clear, radius: 2, x: 0, y: 1)
        }
        .buttonStyle(.plain)
    }

    private func isSubjectActive(_ subj: SubjectID) -> Bool {
        switch app.route {
        case .subjectCenter(let s), .knowledgeGraph(let s): return s == subj
        default: return false
        }
    }

    @ViewBuilder
    private var routeContent: some View {
        switch app.route {
        case .home:
            HomeView()
        case .report:
            ReportView()
        case .review:
            ReviewView()
        case .wrongAnswers:
            WrongAnswersView()
        case .projects:
            ProjectsView()
        case .settings:
            SettingsView()
        case .subjectCenter(let subj):
            SubjectCenterView(subject: subj)
        case .knowledgeGraph(let subj):
            KnowledgeGraphView(subject: subj)
        case .activity(let kpId, let mode):
            ActivityHostView(kpId: kpId, initialMode: mode)
                .id("\(kpId)-\(mode.rawValue)")
        case .exam(let sid, let title, let unitExamId):
            ExamView(subjectId: sid, title: title, unitExamId: unitExamId)
        }
    }
}
