//
//  SearchView.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 14/12/26.
//

import SwiftUI
import AppKit
import Carbon.HIToolbox

struct SearchView: View {
    @StateObject private var viewModel = SearchViewModel()
    @State private var monitor: Any?
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                TextField("Ketik kata Jepang atau \(viewModel.language.title)", text: $viewModel.query)
                    .textFieldStyle(.plain)
                    .font(.system(size: 26))
                    .focused($focused)
                if !viewModel.query.isEmpty {
                    Button { viewModel.query = "" } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)

            Divider()

            ZStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        Color.clear.frame(height: 0).id("top")
                        if let word = viewModel.detail {
                            Button { viewModel.back() } label: {
                                Label("Kembali", systemImage: "chevron.left")
                            }
                            DetailView(viewModel: viewModel, word: word)
                        } else {
                            if !viewModel.status.isEmpty {
                                Text(viewModel.status).foregroundStyle(.secondary)
                            }
                            if !viewModel.words.isEmpty {
                                Text(viewModel.summary).foregroundStyle(.secondary)
                            }
                            ForEach(Array(viewModel.words.enumerated()), id: \.offset) { i, word in
                                row(i, word).id(i)
                            }
                            if viewModel.pageCount > 1 {
                                pager
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                }
                .onChange(of: viewModel.selected) { value in proxy.scrollTo(value) }
                .onChange(of: viewModel.page) { _ in proxy.scrollTo("top", anchor: .top) }
                .onChange(of: viewModel.detail?.slug) { value in
                    if value != nil { proxy.scrollTo("top", anchor: .top) }
                }
            }

                .opacity(showsHistory ? 0 : 1)
                .allowsHitTesting(!showsHistory)

                HistoryView(viewModel: viewModel)
                    .opacity(showsHistory ? 1 : 0)
                    .allowsHitTesting(showsHistory)
            }

            Text(viewModel.detail == nil ? "↑↓ pilih   ⏎ buka   ⌘← ⌘→ ganti halaman   esc tutup" : "← atau esc kembali")
                .font(.caption).foregroundStyle(.secondary).padding(6)
        }
        .frame(width: 760, height: 640)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .onReceive(NotificationCenter.default.publisher(for: .panelShown)) { _ in
            focused = true
            DispatchQueue.main.async {
                (NSApp.keyWindow?.firstResponder as? NSTextView)?.selectAll(nil)
            }
        }
        .onAppear { installKeys() }
        .onReceive(NotificationCenter.default.publisher(for: .languageChanged)) { _ in
            viewModel.reloadLanguage()
        }
        .task(id: viewModel.query + viewModel.language.rawValue) { await viewModel.search() }
    }

    private var showsHistory: Bool {
        viewModel.trimmedQuery.isEmpty && viewModel.detail == nil
    }

    private var pager: some View {
        HStack {
            Button("‹ Sebelumnya") { viewModel.go(to: viewModel.page - 1) }
                .disabled(viewModel.page == 0)
            Spacer()
            Text("Halaman \(viewModel.page + 1) dari \(viewModel.pageCount)")
            Spacer()
            Button("Berikutnya ›") { viewModel.go(to: viewModel.page + 1) }
                .disabled(viewModel.page + 1 >= viewModel.pageCount)
        }
        .padding(.top, 6)
    }

    private func row(_ i: Int, _ word: Word) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Header(word: word, text: word.title, reading: word.reading)
            Text(viewModel.meaning(of: word)).lineLimit(2)
            if let english = word.senses.first?.english_definitions.joined(separator: ", "), word.isTranslated, viewModel.language == .indonesia {
                Text(english).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(i == viewModel.selected ? Color.accentColor.opacity(0.25) : Color.primary.opacity(0.05),
                    in: RoundedRectangle(cornerRadius: 8))
        .contentShape(Rectangle())
        .onTapGesture { viewModel.open(i) }
    }

    private func installKeys() {
        guard monitor == nil else { return }
        let viewModel = self.viewModel
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            // Jangan ganggu saat keyboard Jepang sedang mengubah huruf
            if (NSApp.keyWindow?.firstResponder as? NSTextView)?.hasMarkedText() == true { return event }

            // Sedang mengedit arti: tombol dipakai kolom edit, Esc membatalkan
            if viewModel.editing {
                if Int(event.keyCode) == kVK_Escape { viewModel.editing = false; return nil }
                return event
            }

            switch Int(event.keyCode) {
            case kVK_Escape:
                if viewModel.detail != nil { viewModel.back() }
                else { NotificationCenter.default.post(name: .togglePanel, object: nil) }
                return nil
            case kVK_LeftArrow where viewModel.detail != nil
                    && event.modifierFlags.intersection([.command, .option, .shift]).isEmpty:
                viewModel.back()
                return nil
            case kVK_LeftArrow where viewModel.detail == nil && event.modifierFlags.contains(.command):
                viewModel.go(to: viewModel.page - 1)
                return nil
            case kVK_RightArrow where viewModel.detail == nil && event.modifierFlags.contains(.command):
                viewModel.go(to: viewModel.page + 1)
                return nil
            case kVK_DownArrow where viewModel.detail == nil:
                viewModel.moveSelection(by: 1)
                return nil
            case kVK_UpArrow where viewModel.detail == nil:
                viewModel.moveSelection(by: -1)
                return nil
            case kVK_Return where viewModel.detail == nil:
                if viewModel.trimmedQuery.isEmpty { viewModel.openHistory(viewModel.historySelected) }
                else { viewModel.open(viewModel.selected) }
                return nil
            default:
                return event
            }
        }
    }
}
