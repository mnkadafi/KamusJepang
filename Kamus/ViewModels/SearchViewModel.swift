//
//  SearchViewModel.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 14/12/26.
//

import Foundation
import Combine

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var query = ""
    @Published var words: [Word] = []     // kata di halaman yang tampil
    @Published var total = 0
    @Published var page = 0
    @Published var selected = 0
    @Published var detail: Word? {
        didSet { if let detail { remember(detail, moveToTop: oldValue?.slug != detail.slug && !trimmedQuery.isEmpty) } }
    }
    @Published var history: [Word] = HistoryService.load()
    @Published var historyCount = 10      // yang sudah dimuat di layar
    @Published var historySelected = 0
    @Published var edits: [String: String] = EditService.load()
    @Published var editing = false
    @Published var draft = ""
    @Published var status = ""
    @Published var language = Language.saved

    let pageSize = 10
    private let database = DatabaseService()
    private var all: [Word] = []          // semua hasil pencarian
    private var lastText = ""
    private var dismissed = false         // sudah tekan kembali: jangan buka detail otomatis

    var pageCount: Int { max((total + pageSize - 1) / pageSize, 1) }

    var summary: String {
        let first = page * pageSize + 1
        let count = total >= DatabaseService.resultLimit ? "\(total)+" : "\(total)"
        return "Menampilkan \(first) - \(first + words.count - 1) dari \(count) hasil untuk \"\(lastText)\""
    }

    var visibleHistory: [Word] { Array(history.prefix(historyCount)) }

    func loadMoreHistory() {
        if historyCount < history.count { historyCount += pageSize }
    }

    func openHistory(_ index: Int) {
        guard visibleHistory.indices.contains(index) else { return }
        historySelected = index
        detail = history[index]
    }

    func clearHistory() {
        history = []
        historyCount = pageSize
        historySelected = 0
        HistoryService.save([])
    }

    // Kata yang detailnya dibuka masuk riwayat
    private func remember(_ word: Word, moveToTop: Bool) {
        if let i = history.firstIndex(where: { $0.slug == word.slug }) {
            if moveToTop {
                history.remove(at: i)
                history.insert(word, at: 0)
            } else {
                history[i] = word      // perbarui terjemahannya saja
            }
        } else {
            history.insert(word, at: 0)
        }
        HistoryService.save(history)
    }

    var trimmedQuery: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }

    func moveSelection(by step: Int) {
        if trimmedQuery.isEmpty {
            historySelected = min(max(historySelected + step, 0), max(visibleHistory.count - 1, 0))
            if historySelected == visibleHistory.count - 1 { loadMoreHistory() }
            return
        }
        selected = min(max(selected + step, 0), max(words.count - 1, 0))
    }

    // Editan disimpan terpisah untuk tiap bahasa
    func editKey(_ word: Word) -> String {
        language == .english ? word.slug + ":en" : word.slug
    }

    func meaning(of word: Word) -> String { edits[editKey(word)] ?? word.meanings(in: language) }

    // Bahasa diganti dari menu bar: cari ulang
    func reloadLanguage() {
        guard language != Language.saved else { return }
        language = Language.saved
        editing = false
        if !trimmedQuery.isEmpty {
            words = []; all = []; detail = nil; lastText = ""; dismissed = false
        }
    }

    func startEditing() {
        guard let word = detail else { return }
        draft = meaning(of: word)
        editing = true
    }

    // Disimpan kosong = kembali ke arti asli
    func saveEdit() {
        guard let word = detail else { return }
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        edits[editKey(word)] = text.isEmpty || text == word.meanings(in: language) ? nil : text
        EditService.save(edits)
        editing = false
    }

    func back() {
        editing = false
        dismissed = true
        detail = nil
    }

    func open(_ index: Int) {
        guard words.indices.contains(index) else { return }
        selected = index
        detail = words[index]
    }

    func go(to newPage: Int) {
        guard newPage >= 0, newPage < pageCount else { return }
        showPage(newPage)
    }

    private func showPage(_ newPage: Int) {
        page = newPage
        selected = 0
        detail = nil
        words = Array(all.dropFirst(page * pageSize).prefix(pageSize))

        // Diketik pakai kanji dan cocok persis: langsung buka detailnya
        if newPage == 0, !dismissed, hasKanji(lastText),
           let i = words.firstIndex(where: { w in w.japanese.contains { $0.word == lastText } }) {
            selected = i
            detail = words[i]
        }
    }

    func search() async {
        let text = trimmedQuery
        // Kolom masih kosong: biarkan detail dari riwayat tetap terbuka
        if text.isEmpty && lastText.isEmpty && words.isEmpty && status.isEmpty { return }
        // Kata yang sama masih tampil: biarkan apa adanya
        if text == lastText && !words.isEmpty { return }

        all = []; words = []; total = 0; page = 0
        detail = nil; editing = false; selected = 0; status = ""; lastText = ""
        dismissed = false
        guard !text.isEmpty else { return }
        guard database.isReady else {
            status = "kamus.sqlite belum dimasukkan ke project Xcode."
            return
        }

        do { try await Task.sleep(nanoseconds: 80_000_000) } catch { return }

        lastText = text
        all = database.search(text, language: language)
        total = all.count
        if all.isEmpty { status = "Tidak ditemukan." } else { showPage(0) }
    }
}
