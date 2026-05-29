import SwiftUI
import TimebarCore

struct TimeAlignmentGridView: View {
    @ObservedObject var store: TimebarStore

    private enum Metrics {
        static let rowCornerRadius: CGFloat = 12
        static let timelineHorizontalPadding: CGFloat = 8
        static let gridPadding: CGFloat = 12
        static let homeRowBackgroundOpacity: CGFloat = 0.08
        static let standardRowBackgroundOpacity: CGFloat = 0.28
    }

    var body: some View {
        ScrollView(.vertical) {
            HStack(alignment: .top, spacing: 0) {
                rowHeadersColumn
                timelineColumn
            }
            .padding(Metrics.gridPadding)
        }
    }

    private var rowHeadersColumn: some View {
        VStack(spacing: AppConstants.rowGap) {
            ForEach(store.entries) { entry in
                TimeZoneRowHeaderView(
                    entry: entry,
                    liveNow: store.liveNow,
                    usesTwentyFourHourClock: store.preferences.usesTwentyFourHourClock,
                    timeZone: store.timeZone(for: entry),
                    canMoveUp: canMoveUp(entry),
                    canMoveDown: canMoveDown(entry),
                    remove: { store.removeEntry(id: entry.id) },
                    moveUp: { store.moveEntry(id: entry.id, direction: .upward) },
                    moveDown: { store.moveEntry(id: entry.id, direction: .downward) }
                )
                .frame(
                    width: AppConstants.rowInfoColumnWidth, height: AppConstants.timelineRowHeight,
                    alignment: .leading
                )
                .background(rowBackground(for: entry), in: RoundedRectangle(cornerRadius: Metrics.rowCornerRadius))
            }
        }
    }

    private var timelineColumn: some View {
        let slots = store.selectedSlots
        let selectedSlot = store.selectedSlot
        let currentSlot = store.currentSlot

        return ScrollView(.horizontal, showsIndicators: true) {
            VStack(spacing: AppConstants.rowGap) {
                ForEach(store.entries) { entry in
                    TimeZoneRowView(
                        entry: entry,
                        slots: slots,
                        selectedSlot: selectedSlot,
                        currentSlot: currentSlot,
                        usesTwentyFourHourClock: store.preferences.usesTwentyFourHourClock,
                        timeZone: store.timeZone(for: entry),
                        selectSlot: store.select
                    )
                    .frame(height: AppConstants.timelineRowHeight)
                    .background(rowBackground(for: entry), in: RoundedRectangle(cornerRadius: Metrics.rowCornerRadius))
                }
            }
            .padding(.horizontal, Metrics.timelineHorizontalPadding)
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

    private func rowBackground(for entry: TimeZoneEntry) -> some ShapeStyle {
        entry.isHome
            ? AnyShapeStyle(.blue.opacity(Metrics.homeRowBackgroundOpacity))
            : AnyShapeStyle(.quaternary.opacity(Metrics.standardRowBackgroundOpacity))
    }
}
