import Foundation

public enum TimeFormatting {
    public static func string(for date: Date, in timeZone: TimeZone, dateFormat: String) -> String {
        formatter(dateFormat: dateFormat, timeZone: timeZone).string(from: date)
    }

    public static func timeString(
        for date: Date,
        in timeZone: TimeZone,
        usesTwentyFourHourClock: Bool
    ) -> String {
        string(for: date, in: timeZone, dateFormat: usesTwentyFourHourClock ? "HH:mm" : "h:mma")
            .lowercased()
    }

    public static func dateString(for date: Date, in timeZone: TimeZone) -> String {
        string(for: date, in: timeZone, dateFormat: "EEE, MMM d")
    }

    public static func abbreviation(for date: Date, in timeZone: TimeZone) -> String {
        timeZone.abbreviation(for: date) ?? timeZone.identifier
    }

    private static func formatter(dateFormat: String, timeZone: TimeZone) -> DateFormatter {
        let key = "timebar.dateFormatter.\(dateFormat).\(timeZone.identifier)"
        let dictionary = Thread.current.threadDictionary

        if let cached = dictionary[key] as? DateFormatter {
            return cached
        }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timeZone
        formatter.dateFormat = dateFormat
        dictionary[key] = formatter
        return formatter
    }
}
