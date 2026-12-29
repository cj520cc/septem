import AppKit
import Foundation
import SeptemCore
import SeptemDesign
import SeptemEngines
import SwiftUI

var passed = 0
var failed = 0

func expect(_ condition: @autoclosure () -> Bool, _ message: String) {
    if !condition() {
        fputs("FAIL: \(message)\n", stderr)
        failed += 1
    }
}

func runTest(_ name: String, _ body: () throws -> Void) {
    let before = failed
    do {
        try body()
    } catch {
        fputs("FAIL [\(name)]: threw \(error)\n", stderr)
        failed += 1
    }
    if failed == before {
        print("PASS: \(name)")
        passed += 1
    }
}

// 1. Content Pack Integrity & Counts
runTest("ContentPackIntegrityAndCounts") {
    let store = try ContentStore(verifyChecksum: true)
    expect(store.checksumVerified, "checksumVerified should be true")
    expect(store.subjects.count == 7, "expected 7 subjects, got \(store.subjects.count)")
    expect(store.manifest.stats["primaryVolumes"] == 33, "expected 33 primary volumes")
    expect(store.poems.count == 74, "expected 74 poems (60 base + 14 G8A), got \(store.poems.count)")
    expect(store.masterpieces.count == 13, "expected 13 masterpieces, got \(store.masterpieces.count)")
    expect(store.masterpieces.first?.id == "book.1" && store.masterpieces.first?.title == "《朝花夕拾》", "book.1 preserved")
    expect(store.masterpieces.last?.id == "book.13" && store.masterpieces.last?.title == "《红岩》", "book.13 is 《红岩》")
    expect(store.elements.count == 118, "expected 118 elements, got \(store.elements.count)")
    expect(store.equations.count == 20, "expected 20 equations, got \(store.equations.count)")
    expect(store.provinces.count == 34, "expected 34 provinces, got \(store.provinces.count)")
    expect(store.ipaGroups.flatMap(\.symbols).count == 48, "expected 48 IPA symbols")
    expect(store.projects.count == 9, "expected 9 interdisciplinary projects")
    expect(store.projects.contains { $0.id == "proj.rainwater" }, "expected proj.rainwater")
    expect(store.projects.contains { $0.id == "proj.soundproof_room" }, "expected proj.soundproof_room")
    expect(store.historicalSources.count == 7, "expected 7 historical sources, got \(store.historicalSources.count)")
    expect(store.grammarCards.count == 4, "expected 4 grammar cards")
    expect(!store.search(query: "凸透镜").isEmpty, "search for 凸透镜 should return results")
    expect(store.editionDiffNote(forKP: "math.kp.linear_graph", currentEditionId: "math.pep") != nil, "dual-edition diff note should exist")
}

// 2. SM-2 Scheduler & Mastery Engine
runTest("SM2SchedulerAndMastery") {
    let r1 = SM2Scheduler.schedule(previous: nil, kpId: "k1", quality: 4, now: 0)
    expect(r1.repetitions == 1 && r1.intervalDays == 1, "r1 should be rep=1, interval=1")

    let r2 = SM2Scheduler.schedule(previous: r1, kpId: "k1", quality: 4, now: 86_400)
    expect(r2.repetitions == 2 && r2.intervalDays == 6, "r2 should be rep=2, interval=6")

    let r3 = SM2Scheduler.schedule(previous: r2, kpId: "k1", quality: 5, now: 7 * 86_400)
    expect(r3.repetitions == 3 && r3.intervalDays > 6, "r3 should grow interval > 6")

    let fail = SM2Scheduler.schedule(previous: r3, kpId: "k1", quality: 1, now: 20 * 86_400)
    expect(fail.repetitions == 0 && fail.intervalDays == 1 && fail.lapses == 1, "lapse should reset")

    var low = r1
    for _ in 0..<10 { low = SM2Scheduler.schedule(previous: low, kpId: "k1", quality: 0, now: 0) }
    expect(low.easeFactor >= 1.3, "easeFactor floor must be >= 1.3")

    expect(MasteryEngine.computeLevel(weightedAccuracy: 0.95, reviewIntervalDays: 30, attempts: 10, hasCompletedExperiment: true) == 5, "mastery level 5")
    expect(MasteryEngine.computeLevel(weightedAccuracy: 0.92, reviewIntervalDays: 14, attempts: 10) == 4, "mastery level 4")
    expect(MasteryEngine.computeLevel(weightedAccuracy: 0.85, reviewIntervalDays: 2, attempts: 10) == 3, "mastery level 3")
    expect(MasteryEngine.computeLevel(weightedAccuracy: 0.65, reviewIntervalDays: 0, attempts: 5) == 2, "mastery level 2")
    expect(MasteryEngine.computeLevel(weightedAccuracy: 0.30, reviewIntervalDays: 0, attempts: 5) == 1, "mastery level 1")
    expect(MasteryEngine.computeLevel(weightedAccuracy: 0.0, reviewIntervalDays: 0, attempts: 0) == 0, "mastery level 0")

    let content = try ContentStore(verifyChecksum: true)
    let now: Int64 = 1_000_000
    let dueRev = ReviewItem(kpId: "phy.kp.density", repetitions: 1, easeFactor: 2.5, intervalDays: 1, dueAt: now - 10, lapses: 0)
    let weakM = KPMastery(kpId: "math.kp.linear_graph", level: 2, score: 0.5, attempts: 4, correct: 2, lastAt: now - 100, manualOverride: false)
    let recs = MasteryEngine.buildRecommendations(knowledgePoints: content.knowledgePoints, masteryMap: ["math.kp.linear_graph": weakM], reviewQueue: [dueRev], now: now, limit: 3)
    expect(recs.count == 3, "should return 3 recommendations")
    expect(recs[0].kpId == "phy.kp.density", "due review should come first")
    expect(recs[1].kpId == "math.kp.linear_graph", "weak KP should come second")
}

