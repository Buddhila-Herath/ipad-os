import SwiftUI

struct QuickActionsView: View {
    let child: Child
    @State private var showAddEntry = false
    @State private var showIncident = false

    var body: some View {
        VStack(spacing: 20) {
            Text(child.name)
                .font(.title3.bold())
                .frame(maxWidth: .infinity, alignment: .leading)

            if !child.allergies.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Dietary Alerts")
                        .font(.headline)
                    ForEach(child.allergies, id: \.self) { allergy in
                        Label(allergy, systemImage: "exclamationmark.triangle.fill")
                            .font(.subheadline)
                            .foregroundColor(.red)
                    }
                }
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(12)
            }

            Text("Quick Actions")
                .font(.title2)
                .padding(.top)

            Button {
                showAddEntry = true
            } label: {
                Label("Add Diary Entry", systemImage: "plus.circle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .keyboardShortcut("d", modifiers: .command)

            Button {
                showIncident = true
            } label: {
                Label("Report Incident", systemImage: "exclamationmark.triangle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)

            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .top)
        .background(Color(.secondarySystemBackground).ignoresSafeArea())
        .sheet(isPresented: $showAddEntry) {
            AddEntryView(child: child)
        }
        .sheet(isPresented: $showIncident) {
            IncidentReportView(child: child)
        }
    }
}
