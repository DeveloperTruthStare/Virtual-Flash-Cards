//
//  NightStandCards.swift
//  NightStandCards
//
//  Created by Miles  on 6/18/26.
//

import WidgetKit
import SwiftUI

struct StandbyProvider: TimelineProvider {
    func placeholder(in context: Context) -> StandbyEntry {
        StandbyEntry(date: Date())
    }
    
    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<StandbyEntry>) -> Void) {
        var entries: [StandbyEntry] = []
        
        let currentDate = Date()
        for hourOffset in 0..<5 {
            let entryDate = Calendar.current.date(byAdding: .minute, value: 2 * hourOffset, to: currentDate)!
            entries.append(StandbyEntry(date: entryDate))
        }
        
        let timeline = Timeline(entries: entries, policy: .atEnd)
        completion(timeline)
    }
        
    func getSnapshot(in context: Context, completion: @escaping (StandbyEntry) -> Void) {
        completion(StandbyEntry(date: Date()))
    }
}

struct StandbyCardsEntryView: View {
    let entry: StandbyEntry
    
    var body: some View {
        Text("Currently it is \(entry.date)")
    }
}

struct StandbyEntry: TimelineEntry {
    let date: Date
}

struct StandbyCards: Widget {
    let kind: String = "StandbyCards"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: StandbyProvider()) { entry in
            StandbyCardsEntryView(entry: entry)
                .containerBackground(for: .widget) {
                    Color.clear
                }
        }
        .configurationDisplayName("Standby Flash Cards")
        .description("View random flash cards")
        .supportedFamilies([.systemSmall])
    }
}
