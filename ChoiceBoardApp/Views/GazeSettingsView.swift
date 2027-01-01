import SwiftUI

/// Gaze-friendly layout settings: tile size and spacing.
/// Tuned per-user — what works for one child's gaze may not suit another.
struct GazeSettingsView: View {
    @EnvironmentObject var store: BoardStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading) {
                        Text("Tile size")
                        Slider(value: $store.tileMinSize, in: 140...320, step: 10) {
                            Text("Tile size")
                        } minimumValueLabel: {
                            Image(systemName: "square")
                        } maximumValueLabel: {
                            Image(systemName: "square.fill")
                        }
                        Text("Bigger tiles are easier targets for dwell selection.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    VStack(alignment: .leading) {
                        Text("Spacing between tiles")
                        Slider(value: $store.tileSpacing, in: 8...64, step: 4) {
                            Text("Spacing")
                        } minimumValueLabel: {
                            Image(systemName: "minus.circle")
                        } maximumValueLabel: {
                            Image(systemName: "plus.circle")
                        }
                        Text("More space reduces accidental selections between tiles.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Board layout")
                } footer: {
                    Text("Settings apply immediately and are saved on this iPad.")
                }
            }
            .navigationTitle("Gaze & Layout")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.bold)
                }
            }
        }
    }
}
