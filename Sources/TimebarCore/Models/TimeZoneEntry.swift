import Foundation

public struct TimeZoneEntry: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var displayName: String
    public var subtitle: String
    public var timeZoneIdentifier: String
    public var isHome: Bool

    public var isRemovable: Bool {
        !isHome
    }

    public init(
        displayName: String,
        subtitle: String,
        timeZoneIdentifier: String,
        isHome: Bool = false,
        id: UUID = UUID()
    ) {
        self.id = id
        self.displayName = displayName
        self.subtitle = subtitle
        self.timeZoneIdentifier = timeZoneIdentifier
        self.isHome = isHome
    }

    /// Human-friendly city and region labels derived from an IANA timezone
    /// identifier such as `America/Argentina/Buenos_Aires`. The city is the
    /// last path component with underscores turned into spaces and each word
    /// title-cased (`Buenos Aires`); the region is the leading components
    /// rejoined (`America/Argentina`), falling back to the whole identifier
    /// when there is no region prefix (e.g. `UTC`). Shared by the auto-detected
    /// home row and the Foundation identifier fallback in `TimeZoneCatalog`.
    public static func displayLabels(forIdentifier identifier: String) -> (city: String, region: String) {
        let parts = identifier.split(separator: "/").map(String.init)
        let city = parts.last.map(titleCasedComponent) ?? identifier
        let region = parts.dropLast().joined(separator: "/")
        return (city, region.isEmpty ? identifier : region)
    }

    private static func titleCasedComponent(_ component: String) -> String {
        component
            .replacingOccurrences(of: "_", with: " ")
            .split(separator: " ")
            .map { word in word.prefix(1).uppercased() + word.dropFirst().lowercased() }
            .joined(separator: " ")
    }
}
