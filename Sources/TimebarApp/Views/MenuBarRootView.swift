import SwiftUI

struct MenuBarRootView: View {
    private enum Metrics {
        static let tickInterval: TimeInterval = 30
        static let sectionHorizontalPadding: CGFloat = 12
        static let sectionVerticalPadding: CGFloat = 10
        static let headerSpacing: CGFloat = 10
        static let headerTitleSpacing: CGFloat = 2
        static let headerDividerHeight: CGFloat = 22

        static let swatchSize: CGFloat = 12
        static let swatchCornerRadius: CGFloat = 3
        static let nowSwatchWidth: CGFloat = 2
        static let legendSpacing: CGFloat = 12
        static let legendItemSpacing: CGFloat = 4
        static let legendSwatchSpacing: CGFloat = 5
        static let legendSpacerMinLength: CGFloat = 8
        static let legendVerticalPadding: CGFloat = 6
        static let selectedSwatchFillOpacity: Double = 0.18
        static let selectedSwatchStrokeWidth: CGFloat = 1.5

        static let maxPopoverHeight: CGFloat = 560
        static let estimatedToolbarHeight: CGFloat = 44
        static let legendRowHeight: CGFloat = 34
        static let gridVerticalChrome: CGFloat = 20
    }

    @ObservedObject var store: TimebarStore
    @State private var showsSettings = false
    @State private var showsAddTimeZone = false

    private let timer = Timer.publish(every: Metrics.tickInterval, on: .main, in: .common).autoconnect()

    private var popoverWidth: CGFloat {
        AppConstants.rowInfoColumnWidth
            + AppConstants.infoStripSpacing
            + AppConstants.hourCellWidth * CGFloat(AppConstants.hourColumnCount)
            + AppConstants.gridHorizontalPadding + AppConstants.gridHorizontalPadding
    }

    private var popoverHeight: CGFloat {
        let content = CGFloat(store.entries.count) * (AppConstants.timelineRowHeight + AppConstants.rowGap)
        let chrome = Metrics.estimatedToolbarHeight + Metrics.legendRowHeight + Metrics.gridVerticalChrome
        return min(Metrics.maxPopoverHeight, chrome + content)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            if showsAddTimeZone {
                AddTimeZoneView(store: store)
                    .padding(.horizontal, Metrics.sectionHorizontalPadding)
                    .padding(.vertical, Metrics.sectionVerticalPadding)
                Divider()
            }
            if showsSettings {
                SettingsView(store: store)
                    .padding(.horizontal, Metrics.sectionHorizontalPadding)
                    .padding(.vertical, Metrics.sectionVerticalPadding)
                Divider()
            }
            TimeAlignmentGridView(store: store)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            Divider()
            legend
        }
        .frame(width: popoverWidth, height: popoverHeight)
        .background(.regularMaterial)
        .onReceive(timer) { date in
            store.tick(now: date)
        }
    }

    private var header: some View {
        HStack(spacing: Metrics.headerSpacing) {
            Image(systemName: "clock")
                .font(.title3)
                .foregroundStyle(.blue)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Metrics.headerTitleSpacing) {
                Text("Timebar")
                    .font(.headline)
                Text("Home: \(store.homeDisplayName) • \(store.selectedHomeDateTitle)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            headerControls
        }
        .buttonStyle(.borderless)
        .padding(.horizontal, Metrics.sectionHorizontalPadding)
        .padding(.vertical, Metrics.sectionVerticalPadding)
    }

    private var headerControls: some View {
        Group {
            dayNavigationControls
            Divider()
                .frame(height: Metrics.headerDividerHeight)
            hourNavigationControls
            Divider()
                .frame(height: Metrics.headerDividerHeight)
            viewToggleControls
        }
    }

    private var dayNavigationControls: some View {
        Group {
            Button {
                store.shiftSelectedHomeDay(by: -1)
            } label: {
                Image(systemName: "chevron.left")
            }
            .help("Previous day")
            .accessibilityLabel("Previous day")
            Button("Today") {
                store.selectCurrentHomeHour()
            }
            .keyboardShortcut("t", modifiers: [])
            Button {
                store.shiftSelectedHomeDay(by: 1)
            } label: {
                Image(systemName: "chevron.right")
            }
            .help("Next day")
            .accessibilityLabel("Next day")
        }
    }

    private var hourNavigationControls: some View {
        Group {
            Button {
                store.shiftSelectedHour(by: -1)
            } label: {
                Image(systemName: "minus")
            }
            .keyboardShortcut(.leftArrow, modifiers: [])
            .help("Previous hour")
            .accessibilityLabel("Previous hour")
            Button {
                store.shiftSelectedHour(by: 1)
            } label: {
                Image(systemName: "plus")
            }
            .keyboardShortcut(.rightArrow, modifiers: [])
            .help("Next hour")
            .accessibilityLabel("Next hour")
        }
    }

    private var viewToggleControls: some View {
        Group {
            Button {
                showsAddTimeZone.toggle()
                if showsAddTimeZone { showsSettings = false }
            } label: {
                Label("Add", systemImage: "plus")
            }
            .help("Add timezone")
            Button {
                showsSettings.toggle()
                if showsSettings { showsAddTimeZone = false }
            } label: {
                Image(systemName: "gearshape")
            }
            .accessibilityLabel("Settings")
            .help("Settings")
        }
    }

    private var legend: some View {
        HStack(spacing: Metrics.legendSpacing) {
            legendSwatch(.working)
            legendSwatch(.awake)
            legendSwatch(.asleep)
            Spacer(minLength: Metrics.legendSpacerMinLength)
            HStack(spacing: Metrics.legendItemSpacing) {
                Rectangle()
                    .fill(.white)
                    .frame(width: Metrics.nowSwatchWidth, height: Metrics.swatchSize)
                Text("now")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: Metrics.legendItemSpacing) {
                RoundedRectangle(cornerRadius: Metrics.swatchCornerRadius)
                    .fill(Color.blue.opacity(Metrics.selectedSwatchFillOpacity))
                    .overlay(
                        RoundedRectangle(cornerRadius: Metrics.swatchCornerRadius)
                            .stroke(Color.blue, lineWidth: Metrics.selectedSwatchStrokeWidth)
                    )
                    .frame(width: Metrics.swatchSize, height: Metrics.swatchSize)
                Text("selected")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, Metrics.sectionHorizontalPadding)
        .padding(.vertical, Metrics.legendVerticalPadding)
    }

    private func legendSwatch(_ state: DayState) -> some View {
        HStack(spacing: Metrics.legendSwatchSpacing) {
            RoundedRectangle(cornerRadius: Metrics.swatchCornerRadius)
                .fill(state.fill)
                .frame(width: Metrics.swatchSize, height: Metrics.swatchSize)
            Text(state.label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}