// 3. Persistence, Exam Checkpoint, Backup Roundtrip, Tamper Rejection & Snapshot Rollback
runTest("PersistenceBackupAndSnapshot") {
    let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("septem_selftest_\(UUID().uuidString)")
    defer { try? FileManager.default.removeItem(at: tmp) }

    let content = try ContentStore(verifyChecksum: true)
    let store = try UserStore(directory: tmp, content: content, seedDemoIfEmpty: false)
    guard let q = content.quizItem(id: "q.phy.de.1") else {
        expect(false, "missing q.phy.de.1")
        return
    }

    let ok = try store.recordAttempt(profileId: "default", item: q, selectedAnswer: "WRONG_SENTINEL")
    expect(!ok, "wrong answer should return false")
    expect(store.listMistakes(profileId: "default").count == 1, "mistake should be logged")

    // Exam checkpoint
    let exam = ExamSession(
        id: "exam.math", title: "测试卷", subjectId: "math",
        itemIds: ["q.math.1"], answers: ["q.math.1": "(0, -3)"], flaggedIds: ["q.math.1"],
        currentIndex: 0, remainingSeconds: 1200, submitted: false, score: 0, totalScore: 10,
        updatedAt: Int64(Date().timeIntervalSince1970)
    )
    try store.saveExamSession(profileId: "default", session: exam)
    let loadedExam = store.loadExamSession(profileId: "default", id: "exam.math")
    expect(loadedExam?.answers["q.math.1"] == "(0, -3)", "exam checkpoint should restore")

    // Export backup
    let exported = try store.exportBackupData(profileId: "default", profileName: "默认档案")

    // Tamper checksum
    var json = try JSONSerialization.jsonObject(with: exported) as! [String: Any]
    json["checksum"] = "sha256:0000000000000000"
    let tampered = try JSONSerialization.data(withJSONObject: json)
    var threw = false
    do {
        _ = try store.importBackupData(tampered, into: "default", createPreSnapshot: false)
    } catch {
        threw = true
    }
    expect(threw, "tampered backup must throw")
    expect(store.listMistakes(profileId: "default").count == 1, "data must stay intact after rejected import")

    // Snapshot & rollback
    let snap = try store.createSnapshot(profileId: "default", reason: "测试快照")
    try store.clearProfileData(profileId: "default")
    expect(store.listMistakes(profileId: "default").isEmpty, "data should be cleared")
    try store.rollback(to: snap, profileId: "default")
    expect(store.listMistakes(profileId: "default").count == 1, "rollback should restore mistake")

    // Full import roundtrip
    try store.clearProfileData(profileId: "default")
    _ = try store.importBackupData(exported, into: "default", createPreSnapshot: false)
    expect(store.listMistakes(profileId: "default").count == 1, "import roundtrip should restore mistake")
}

// 4. Local PDF Report Export
runTest("PDFReportExport") {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("septem_report_\(UUID().uuidString).pdf")
    defer { try? FileManager.default.removeItem(at: url) }
    let data = ReportSummaryData(
        periodLabel: "周报",
        totalHours: 6.5,
        streakDays: 12,
        accuracyPercent: 82,
        completedTasks: 17,
        subjectMastery: [("语文", 3.1, "#D98590"), ("数学", 2.8, "#6F94D9"), ("物理", 2.6, "#E39B66")],
        weakPoints: [("化学", "方程式配平", 1)]
    )
    try ReportExporter.renderPDF(data: data, to: url)
    let bytes = try Data(contentsOf: url)
    expect(bytes.count > 500, "PDF should be non-empty")
    expect(String(data: bytes.prefix(5), encoding: .ascii) == "%PDF-", "file should have PDF header")
}

// 5. Physics Invariants
runTest("PhysicsInvariants") {
    let r2f = PhysicsSolvers.convexLens(u: 20, f: 10)
    expect(abs((r2f.imageDistance ?? 0) - 20) < 1e-6, "u=2f -> v=2f")
    expect(abs((r2f.magnification ?? 0) - (-1)) < 1e-6, "u=2f -> m=-1")
    expect(r2f.isReal, "u=2f -> real image")

    expect(PhysicsSolvers.convexLens(u: 10, f: 10).imageDistance == nil, "u=f -> no image")

    let rVirt = PhysicsSolvers.convexLens(u: 5, f: 10)
    expect(!rVirt.isReal && (rVirt.magnification ?? 0) > 1.0, "u<f -> virtual upright magnified")

    let snell = PhysicsSolvers.snellRefraction(incidenceDeg: 60, n1: 1.0, n2: 1.333)
    expect(abs((snell.refractionDeg ?? 0) - 40.5) < 0.2, "Snell air->water i=60 -> r~40.5")
    expect(!snell.isTIR, "air->water cannot TIR")

    let tir = PhysicsSolvers.snellRefraction(incidenceDeg: 60, n1: 1.5, n2: 1.0)
    expect(tir.isTIR && tir.refractionDeg == nil, "glass->air i=60 -> TIR")

    expect(abs(PhysicsSolvers.liquidPressure(densityKgM3: 1000, depthM: 0.5) - 5000) < 1e-6, "p=rho*g*h")
    expect(abs(PhysicsSolvers.buoyancy(liquidDensity: 1000, displacedVolumeM3: 2e-4) - 2.0) < 1e-6, "F_b=rho*g*V")
    expect(abs(PhysicsSolvers.leverEffort(resistanceForce: 30, resistanceArm: 0.2, effortArm: 0.6) - 10.0) < 1e-6, "F1L1=F2L2")
    expect(abs(PhysicsSolvers.pulleyEfficiency(loadWeight: 60, ropeCount: 2, pullForce: 40) - 0.75) < 1e-6, "eta=G/(nF)")
    let c = PhysicsSolvers.ohmCircuit(voltage: 12, r1: 6, r2: 6, parallel: false)
    expect(abs(c.current - 1.0) < 1e-6 && abs(c.power - 12.0) < 1e-6, "Ohm series")
}

// 6. Math Invariants
runTest("MathInvariants") {
    let angles = MathSolvers.triangleAngles(a: (0, 0), b: (3, 0), c: (0, 4))
    expect(abs((angles.0 + angles.1 + angles.2) - 180.0) < 1e-6, "triangle angles sum 180")
    expect(abs(MathSolvers.pythagoreanHypotenuse(a: 6, b: 8) - 10.0) < 1e-6, "6-8-10 right triangle")
    let v = MathSolvers.quadraticVertex(a: 1, b: -2, c: 4)
    expect(abs((v?.h ?? 0) - 1.0) < 1e-6 && abs((v?.k ?? 0) - 3.0) < 1e-6, "quadratic vertex (1, 3)")
    expect(MathSolvers.quadraticRoots(a: 1, b: -3, c: 2) == [1.0, 2.0], "quadratic roots [1, 2]")
}

