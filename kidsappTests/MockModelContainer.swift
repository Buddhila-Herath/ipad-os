import Foundation
import SwiftData
@testable import kidsapp

@MainActor
struct MockModelContainer {
    static func create() throws -> ModelContainer {
        let schema = Schema([
            Child.self,
            DiaryEntry.self,
            IncidentReport.self,
            MilestoneEntry.self,
            AttendanceRecord.self
        ])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: configuration)
    }

    static func createWithSampleData() throws -> (ModelContainer, Child) {
        let container = try create()
        let context = container.mainContext

        let child = Child(name: "Test Child", age: 3, allergies: ["Peanuts"], emergencyContact: "Mom", avatar: "👧")
        context.insert(child)

        let mealEntry = DiaryEntry(type: .meal, note: "Lunch", timestamp: Date(), food: "Pasta", portion: "Full")
        mealEntry.child = child
        context.insert(mealEntry)

        let sleepEntry = DiaryEntry(type: .sleep, note: "Nap", timestamp: Date(), startTime: Date().addingTimeInterval(-7200), endTime: Date())
        sleepEntry.child = child
        context.insert(sleepEntry)

        let moodEntry = DiaryEntry(type: .mood, note: "Happy", timestamp: Date(), moodState: .happy)
        moodEntry.child = child
        context.insert(moodEntry)

        try context.save()
        return (container, child)
    }
}
