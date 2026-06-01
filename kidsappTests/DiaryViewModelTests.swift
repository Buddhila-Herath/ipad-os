import XCTest
import SwiftData
@testable import kidsapp

@MainActor
final class DiaryViewModelTests: XCTestCase {
    var container: ModelContainer!
    var context: ModelContext!
    var child: Child!
    var viewModel: DiaryViewModel!

    override func setUp() async throws {
        container = try MockModelContainer.create()
        context = container.mainContext
        child = Child(name: "Test", age: 2)
        context.insert(child)
        try context.save()
        viewModel = DiaryViewModel(modelContext: context, child: child)
    }

    override func tearDown() {
        container = nil
        context = nil
        child = nil
        viewModel = nil
    }

    func testAddValidMealEntry_IncreasesEntryCount() {
        let initialCount = viewModel.sortedEntries.count
        viewModel.addEntry(type: .meal, note: "Lunch", timestamp: Date(), food: "Pasta", portion: "Full")

        let newCount = viewModel.sortedEntries.count
        XCTAssertEqual(newCount, initialCount + 1, "Entry count should increase by 1")
    }

    func testRejectMealEntry_WhenFoodIsEmpty() {
        let initialCount = viewModel.sortedEntries.count
        viewModel.addEntry(type: .meal, note: "", timestamp: Date(), food: "", portion: "Full")

        let newCount = viewModel.sortedEntries.count
        XCTAssertEqual(newCount, initialCount, "Entry with empty food should not be added")
    }

    func testRejectSleepEntry_WhenEndTimeBeforeStart() {
        let start = Date()
        let end = start.addingTimeInterval(-3600)
        let initialCount = viewModel.sortedEntries.count
        viewModel.addEntry(type: .sleep, note: "", timestamp: Date(), startTime: start, endTime: end)

        let newCount = viewModel.sortedEntries.count
        XCTAssertEqual(newCount, initialCount, "Sleep with end before start should be rejected")
    }

    func testDeleteEntry_RemovesEntry() {
        viewModel.addEntry(type: .meal, note: "To delete", timestamp: Date(), food: "Rice", portion: "Full")
        guard let entryToDelete = viewModel.sortedEntries.first else {
            XCTFail("No entry to delete")
            return
        }
        let initialCount = viewModel.sortedEntries.count
        viewModel.deleteEntry(entryToDelete)

        let newCount = viewModel.sortedEntries.count
        XCTAssertEqual(newCount, initialCount - 1, "Entry should be removed")
    }

    func testCheckIn_WithValidDropOff_ReturnsNilAndCreatesRecord() {
        let error = viewModel.checkIn(dropOffPerson: "Sarah", time: Date())
        XCTAssertNil(error, "Check in should succeed")
        XCTAssertNotNil(viewModel.latestAttendance, "Attendance record should exist")
        XCTAssertTrue(viewModel.isCheckedIn, "Child should be checked in")
    }

    func testCheckIn_WithEmptyDropOff_ReturnsError() {
        let error = viewModel.checkIn(dropOffPerson: "", time: Date())
        XCTAssertNotNil(error, "Empty drop off person should return error")
    }

    func testCheckOut_AfterCheckIn_Succeeds() {
        _ = viewModel.checkIn(dropOffPerson: "Sarah", time: Date())
        let error = viewModel.checkOut(pickUpPerson: "John", time: Date())
        XCTAssertNil(error, "Check out should succeed after check in")
        XCTAssertFalse(viewModel.isCheckedIn, "Child should be checked out")
    }

    func testCheckOut_WithoutCheckIn_ReturnsError() {
        let error = viewModel.checkOut(pickUpPerson: "John", time: Date())
        XCTAssertNotNil(error, "Check out without check in should return error")
    }

    func testAddValidMilestone_ReturnsNil() {
        let error = viewModel.addMilestone(area: .communication, observation: "Says first word", nextSteps: "Encourage more", date: Date())
        XCTAssertNil(error, "Valid milestone should be added")
    }

    func testRejectMilestone_WhenObservationEmpty_ReturnsError() {
        let error = viewModel.addMilestone(area: .communication, observation: "", nextSteps: "Next step", date: Date())
        XCTAssertNotNil(error, "Empty observation should return error")
    }

    func testRejectMilestone_WhenNextStepsEmpty_ReturnsError() {
        let error = viewModel.addMilestone(area: .communication, observation: "Says word", nextSteps: "", date: Date())
        XCTAssertNotNil(error, "Empty next steps should return error")
    }

    func testAddValidIncident_ReturnsNil() {
        let error = viewModel.addIncidentReport(timestamp: Date(), details: "Fell during play", actionTaken: "Applied ice", witnesses: "Sarah")
        XCTAssertNil(error, "Valid incident should be added")
    }

    func testRejectIncident_WhenDetailsEmpty_ReturnsError() {
        let error = viewModel.addIncidentReport(timestamp: Date(), details: "", actionTaken: "Action", witnesses: "")
        XCTAssertNotNil(error, "Empty details should return error")
    }

    func testRejectIncident_WhenActionEmpty_ReturnsError() {
        let error = viewModel.addIncidentReport(timestamp: Date(), details: "Details", actionTaken: "", witnesses: "")
        XCTAssertNotNil(error, "Empty action taken should return error")
    }
}
