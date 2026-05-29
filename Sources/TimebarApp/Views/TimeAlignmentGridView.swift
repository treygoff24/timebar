import SwiftUI
import TimebarCore

/// Vertical list of zones. Each row pairs the fixed-width info column with the
/// full 24-hour strip, so a whole day is visible without horizontal scrolling.
struct TimeAlignmentGridView: View {
    @ObservedObject var store: TimebarStore
    @State private var hoveredEntryID: TimeZoneEntry.ID?

    var body: some View {
        let slots = store.selectedSlots
        let selectedSlot = store.selectedSlot
        let currentSlot = store.currentSlot

        return ScrollView(.vertical) {
            VStack(spacing: AppConstants.rowGap) {
                ForEach(store.entries) { entry in
                    row(for: entry, slots: slots, selectedSlot: selectedSlot, currentSlot: currentSlot)
                }
            }
            .padding(.horizontal, AppConstants.gridHorizontalPadding)
            .padding(.vertical, AppConstants.rowGap)
        }
    }

    private func row(
        for entry: TimeZoneEntry,
        slots: [TimelineSlot],
        selectedSlot: TimelineSlot,
        currentSlot: TimelineSlot
    ) -> some View {
        HStack(spacing: AppConstants.infoStripSpacing) {
            TimeZoneRowHeaderView(
                entry: entry,
                liveNow: store.liveNow,
                usesTwentyFourHourClock: store.preferences.usesTwentyFourHourClock,
                timeZone: store.timeZone(for: entry),
                canMoveUp: canMoveUp(entry),
                canMoveDown: canMoveDown(entry),
                remove: { store.removeEntry(id: entry.id) },
                moveUp: { store.moveEntry(id: entry.id, direction: .upward) },
                moveDown: { store.moveEntry(id: entry.id, direction: .downward) },
                isHovered: hoveredEntryID == entry.id
            )
            TimeZoneRowView(
                entry: entry,
                slots: slots,
                selectedSlot: selectedSlot,
                currentSlot: currentSlot,
                usesTwentyFourHourClock: store.preferences.usesTwentyFourHourClock,
                timeZone: store.timeZone(for: entry),
                selectSlot: store.select
            )
        }
        .contentShape(Rectangle())
        .onHover { hovering in
            if hovering {
                hoveredEntryID = entry.id
            } else if hoveredEntryID == entry.id {
                hoveredEntryID = nil
            }
        }
    }

    private func canMoveUp(_ entry: TimeZoneEntry) -> Bool {
        guard let index = store.entries.firstIndex(where: { $0.id == entry.id }) else { return false }
        return index > 1
    }

    private func canMoveDown(_ entry: TimeZoneEntry) -> Bool {
        guard let index = store.entries.firstIndex(where: { $0.id == entry.id }) else { return false }
        return entry.isRemovable && index < store.entries.count - 1
    }
}
