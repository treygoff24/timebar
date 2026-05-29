import Foundation
import SwiftUI
import TimebarCore

@preconcurrency
@MainActor
public final class TimebarStore: ObservableObject {
    @Published public private(set) var preferences: UserPreferences
    @Published public var selectedInstant: Date
    @Published public private(set) var liveNow: Date

    private let persistence: TimeZonePersistence
    private let homeTimeZone: TimeZone
    private let conversionEngine: TimeConversionEngine

    /// Number of hourly slots shown in the alignment grid (one full day).
    private static let visibleHourCount = 24

    private enum DayOffset {
        static let today = 0
        static let tomorrow = 1
        static let yesterday = -1
    }

    public init(
        persistence: TimeZonePersistence = TimeZonePersistence(),
        now: Date = Date()
    ) {
        let loadedPreferences = persistence.load()
        let resolvedHomeTimeZone = TimeZone(identifier: DefaultTimeZones.home.timeZoneIdentifier) ?? .current
        let engine = TimeConversionEngine(homeTimeZone: resolvedHomeTimeZone)

        self.persistence = persistence
        self.preferences = loadedPreferences
        self.homeTimeZone = resolvedHomeTimeZone
        self.conversionEngine = engine
        self.selectedInstant =
            loadedPreferences.selectedHomeDate.map { engine.slot(containing: $0).instant }
            ?? engine.currentHomeHour(now: now)
        self.liveNow = now
    }

    public var entries: [TimeZoneEntry] {
        preferences.entries
    }

    /// Display name of the pinned home row (always first after normalization),
    /// e.g. the user's detected home city.
    public var homeDisplayName: String {
        entries.first?.displayName ?? DefaultTimeZones.home.displayName
    }

    public var selectedSlots: [TimelineSlot] {
        conversionEngine.slots(forHomeDateContaining: selectedInstant, hourCount: Self.visibleHourCount)
    }

    public var selectedSlot: TimelineSlot {
        conversionEngine.slot(containing: selectedInstant)
    }

    public var currentSlot: TimelineSlot {
        conversionEngine.slot(containing: liveNow)
    }

    public var selectedHomeDateTitle: String {
        TimeFormatting.dateString(for: selectedInstant, in: homeTimeZone)
    }

    /// Whether the selected day is the current day in the home timezone.
    public var isViewingToday: Bool {
        homeCalendar.isDate(selectedInstant, inSameDayAs: liveNow)
    }

    /// Whole-day difference between the selected day and today, in the home timezone.
    public var selectedDayOffset: Int {
        let today = homeCalendar.startOfDay(for: liveNow)
        let selectedDay = homeCalendar.startOfDay(for: selectedInstant)
        return homeCalendar.dateComponents([.day], from: today, to: selectedDay).day ?? 0
    }

    /// Human label for the selected day: "Today" / "Tomorrow" / "Yesterday", else the date.
    public var selectedDayLabel: String {
        switch selectedDayOffset {
        case DayOffset.today: return "Today"
        case DayOffset.tomorrow: return "Tomorrow"
        case DayOffset.yesterday: return "Yesterday"
        default: return selectedHomeDateTitle
        }
    }

    private var homeCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = homeTimeZone
        return calendar
    }

    public func timeZone(for entry: TimeZoneEntry) -> TimeZone {
        TimeZone(identifier: entry.timeZoneIdentifier) ?? homeTimeZone
    }

    public func tick(now: Date = Date()) {
        liveNow = now
    }

    public func select(_ slot: TimelineSlot) {
        setSelectedInstant(slot.instant)
    }

    public func selectCurrentHomeHour(now: Date = Date()) {
        liveNow = now
        setSelectedInstant(conversionEngine.currentHomeHour(now: now))
    }

    public func shiftSelectedHour(by hours: Int) {
        setSelectedInstant(conversionEngine.shiftingSelectedInstant(selectedInstant, byHours: hours))
    }

    public func shiftSelectedHomeDay(by days: Int) {
        setSelectedInstant(conversionEngine.shiftingSelectedInstant(selectedInstant, byHomeDays: days))
    }

    public func addEntry(_ entry: TimeZoneEntry) {
        guard TimeZoneListRules.canAdd(entry, to: preferences.entries) else { return }
        preferences.entries.append(entry)
        persist()
    }

    public func removeEntry(id: TimeZoneEntry.ID) {
        guard let entry = preferences.entries.first(where: { $0.id == id }), entry.isRemovable else { return }
        preferences.entries.removeAll { $0.id == id }
        preferences.entries = TimeZoneListRules.normalized(preferences.entries)
        persist()
    }

    public func moveEntry(id: TimeZoneEntry.ID, direction: MoveDirection) {
        guard let index = preferences.entries.firstIndex(where: { $0.id == id }), index > 0 else { return }
        let target: Int
        switch direction {
        case .upward:
            target = max(1, index - 1)
        case .downward:
            target = min(preferences.entries.count - 1, index + 1)
        }
        guard target != index else { return }
        let entry = preferences.entries.remove(at: index)
        preferences.entries.insert(entry, at: target)
        preferences.entries = TimeZoneListRules.normalized(preferences.entries)
        persist()
    }

    public func moveEntries(from offsets: IndexSet, to destination: Int) {
        var mutable = preferences.entries
        mutable.move(fromOffsets: offsets, toOffset: destination)
        preferences.entries = TimeZoneListRules.normalized(mutable)
        persist()
    }

    public func setTwentyFourHourClock(_ enabled: Bool) {
        preferences.usesTwentyFourHourClock = enabled
        persist()
    }

    public func resetToDefaults() {
        let currentHomeHour = conversionEngine.currentHomeHour(now: liveNow)
        preferences = UserPreferences(entries: DefaultTimeZones.entries, selectedHomeDate: currentHomeHour)
        selectedInstant = currentHomeHour
        persist()
    }

    private func setSelectedInstant(_ instant: Date) {
        selectedInstant = conversionEngine.slot(containing: instant).instant
        preferences.selectedHomeDate = selectedInstant
        persist()
    }

    private func persist() {
        persistence.save(preferences)
    }
}

public enum MoveDirection {
    case upward
    case downward
}
