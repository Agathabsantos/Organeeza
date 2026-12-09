//
//  liveTimer.swift
//  liveTimer
//
//  Created by Pedro Canute on 08/12/26.
//

import WidgetKit
import SwiftUI

/// Fornece as entradas do widget de exemplo da extensão, com horário e emoji.
///
/// O WidgetKit consulta `Provider()` por meio da configuração de `liveTimer` para obter a prévia e a
/// sequência de entradas.
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), emoji: "😀")
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let entry = SimpleEntry(date: Date(), emoji: "😀")
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        var entries: [SimpleEntry] = []

        // Generate a timeline consisting of five entries an hour apart, starting from the current date.
        let currentDate = Date()
        for hourOffset in 0 ..< 5 {
            let entryDate = Calendar.current.date(byAdding: .hour, value: hourOffset, to: currentDate)!
            let entry = SimpleEntry(date: entryDate, emoji: "😀")
            entries.append(entry)
        }

        let timeline = Timeline(entries: entries, policy: .atEnd)
        completion(timeline)
    }

//    func relevances() async -> WidgetRelevances<Void> {
//        // Generate a list containing the contexts this widget is relevant in.
//    }
}

/// Amostra de horário e emoji usada na linha do tempo do widget de exemplo.
///
/// Crie `SimpleEntry(date: .now, emoji: "😀")` no provedor ou na preview do widget.
struct SimpleEntry: TimelineEntry {
    let date: Date
    let emoji: String
}

/// Componente que desenha o horário e o emoji de uma entrada do widget de exemplo.
///
/// Na configuração do widget, use `liveTimerEntryView(entry: entry)` com a entrada entregue pelo
/// WidgetKit.
struct liveTimerEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        VStack {
            Text("Time:")
            Text(entry.date, style: .time)

            Text("Emoji:")
            Text(entry.emoji)
        }
    }
}

/// Widget de exemplo da extensão, alimentado pela linha do tempo de `Provider`.
///
/// O bundle registra `liveTimer()` e `liveTimerLiveActivity()` como configurações distintas. O
/// cronômetro do tema usa a segunda.
struct liveTimer: Widget {
    let kind: String = "liveTimer"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                liveTimerEntryView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                liveTimerEntryView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .configurationDisplayName("My Widget")
        .description("This is an example widget.")
    }
}

#Preview(as: .systemSmall) {
    liveTimer()
} timeline: {
    SimpleEntry(date: .now, emoji: "😀")
    SimpleEntry(date: .now, emoji: "🤩")
}
