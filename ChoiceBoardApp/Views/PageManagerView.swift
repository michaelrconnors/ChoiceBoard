import SwiftUI

/// Manage pages: add, rename, delete. Presented from the board toolbar.
struct PageManagerView: View {
    @EnvironmentObject var store: BoardStore
    @Environment(\.dismiss) private var dismiss

    @State private var newPageName = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Pages") {
                    ForEach(store.pages) { page in
                        HStack {
                            TextField("Page name", text: binding(for: page))
                                .font(.title3)
                            Spacer()
                            Button(role: .destructive) {
                                store.deletePage(page.id)
                            } label: {
                                Image(systemName: "trash.fill")
                            }
                            .disabled(store.pages.count <= 1)
                        }
                    }

                    HStack {
                        TextField("New page name", text: $newPageName)
                            .font(.title3)
                        Button {
                            let name = newPageName.trimmingCharacters(in: .whitespaces)
                            guard !name.isEmpty else { return }
                            store.addPage(name: name)
                            newPageName = ""
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                        }
                        .disabled(newPageName.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
            }
            .navigationTitle("Manage Pages")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.bold)
                }
            }
        }
    }

    private func binding(for page: BoardPage) -> Binding<String> {
        Binding(
            get: { store.pages.first(where: { $0.id == page.id })?.name ?? "" },
            set: { store.renamePage(page.id, to: $0) }
        )
    }
}