// 7. Chemistry Gaussian Elimination Balancer (ALL 20 equations)
runTest("ChemBalancerAll20Equations") {
    let store = try ContentStore(verifyChecksum: true)
    for eq in store.equations {
        guard let solved = ChemBalancer.solve(reactants: eq.reactants, products: eq.products) else {
            expect(false, "failed to solve \(eq.display)")
            continue
        }
        let check = ChemBalancer.checkBalance(reactants: eq.reactants, products: eq.products, coeffs: solved)
        expect(check.isBalanced, "not balanced: \(eq.display) -> \(solved)")
        expect(check.isMinimal, "not minimal integer: \(eq.display) -> \(solved)")
    }
}

// 8. Chinese Dictation LCS Diff & English Writing Analyzer
runTest("ChineseDiffAndEnglishAnalyzer") {
    let exact = ChineseDictationDiff.compare(expected: "不识庐山真面目，只缘身在此山中。", input: "不识庐山真面目只缘身在此山中")
    expect(abs(exact.accuracy - 1.0) < 1e-6, "exact match accuracy 1.0")
    let wrong = ChineseDictationDiff.compare(expected: "只缘身在此山中", input: "只因身在此山中")
    expect(wrong.accuracy < 1.0, "wrong char lowers accuracy")
    expect(wrong.tokens.contains { $0.kind == .wrong }, "wrong token detected")

    let analysis = EnglishWritingAnalyzer.analyze("First, I like reading. However, I also enjoy science. In conclusion, learning is fun.")
    expect(analysis.wordCount > 10, "word count > 10")
    expect(analysis.foundConnectors.contains("first") && analysis.foundConnectors.contains("however") && analysis.foundConnectors.contains("in conclusion"), "connectors detected")
}

// 9. v6.0 GeoSolvers & Rheostat Series Circuit
runTest("GeoSolversAndRheostatCircuit") {
    let g1 = GeoSolvers.globeInfo(lat: 40, lon: 30)
    expect(g1.hemisphere == "北半球 · 东半球", "40N 30E hemisphere")
    expect(g1.latitudeBand == "中纬度（30°–60°）", "40N latitude band")
    expect(g1.climateZone == "北温带", "40N climate zone")

    let g2 = GeoSolvers.globeInfo(lat: -10, lon: -60)
    expect(g2.hemisphere == "南半球 · 西半球" && g2.climateZone == "热带", "10S 60W tropical")

    let g3 = GeoSolvers.globeInfo(lat: 70, lon: 0)
    expect(g3.climateZone == "北寒带", "70N arctic")

    let st = GeoSolvers.climateStats(temps: [-4, -1, 6, 14, 20, 25, 26, 25, 20, 13, 5, -2], rain: [3, 6, 10, 22, 34, 78, 185, 160, 48, 22, 8, 2])
    expect(abs(st.tempRange - 30) < 1e-6, "Beijing temp range 30")
    expect(st.annualRain > 500 && st.summerRainSharePct > 70, "Beijing monsoon rain share > 70%")

    let rain = GeoSolvers.rainwaterVolumeLiters(areaM2: 20, rainfallMm: 30)
    expect(abs(rain.m3 - 0.6) < 1e-6 && abs(rain.liters - 600.0) < 1e-6, "20m2 * 30mm = 0.6m3 = 600L")

    let cOpen = PhysicsSolvers.rheostatSeriesCircuit(voltage: 6, r1: 10, r2: 20, switchClosed: false)
    expect(cOpen.current == 0 && cOpen.p1 == 0, "open switch gives 0 current")

    let cClosed = PhysicsSolvers.rheostatSeriesCircuit(voltage: 6, r1: 10, r2: 20, switchClosed: true)
    expect(abs(cClosed.current - 0.20) < 1e-6, "I = 0.20A")
    expect(abs(cClosed.u1 - 2.0) < 1e-6 && abs(cClosed.u2 - 4.0) < 1e-6, "U1=2V U2=4V")
    expect(abs(cClosed.p1 - 0.40) < 1e-6, "P1 = 0.40W")
}

