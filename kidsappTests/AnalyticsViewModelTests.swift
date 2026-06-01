import XCTest
import SwiftData
@testable import kidsapp

@MainActor
final class AnalyticsViewModelTests: XCTestCase {
    var container: ModelContainer!
    var context: ModelContext!
    var child: Child!

    override func setUp() async throws {
        container = try MockModelContainer.create()
        context = container.mainContext
        child = Child(name: "Test", age: 2)
        context.insert(child)
        try context.save()
    }

    override func tearDown() {
        container = nil
        context = nil
        child = nil
    }

    func testWeeklyMoodData_WithHappyMood_ReturnsOne() {
        let entry = DiaryEntry(type: .mood, note: "", timestamp: Date(), moodState: .happy)
        entry.child = child
        context.insert(entry)
        try? context.save()

        let vm = AnalyticsViewModel(child: child, modelContext: context)
        let data = vm.weeklyMoodData
        let lastScore = data.last?.score ?? 0
        XCTAssertEqual(lastScore, 1.0, accuracy: 0.01, "Happy mood -> 1.0")
    }

    func testWeeklyMoodData_WithUnsettledMood_ReturnsZeroPointTwo() {
        let entry = DiaryEntry(type: .mood, note: "", timestamp: Date(), moodState: .unsettled)
        entry.child = child
        context.insert(entry)
        try? context.save()

        let vm = AnalyticsViewModel(child: child, modelContext: context)
        let data = vm.weeklyMoodData
        let lastScore = data.last?.score ?? 0
        XCTAssertEqual(lastScore, 0.2, accuracy: 0.01, "Unsettled mood -> 0.2")
    }

    func testWeeklyMoodData_WithPoorlyMood_ReturnsZero() {
        let entry = DiaryEntry(type: .mood, note: "", timestamp: Date(), moodState: .poorly)
        entry.child = child
        context.insert(entry)
        try? context.save()

        let vm = AnalyticsViewModel(child: child, modelContext: context)
        let data = vm.weeklyMoodData
        let lastScore = data.last?.score ?? 1
        XCTAssertEqual(lastScore, 0.0, accuracy: 0.01, "Poorly mood -> 0.0")
    }

    func testWeeklySleepData_CalculatesHoursCorrectly() {
        let start = Date().addingTimeInterval(-7200)
        let end = Date()
        let entry = DiaryEntry(type: .sleep, note: "", timestamp: Date(), startTime: start, endTime: end)
        entry.child = child
        context.insert(entry)
        try? context.save()

        let vm = AnalyticsViewModel(child: child, modelContext: context)
        let data = vm.weeklySleepData
        let lastHours = data.last?.hours ?? 0
        XCTAssertEqual(lastHours, 2.0, accuracy: 0.01, "2 hour sleep -> 2.0 hours")
    }

    func testWeeklySleepData_NoSleepEntries_ReturnsZero() {
        let vm = AnalyticsViewModel(child: child, modelContext: context)
        let data = vm.weeklySleepData
        let lastHours = data.last?.hours ?? 1
        XCTAssertEqual(lastHours, 0.0, accuracy: 0.01, "No sleep entries -> 0.0")
    }

    func testWeeklyMealData_FullPortion_ReturnsOne() {
        let entry = DiaryEntry(type: .meal, note: "", timestamp: Date(), food: "Pasta", portion: "Full")
        entry.child = child
        context.insert(entry)
        try? context.save()

        let vm = AnalyticsViewModel(child: child, modelContext: context)
        let data = vm.weeklyMealData
        let lastCompletion = data.last?.completion ?? 0
        XCTAssertEqual(lastCompletion, 1.0, accuracy: 0.01, "Full portion -> 1.0")
    }

    func testWeeklyMealData_HalfPortion_ReturnsPointFive() {
        let entry = DiaryEntry(type: .meal, note: "", timestamp: Date(), food: "Pasta", portion: "Half")
        entry.child = child
        context.insert(entry)
        try? context.save()

        let vm = AnalyticsViewModel(child: child, modelContext: context)
        let data = vm.weeklyMealData
        let lastCompletion = data.last?.completion ?? 0
        XCTAssertEqual(lastCompletion, 0.5, accuracy: 0.01, "Half portion -> 0.5")
    }

    func testWeeklyMealData_SmallPortion_ReturnsPointTwoFive() {
        let entry = DiaryEntry(type: .meal, note: "", timestamp: Date(), food: "Pasta", portion: "Small")
        entry.child = child
        context.insert(entry)
        try? context.save()

        let vm = AnalyticsViewModel(child: child, modelContext: context)
        let data = vm.weeklyMealData
        let lastCompletion = data.last?.completion ?? 0
        XCTAssertEqual(lastCompletion, 0.25, accuracy: 0.01, "Small portion -> 0.25")
    }

    func testWeeklyMealData_NonePortion_ReturnsZero() {
        let entry = DiaryEntry(type: .meal, note: "", timestamp: Date(), food: "Pasta", portion: "None")
        entry.child = child
        context.insert(entry)
        try? context.save()

        let vm = AnalyticsViewModel(child: child, modelContext: context)
        let data = vm.weeklyMealData
        let lastCompletion = data.last?.completion ?? 1
        XCTAssertEqual(lastCompletion, 0.0, accuracy: 0.01, "None portion -> 0.0")
    }
}
