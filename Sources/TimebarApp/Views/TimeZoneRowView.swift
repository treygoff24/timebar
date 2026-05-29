import SwiftUI
import TimebarCore

struct TimeZoneRowView: View {
    let entry: TimeZoneEntry
    let slots: [TimelineSlot]
    let selectedSlot: TimelineSlot
    let currentSlot: TimelineSlot
    let usesTwentyFourHourClock: Bool
    let timeZone: TimeZone
    let selectSlot: (TimelineSlot) -> Void

    private enum Metrics {
        static let cellSpacing: CGFloat = 2
    }

    var body: some View {
        HStack(spacing: Metrics.cellSpacing) {
            ForEach(Array(slots.enumerated()), id: \.element.id) { index, slot in
                let previous = index > 0 ? slots[index - 1] : nil
                HourCellView(
                    entry: entry,
                    slot: slot,
                    previousSlot: previous,
                    timeZone: timeZone,
                    isSelected: slot.instant == selectedSlot.instant,
                    isCurrentHour: slot.instant == currentSlot.instant,
                    usesTwentyFourHourClock: usesTwentyFourHourClock,
                    select: { selectSlot(slot) }
                )
            }
        }
        .accessibilityElement(children: .contain)
    }
}