// 10. Issue #1 P0 Factual Fixes & Showcase Unit Gate
runTest("Issue1P0FixesAndShowcaseUnit") {
    let store = try ContentStore(verifyChecksum: true)

    // Chemistry electron shells & periods
    let elByZ = Dictionary(uniqueKeysWithValues: store.elements.map { ($0.z, $0) })
    expect(elByZ[19]?.shells == [2,8,8,1], "K shells must be [2,8,8,1]")
    expect(elByZ[20]?.shells == [2,8,8,2], "Ca shells must be [2,8,8,2]")
    expect(elByZ[26]?.shells == [2,8,14,2], "Fe shells must be [2,8,14,2]")
    expect(elByZ[29]?.shells == [2,8,18,1], "Cu shells must be [2,8,18,1]")
    expect(elByZ[92]?.period == 7, "U period must be 7")
    expect(store.elements.allSatisfy { (1...7).contains($0.period) && $0.shells.reduce(0, +) == $0.z }, "all 118 elements period 1..7 and shell sum == z")

    // Chinese curriculum & 出师表 fix
    let titles = Set(store.poems.map(\.title))
    expect(!titles.contains("静夜思") && !titles.contains("春夜喜雨"), "elementary poems removed")
    let chushi = store.poems.first { $0.title == "出师表" }
    expect(chushi?.lines.contains("亲贤臣") == true, "出师表 corrected to authentic text")

    // History year fix
    let printEv = store.historyEvents.first { $0.title == "活字印刷术发明" }
    expect(printEv?.year == 1041, "movable type year fixed to 1041")

    // English conditional grammar fix
    let grIf = store.grammarCards.first { $0.id == "gr.if" }
    expect(grIf?.examples.allSatisfy { $0.lowercased().contains("if ") } == true, "conditional examples must contain If")

    // Showcase unit: Physics G8 Vol.1 Ch.4 & Ch.5 (remapped cleanly per Issue #4)
    let ch4KPs = ["phy.kp.light_straight", "phy.kp.reflection", "phy.kp.plane_mirror", "phy.kp.refraction", "phy.kp.dispersion", "phy.kp.lens_basics", "phy.kp.lens_life", "phy.kp.lens", "phy.kp.eye_glasses", "phy.kp.telescope"]
    for kpId in ch4KPs {
        let qs = store.items(forKP: kpId)
        expect(qs.count >= 8, "\(kpId) must have >= 8 items (got \(qs.count))")
        let guide = store.studyResource(forKP: kpId)
        expect(guide != nil, "\(kpId) must have study guide")
        expect(guide?.payload.memoryTip != nil, "\(kpId) must have memoryTip")
        expect(store.flashcard(forKP: kpId) != nil, "\(kpId) must have flashcard")
    }

    // Unit exam scoping (replaced mixed exam.phy.g8u4 with clean Ch.4 & Ch.5 exams)
    let ch4LightKPs = Set(["phy.kp.light_straight", "phy.kp.reflection", "phy.kp.plane_mirror", "phy.kp.refraction", "phy.kp.dispersion"])
    let ch5LensKPs = Set(["phy.kp.lens_basics", "phy.kp.lens_life", "phy.kp.lens", "phy.kp.eye_glasses", "phy.kp.telescope"])
    let phyLightExam = store.unitExam(id: "exam.phy.g8u4_light")
    expect(phyLightExam != nil && (phyLightExam?.itemIds.count ?? 0) == 12, "exam.phy.g8u4_light should have 12 items")
    for qid in phyLightExam?.itemIds ?? [] {
        let kp = store.quizItem(id: qid)?.kpId ?? ""
        expect(ch4LightKPs.contains(kp), "exam.phy.g8u4_light item \(qid) belongs to Ch.4 (\(kp))")
    }
    let phyLensExam = store.unitExam(id: "exam.phy.g8u5_lens")
    expect(phyLensExam != nil && (phyLensExam?.itemIds.count ?? 0) == 12, "exam.phy.g8u5_lens should have 12 items")
    for qid in phyLensExam?.itemIds ?? [] {
        let kp = store.quizItem(id: qid)?.kpId ?? ""
        expect(ch5LensKPs.contains(kp), "exam.phy.g8u5_lens item \(qid) belongs to Ch.5 (\(kp))")
    }

    // Clean new UserStore starts with zero fake data
    let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("septem_clean_\(UUID().uuidString)")
    defer { try? FileManager.default.removeItem(at: tmp) }
    let cleanStore = try UserStore(directory: tmp, content: store)
    expect(cleanStore.masteryMap(profileId: "default").isEmpty, "new profile mastery must start empty")
    expect(cleanStore.listMistakes(profileId: "default").isEmpty, "new profile mistakes must start empty")
    expect(cleanStore.listSessions(profileId: "default").isEmpty, "new profile sessions must start empty")
}

// 11. Issues #3-#9 Complete Content Ingestion Gate
runTest("Issues3To9ContentIngestion") {
    let store = try ContentStore(verifyChecksum: true)
    expect(store.knowledgePoints.count >= 66, "expected >=66 active KPs, got \(store.knowledgePoints.count)")
    expect(store.items.count >= 360, "expected >=360 active items, got \(store.items.count)")
    expect(store.unitExams.count == 14, "expected 14 active unit exams, got \(store.unitExams.count)")

    let requiredUnits: Set<String> = [
        "phy.u.mech_motion", "phy.u.sound", "phy.u.phase_change", "phy.u.optics", "phy.u.lens_app", "phy.u.mass_density",
        "chi.u.redstar", "chi.u.hongyan"
    ]
    let actualUnits = Set(store.units.map(\.id))
    for uid in requiredUnits {
        expect(actualUnits.contains(uid), "missing unit \(uid)")
    }

    let requiredExams = [
        "exam.phy.g8u1_motion", "exam.phy.g8u2_sound", "exam.phy.g8u3_phase_change",
        "exam.phy.g8u4_light", "exam.phy.g8u5_lens", "exam.phy.g8u6",
        "exam.chi.g8_redstar", "exam.chi.hongyan", "exam.math.g8c19"
    ]
    for eid in requiredExams {
        guard let ex = store.unitExam(id: eid) else {
            expect(false, "missing exam \(eid)")
            continue
        }
        expect(ex.itemIds.count >= 8, "exam \(eid) should have >=8 items")
        for qid in ex.itemIds {
            guard let item = store.quizItem(id: qid),
                  let kp = store.knowledgePoint(id: item.kpId) else {
                expect(false, "exam \(eid) missing item/kp \(qid)")
                continue
            }
            expect(kp.subjectId == ex.subjectId, "exam \(eid) item \(qid) subject mismatch")
        }
    }

    // Issue #8 follow-up factual corrections present
    let figGuide = store.studyResource(forKP: "chi.kp.redstar_figures")
    let figText = (figGuide?.payload.keyPoints.joined(separator: " ") ?? "") + (figGuide?.payload.summary ?? "")
    expect(figText.contains("彭德怀") && figText.contains("棉衣") && figText.contains("92 天") && figText.contains("向季邦"), "Issue #8 factual corrections missing")

    // Zero raw LaTeX \text{ or duplicate pitfall prefixes across all 366+ items
    for q in store.items {
        expect(!q.stem.contains("\\text{"), "raw LaTeX in stem \(q.id)")
        expect(!q.pitfall.hasPrefix("易错：") && !q.pitfall.hasPrefix("最易错："), "duplicate pitfall prefix in \(q.id)")
    }
}

// 12. Visual Learning Engine Gate (14 pilot KPs across all 7 subjects, all 9 visual modes)
runTest("VisualLearningEngineTests") {
    let store = try ContentStore(verifyChecksum: true)
    expect(store.visualLessons.count >= 24, "expected >=24 visual lessons, got \(store.visualLessons.count)")

    let allKinds = Set(VisualKind.allCases)
    let foundKinds = Set(store.visualLessons.map(\.kind))
    expect(foundKinds == allKinds, "missing visual kinds: \(allKinds.subtracting(foundKinds))")

    let kpIds = Set(store.knowledgePoints.map(\.id))
    var kpsBySubject: [String: Set<String>] = [:]
    for lesson in store.visualLessons {
        expect(kpIds.contains(lesson.kpId), "visual lesson \(lesson.id) references missing KP \(lesson.kpId)")
        expect(!lesson.sourceNote.trimmingCharacters(in: .whitespaces).isEmpty, "visual lesson \(lesson.id) missing sourceNote")
        if let chk = lesson.check {
            expect(chk.options.contains(chk.answer), "visual lesson \(lesson.id) check answer not in options")
        }
        kpsBySubject[lesson.subjectId, default: []].insert(lesson.kpId)
    }

    for subj in SubjectID.allCases {
        let count = kpsBySubject[subj.rawValue]?.count ?? 0
        expect(count >= 2, "subject \(subj.rawValue) must have >=2 visual pilot KPs, got \(count)")
    }
    expect(store.hasVisualLessons(forKP: "phy.kp.lens"), "phy.kp.lens must have visual lessons")
    expect(store.visualLessons(forKP: "phy.kp.lens").count >= 4, "phy.kp.lens should have >=4 visual lessons")
}

