//
//  HistoryView.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 14/12/26.
//

import SwiftUI

struct HistoryView: View {
    @ObservedObject var viewModel: SearchViewModel

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Riwayat").font(.headline)
                        Spacer()
                        if !viewModel.history.isEmpty {
                            Button("Hapus riwayat") { viewModel.clearHistory() }
                        }
                    }
                    if viewModel.history.isEmpty {
                        Text("Belum ada riwayat.").foregroundStyle(.secondary)
                    }
                    ForEach(Array(viewModel.visibleHistory.enumerated()), id: \.element.slug) { i, word in
                        item(i, word)
                            .onAppear {
                                // Sampai di data terbawah: muat 10 berikutnya
                                if i == viewModel.visibleHistory.count - 1 { viewModel.loadMoreHistory() }
                            }
                    }
                }
                .padding(16)
            }
            .onChange(of: viewModel.historySelected) { value in
                if viewModel.visibleHistory.indices.contains(value) {
                    proxy.scrollTo(viewModel.visibleHistory[value].slug)
                }
            }
        }
    }

    private func item(_ i: Int, _ word: Word) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(word.title).font(.title2)
                Text(word.reading).foregroundStyle(.secondary)
            }
            Text(viewModel.meaning(of: word)).foregroundStyle(.secondary).lineLimit(1)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(i == viewModel.historySelected ? Color.accentColor.opacity(0.25) : Color.primary.opacity(0.05),
                    in: RoundedRectangle(cornerRadius: 8))
        .contentShape(Rectangle())
        .onTapGesture { viewModel.openHistory(i) }
        .id(word.slug)
    }
}
