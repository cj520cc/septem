import SeptemCore
import SeptemDesign
import SwiftUI

// MARK: - SettingsView (matches samples/settings.html)

public struct SettingsView: View {
    @EnvironmentObject private var app: AppState
    @State private var tab: String = "数据与备份"
    @State private var autoSnapshot: Bool = true
    @State private var remindBackup: Bool = true
    @State private var showResetConfirm: Bool = false

    public init() {}

    public var body: some View {
        HStack(alignment: .top, spacing: 24) {
            VStack(alignment: .leading, spacing: 4) {
                Text("设置").font(SeptemFonts.ui(24, weight: .semibold)).padding(.bottom, 12)
                ForEach(["外观与显示", "学习与版本", "数据与备份", "内容包", "帮助与关于"], id: \.self) { t in
                    Button { tab = t } label: {
                        Text(t)
                            .font(SeptemFonts.ui(13.5, weight: tab == t ? .semibold : .regular))
                            .foregroundStyle(SeptemPalette.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(tab == t ? SeptemPalette.panel : Color.clear)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
            .frame(width: 190)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(tab).font(SeptemFonts.ui(22, weight: .semibold))
                    switch tab {
                    case "外观与显示":
                        PaperCard {
                            VStack(alignment: .leading, spacing: 14) {
                                Text("纸面浅色主题（Septem v4.0 设计规范）").font(SeptemFonts.ui(14, weight: .medium))
                                HStack {
                                    Text("内容缩放").font(SeptemFonts.ui(13.5))
                                    Spacer()
                                    Text("\(Int((app.contentZoom * 100).rounded()))%").font(SeptemFonts.mono(13))
                                    Slider(value: $app.contentZoom, in: 0.8...1.3, step: 0.1).frame(width: 180)
                                }
                            }
                        }
                    case "学习与版本":
                        PaperCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("当前档案：\(app.activeProfile.name)（\(app.activeProfile.grade)\(app.activeProfile.semester)）")
                                    .font(SeptemFonts.ui(14, weight: .medium))
                                Button("重新打开首次启动引导") { app.showOnboarding = true }
                                    .buttonStyle(PaperSecondaryButtonStyle())
                            }
                        }
                    case "数据与备份":
                        dataAndBackupPanel
                    case "内容包":
                        PaperCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("内置离线内容包：\(app.content.manifest.packId)").font(SeptemFonts.mono(13, weight: .semibold))
                                Text("内容版本：\(app.content.manifest.contentVersion)").font(SeptemFonts.mono(12.5))
                                Text("完整性校验：\(app.content.checksumVerified ? "✓ SHA-256 验证通过" : "未校验")")
                                    .font(SeptemFonts.ui(13, weight: .medium))
                                    .foregroundStyle(app.content.checksumVerified ? SeptemPalette.success : SeptemPalette.warning)
                                Text("SHA-256：\(app.content.manifest.sha256.prefix(24))…")
                                    .font(SeptemFonts.mono(11.5)).foregroundStyle(SeptemPalette.muted)
                            }
                        }
                    default:
                        PaperCard {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 12) {
                                    SeptemIconView(size: 48)
                                    VStack(alignment: .leading) {
                                        Text("SEPTEM").font(SeptemFonts.ui(18, weight: .bold)).tracking(1.4)
                                        Text("Studium Septem Disciplinarum").font(SeptemFonts.latin(13)).foregroundStyle(SeptemPalette.muted)
                                        Text("Bundle ID: com.veritas.septem · v1.0.0").font(SeptemFonts.mono(11.5)).foregroundStyle(SeptemPalette.muted)
                                    }
                                }
                                Divider()
                                Text("快捷键：⌘1–⌘7 切换七科 · ⌘⇧H 首页 · ⌘⇧R 今日复习 · ⌘⇧M 错题本 · ⌘F 搜索 · ⌘, 设置")
                                    .font(SeptemFonts.mono(12)).foregroundStyle(SeptemPalette.ink2)
                                Text("隐私说明：所有学习数据只保存在这台 Mac 上。Septem 运行时不联网，不需要账号，无遥测与广告。")
                                    .font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.muted)
                            }
                        }
                    }
                }
            }
        }
        .padding(36)
        .confirmationDialog("确定要清除这台 Mac 上的全部学习记录吗？清除前会自动保存一份快照。", isPresented: $showResetConfirm) {
            Button("清除全部数据", role: .destructive) {
                try? app.userStore.clearProfileData(profileId: app.activeProfile.id)
                app.reloadUserData()
                app.showToast("已清除学习数据（已留存自动快照）")
            }
            Button("取消", role: .cancel) {}
        }
    }

    private var dataAndBackupPanel: some View {
        VStack(alignment: .leading, spacing: 16) {
            PaperCard {
                VStack(alignment: .leading, spacing: 12) {
                    SectionLabel("自动快照")
                    Toggle("退出时自动保存快照", isOn: $autoSnapshot).font(SeptemFonts.ui(13.5))
                    Toggle("超过 7 天未备份时提醒", isOn: $remindBackup).font(SeptemFonts.ui(13.5))
                    Divider()
                    ForEach(app.snapshots.prefix(5)) { snap in
                        let dt = Date(timeIntervalSince1970: TimeInterval(snap.createdAt))
                        let df = DateFormatter()
                        let _ = { df.dateFormat = "yyyy-MM-dd HH:mm" }()
                        HStack {
                            Text(df.string(from: dt)).font(SeptemFonts.mono(12.5))
                            Text(snap.reason).font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.muted)
                            Spacer()
                            Text(String(format: "%.1f KB", Double(snap.byteSize) / 1024.0)).font(SeptemFonts.mono(12)).foregroundStyle(SeptemPalette.muted)
                            Button("回滚到此版本") {
                                try? app.userStore.rollback(to: snap, profileId: app.activeProfile.id)
                                app.reloadUserData()
                                app.showToast("✓ 已回滚到快照")
                            }.buttonStyle(PaperSecondaryButtonStyle(compact: true))
                        }
                    }
                    HStack {
                        Button("立即创建快照") {
                            _ = try? app.userStore.createSnapshot(profileId: app.activeProfile.id, reason: "手动")
                            app.reloadUserData()
                            app.showToast("✓ 已创建快照")
                        }.buttonStyle(PaperSecondaryButtonStyle(compact: true))
                    }
                }
            }

            PaperCard {
                VStack(alignment: .leading, spacing: 12) {
                    SectionLabel("手动备份")
                    Text("备份文件为 .septembackup（JSON + SHA-256 校验和），包含进度、错题、复习队列和设置。")
                        .font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.muted)
                    HStack(spacing: 10) {
                        Button("导出全部数据") { app.exportFullBackupWithPanel() }
                            .buttonStyle(SubjectPrimaryButtonStyle(subject: .forSubject("physics")))
                        Button("导入备份…") { app.importBackupWithPanel() }
                            .buttonStyle(PaperSecondaryButtonStyle())
                        Button("在 Finder 中显示") { app.revealDataInFinder() }
                            .buttonStyle(PaperSecondaryButtonStyle())
                        Button("载入演示数据（体验）") { app.loadDemoData() }
                            .buttonStyle(PaperSecondaryButtonStyle())
                    }
                }
            }

            PaperCard(borderColor: SeptemPalette.error.opacity(0.35)) {
                VStack(alignment: .leading, spacing: 10) {
                    SectionLabel("清除数据")
                    Text("删除这台 Mac 上的全部学习记录。需要二次确认。").font(SeptemFonts.ui(13)).foregroundStyle(SeptemPalette.muted)
                    Button("清除本机学习数据…") { showResetConfirm = true }
                        .buttonStyle(PaperSecondaryButtonStyle())
                        .foregroundStyle(SeptemPalette.error)
                }
            }
        }
    }
}