// 13. Issue #10 Remediation: Option Balance, Difficulty Distribution, KP Coverage & Provenance
runTest("Issue10QuestionQualityAndOptionBalance") {
    let store = try ContentStore(verifyChecksum: true)
    let single4 = store.items.filter { $0.type == "single" && $0.options.count == 4 }
    expect(single4.count >= 400, "expected >=400 4-option single-choice items, got \(single4.count)")

    var slotCounts = [0, 0, 0, 0]
    for q in single4 {
        guard let idx = q.options.firstIndex(of: q.answer) else {
            expect(false, "answer missing from options in \(q.id)")
            continue
        }
        slotCounts[idx] += 1
    }
    let shares = slotCounts.map { Double($0) / Double(single4.count) }
    for (i, s) in shares.enumerated() {
        expect(s >= 0.20 && s <= 0.30, "option index \(i) share \(String(format: "%.3f", s)) outside 20%–30% (\(slotCounts))")
    }
    expect((shares.max() ?? 1) - (shares.min() ?? 0) <= 0.10, "option spread > 10pp (\(slotCounts))")

    let total = Double(store.items.count)
    let lv1Count = store.items.filter { $0.difficulty == 1 }.count
    let hiCount = store.items.filter { $0.difficulty >= 4 }.count
    expect(Double(hiCount) / total >= 0.15, "Lv.4–5 share too low: \(hiCount)/\(store.items.count)")
    expect(Double(lv1Count) / total <= 0.40, "Lv.1 share too high: \(lv1Count)/\(store.items.count)")

    for kp in store.knowledgePoints {
        let kpItems = store.items(forKP: kp.id)
        expect(kpItems.count >= 2, "KP \(kp.id) has fewer than 2 items (\(kpItems.count))")
        expect(kpItems.contains { $0.difficulty >= 4 }, "KP \(kp.id) missing Lv.4–5 item")
    }

    let realAdapted = store.items.filter(\.isRealExamAdapted)
    expect(realAdapted.count >= 25, "expected >=25 real exam adapted items, got \(realAdapted.count)")
    expect(realAdapted.allSatisfy { (2020...2025).contains($0.year) }, "all real exam adapted items must have year 2020..2025")
    expect(store.items.allSatisfy { !$0.region.isEmpty && !$0.examType.isEmpty && !$0.sourceExam.isEmpty }, "all items must carry provenance fields")
    expect(store.items.allSatisfy { $0.year != 2026 }, "placeholder year 2026 must be eliminated")
    let distinctYears = Set(store.items.map(\.year))
    expect(distinctYears.count >= 4, "expected >=4 distinct years, got \(distinctYears)")

    // Fixed Hongyan answer keys & zero backslash artifacts
    expect(store.quizItem(id: "q.chi.hy.pl.1")?.answer == "甫志高", "q.chi.hy.pl.1 must be 甫志高")
    expect(store.quizItem(id: "q.chi.hy.pl.2")?.answer == "江姐（江雪琴）", "q.chi.hy.pl.2 must be 江姐（江雪琴）")
    expect(store.quizItem(id: "q.chi.hy.pl.8")?.answer.contains("脱离监禁") == true, "q.chi.hy.pl.8 must target the mistaken option")
    expect(store.items.allSatisfy { !$0.explanation.contains("\\") && !$0.stem.contains("\\") }, "no stray backslash artifacts")
}

// 14. Issue #11 Physics G8A Reorder, Reversible Archive & Visual Scene Registry
runTest("Issue11PhysicsG8AReorderArchiveAndVisualScenes") {
    let store = try ContentStore(verifyChecksum: true)
    let pepChapters = store.chapters(forEdition: "phy.pep")
    expect(pepChapters.map(\.id) == [
        "phy.pep.g8u0", "phy.pep.g8u1", "phy.pep.g8u2", "phy.pep.g8u3",
        "phy.pep.g8u4", "phy.pep.g8u5", "phy.pep.g8u6",
    ], "phy.pep chapters must be ordered 0..6, got \(pepChapters.map(\.id))")
    expect(pepChapters[4].kpIds == ["phy.kp.light_straight", "phy.kp.reflection", "phy.kp.plane_mirror", "phy.kp.refraction", "phy.kp.dispersion"], "Ch.4 kp order mismatch")
    expect(pepChapters[5].kpIds == ["phy.kp.lens_basics", "phy.kp.lens_life", "phy.kp.lens", "phy.kp.eye_glasses", "phy.kp.telescope"], "Ch.5 kp order mismatch")

    let phyKPs = store.knowledgePoints(forSubject: "physics")
    expect(phyKPs.count == 29, "expected 29 active G8A physics KPs, got \(phyKPs.count)")
    expect(phyKPs.first?.code == "WL-0.1" && phyKPs.last?.code == "WL-6.4", "physics KP codes must run WL-0.1..WL-6.4")
    expect(store.knowledgePoint(id: "phy.kp.lens")?.unitId == "phy.u.lens_app", "phy.kp.lens must belong to phy.u.lens_app")

    for archived in ["phy.kp.pressure", "phy.kp.buoyancy", "phy.kp.lever_pulley", "phy.kp.ohm_power"] {
        expect(store.archivedKPIds.contains(archived), "\(archived) must be archived")
        expect(store.knowledgePoint(id: archived) == nil, "\(archived) must not appear in active KPs")
    }
    expect(store.unitExam(id: "exam.phy.g8u4") == nil, "mixed exam.phy.g8u4 must be archived")
    expect(!store.experiments.contains { $0.id == "exp.phy.snell" }, "exp.phy.snell must be archived")

    // Zero silent fallback: every visual lesson scene ID must be registered
    for vl in store.visualLessons {
        if let sid = vl.payload.sceneId {
            expect(VisualSceneRegistry.annotatedScenes.contains(sid), "unregistered annotated scene \(sid) in \(vl.id)")
        }
        if let aid = vl.payload.animationSceneId {
            expect(VisualSceneRegistry.animationScenes.contains(aid), "unregistered animation scene \(aid) in \(vl.id)")
        }
        if let iid = vl.payload.interactive?.sceneId {
            expect(VisualSceneRegistry.interactiveScenes.contains(iid), "unregistered interactive scene \(iid) in \(vl.id)")
        }
    }
    // Strip high-school Gaussian formula from student-facing lens animation
    if let lensAnim = store.visualLessons.first(where: { $0.id == "vl.phy.lens.anim" }) {
        expect(!lensAnim.summary.contains("1/v") && !lensAnim.sourceNote.contains("高斯"), "no Gaussian formula in student-facing lens animation")
    }
    // Route check for all active physics KPs
    for kp in phyKPs {
        let route = PhysicsLabView.route(forKP: kp.id)
        expect(route.experimentId.hasPrefix("exp.phy."), "invalid lab route for \(kp.id)")
    }
}

