import Foundation

public struct TimeZoneCatalog: Sendable {
    public static let `default` = Self(
        entries: DefaultTimeZones.entries.filter { !$0.isHome }
    )

    public let entries: [TimeZoneEntry]

    public init(entries: [TimeZoneEntry]) {
        self.entries = entries
    }

    private enum Constants {
        /// Best rank: the query exactly matches the display name.
        static let exactDisplayNameRank = 0
        /// The display name has the query as an anchored (prefix) match.
        static let displayNamePrefixRank = 1
        /// The display name contains the query somewhere within it.
        static let displayNameContainsRank = 2
        /// Only the subtitle contains the query.
        static let subtitleContainsRank = 3
        /// Worst rank: no meaningful match (or entry not in the catalog).
        static let noMatchRank = 4

        /// Mask retaining the low 48 bits of the hash for the UUID tail.
        static let uuidTailMask: UInt64 = 0x0000_FFFF_FFFF_FFFF
        /// Bit shift selecting the hash bits used for the third UUID group.
        static let uuidGroup3Shift: UInt64 = 48
        /// Bit shift selecting the hash bits used for the fourth UUID group.
        static let uuidGroup4Shift: UInt64 = 32
        /// Mask retaining 16 bits for a UUID group.
        static let uuidGroupMask: UInt64 = 0xFFFF
    }

    public func search(_ query: String) -> [TimeZoneEntry] {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedQuery = normalizedTimeZoneSearchText(trimmedQuery)
        guard !normalizedQuery.isEmpty else {
            return entries
        }

        let catalogMatches = entries.filter { entry in
            entry.matches(normalizedQuery)
        }
        let fallbackMatches = fallbackEntries(matching: normalizedQuery)

        var seenIDs = Set<UUID>()
        var seenIdentifiersAndNames = Set<String>()

        return (catalogMatches + fallbackMatches)
            .filter { entry in
                let identifierAndName = "\(entry.timeZoneIdentifier)|\(entry.displayName)"
                guard !seenIDs.contains(entry.id),
                    !seenIdentifiersAndNames.contains(identifierAndName)
                else {
                    return false
                }

                seenIDs.insert(entry.id)
                seenIdentifiersAndNames.insert(identifierAndName)
                return true
            }
            .sorted { lhs, rhs in
                let lhsRank = rank(lhs, for: normalizedQuery)
                let rhsRank = rank(rhs, for: normalizedQuery)

                if lhsRank != rhsRank {
                    return lhsRank < rhsRank
                }

                return lhs.displayName.localizedCaseInsensitiveCompare(rhs.displayName) == .orderedAscending
            }
    }

    private func fallbackEntries(matching query: String) -> [TimeZoneEntry] {
        TimeZone.knownTimeZoneIdentifiers
            .map(Self.entry(forIdentifier:))
            .filter { entry in
                entry.matches(query)
            }
            .filter { entry in
                !entries.contains { existing in
                    existing.timeZoneIdentifier == entry.timeZoneIdentifier
                        && existing.displayName == entry.displayName
                }
            }
            .filter { entry in
                !TimeZoneListRules.isHomeEquivalent(entry)
            }
    }

    private func rank(_ entry: TimeZoneEntry, for query: String) -> Int {
        guard entries.contains(where: { $0.id == entry.id }) else {
            return Constants.noMatchRank
        }

        if entry.displayName.caseInsensitiveCompare(query) == .orderedSame {
            return Constants.exactDisplayNameRank
        }

        if entry.displayName.range(of: query, options: [.caseInsensitive, .anchored]) != nil {
            return Constants.displayNamePrefixRank
        }

        if entry.displayName.localizedCaseInsensitiveContains(query) {
            return Constants.displayNameContainsRank
        }

        if entry.subtitle.localizedCaseInsensitiveContains(query) {
            return Constants.subtitleContainsRank
        }

        return Constants.noMatchRank
    }

    private static func entry(forIdentifier identifier: String) -> TimeZoneEntry {
        let labels = TimeZoneEntry.displayLabels(forIdentifier: identifier)

        return TimeZoneEntry(
            displayName: labels.city,
            subtitle: labels.region,
            timeZoneIdentifier: identifier,
            id: UUID(uuidString: stableUUIDString(for: identifier)) ?? UUID()
        )
    }

    private static func stableUUIDString(for identifier: String) -> String {
        let hash = fnv1a64(identifier)
        let tail = String(format: "%012llx", hash & Constants.uuidTailMask)
        let group3 = String(format: "%04llx", (hash >> Constants.uuidGroup3Shift) & Constants.uuidGroupMask)
        let group4 = String(format: "%04llx", (hash >> Constants.uuidGroup4Shift) & Constants.uuidGroupMask)
        return "10000000-0000-\(group3)-\(group4)-\(tail)"
    }

    private static func fnv1a64(_ string: String) -> UInt64 {
        let prime: UInt64 = 1_099_511_628_211
        var hash: UInt64 = 14_695_981_039_346_656_037

        for byte in string.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* prime
        }

        return hash
    }
}

private func normalizedTimeZoneSearchText(_ value: String) -> String {
    let folded = value.folding(
        options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
    let separated = folded.unicodeScalars.map { scalar in
        CharacterSet.alphanumerics.contains(scalar) ? String(scalar) : " "
    }

    return
        separated
        .joined()
        .split(whereSeparator: \.isWhitespace)
        .joined(separator: " ")
}

private extension TimeZoneEntry {
    func matches(_ query: String) -> Bool {
        let normalizedQuery = normalizedTimeZoneSearchText(query)
        guard !normalizedQuery.isEmpty else {
            return false
        }

        return normalizedTimeZoneSearchText("\(displayName) \(subtitle) \(timeZoneIdentifier)")
            .contains(normalizedQuery)
    }
}
