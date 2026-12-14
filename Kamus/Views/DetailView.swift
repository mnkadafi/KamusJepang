//
//  DetailView.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 14/12/26.
//

import SwiftUI

struct DetailView: View {
    @ObservedObject var viewModel: SearchViewModel
    let word: Word

    var body: some View {
        let form = word.form(for: viewModel.trimmedQuery)
        let text = form?.word ?? form?.reading ?? word.title
        let reading = form?.reading ?? text
        let rows = conjugate(word: text, reading: reading, pos: word.partsOfSpeech)

        VStack(alignment: .leading, spacing: 8) {
            Header(word: word, text: text, reading: reading)

            // Arti utama
            Text(viewModel.meaning(of: word))
                .font(.title2.weight(.semibold))
                .lineLimit(3)
            Text(source).font(.caption).foregroundStyle(.secondary)

            if viewModel.language == .indonesia, let indo = word.indo {
                Text("Rincian arti").font(.headline).padding(.top, 8)
                ForEach(Array(indo.enumerated()), id: \.offset) { i, line in
                    Text("\(i + 1). \(line)")
                }
            }

            Text("English").font(.headline).padding(.top, 8)
            ForEach(Array(word.senses.enumerated()), id: \.offset) { i, sense in
                Text("\(i + 1). \(sense.english_definitions.joined(separator: "; "))")
                    .font(.callout).foregroundStyle(.secondary)
            }

            if viewModel.editing {
                HStack {
                    TextField("Arti menurut kamu", text: $viewModel.draft)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit { viewModel.saveEdit() }
                    Button("Simpan") { viewModel.saveEdit() }
                    Button("Batal") { viewModel.editing = false }
                }
            } else {
                Button { viewModel.startEditing() } label: {
                    Label("Edit arti", systemImage: "pencil")
                }
            }

            if !rows.isEmpty {
                ConjugationView(rows: rows)
            }

            Text("Sumber: JIDict (CC BY-NC 4.0), JMdict/EDRDG (CC BY-SA 4.0), level JLPT dari Jonathan Waller (CC BY)")
                .font(.caption2).foregroundStyle(.secondary).padding(.top, 12)
        }
    }

    private var source: String {
        if viewModel.edits[viewModel.editKey(word)] != nil { return "✎ editan kamu" }
        if viewModel.language == .english { return "dari JMdict" }
        return word.isTranslated ? "dari JIDict" : "belum ada arti Indonesia (bahasa Inggris)"
    }
}

struct ConjugationView: View {
    let rows: [Conjugation]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Conjugation").font(.title2.bold()).padding(.top, 10)
            HStack {
                Text("").frame(width: 150, alignment: .leading)
                Text("Plain").bold().frame(maxWidth: .infinity, alignment: .leading)
                Text("Keigo (polite)").bold().frame(maxWidth: .infinity, alignment: .leading)
            }
            ForEach(rows) { row in
                Divider()
                HStack(alignment: .top) {
                    Text(row.id).bold().frame(width: 150, alignment: .leading)
                    Cell(value: row.plain)
                    Cell(value: row.polite)
                }
            }
        }
    }
}
