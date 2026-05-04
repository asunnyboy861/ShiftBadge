import SwiftData
import Foundation

enum TimeOffCategory: String, Codable, CaseIterable, Identifiable {
    case vacation = "Vacation"
    case sick = "Sick"
    case personal = "Personal"
    case compTime = "Comp Time"
    case familySick = "Family Sick"
    case bereavement = "Bereavement"
    case military = "Military"

    var id: String { rawValue }

    var systemIconName: String {
        switch self {
        case .vacation: return "palm.tree.fill"
        case .sick: return "cross.case.fill"
        case .personal: return "person.fill"
        case .compTime: return "arrow.triangle.2.circlepath"
        case .familySick: return "heart.text.square.fill"
        case .bereavement: return "heart.fill"
        case .military: return "shield.fill"
        }
    }

    var defaultColorHex: String {
        switch self {
        case .vacation: return "#66BB6A"
        case .sick: return "#AB47BC"
        case .personal: return "#FFA726"
        case .compTime: return "#EC407A"
        case .familySick: return "#EF5350"
        case .bereavement: return "#78909C"
        case .military: return "#455A64"
        }
    }
}

@Model
final class TimeOffBalance {
    var id: UUID = UUID()
    var categoryRaw: String = TimeOffCategory.vacation.rawValue
    var totalAllowed: Double = 0
    var used: Double = 0
    var carryover: Double = 0
    var periodStart: Date = Date()
    var periodEnd: Date = Date()

    var category: TimeOffCategory {
        get { TimeOffCategory(rawValue: categoryRaw) ?? .vacation }
        set { categoryRaw = newValue.rawValue }
    }

    var remaining: Double {
        totalAllowed + carryover - used
    }

    var progress: Double {
        guard totalAllowed > 0 else { return 0 }
        return min(used / totalAllowed, 1.0)
    }

    init(category: TimeOffCategory, totalAllowed: Double, used: Double = 0,
         carryover: Double = 0, periodStart: Date, periodEnd: Date) {
        self.id = UUID()
        self.categoryRaw = category.rawValue
        self.totalAllowed = totalAllowed
        self.used = used
        self.carryover = carryover
        self.periodStart = periodStart
        self.periodEnd = periodEnd
    }
}
