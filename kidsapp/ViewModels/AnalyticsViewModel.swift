import Foundation
import SwiftData
import SwiftUI

@MainActor
@Observable
final class AnalyticsViewModel {
    private var modelContext: ModelContext
    private var child: Child
    var entries: [DiaryEntry] = []

    init(child: Child, modelContext: ModelContext) {
        self.child = child
        self.modelContext = modelContext
        fetchEntries()
    }

    func fetchEntries() {
    let descriptor = FetchDescriptor<DiaryEntry>(
        sortBy: [SortDescriptor(\.timestamp)]
    )

    let allEntries = (try? modelContext.fetch(descriptor)) ?? []

    entries = allEntries.filter {
        $0.child?.id == child.id
    }
}

    struct MoodData: Identifiable {
        let id = UUID()
        let date: Date
        let score: Double
    }

    var weeklyMoodData: [MoodData] {
        let calendar = Calendar.current
        let today = Date()
        var result: [MoodData] = []
        for dayOffset in 0...6 {
            let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) ?? today
            let start = calendar.startOfDay(for: date)
            let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start
            let moods = entries.filter { $0.type == .mood && $0.timestamp >= start && $0.timestamp < end }
            let avg = moods.map { entry -> Double in
                switch entry.moodState {
                case .happy: return 1.0
                case .unsettled: return 0.2
                case .poorly: return 0.0
                default: return 0.5
                }
            }.reduce(0, +) / Double(max(1, moods.count))
            result.append(MoodData(date: date, score: avg))
        }
        return result.reversed()
    }

    struct SleepData: Identifiable {
        let id = UUID()
        let date: Date
        let hours: Double
    }

    var weeklySleepData: [SleepData] {
        let calendar = Calendar.current
        let today = Date()
        var result: [SleepData] = []
        for dayOffset in 0...6 {
            let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) ?? today
            let start = calendar.startOfDay(for: date)
            let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start
            let sleeps = entries.filter { $0.type == .sleep && $0.timestamp >= start && $0.timestamp < end }
            let totalMinutes = sleeps.compactMap { entry -> Double? in
                guard let s = entry.startTime, let e = entry.endTime else { return nil }
                return e.timeIntervalSince(s) / 60
            }.reduce(0, +)
            result.append(SleepData(date: date, hours: totalMinutes / 60))
        }
        return result.reversed()
    }

    struct MealData: Identifiable {
        let id = UUID()
        let date: Date
        let completion: Double
    }

    var weeklyMealData: [MealData] {
        let calendar = Calendar.current
        let today = Date()
        var result: [MealData] = []
        for dayOffset in 0...6 {
            let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) ?? today
            let start = calendar.startOfDay(for: date)
            let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start
            let meals = entries.filter { $0.type == .meal && $0.timestamp >= start && $0.timestamp < end }
            let scores = meals.compactMap { entry -> Double? in
                guard let portion = entry.portion else { return nil }
                switch portion {
                case "Full": return 1.0
                case "Half": return 0.5
                case "Small": return 0.25
                case "None": return 0.0
                default: return 0.5
                }
            }
            let avg = scores.isEmpty ? 0.0 : scores.reduce(0, +) / Double(scores.count)
            result.append(MealData(date: date, completion: avg))
        }
        return result.reversed()
    }
}