// 15. Issue #13 History G8A Lessons 1-21 Dictation, Treaty Match & Persistence
runTest("Issue13HistoryG8ADictationAndGames") {
    let store = try ContentStore(verifyChecksum: true)
    let hisKPs = store.knowledgePoints(forSubject: "history").filter { $0.id.hasPrefix("his.kp.g8a.") }
    expect(hisKPs.count == 9, "expected 9 new G8A history KPs, got \(hisKPs.count)")
    let hisNewItems = store.items.filter { $0.id.hasPrefix("q.his.g8a.") }
    expect(hisNewItems.count == 54, "expected 54 new G8A history items, got \(hisNewItems.count)")
    let hisExams = store.unitExams(forSubject: "history")
    expect(hisExams.count == 4, "expected 4 history unit exams, got \(hisExams.count)")

    let modernEvents = store.historyEvents.filter { $0.era == "中国近代" }
    expect(modernEvents.count == 28, "expected 28 中国近代 events, got \(modernEvents.count)")
    expect(store.historyEvents.count == 41, "expected 41 total history events, got \(store.historyEvents.count)")

    let parsed = HistoryDictationParser.parse(resources: store.resources)
    expect(parsed.count == 17, "expected 17 parsed history dictation blocks, got \(parsed.count)")
    let qaTotal = parsed.reduce(0) { $0 + $1.qas.count }
    expect(qaTotal == 99, "expected 99 parsed Q&As, got \(qaTotal)")

    let treatyDiff = ChineseDictationDiff.compare(expected: "①《南京条约》", input: "南京条约")
    expect(abs(treatyDiff.accuracy - 1.0) < 1e-6, "ChineseDictationDiff must ignore book titles and ① markers (got \(treatyDiff.accuracy))")

    let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("septem_his_\(UUID().uuidString)")
    defer { try? FileManager.default.removeItem(at: tmp) }
    let ustore = try UserStore(directory: tmp, content: store, seedDemoIfEmpty: false)
    let rec = HistoryDictationProgress(lessonKey: "his.d.his.kp.g8a.opium.0", kpId: "his.kp.g8a.opium", bestAccuracy: 0.92, stars: 2, passedAt: 123456, attempts: 1)
    try ustore.saveHistoryDictationProgress(profileId: "default", record: rec)
    let loaded = ustore.historyDictationProgress(profileId: "default")
    expect(loaded["his.d.his.kp.g8a.opium.0"]?.bestAccuracy == 0.92, "history dictation progress must persist")
    let backup = try ustore.exportBackupData(profileId: "default", profileName: "test")
    try ustore.clearProfileData(profileId: "default")
    expect(ustore.historyDictationProgress(profileId: "default").isEmpty, "clear must remove history dictation progress")
    _ = try ustore.importBackupData(backup, into: "default", createPreSnapshot: false)
    expect(ustore.historyDictationProgress(profileId: "default")["his.d.his.kp.g8a.opium.0"]?.stars == 2, "backup roundtrip must restore history dictation progress")
}

