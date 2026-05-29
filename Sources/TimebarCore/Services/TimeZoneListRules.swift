import Foundation

public enum TimeZoneListRules {
    public static func isHomeEquivalent(_ entry: TimeZoneEntry) -> Bool {
        let hasHomeID = entry.id == DefaultTimeZones.home.id
        let hasCanonicalHomeTuple =
            entry.displayName == DefaultTimeZones.home.displayName
            && entry.timeZoneIdentifier == DefaultTimeZones.home.timeZoneIdentifier

        return hasHomeID || entry.isHome || hasCanonicalHomeTuple
    }

    public static func canAdd(_ entry: TimeZoneEntry, to entries: [TimeZoneEntry]) -> Bool {
        guard !isHomeEquivalent(entry) else {
            return false
        }

        return !entries.contains { existing in
            existing.id == entry.id
        }
    }

    public static func normalized(_ entries: [TimeZoneEntry]) -> [TimeZoneEntry] {
        let nonHomeEntries = entries.filter { entry in
            !isHomeEquivalent(entry)
        }

        return [DefaultTimeZones.home] + nonHomeEntries
    }
}
