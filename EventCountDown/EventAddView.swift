//
//  EventAddView.swift
//  EventCountDown
//
//  Created by Anthony.Franchitti on 2026/03/10.
//
import Foundation
import SwiftUI

struct EventAddView: View {
    @Environment(\.dismiss) private var dismiss

    @ObservedObject var manager: EventsManager

    @State private var title = ""
    @State private var date = Date()
    @State private var eventColors = Color(.sRGB, red: 0, green: 0, blue: 0)
    @State private var titleError: String? = nil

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

    private func saveEvent() {
        // Convert Color to hex String for storage
        let colorHex = UIColor(eventColors).toHexString()

        // Format date for display
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        let formattedDate = formatter.string(from: date)

        // Build the new EventsModel
        let newEvent = EventsModel(
            title: title,
            createdDate: Date.now,
            date: date,
            formattedDate: formattedDate,
            textColor: colorHex
        )
        
        print("newEvent: \(newEvent)")

        manager.addEvent(newEvent)
        dismiss()   // navigate back
    }

    var body: some View {
        Form {
            Section("Event Details") {
                TextField(
                    "Title",
                    text: $title,
                    prompt: Text("Title")
                )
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
                    "Event Start",
                    selection: $date,
                    in: dateRange,
                    displayedComponents: [.date, .hourAndMinute]
                )

                ColorPicker("Event Colour", selection: $eventColors)

                HStack {
                    Button("Add Event", systemImage: "document.badge.plus") {
                        if validateTitle() {
                            saveEvent()  // save event
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .labelStyle(.titleAndIcon)

                    Spacer()

                    Button("Cancel", systemImage: "text.page.slash.rtl") {
                        dismiss()  // no validation, just dismiss back to list
                    }
                    .buttonStyle(.borderedProminent)
                    .labelStyle(.titleAndIcon)
                    .tint(.red)
                }
            }
        }
    }
}

/*#Preview {
    EventAddView()
}*/
