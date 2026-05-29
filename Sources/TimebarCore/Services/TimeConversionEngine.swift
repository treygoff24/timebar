import Foundation

public struct TimeConversionEngine: Sendable {
    public let homeTimeZone: TimeZone

    private enum Constants {
        /// Number of seconds in one minute.
        static let secondsPerMinute = 60
        /// Number of minutes in one hour.
        static let minutesPerHour = 60
    }

    public init(homeTimeZone: TimeZone) {
        self.homeTimeZone = homeTimeZone
    }

    public func slot(containing instant: Date) -> TimelineSlot {
        let calendar = Calendar.gregorian(timeZone: homeTimeZone)
        let startOfHour = calendar.dateInterval(of: .hour, for: instant)?.start ?? instant
        return TimelineSlot(instant: startOfHour)
    }

    public func slots(forHomeDateContaining selectedDate: Date, hourCount: Int = 24) -> [TimelineSlot] {
        guard hourCount > 0 else {
            return []
        }

        let calendar = Calendar.gregorian(timeZone: homeTimeZone)
        let startOfDay = calendar.startOfDay(for: selectedDate)

        return (0..<hourCount).map { offset in
            TimelineSlot(
                instant: startOfDay.addingTimeInterval(
                    TimeInterval(offset * Constants.minutesPerHour * Constants.secondsPerMinute)
                )
            )
        }
    }

    public func currentHomeHour(now: Date = Date()) -> Date {
        Calendar.gregorian(timeZone: homeTimeZone).dateInterval(of: .hour, for: now)?.start ?? now
    }

    public func shiftingSelectedInstant(_ selectedInstant: Date, byHours hours: Int) -> Date {
        Calendar.gregorian(timeZone: homeTimeZone).date(
            byAdding: .hour,
            value: hours,
            to: selectedInstant
        ) ?? selectedInstant
    }

    public func shiftingSelectedInstant(_ selectedInstant: Date, byHomeDays days: Int) -> Date {
        Calendar.gregorian(timeZone: homeTimeZone).date(
            byAdding: .day,
            value: days,
            to: selectedInstant
        ) ?? selectedInstant
    }
}

public extension Calendar {
    static func gregorian(timeZone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US_POSIX")
        calendar.timeZone = timeZone
        return calendar
    }
}
