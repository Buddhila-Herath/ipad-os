import SwiftUI
import SwiftData

struct MilestoneListView: View {
    let child: Child
    @Environment(\.modelContext) private var modelContext
    @State private var milestones: [MilestoneEntry] = []
    @State private var showAddSheet = false

    var body: some View {
        Group {
            if milestones.isEmpty {
                ContentUnavailableView(
                    "No Milestones Yet",
                    systemImage: "flag",
                    description: Text("Add a milestone to track your child's development.")
                )
            } else {
                let grouped = Dictionary(grouping: milestones, by: { $0.area })
                List {
                    ForEach(MilestoneArea.allCases, id: \.self) { area in
                        if let items = grouped[area], !items.isEmpty {
                            Section(area.rawValue) {
                                ForEach(items) { milestone in
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(milestone.observation)
                                            .font(.body)
                                        Text("Next: \(milestone.nextSteps)")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                        Text(milestone.date.formatted(date: .abbreviated, time: .omitted))
                                            .font(.caption2)
                                    }
                                    .padding(.vertical, 4)
                                }
                                .onDelete { offsets in
                                    deleteMilestones(in: items, at: offsets)
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Milestones")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showAddSheet = true
                } label: {
                    Image(systemName: "plus")
                }
                .keyboardShortcut("n", modifiers: .command)
            }
        }
        .sheet(isPresented: $showAddSheet) {
            AddMilestoneSheet { area, observation, nextSteps, date in
                let vm = DiaryViewModel(modelContext: modelContext, child: child)
                let result = vm.addMilestone(area: area, observation: observation, nextSteps: nextSteps, date: date)
                if result == nil {
                    fetchMilestones()
                    return true
                }
                return false
            }
        }
        .onAppear {
            fetchMilestones()
        }
    }

    // FIXED: No predicate needed - filter in memory
    private func fetchMilestones() {
        let descriptor = FetchDescriptor<MilestoneEntry>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        let allMilestones = (try? modelContext.fetch(descriptor)) ?? []
        milestones = allMilestones.filter { $0.child?.id == child.id }
    }

    private func deleteMilestones(in items: [MilestoneEntry], at offsets: IndexSet) {
        for index in offsets {
            let milestone = items[index]
            modelContext.delete(milestone)
        }
        try? modelContext.save()
        fetchMilestones()
    }
}