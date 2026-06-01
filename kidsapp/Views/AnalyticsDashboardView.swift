import SwiftUI
import Charts

struct AnalyticsDashboardView: View {
    let child: Child
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: AnalyticsViewModel?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if let moodData = viewModel?.weeklyMoodData {
                    ChartCard(title: "Mood Trend (last 7 days)") {
                        Chart(moodData) { item in
                            LineMark(x: .value("Day", item.date, unit: .day), y: .value("Mood", item.score))
                                .interpolationMethod(.catmullRom)
                                .foregroundStyle(.orange)
                        }
                        .chartYScale(domain: 0...1)
                        .frame(height: 180)
                    }
                }

                if let sleepData = viewModel?.weeklySleepData {
                    ChartCard(title: "Sleep Duration (hours)") {
                        Chart(sleepData) { item in
                            BarMark(x: .value("Day", item.date, unit: .day), y: .value("Hours", item.hours))
                                .foregroundStyle(.blue)
                        }
                        .frame(height: 180)
                    }
                }

                if let mealData = viewModel?.weeklyMealData {
                    ChartCard(title: "Meal Completion (0 = none, 1 = full)") {
                        Chart(mealData) { item in
                            BarMark(x: .value("Day", item.date, unit: .day), y: .value("Score", item.completion))
                                .foregroundStyle(.green)
                        }
                        .chartYScale(domain: 0...1)
                        .frame(height: 180)
                    }
                }
            }
            .padding()
        }
        .onAppear {
            viewModel = AnalyticsViewModel(child: child, modelContext: modelContext)
        }
    }
}

struct ChartCard<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text(title).font(.headline)
            content
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}
