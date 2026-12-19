import Foundation

public struct SM2Result: Equatable, Sendable {
    public let repetitions: Int
    public let easeFactor: Double
    public let intervalDays: Int
    public let dueAt: Int64
    public let lapses: Int
}

/// Standard SuperMemo-2 spaced repetition scheduler (PRD 7.7).
public enum SM2Scheduler {
    public static let daySeconds: Int64 = 86_400

    public static func schedule(
        previous: ReviewItem?,
        kpId: String,
        quality rawQuality: Int,
        now: Int64 = Int64(Date().timeIntervalSince1970)
    ) -> ReviewItem {
        let q = min(max(rawQuality, 0), 5)
        let prevReps = previous?.repetitions ?? 0
        let prevEase = previous?.easeFactor ?? 2.5
        let prevInterval = previous?.intervalDays ?? 0
        let prevLapses = previous?.lapses ?? 0

        let newReps: Int
        let newInterval: Int
        let newLapses: Int

        if q >= 3 {
            switch prevReps {
            case 0: newInterval = 1
            case 1: newInterval = 6
            default: newInterval = max(1, Int((Double(max(prevInterval, 1)) * prevEase).rounded()))
            }
            newReps = prevReps + 1
            newLapses = prevLapses
        } else {
            newReps = 0
            newInterval = 1
            newLapses = prevLapses + 1
        }

        let dq = Double(5 - q)
        let updatedEase = max(1.3, prevEase + (0.1 - dq * (0.08 + dq * 0.02)))
        let due = now + Int64(newInterval) * daySeconds

        return ReviewItem(
            kpId: kpId,
            repetitions: newReps,
            easeFactor: updatedEase,
            intervalDays: newInterval,
            dueAt: due,
            lapses: newLapses
        )
    }

    public static func previewIntervalDays(previous: ReviewItem?, quality: Int) -> Int {
        schedule(previous: previous, kpId: previous?.kpId ?? "", quality: quality, now: 0).intervalDays
    }
}

/// Computes 0-5 mastery level and generates explainable daily recommendations.
public enum MasteryEngine {
    public static func computeLevel(
        weightedAccuracy: Double,
        reviewIntervalDays: Int,
        attempts: Int,
        hasCompletedExperiment: Bool = false
    ) -> Int {
        if attempts == 0 && !hasCompletedExperiment { return 0 }
        let acc = min(max(weightedAccuracy, 0), 1)
        if acc >= 0.90 && reviewIntervalDays >= 30 && hasCompletedExperiment { return 5 }
        if acc >= 0.90 && reviewIntervalDays >= 14 { return 4 }
        if acc >= 0.80 && reviewIntervalDays >= 1 { return 3 }
        if acc >= 0.60 { return 2 }
        return 1
    }

    public static func buildRecommendations(
        knowledgePoints: [KnowledgePoint],
        masteryMap: [String: KPMastery],
        reviewQueue: [ReviewItem],
        now: Int64 = Int64(Date().timeIntervalSince1970),
        limit: Int = 3
    ) -> [HomeTaskRecommendation] {
        let kpById = Dictionary(uniqueKeysWithValues: knowledgePoints.map { ($0.id, $0) })
        var recs: [HomeTaskRecommendation] = []
        var usedKPs = Set<String>()

        // 1. Due review items first
        for rev in reviewQueue.filter({ $0.dueAt <= now }).sorted(by: { $0.dueAt < $1.dueAt }) {
            guard recs.count < limit, let kp = kpById[rev.kpId], !usedKPs.contains(kp.id) else { continue }
            usedKPs.insert(kp.id)
            recs.append(
                HomeTaskRecommendation(
                    id: "rec.rev.\(kp.id)",
                    subjectId: kp.subjectId,
                    title: "\(kp.title) · 到期复习",
                    reason: "间隔复习今天到期",
                    estimatedMinutes: 8,
                    kpId: kp.id,
                    targetMode: "review"
                )
            )
        }

        // 2. Weak knowledge points (level 1...2)
        let weakKPs = masteryMap.values
            .filter { $0.level >= 1 && $0.level <= 2 && !usedKPs.contains($0.kpId) }
            .sorted { $0.score < $1.score }
        for m in weakKPs {
            guard recs.count < limit, let kp = kpById[m.kpId] else { continue }
            usedKPs.insert(kp.id)
            recs.append(
                HomeTaskRecommendation(
                    id: "rec.weak.\(kp.id)",
                    subjectId: kp.subjectId,
                    title: "\(kp.title) · 薄弱点",
                    reason: "最近练习正确率偏低",
                    estimatedMinutes: 12,
                    kpId: kp.id,
                    targetMode: "practice"
                )
            )
        }

        // 3. Next unlearned knowledge point
        for kp in knowledgePoints where !usedKPs.contains(kp.id) {
            guard recs.count < limit else { break }
            let lvl = masteryMap[kp.id]?.level ?? 0
            if lvl == 0 {
                usedKPs.insert(kp.id)
                recs.append(
                    HomeTaskRecommendation(
                        id: "rec.next.\(kp.id)",
                        subjectId: kp.subjectId,
                        title: kp.title,
                        reason: "当前单元的下一个活动",
                        estimatedMinutes: 15,
                        kpId: kp.id,
                        targetMode: "guide"
                    )
                )
            }
        }

        return recs
    }
}