// MARK: - OnboardingView (matches samples/onboarding.html)

public struct OnboardingView: View {
    @EnvironmentObject private var app: AppState
    @State private var step: Int = 1
    @State private var grade: String = "八年级"
    @State private var semester: String = "上学期"
    @State private var editions: [String: String] = [
        "chinese": "chi.tongbian",
        "math": "math.pep",
        "english": "eng.fltrp",
        "history": "his.tongbian",
        "geo": "geo.xiang",
        "physics": "phy.pep",
        "chem": "chem.pep"
    ]

    public init() {}

    public var body: some View {
        VStack(spacing: 24) {
            SeptemIconView(size: 64, showShadow: true)
            VStack(spacing: 4) {
                Text("SEPTEM").font(SeptemFonts.ui(24, weight: .bold)).tracking(2.0)
                Text("Studium Septem Disciplinarum").font(SeptemFonts.latin(14)).foregroundStyle(SeptemPalette.muted)
                Text("七门学科，各有其光").font(SeptemFonts.ui(13.5)).foregroundStyle(SeptemPalette.ink2)
            }

            if step == 1 {
                VStack(spacing: 14) {
                    Text("你现在读几年级？").font(SeptemFonts.ui(16, weight: .semibold))
                    HStack(spacing: 10) {
                        ForEach(["七年级", "八年级", "九年级"], id: \.self) { g in
                            FilterCapsuleButton(title: g, isSelected: grade == g, subject: .forSubject("math")) { grade = g }
                        }
                    }
                    HStack(spacing: 10) {
                        ForEach(["上学期", "下学期"], id: \.self) { s in
                            FilterCapsuleButton(title: s, isSelected: semester == s, subject: .forSubject("math")) { semester = s }
                        }
                    }
                }
            } else {
                VStack(spacing: 10) {
                    Text("教材版本（可随时在设置里更改）").font(SeptemFonts.ui(15, weight: .semibold))
                    ForEach(SubjectID.allCases) { subj in
                        let eds = app.content.editions(forSubject: subj.rawValue)
                        HStack {
                            Text(subj.displayName).frame(width: 50, alignment: .leading)
                            Spacer()
                            ForEach(eds) { ed in
                                FilterCapsuleButton(title: ed.name, isSelected: editions[subj.rawValue] == ed.id, subject: .forSubject(subj.rawValue)) {
                                    editions[subj.rawValue] = ed.id
                                }
                            }
                        }
                        .frame(maxWidth: 380)
                    }
                }
            }

            Text("数据只保存在这台 Mac 上，不需要账号。")
                .font(SeptemFonts.ui(12)).foregroundStyle(SeptemPalette.muted)

            HStack(spacing: 12) {
                Button("跳过") { app.completeOnboarding(grade: grade, semester: semester, editions: editions) }
                    .buttonStyle(PaperSecondaryButtonStyle())
                if step == 1 {
                    Button("继续") { step = 2 }.buttonStyle(SubjectPrimaryButtonStyle(subject: .forSubject("physics")))
                } else {
                    Button("开始使用 Septem") { app.completeOnboarding(grade: grade, semester: semester, editions: editions) }
                        .buttonStyle(SubjectPrimaryButtonStyle(subject: .forSubject("physics")))
                }
            }
        }
        .padding(32)
        .background(SeptemPalette.paper)
    }
}

