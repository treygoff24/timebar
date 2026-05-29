import Foundation

public struct TimelineSlot: Identifiable, Equatable, Sendable {
    public let instant: Date

    public var id: Date {
        instant
    }

    public init(instant: Date) {
        self.instant = instant
    }

    public func components(in timeZone: TimeZone) -> DateComponents {
        Calendar.gregorian(timeZone: timeZone).dateComponents(
            [.year, .month, .day, .weekday, .hour, .minute],
            from: instant
        )
    }

    public func hour(in timeZone: TimeZone) -> Int {
        components(in: timeZone).hour ?? 0
    }
}
