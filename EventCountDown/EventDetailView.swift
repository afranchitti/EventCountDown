//
//  EventDetailView.swift
//  EventCountDown
//
//  Created by Anthony.Franchitti on 2026/03/10.
//

import SwiftUI

struct EventDetailView: View {
    let event: EventsModel
    let manager: EventsManager
    @State private var showEditEvent = false
    // Single conversion from hex String to Color
    private var eventColor: Color {
        Color(hex: event.textColor)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Hero banner
                ZStack(alignment: .bottomLeading) {
                    Rectangle()
                        .fill(eventColor.gradient)
                        .frame(height: 220)

                    VStack(alignment: .leading, spacing: 6) {
                        Label("Event", systemImage: "calendar.badge.clock")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(.white.opacity(0.15))
                            .clipShape(Capsule())

                        Text(event.title)
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                    }
                    .padding(24)
                }

                // Detail cards
                VStack(spacing: 16) {
                    DetailCard(
                        icon: "clock.fill",
                        iconColor: eventColor,
                        label: "Date Created",
                        value: event.createdDate.formatted(date: .long, time: .omitted)
                    )

                    DetailCard(
                        icon: "calendar",
                        iconColor: eventColor,
                        label: "Scheduled",
                        value: event.formattedDate
                    )

                    HStack(spacing: 16) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(eventColor.opacity(0.15))
                                .frame(width: 48, height: 48)
                            Image(systemName: "paintpalette.fill")
                                .foregroundColor(eventColor)
                                .font(.system(size: 20))
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Event Colour")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            RoundedRectangle(cornerRadius: 6)
                                .fill(eventColor)
                                .frame(width: 80, height: 20)
                        }

                        Spacer()
                    }
                    .padding(16)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)

                    NavigationLink(isActive: $showEditEvent) {
                        EventEditView( manager: manager, event: event)
                    } label: {
                        EmptyView()  // nvisible, triggered programmatically by toolbar button
                    }
                }
                .padding(20)
                .background(Color(.systemGroupedBackground))
            }
        }
        .ignoresSafeArea(edges: .top)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit", systemImage: "square.and.pencil") {
                    showEditEvent = true  // triggers NavigationLink above
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

// Reusable detail row card
struct DetailCard: View {
    let icon: String
    let iconColor: Color
    let label: String
    let value: String

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 48, height: 48)
                Image(systemName: icon)
                    .foregroundColor(iconColor)
                    .font(.system(size: 20))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }

            Spacer()
        }
        .padding(16)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

/*#Preview {
    EventDetailView(event: .eventOne)
}*/