// 16. Issue #12 Chinese G8A 20-Day Recitation Plan, 27 Verified Passages, Wordlists & Persistence
runTest("Issue12ChineseG8ARecitation20Days") {
    let store = try ContentStore(verifyChecksum: true)
    expect(store.recitationPassages.count == 27, "expected 27 recitation passages, got \(store.recitationPassages.count)")
    expect(store.recitationPassages.filter { $0.category == "poem" }.count == 18, "expected 18 poem/lyric passages")
    expect(store.recitationPassages.filter { $0.category == "prose" }.count == 9, "expected 9 classical prose passages")
    for p in store.recitationPassages {
        let allLines = p.segments.flatMap(\.lines)
        expect(!allLines.isEmpty, "passage \(p.id) has no lines")
        expect(allLines.allSatisfy { !$0.text.isEmpty && !$0.pinyin.isEmpty && !$0.translation.isEmpty }, "passage \(p.id) has empty text/pinyin/translation")
        if p.category == "prose" {
            expect(p.notes.count >= 6, "prose passage \(p.id) should have >=6 real notes, got \(p.notes.count)")
        }
    }

    // Verified textbook exact characters
    let byId = Dictionary(uniqueKeysWithValues: store.recitationPassages.map { ($0.id, $0) })
    expect(byId["rp.gui_sui_shou"]?.fullText().contains("腾蛇乘雾") == true, "《龟虽寿》 must use 腾蛇")
    expect(byId["rp.qian_tang_hu"]?.fullText().contains("绿杨阴里白沙堤") == true, "《钱塘湖春行》 must use 绿杨阴里白沙堤")
    expect(byId["rp.huang_he_lou"]?.fullText().contains("晴川历历汉阳树") == true, "《黄鹤楼》 must include 晴川历历汉阳树")
    expect(byId["rp.chi_bi"]?.fullText().contains("折戟沉沙铁未销") == true, "《赤壁》 must use 折戟沉沙铁未销")
    expect(byId["rp.xiang_jian_huan"]?.notes.contains { $0.term == "倩" && $0.pinyin.contains("qìng") } == true, "《相见欢》 倩 must be annotated qìng")

    // 20-day deduplicated plan with valid IDs
    expect(store.recitationPlan.count == 20, "expected 20 days, got \(store.recitationPlan.count)")
    expect(store.recitationPlan.first?.defaultDate == "2026-12-29" && store.recitationPlan.last?.defaultDate == "2027-01-17", "plan dates must run 2026-12-29..2027-01-17")
    for day in store.recitationPlan {
        for t in day.tasks {
            if let pid = t.passageId { expect(byId[pid] != nil, "day \(day.dayIndex) references missing passage \(pid)") }
            if let wl = t.wordlistRef { expect(wl == "wordlist_4_5", "unexpected wordlistRef \(wl)") }
        }
    }

    // 9 lessons / 137 words verified
    expect(store.recitationWordlists.count == 9, "expected 9 wordlist lessons, got \(store.recitationWordlists.count)")
    let totalWords = store.recitationWordlists.flatMap(\.words)
    expect(totalWords.count == 137, "expected 137 words, got \(totalWords.count)")
    expect(totalWords.allSatisfy { !$0.word.isEmpty && !$0.pinyin.isEmpty }, "all wordlist entries must have non-empty pinyin")

    // Stable poem IDs & in-place sync
    let p16 = store.poems.first { $0.id == "poem.16" }
    let p26 = store.poems.first { $0.id == "poem.26" }
    let p45 = store.poems.first { $0.id == "poem.45" }
    expect(p16?.title == "黄鹤楼" && p16?.lines.contains("晴川历历汉阳树") == true, "poem.16 must be repaired 黄鹤楼")
    expect(p26?.title == "赤壁" && p26?.lines.contains("折戟沉沙铁未销") == true, "poem.26 must be repaired 赤壁")
    expect(p45?.author == "范仲淹", "poem.45 范仲淹《渔家傲·秋思》 must remain untouched")
    expect(store.poems.contains { $0.id == "poem.61" && $0.title == "野望" }, "poem.61 must be 野望")
    expect(store.poems.contains { $0.id == "poem.74" && $0.title.contains("如梦令") }, "poem.74 must be 如梦令")

    // 《愚公移山》 4-segment scoping + multiline diff + 0-typo pass gate
    guard let yg = byId["rp.yu_gong_yi_shan"] else { expect(false, "missing rp.yu_gong_yi_shan"); return }
    expect(yg.totalSegments == 4 && yg.segments.count == 4, "《愚公移山》 must have 4 segments")
    let seg12Lines = yg.segments.filter { $0.index <= 2 }.flatMap(\.lines).map(\.text)
    let multilineInput = seg12Lines.joined(separator: "\n")
    let exactDiff = ChineseRecitationDiffEngine.compareLines(expectedLines: seg12Lines, input: multilineInput)
    expect(exactDiff.isExactPass && exactDiff.errorCount == 0, "seg 1-2 multiline dictation must pass with 0 errors, got \(exactDiff.errorCount)")
    let typoInput = multilineInput.replacingOccurrences(of: "始一反焉", with: "始一返焉")
    let typoDiff = ChineseRecitationDiffEngine.compareLines(expectedLines: seg12Lines, input: typoInput)
    expect(!typoDiff.isExactPass && typoDiff.errorCount == 1, "single typo (反->返) must fail 0-typo gate with errorCount=1, got \(typoDiff.errorCount)")

    // Persistence & backup roundtrip
    let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("septem_chi_\(UUID().uuidString)")
    defer { try? FileManager.default.removeItem(at: tmp) }
    let ustore = try UserStore(directory: tmp, content: store, seedDemoIfEmpty: false)
    let rec = RecitationProgressRecord(targetId: "rp.ye_wang", recitePassed: true, dictationPassed: true, bestDictationAccuracy: 1.0, stars: 3, checkinDayIndex: 1, passedAt: 1000, bookmarked: true)
    try ustore.saveRecitationProgress(profileId: "default", record: rec)
    try ustore.recordRecitationMistake(profileId: "default", passageId: "rp.ye_wang", expectedToken: "徙", contextText: "东皋薄暮望，徙倚欲何依。", wrongText: "徒")
    expect(ustore.recitationProgress(profileId: "default")["rp.ye_wang"]?.bookmarked == true, "recitation bookmark must persist")
    expect(ustore.recitationMistakes(profileId: "default").count == 1, "recitation mistake must persist")
    let backup = try ustore.exportBackupData(profileId: "default", profileName: "test")
    try ustore.clearProfileData(profileId: "default")
    expect(ustore.recitationProgress(profileId: "default").isEmpty && ustore.recitationMistakes(profileId: "default").isEmpty, "clear must wipe recitation tables")
    _ = try ustore.importBackupData(backup, into: "default", createPreSnapshot: false)
    expect(ustore.recitationProgress(profileId: "default")["rp.ye_wang"]?.dictationPassed == true, "backup roundtrip must restore recitation progress")
    expect(ustore.recitationMistakes(profileId: "default").first?.expectedToken == "徙", "backup roundtrip must restore recitation mistakes")
}

