import Foundation

public struct TimeZonePersistence {
    public static let userPreferencesKey = "timebar.userPreferences.v1"

    private let defaults: UserDefaults
    private let key: String
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(defaults: UserDefaults = .standard, key: String = Self.userPreferencesKey) {
        self.defaults = defaults
        self.key = key

        let jsonEncoder = JSONEncoder()
        jsonEncoder.dateEncodingStrategy = .iso8601
        self.encoder = jsonEncoder

        let jsonDecoder = JSONDecoder()
        jsonDecoder.dateDecodingStrategy = .iso8601
        self.decoder = jsonDecoder
    }

    public func load() -> UserPreferences {
        guard let data = defaults.data(forKey: key),
            let decoded = try? decoder.decode(UserPreferences.self, from: data)
        else {
            return UserPreferences()
        }

        return normalized(decoded)
    }

    public func save(_ preferences: UserPreferences) {
        guard let data = try? encoder.encode(normalized(preferences)) else {
            return
        }

        defaults.set(data, forKey: key)
    }

    private func normalized(_ preferences: UserPreferences) -> UserPreferences {
        var normalized = preferences
        normalized.entries = TimeZoneListRules.normalized(preferences.entries)
        return normalized
    }
}
