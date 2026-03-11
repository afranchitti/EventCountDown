//
//  EventAddView.swift
//  EventCountDown
//
//  Created by Anthony.Franchitti on 2026/03/10.
//
import Foundation
import SwiftUI

func editEvent(title: String, date: Date, color: Color) {
    print(title, date, color)
}

struct EventEditView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var manager: EventsManager
    
    let event: EventsModel
    @State private var title = ""
    @State private var date = Date()
    @State private var eventColors = Color(.sRGB, red: 0, green: 0, blue: 0)
    @State private var titleError: String? = nil
    @State private var showDeleteConfirmation = false

    private let maxTitleLength = 100

    let dateRange: ClosedRange<Date> = {
        let calendar = Calendar.current
        let startComponents = DateComponents(year: 2026, month: 3, day: 10)
        let endComponents = DateComponents(year: 2099, month: 12, day: 31, hour: 23, minute: 59, second: 59)
        return calendar.date(from: startComponents)!
            ...
            calendar.date(from: endComponents)!
    }()

    private func validateTitle() -> Bool {
        if title.trimmingCharacters(in: .whitespaces).isEmpty {
            titleError = "Title is required."
            return false
        }
        if title.count > maxTitleLength {
            titleError = "Title must be \(maxTitleLength) characters or less."
            return false
        }
        titleError = nil
        return true
    }
    
    

    var body: some View {
        Form {
            Section("Event Details") {

                // Title field pre-populated from event model
                TextField("Title", text: $title)
                    .foregroundColor(eventColors)
                    .onChange(of: title) {
                        if title.count > maxTitleLength {
                            title = String(title.prefix(maxTitleLength))
                        }
                        if titleError != nil { _ = validateTitle() }
                    }

                HStack {
                    if let error = titleError {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                    Spacer()
                    Text("\(title.count)/\(maxTitleLength)")
                        .font(.caption)
                        .foregroundColor(title.count >= maxTitleLength ? .red : .secondary)
                }

                DatePicker(
                    "Change Date",
                    selection: $date,
                    in: dateRange,
                    displayedComponents: [.date, .hourAndMinute]
                )

                ColorPicker("Edit Colour", selection: $eventColors)

                HStack {
                    // Edit saves the updated event
                    Button("Edit Event", systemImage: "square.and.pencil") {
                        if validateTitle() {
                            editEvent()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .labelStyle(.titleAndIcon)

                    Spacer()

                    // Delete prompts confirmation before deleting
                    Button("Delete Event", systemImage: "trash") {
                        showDeleteConfirmation = true  // no validation needed for delete
                    }
                    .buttonStyle(.borderedProminent)
                    .labelStyle(.titleAndIcon)
                    .tint(.red)
                    .confirmationDialog(
                        "Are you sure you want to delete \"\(event.title)\"?",
                        isPresented: $showDeleteConfirmation,
                        titleVisibility: .visible
                    ) {
                        Button("Delete", role: .destructive) {
                            deleteEvent(event)
                        }
                        Button("Cancel", role: .cancel) {}
                    }
                }
            }
        }
        // Pre-populate all fields from the received EventsModel
        .onAppear {
            title = event.title
            date = event.date
            eventColors = Color(hex: event.textColor)
        }
    }
    
    private func editEvent() {
        // Convert Color to hex String for storage
        let colorHex = UIColor(eventColors).toHexString()

        // Format date for display
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        let formattedDate = formatter.string(from: date)

        // Build the new EventsModel
        let editedEvent = EventsModel(
            id: event.id,
            title: title,
            createdDate: event.createdDate,
            date: date,
            formattedDate: formattedDate,
            textColor: colorHex
        )
        
        print("editEvent: \(editedEvent)")

        manager.editEvent(editedEvent)
        dismiss() // back to EventsRowView
    }
    
    private func deleteEvent(_ event: EventsModel) {
        manager.deleteEvent(event)
        dismiss() // back to EventsRowView
    }
}

/*#Preview {
    EventEditView(event: .eventOne)
}*/