// Optional Retina screenshot exporter for docs/visual-learning/screenshots
@MainActor
func exportVisualScreenshots(to dirPath: String) throws {
    _ = NSApplication.shared
    let fm = FileManager.default
    let dirURL = URL(fileURLWithPath: dirPath)
    try fm.createDirectory(at: dirURL, withIntermediateDirectories: true)
    let store = try ContentStore(verifyChecksum: true)

    func savePNG<V: View>(_ view: V, fileName: String, width: CGFloat = 1120, height: CGFloat = 680) throws {
        let framed = view
            .padding(24)
            .frame(width: width, height: height, alignment: .topLeading)
            .background(SeptemPalette.paper)
            .environment(\.colorScheme, .light)
        let renderer = ImageRenderer(content: framed)
        renderer.scale = 2.0
        guard let nsImage = renderer.nsImage,
              let tiff = nsImage.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff),
              let png = rep.representation(using: .png, properties: [:]) else {
            throw NSError(domain: "SeptemScreenshot", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to render \(fileName)"])
        }
        let outURL = dirURL.appendingPathComponent(fileName)
        try png.write(to: outURL)
        print("RENDERED: \(fileName) (\(png.count) bytes)")
    }

    // 1. Before: text-only guide comparison card
    if let kp = store.knowledgePoint(id: "phy.kp.lens"), let res = store.studyResource(forKP: "phy.kp.lens") {
        let col = SubjectColorSet.forSubject("physics")
        let beforeView = PaperCard(padding: 28) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("升级前 · 纯文字阅读模式")
                        .font(SeptemFonts.ui(12, weight: .semibold))
                        .foregroundStyle(SeptemPalette.muted)
                        .padding(.horizontal, 10).padding(.vertical, 4)
                        .background(SeptemPalette.panel2).clipShape(Capsule())
                    Spacer()
                    Text(kp.code).font(SeptemFonts.mono(12)).foregroundStyle(SeptemPalette.muted)
                }
                Text(res.title).font(SeptemFonts.ui(24, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
                Text(res.payload.summary).font(SeptemFonts.ui(15)).lineSpacing(6).foregroundStyle(SeptemPalette.ink2)
                Text(res.payload.formula).font(SeptemFonts.mono(14.5, weight: .semibold)).foregroundStyle(col.deep)
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading).background(col.tint).clipShape(RoundedRectangle(cornerRadius: 10))
                ForEach(res.payload.keyPoints, id: \.self) { pt in
                    Text("• \(pt)").font(SeptemFonts.ui(14)).foregroundStyle(SeptemPalette.ink)
                }
                if let sec = res.payload.sections?.first {
                    Divider()
                    Text(sec.heading).font(SeptemFonts.ui(16, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
                    Text(sec.body).font(SeptemFonts.ui(14)).lineSpacing(6).foregroundStyle(SeptemPalette.ink2)
                }
                Spacer(minLength: 0)
            }
        }
        try savePNG(beforeView, fileName: "01_before_text_only.png", width: 1040, height: 640)
    }

    func renderLesson(id: String, fileName: String, height: CGFloat = 680) throws {
        guard let lesson = store.visualLessons.first(where: { $0.id == id }),
              let kp = store.knowledgePoint(id: lesson.kpId) else {
            throw NSError(domain: "SeptemScreenshot", code: 2, userInfo: [NSLocalizedDescriptionKey: "Missing lesson \(id)"])
        }
        let col = SubjectColorSet.forSubject(lesson.subjectId)
        let allForKP = store.visualLessons(forKP: kp.id)
        let idx = allForKP.firstIndex(where: { $0.id == id }) ?? 0
        let deck = VisualLearningDeckView(
            kp: kp,
            lessons: allForKP,
            resource: store.studyResource(forKP: kp.id),
            elements: store.elements,
            subjectColor: col,
            initialIndex: idx
        )
        try savePNG(deck, fileName: fileName, width: 1040, height: height)
    }

    try renderLesson(id: "vl.phy.lens.anim", fileName: "02_physics_lens_animated_visual.png", height: 830)
    try renderLesson(id: "vl.chem.bal.anim", fileName: "03_chem_particles_conservation.png", height: 830)
    try renderLesson(id: "vl.math.pyth.inter", fileName: "04_math_pythagoras_interactive.png", height: 800)
    try renderLesson(id: "vl.chi.poetry.scene", fileName: "05_chinese_lushan_annotated.png", height: 840)
    try renderLesson(id: "vl.eng.write.inter", fileName: "06_english_syntax_tree.png", height: 700)
    try renderLesson(id: "vl.his.ancient.concept", fileName: "07_history_qin_concept_map.png", height: 840)
    try renderLesson(id: "vl.geo.climate.anim", fileName: "08_geo_water_cycle_animated.png", height: 830)
}

@MainActor
func exportHistoryScreenshots(to dirPath: String) throws {
    _ = NSApplication.shared
    let dirURL = URL(fileURLWithPath: dirPath)
    try FileManager.default.createDirectory(at: dirURL, withIntermediateDirectories: true)
    let store = try ContentStore(verifyChecksum: true)
    let lessons = HistoryDictationParser.parse(resources: store.resources)
    let treaty = store.visualLessons.first(where: { $0.id == "vl.his.g8a.treaty_cmp" })
    let sampleProg: [String: HistoryDictationProgress] = Dictionary(uniqueKeysWithValues: lessons.prefix(5).map {
        ($0.id, HistoryDictationProgress(lessonKey: $0.id, kpId: $0.kpId, bestAccuracy: 0.94, stars: 3, passedAt: 1, attempts: 2))
    })

    func savePNG<V: View>(_ view: V, fileName: String, width: CGFloat = 1120, height: CGFloat = 700) throws {
        let framed = view.padding(24).frame(width: width, height: height, alignment: .topLeading)
            .background(SeptemPalette.paper).environment(\.colorScheme, .light)
        let renderer = ImageRenderer(content: framed)
        renderer.scale = 2.0
        guard let nsImage = renderer.nsImage, let tiff = nsImage.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff), let png = rep.representation(using: .png, properties: [:]) else {
            throw NSError(domain: "SeptemScreenshot", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed \(fileName)"])
        }
        try png.write(to: dirURL.appendingPathComponent(fileName))
        print("RENDERED: \(fileName) (\(png.count) bytes)")
    }

    try savePNG(HistoryDictationHubView(lessons: lessons, treatyLesson: treaty, progressMap: sampleProg, initialSubView: .lessons), fileName: "01_history_dictation.png", height: 690)
    try savePNG(HistoryDictationHubView(lessons: lessons, treatyLesson: treaty, progressMap: sampleProg, initialSubView: .treaties), fileName: "02_treaty_match.png", height: 640)
    try savePNG(HistoryStudioView(events: store.historyEvents, sources: store.historicalSources, dictationLessons: lessons, treatyLesson: treaty, dictationProgress: sampleProg, initialTab: .timeline), fileName: "03_timeline_puzzle.png", height: 640)
    try savePNG(HistoryDictationHubView(lessons: lessons, treatyLesson: treaty, progressMap: sampleProg, initialSubView: .passport), fileName: "04_history_passport.png", height: 620)
}

if let flagIdx = CommandLine.arguments.firstIndex(of: "--render-history-screenshots"),
   flagIdx + 1 < CommandLine.arguments.count {
    let targetDir = CommandLine.arguments[flagIdx + 1]
    try MainActor.assumeIsolated {
        try exportHistoryScreenshots(to: targetDir)
    }
}

if let flagIdx = CommandLine.arguments.firstIndex(of: "--render-screenshots"),
   flagIdx + 1 < CommandLine.arguments.count {
    let targetDir = CommandLine.arguments[flagIdx + 1]
    try MainActor.assumeIsolated {
        try exportVisualScreenshots(to: targetDir)
    }
}

print("\nSUMMARY: \(passed) passed, \(failed) failed")
exit(failed == 0 ? 0 : 1)
