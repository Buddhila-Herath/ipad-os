import SwiftUI
import PencilKit
import SwiftData

struct IncidentReportView: View {
    let child: Child
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var timestamp = Date()
    @State private var details = ""
    @State private var actionTaken = ""
    @State private var witnesses = ""
    @State private var canvasView = PKCanvasView()
    @State private var showAlert = false
    @State private var alertMessage = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Incident Details") {
                    DatePicker("Date & Time", selection: $timestamp)
                    TextField("Description", text: $details, axis: .vertical)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.primary)
                        .tint(.orange)
                        .lineLimit(2...5)
                    TextField("Action Taken", text: $actionTaken, axis: .vertical)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.primary)
                        .tint(.orange)
                        .lineLimit(2...5)
                    TextField("Witnesses", text: $witnesses)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.primary)
                        .tint(.orange)
                }

                Section("Body Map (draw with Apple Pencil)") {
                    DrawingCanvas(canvasView: $canvasView)
                        .frame(height: 300)
                        .border(Color.gray.opacity(0.3))
                }
            }
            .navigationTitle("Report Incident")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { saveIncident() } }
            }
            .alert("Cannot Save", isPresented: $showAlert) {
                Button("OK") { }
            } message: {
                Text(alertMessage)
            }
        }
    }

    private func saveIncident() {
        guard !details.trimmingCharacters(in: .whitespaces).isEmpty else {
            alertMessage = "Please enter an incident description."
            showAlert = true
            return
        }
        guard !actionTaken.trimmingCharacters(in: .whitespaces).isEmpty else {
            alertMessage = "Please enter the action taken."
            showAlert = true
            return
        }

        let drawingData = canvasView.drawing.dataRepresentation()
        let incident = IncidentReport(timestamp: timestamp, details: details, actionTaken: actionTaken, witnesses: witnesses)
        incident.bodyMapDrawingData = drawingData
        incident.child = child
        modelContext.insert(incident)
        try? modelContext.save()
        dismiss()
    }
}
