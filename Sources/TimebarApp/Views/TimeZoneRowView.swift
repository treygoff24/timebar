import SwiftUI
import TimebarCore

/// The 24-hour strip for one zone: a continuous band of `HourCellView`s with the
/// selected-hour column and the "now" line overlaid across the full row height.
struct TimeZoneRowView: View {
    let entry: TimeZoneEntry
    let slots: [TimelineSlot]
    let selectedSlot: TimelineSlot
    let currentSlot: TimelineSlot
    let usesTwentyFourHourClock: Bool
    let timeZone: TimeZone
    let selectSlot: (TimelineSlot) -> Void

    private enum Metrics {
        static let cornerRadius: CGFloat = 8
        static let selectionCornerRadius: CGFloat = 6
        static let selectionFillOpacity: Double = 0.18
        static let selectionStrokeWidth: CGFloat = 2
        static let borderOpacity: Double = 0.06
        static let homeBackgroundOpacity: Double = 0.06
        static let standardBackgroundOpacity: Double = 0.06
        static let nowLineWidth: CGFloat = 2
        static let nowLineShadowOpacity: Double = 0.5
        static let nowLineShadowRadius: CGFloat = 1
        static let nowLineHalfWidthInset: CGFloat = 1
        static let cellCenterFraction: CGFloat = 0.5
        static let selectionAnimationDuration: Double = 0.15
    }

    private var selectedIndex: Int? {
        slots.firstIndex { $0.instant == selectedSlot.instant }
    }

    private var currentIndex: Int? {
        slots.firstIndex { $0.instant == currentSlot.instant }
    }

    var body: some View {
        ZStack(alignment: .leading) {
            strip
            selectionOverlay
            nowLine
        }
        .frame(width: AppConstants.hourCellWidth * CGFloat(slots.count), height: AppConstants.timelineRowHeight)
        .accessibilityElement(children: .contain)
    }

    private var strip: some View {
        HStack(spacing: 0) {
            ForEach(Array(slots.enumerated()), id: \.element.id) { index, slot in
                HourCellView(
                    entry: entry,
                    slot: slot,
                    previousSlot: index > 0 ? slots[index - 1] : nil,
                    timeZone: timeZone,
                    isSelected: slot.instant == selectedSlot.instant,
                    isCurrentHour: slot.instant == currentSlot.instant,
                    usesTwentyFourHourClock: usesTwentyFourHourClock,
                    select: { selectSlot(slot) }
                )
            }
        }
        .background(
            RoundedRectangle(cornerRadius: Metrics.cornerRadius)
                .fill(
                    entry.isHome
                        ? Color.blue.opacity(Metrics.homeBackgroundOpacity)
                        : Color.secondary.opacity(Metrics.standardBackgroundOpacity))
        )
        .clipShape(RoundedRectangle(cornerRadius: Metrics.cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: Metrics.cornerRadius)
                .stroke(.white.opacity(Metrics.borderOpacity), lineWidth: 1)
        )
    }

    @ViewBuilder
    private var selectionOverlay: some View {
        if let selectedIndex {
            RoundedRectangle(cornerRadius: Metrics.selectionCornerRadius)
                .fill(Color.blue.opacity(Metrics.selectionFillOpacity))
                .overlay(
                    RoundedRectangle(cornerRadius: Metrics.selectionCornerRadius)
                        .stroke(Color.blue, lineWidth: Metrics.selectionStrokeWidth)
                )
                .frame(width: AppConstants.hourCellWidth, height: AppConstants.timelineRowHeight)
                .offset(x: CGFloat(selectedIndex) * AppConstants.hourCellWidth)
                .allowsHitTesting(false)
                .animation(.easeInOut(duration: Metrics.selectionAnimationDuration), value: selectedSlot.instant)
        }
    }

    @ViewBuilder
    private var nowLine: some View {
        if let currentIndex {
            Rectangle()
                .fill(.white)
                .frame(width: Metrics.nowLineWidth, height: AppConstants.timelineRowHeight)
                .offset(
                    x: (CGFloat(currentIndex) + Metrics.cellCenterFraction) * AppConstants.hourCellWidth
                        - Metrics.nowLineHalfWidthInset
                )
                .shadow(color: .black.opacity(Metrics.nowLineShadowOpacity), radius: Metrics.nowLineShadowRadius)
                .allowsHitTesting(false)
        }
    }
}
