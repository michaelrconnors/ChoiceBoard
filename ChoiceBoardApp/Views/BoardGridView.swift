import SwiftUI

/// Main screen: page tabs on top, message bar, and a large-target grid.
/// Targets are intentionally big and well-spaced for eye-gaze dwell selection.
struct BoardGridView: View {
    @EnvironmentObject var store: BoardStore
    @Environment(\.dismiss) private var dismiss

    @State private var editingItem: ChoiceItem?
    @State private var showingNewTile = false
    @State private var showingPageManager = false
    @State private var showingSpeechSettings = false
    @State private var showingGazeSettings = false

    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: store.tileMinSize, maximum: store.tileMinSize * 1.5),
                   spacing: store.tileSpacing)]
    }

    var body: some View {
        VStack(spacing: 16) {
            pageTabs
            messageBar
            choiceGrid
        }
        .padding()
        .sheet(isPresented: $showingNewTile) {
            TileEditorView(existing: nil)
        }
        .sheet(item: $editingItem) { item in
            TileEditorView(existing: item)
        }
        .sheet(isPresented: $showingPageManager) {
            PageManagerView()
        }
        .sheet(isPresented: $showingSpeechSettings) {
            SpeechSettingsView()
        }
        .sheet(isPresented: $showingGazeSettings) {
            GazeSettingsView()
        }
    }

    private var pageTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(Array(store.pages.enumerated()), id: \.element.id) { index, page in
                    Button {
                        store.currentPageIndex = index
                    } label: {
                        Label(page.name, systemImage: page.symbolName ?? "square.grid.2x2")
                            .font(.title2.weight(.semibold))
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.bordered)
                    .tint(index == store.currentPageIndex ? .accentColor : .gray)
                }

                // Manage pages / export / import
                Menu {
                    Button {
                        showingPageManager = true
                    } label: {
                        Label("Manage Pages", systemImage: "square.grid.3x3.fill")
                    }
                    Button {
                        if let data = BoardFileService.exportData(pages: store.pages) {
                            BoardFileService.share(exportData: data, from: nil)
                        }
                    } label: {
                        Label("Export Boards", systemImage: "square.and.arrow.up")
                    }
                    Button {
                        BoardFileService.importBoard { imported in
                            store.pages = imported
                            store.currentPageIndex = 0
                            store.clearMessage()
                        }
                    } label: {
                        Label("Import Boards", systemImage: "square.and.arrow.down")
                    }
                    Button {
                        showingSpeechSettings = true
                    } label: {
                        Label("Voice & Speech", systemImage: "speaker.wave.3.circle.fill")
                    }
                    Button {
                        showingGazeSettings = true
                    } label: {
                        Label("Gaze & Layout", systemImage: "eye.circle.fill")
                    }
                    Button {
                        store.addPracticePage()
                        dismiss()
                    } label: {
                        Label("Add Practice Page", systemImage: "eye.circle.fill")
                    }
                } label: {
                    Label("Manage", systemImage: "ellipsis.circle.fill")
                        .font(.title2.weight(.semibold))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private var messageBar: some View {
        HStack {
            Text(store.messageBuffer.map(\.displayText).joined(separator: " "))
                .font(.title.weight(.medium))
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))

            Button {
                store.speakMessage()
            } label: {
                Label("Say it", systemImage: "speaker.wave.3.fill")
                    .font(.title2.weight(.bold))
                    .padding()
            }
            .buttonStyle(.borderedProminent)
            .disabled(store.messageBuffer.isEmpty)

            Button {
                store.clearMessage()
            } label: {
                Label("Clear", systemImage: "trash.fill")
                    .font(.title2)
                    .padding()
            }
            .buttonStyle(.bordered)
            .disabled(store.messageBuffer.isEmpty)
        }
    }

    private var choiceGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 24) {
                ForEach(store.currentPage?.items ?? []) { item in
                    ChoiceTile(item: item) { edited in
                        editingItem = edited
                    }
                }
                // Add-tile affordance, always last on the page.
                Button {
                    showingNewTile = true
                } label: {
                    VStack(spacing: 10) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 52))
                        Text("Add")
                            .font(.title.weight(.bold))
                    }
                    .frame(maxWidth: .infinity, minHeight: store.tileMinSize * 0.9)
                    .padding(12)
                    .background(Color(.secondarySystemBackground),
                                in: RoundedRectangle(cornerRadius: 20))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .strokeBorder(Color.accentColor.opacity(0.5), lineWidth: 2)
                    )
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical)
        }
    }
}