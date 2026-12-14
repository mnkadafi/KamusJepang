//
//  Components.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 14/12/26.
//

import SwiftUI

struct Chips: View {
    let items: [String]
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    Text(item)
                        .font(.caption.bold())
                        .padding(.horizontal, 7).padding(.vertical, 3)
                        .background(color(item), in: RoundedRectangle(cornerRadius: 4))
                        .foregroundStyle(.white)
                }
            }
        }
    }
    private func color(_ item: String) -> Color {
        if item == "popular" { return .red }
        if item.hasPrefix("JLPT") { return .brown }
        if item.contains("verb") { return .purple }
        return .blue
    }
}

struct Header: View {
    let word: Word
    let text: String
    let reading: String
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(text).font(.system(size: 34))
            Text(reading).font(.title3).foregroundStyle(.secondary)
            Text(romaji(reading)).italic().foregroundStyle(.secondary)
        }
        Chips(items: word.chips)
    }
}

struct Cell: View {
    let value: Spelling?
    var body: some View {
        Group {
            if let value {
                HStack(alignment: .top, spacing: 6) {
                    Button { speak(value.kana) } label: { Image(systemName: "speaker.wave.2.fill") }
                        .buttonStyle(.plain)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(value.text).font(.title3)
                        Text("\(value.kana)  \(romaji(value.kana))")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
            } else {
                Color.clear.frame(height: 1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