// MARK: - SearchSheetView (⌘F Cross-Subject Offline Search)

public struct SearchSheetView: View {
    @EnvironmentObject private var app: AppState
    @State private var query: String = ""

    public init() {}

    public var body: some View {
        let results = app.content.search(query: query)
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                TextField("搜索知识点、题目、古诗文、单词、历史事件、省份…", text: $query)
                    .textFieldStyle(.roundedBorder)
                Button("关闭") { app.showSearchSheet = false }.buttonStyle(PaperSecondaryButtonStyle(compact: true))
            }
            ScrollView {
                VStack(spacing: 6) {
                    ForEach(results) { r in
                        let col = SubjectColorSet.forSubject(r.subjectId)
                        Button {
                            app.showSearchSheet = false
                            app.openKP(r.targetId, mode: .guide)
                        } label: {
                            HStack(spacing: 10) {
                                SubjectCapsule(title: r.kind, subject: col)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(r.title).font(SeptemFonts.ui(13.5, weight: .semibold)).foregroundStyle(SeptemPalette.ink).lineLimit(1)
                                    Text(r.subtitle).font(SeptemFonts.ui(12)).foregroundStyle(SeptemPalette.muted).lineLimit(1)
                                }
                                Spacer()
                            }
                            .padding(10)
                            .background(SeptemPalette.panel)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(SeptemPalette.border, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    if !query.isEmpty && results.isEmpty {
                        Text("未找到匹配内容").font(SeptemFonts.ui(13.5)).foregroundStyle(SeptemPalette.muted).padding(.top, 30)
                    }
                }
            }
        }
        .padding(20)
        .background(SeptemPalette.paper)
    }
}
