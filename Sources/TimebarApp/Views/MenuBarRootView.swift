import SwiftUI

struct MenuBarRootView: View {
    private enum Metrics {
        static let tickInterval: TimeInterval = 30
        static let sectionHorizontalPadding: CGFloat = 12
        static let sectionVerticalPadding: CGFloat = 10
        static let headerSpacing: CGFloat = 10
        static let headerTitleSpacing: CGFloat = 2
        static let headerDividerHeight: CGFloat = 22
    }

    @ObservedObject var store: TimebarStore
    @State private var showsSettings = false
    @State private var showsAddTimeZone = false

    private let timer = Timer.publish(every: Metrics.tickInterval, on: .main, in: .common).autoconnect()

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
        }
        .frame(width: AppConstants.defaultPopoverWidth, height: AppConstants.defaultPopoverHeight)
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
}
