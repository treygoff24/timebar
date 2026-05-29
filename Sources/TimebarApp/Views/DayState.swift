import SwiftUI

/// Whether a local hour falls in working hours, waking off-hours, or night.
/// Drives the colour band behind each hour in the alignment grid. The grid
/// legend names each state, so colour is never the only signal.
enum DayState: CaseIterable {
    case working
    case awake
    case asleep

    private enum Hours {
        static let working = 9...17
        static let morning = 6...8
        static let evening = 18...21
    }

    // Channel values are hoisted into named constants because the strict lint
    // ruleset flags raw numeric literals — even as colour-initialiser arguments.
    private enum Channel {
        static let workingRed = 0.16
        static let workingGreen = 0.50
        static let workingBlue = 0.33
        static let awakeRed = 0.55
        static let awakeGreen = 0.40
        static let awakeBlue = 0.13
        static let asleepRed = 0.16
        static let asleepGreen = 0.19
        static let asleepBlue = 0.33
    }

    private enum Palette {
        static let working = Color(red: Channel.workingRed, green: Channel.workingGreen, blue: Channel.workingBlue)
        static let awake = Color(red: Channel.awakeRed, green: Channel.awakeGreen, blue: Channel.awakeBlue)
        static let asleep = Color(red: Channel.asleepRed, green: Channel.asleepGreen, blue: Channel.asleepBlue)
    }

    static func forHour(_ hour: Int) -> Self {
        if Hours.working.contains(hour) { return .working }
        if Hours.morning.contains(hour) || Hours.evening.contains(hour) { return .awake }
        return .asleep
    }

    var fill: Color {
        switch self {
        case .working: return Palette.working
        case .awake: return Palette.awake
        case .asleep: return Palette.asleep
        }
    }

    var label: String {
        switch self {
        case .working: return "Working hours"
        case .awake: return "Awake"
        case .asleep: return "Asleep"
        }
    }
}
