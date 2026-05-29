import Foundation

public struct UserPreferences: Codable, Equatable, Sendable {
    public var entries: [TimeZoneEntry]
    public var usesTwentyFourHourClock: Bool
    public var selectedHomeDate: Date?

    public init(
        entries: [TimeZoneEntry] = DefaultTimeZones.entries,
        usesTwentyFourHourClock: Bool = false,
        selectedHomeDate: Date? = nil
    ) {
        self.entries = entries
        self.usesTwentyFourHourClock = usesTwentyFourHourClock
        self.selectedHomeDate = selectedHomeDate
    }
}
