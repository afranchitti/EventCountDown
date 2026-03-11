//
//  ContentView.swift
//  EventCountDown
//
//  Created by Anthony.Franchitti on 2026/03/10.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationSplitView {
                EventsRowView()
               } detail: {
                   ContentUnavailableView(
                       "No Events Found",
                       systemImage: "exclamationmark.octagon"
                   )
                   .foregroundStyle(.secondary)
               }
    }
}

#Preview {
    ContentView()
}
