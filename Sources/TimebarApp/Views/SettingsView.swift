import SwiftUI

struct SettingsView: View {
    @ObservedObject var store: TimebarStore

    private enum Metrics {
        static let contentSpacing: CGFloat = 18
    }

    var body: some View {
        HStack(spacing: Metrics.contentSpacing) {
            Toggle(
                "24-hour time",
                isOn: Binding(
                    get: { store.preferences.usesTwentyFourHourClock },
                    set: { store.setTwentyFourHourClock($0) }
                )
            )
            Spacer()
            Button("Reset time zones") {
                store.resetToDefaults()
            }
        }
        .frame(maxWidth: .infinity)
    }
}
