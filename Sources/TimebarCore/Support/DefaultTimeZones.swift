import Foundation

public enum DefaultTimeZones {
    /// Stable identity for the pinned home row. The home's city and zone track
    /// the user's system timezone, but this UUID and the `isHome` flag never
    /// change — that identity is what `TimeZoneListRules` and persistence repair
    /// key on, so the home stays non-removable wherever the user happens to be.
    public static let homeID = fixedUUID("00000000-0000-0000-0000-000000000001")

    /// The pinned, non-removable home row, anchored to the user's current
    /// system timezone (`TimeZone.current`) on first launch.
    public static let home: TimeZoneEntry = makeHome(for: .current)

    /// Builds the home row for a specific timezone. Split out from `home` so
    /// tests can pin a deterministic zone rather than the test machine's.
    public static func makeHome(for timeZone: TimeZone) -> TimeZoneEntry {
        TimeZoneEntry(
            displayName: TimeZoneEntry.displayLabels(forIdentifier: timeZone.identifier).city,
            subtitle: "Local time zone",
            timeZoneIdentifier: timeZone.identifier,
            isHome: true,
            id: homeID
        )
    }

    public static let entries: [TimeZoneEntry] = [
        home,
        TimeZoneEntry(
            displayName: "San Francisco",
            subtitle: "United States, California",
            timeZoneIdentifier: "America/Los_Angeles",
            id: fixedUUID("00000000-0000-0000-0000-000000000002")
        ),
        TimeZoneEntry(
            displayName: "New York",
            subtitle: "United States, New York",
            timeZoneIdentifier: "America/New_York",
            id: fixedUUID("00000000-0000-0000-0000-000000000003")
        ),
        TimeZoneEntry(
            displayName: "London",
            subtitle: "United Kingdom",
            timeZoneIdentifier: "Europe/London",
            id: fixedUUID("00000000-0000-0000-0000-000000000004")
        ),
        TimeZoneEntry(
            displayName: "Tokyo",
            subtitle: "Japan",
            timeZoneIdentifier: "Asia/Tokyo",
            id: fixedUUID("00000000-0000-0000-0000-000000000005")
        ),
    ]
}

/// Builds a `UUID` from a compile-time-constant seed string, trapping if the
/// literal is ever malformed. Used only for the fixed identifiers above, which
/// are known-valid — the trap documents that invariant rather than masking a
/// runtime input.
private func fixedUUID(_ string: String) -> UUID {
    guard let uuid = UUID(uuidString: string) else {
        preconditionFailure("Invalid hardcoded UUID string: \(string)")
    }
    return uuid
}
