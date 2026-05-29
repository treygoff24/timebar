import SwiftUI
import TimebarCore

struct TimeZoneRowHeaderView: View {
    let entry: TimeZoneEntry
    let liveNow: Date
    let usesTwentyFourHourClock: Bool
    let timeZone: TimeZone
    let canMoveUp: Bool
    let canMoveDown: Bool
    let remove: () -> Void
    let moveUp: () -> Void
    let moveDown: () -> Void

    private enum Metrics {
        static let rowSpacing: CGFloat = 10
        static let iconWidth: CGFloat = 22
        static let spacerMinLength: CGFloat = 6
        static let leadingPadding: CGFloat = 12
        static let trailingPadding: CGFloat = 8
        static let summarySpacing: CGFloat = 2
        static let summaryRowSpacing: CGFloat = 5
        static let abbreviationHorizontalPadding: CGFloat = 5
        static let abbreviationVerticalPadding: CGFloat = 2
        static let abbreviationBackgroundOpacity: CGFloat = 0.14
        static let currentTimeSpacing: CGFloat = 2
    }

    var body: some View {
        HStack(spacing: Metrics.rowSpacing) {
            Image(systemName: entry.isHome ? "house.fill" : "clock")
                .foregroundStyle(entry.isHome ? .primary : .secondary)
                .frame(width: Metrics.iconWidth)
                .accessibilityHidden(true)

            summary

            Spacer(minLength: Metrics.spacerMinLength)

            currentTime
                .accessibilityElement(children: .combine)
                .accessibilityLabel(currentTimeAccessibilityLabel)

            rowControls
        }
        .padding(.leading, Metrics.leadingPadding)
        .padding(.trailing, Metrics.trailingPadding)
        .accessibilityElement(children: .contain)
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: Metrics.summarySpacing) {
            HStack(spacing: Metrics.summaryRowSpacing) {
                Text(entry.displayName)
                    .font(.headline)
                    .lineLimit(1)
                Text(TimeFormatting.abbreviation(for: liveNow, in: timeZone))
                    .font(.caption2.weight(.semibold))
                    .padding(.horizontal, Metrics.abbreviationHorizontalPadding)
                    .padding(.vertical, Metrics.abbreviationVerticalPadding)
                    .background(.secondary.opacity(Metrics.abbreviationBackgroundOpacity), in: Capsule())
                    .foregroundStyle(.secondary)
            }
            Text(entry.subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(rowAccessibilityLabel)
    }

    private var currentTime: some View {
        VStack(alignment: .trailing, spacing: Metrics.currentTimeSpacing) {
            Text(
                TimeFormatting.timeString(for: liveNow, in: timeZone, usesTwentyFourHourClock: usesTwentyFourHourClock)
            )
            .font(.headline.monospacedDigit())
            Text(TimeFormatting.dateString(for: liveNow, in: timeZone))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var rowControls: some View {
        if entry.isRemovable {
            VStack(spacing: 1) {
                Button(action: moveUp) {
                    Image(systemName: "chevron.up")
                }
                .disabled(!canMoveUp)
                .help("Move \(entry.displayName) up")
                .accessibilityLabel("Move \(entry.displayName) up")

                Button(action: moveDown) {
                    Image(systemName: "chevron.down")
                }
                .disabled(!canMoveDown)
                .help("Move \(entry.displayName) down")
                .accessibilityLabel("Move \(entry.displayName) down")

                Button(role: .destructive, action: remove) {
                    Image(systemName: "xmark")
                }
                .help("Remove \(entry.displayName)")
                .accessibilityLabel("Remove \(entry.displayName)")
            }
            .buttonStyle(.borderless)
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
    }

    private var rowAccessibilityLabel: String {
        "\(entry.displayName), \(entry.subtitle), \(TimeFormatting.abbreviation(for: liveNow, in: timeZone))"
    }

    private var currentTimeAccessibilityLabel: String {
        let time = TimeFormatting.timeString(
            for: liveNow,
            in: timeZone,
            usesTwentyFourHourClock: usesTwentyFourHourClock
        )
        let date = TimeFormatting.dateString(for: liveNow, in: timeZone)
        return "Current time in \(entry.displayName): \(time), \(date)"
    }
}
