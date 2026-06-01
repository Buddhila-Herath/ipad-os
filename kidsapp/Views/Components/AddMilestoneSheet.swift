import SwiftUI

struct AddMilestoneSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var area: MilestoneArea = .communication
    @State private var observation = ""
    @State private var nextSteps = ""
    @State private var date = Date()

    let onSave: (MilestoneArea, String, String, Date) -> Bool

    var body: some View {
        NavigationStack {
            Form {
                Section("Milestone") {
                    Picker("Area", selection: $area) {
                        ForEach(MilestoneArea.allCases, id: \.self) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    TextField("Observation", text: $observation, axis: .vertical)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.primary)
                        .tint(.orange)
                        .lineLimit(2...5)
                    TextField("Next Steps", text: $nextSteps, axis: .vertical)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.primary)
                        .tint(.orange)
                        .lineLimit(2...5)
                }
            }
            .navigationTitle("Add Milestone")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if onSave(area, observation, nextSteps, date) {
                            dismiss()
                        }
                    }
                }
            }
        }
    }
}
