import SwiftUI

/// Speech settings: pick a device voice and speaking rate.
struct SpeechSettingsView: View {
    @EnvironmentObject var speech: SpeechService
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Voice", selection: $speech.selectedVoiceID) {
                        Text("System default").tag(String?.none)
                        ForEach(speech.availableVoices, id: \.identifier) { voice in
                            Text("\(voice.name) (\(voice.language))")
                                .tag(String?.some(voice.identifier))
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()

                    Button {
                        if let voice = speech.selectedVoice {
                            SpeechService.shared.speak("I like to read a book")
                        } else {
                            SpeechService.shared.speak("This is the default voice")
                        }
                    } label: {
                        Label("Preview voice", systemImage: "speaker.wave.3.fill")
                    }
                } header: {
                    Text("Voice")
                } footer: {
                    Text("More voices can be added in the iPad's Settings → Accessibility → Spoken Content → Voices.")
                }

                Section {
                    VStack(alignment: .leading) {
                        Text("Speaking rate")
                        HStack {
                            Image(systemName: "tortoise.fill")
                            Slider(value: $speech.rate, in: 0.1...0.8)
                            Image(systemName: "hare.fill")
                        }
                        Text("Slower is often easier to understand.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Rate")
                }
            }
            .navigationTitle("Speech")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.bold)
                }
            }
        }
    }
}