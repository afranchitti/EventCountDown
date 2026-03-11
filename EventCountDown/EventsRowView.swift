//
//  EventsView.swift
//  EventCountDown
//
//  Created by Anthony.Franchitti on 2026/03/10.
//

import SwiftUI

struct EventsRowView: View {
    @StateObject private var manager = EventsManager()
    @State private var showAddEvent = false
    @State private var events: [EventsModel] = []

    var body: some View {
        Group {
            if manager.events.isEmpty {
                ContentUnavailableView {
                    Label("No Events", systemImage: "calendar.badge.exclamationmark")
                } description: {
                    Text("Tap the button below to add your first event.")
                } actions: {
                    Button("Add Event", systemImage: "document.badge.plus") {
                        showAddEvent = true  // ← same state flag as toolbar button
                    }
                    .buttonStyle(.borderedProminent)
                    .labelStyle(.titleAndIcon)
                }
            } else {
                List(manager.events) { event in
                    NavigationLink {
                        EventDetailView(event: event, manager: manager)
                    } label: {
                        VStack(alignment: .leading) {
                            Text(event.title)
                                .foregroundColor(Color(hex: event.textColor))
                            Text(event.formattedDate)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(5)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            manager.deleteEvent(event)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .navigationTitle("Events")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !manager.events.isEmpty {
                ToolbarItem(placement: .primaryAction) {
                    Button("Add", systemImage: "document.badge.plus") {
                        showAddEvent = true
                    }
                }
            }
        }
        .navigationDestination(isPresented: $showAddEvent) {
            EventAddView(manager: manager)
        }
    }
}

#Preview {
    EventsRowView()
}
