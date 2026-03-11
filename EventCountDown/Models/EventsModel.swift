//
//  EventsModel.swift
//  EventCountDown
//
//  Created by Anthony.Franchitti on 2026/03/10.
//

import Foundation
import SwiftUI
internal import Combine

func dateRelativeDateTimeFormatter(date: Date) -> String {
    let formatter = RelativeDateTimeFormatter()
    formatter.unitsStyle = .full
    return formatter.localizedString(for: date, relativeTo: .now)
}

struct EventsModel: Codable, Identifiable {
    var id = UUID()
    var title: String
    var date: Date
    let createdDate: Date
    var formattedDate: String
    var textColor: String
    
    init(id: UUID = UUID(), title: String, createdDate: Date, date: Date, formattedDate: String, textColor: String) {
        self.id = id
        self.title = title
        self.createdDate = createdDate
        self.date = date
        self.formattedDate = formattedDate
        self.textColor = textColor
    }
}

protocol Cache {
    func saveEvents(_ events: [EventsModel])
    func getEvents() -> [EventsModel]
}

final class JSONFileManagerCache: Cache {
    private let fileURL: URL
    
    init(filename: String = "events.json") {
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        ).first!
        self.fileURL = dir.appendingPathComponent(filename)
    }
    
    func saveEvents(_ events: [EventsModel]) {
        do {
            let jsonData = try JSONEncoder().encode(events)
            try jsonData.write(to: fileURL)
        } catch {
            print("⚠️  Failed to encode events: \(error)")
        }
    }
    
    func getEvents() -> [EventsModel] {
        guard FileManager.default.fileExists(atPath: fileURL.path),
              let data = try? Data(contentsOf: fileURL),
              let events = try? JSONDecoder().decode([EventsModel].self, from: data)
        else { return [] }
        return events
    }
}

final class EventsManager: ObservableObject {
    @Published var events: [EventsModel] = []
    private let cache: Cache
    
    init(cache: Cache = JSONFileManagerCache()) {
        self.cache = cache
        self.events = cache.getEvents()
    }
    
    func getEvents() -> [EventsModel] {
        return events
    }
    
    func addEvent(_ event: EventsModel) {
        events.append(event)       // append single event
        cache.saveEvents(events)   // persist to events.json
    }
    
    func editEvent(_ event: EventsModel) {
        if let index = events.firstIndex(where: { $0.id == event.id }) {  // find by id
            print ("Found event to edit: \(event)")
            events[index] = event
            cache.saveEvents(events)
        }
    }
    
    func saveEvents(_ events: [EventsModel]) {
        self.events = events
        cache.saveEvents(events)
    
    }
    
    func deleteEvent(_ event: EventsModel) {
        events.removeAll { $0.id == event.id }
        cache.saveEvents(events)
    }
}

/*extension EventsModel {
    
    static let all: [EventsModel] = [.eventOne, .eventTwo, .eventThree, .eventFour]
    
    static let eventOne = EventsModel(title: "Claude Event", date: Date().addingTimeInterval(-3600),
                                      formattedDate: dateRelativeDateTimeFormatter(date: Date().addingTimeInterval(-3600)),
                                      textColor: .blue)
    static let eventTwo = EventsModel(title: "OpenAI Event", date: Date().addingTimeInterval(-7200), formattedDate: dateRelativeDateTimeFormatter(date: Date().addingTimeInterval(-7200)), textColor: .red)
    static let eventThree = EventsModel(title: "Grok Event", date: Date().addingTimeInterval(-14400), formattedDate: dateRelativeDateTimeFormatter(date: Date().addingTimeInterval(-14400)), textColor: .green)
    static let eventFour = EventsModel(title: "Gemini Event", date: Date().addingTimeInterval(-28800), formattedDate: dateRelativeDateTimeFormatter(date: Date().addingTimeInterval(-28800)), textColor: .yellow)
}*/
