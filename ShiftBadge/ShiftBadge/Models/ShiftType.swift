import Foundation

enum ShiftType: String, Codable, CaseIterable, Identifiable {
    case dayShift = "Day"
    case nightShift = "Night"
    case swingShift = "Swing"
    case dayOff = "Off"
    case kellyDay = "Kelly"
    case court = "Court"
    case detail = "Detail"
    case training = "Training"
    case overtime = "OT"
    case vacation = "Vacation"
    case sick = "Sick"
    case personal = "Personal"
    case compTime = "Comp"
    case custom = "Custom"

    var id: String { rawValue }

    var isWorkDay: Bool {
        switch self {
        case .dayOff, .vacation, .sick, .personal, .compTime:
            return false
        default:
            return true
        }
    }

    var defaultColorHex: String {
        switch self {
        case .dayShift: return "#4A90D9"
        case .nightShift: return "#5C6BC0"
        case .swingShift: return "#FF8F00"
        case .dayOff: return "#9E9E9E"
        case .kellyDay: return "#78909C"
        case .court: return "#E53935"
        case .detail: return "#8D6E63"
        case .training: return "#26A69A"
        case .overtime: return "#FF6D00"
        case .vacation: return "#66BB6A"
        case .sick: return "#AB47BC"
        case .personal: return "#FFA726"
        case .compTime: return "#EC407A"
        case .custom: return "#607D8B"
        }
    }

    var abbreviation: String {
        switch self {
        case .dayShift: return "D"
        case .nightShift: return "N"
        case .swingShift: return "S"
        case .dayOff: return "—"
        case .kellyDay: return "K"
        case .court: return "C"
        case .detail: return "DT"
        case .training: return "TR"
        case .overtime: return "OT"
        case .vacation: return "V"
        case .sick: return "SK"
        case .personal: return "P"
        case .compTime: return "CT"
        case .custom: return "X"
        }
    }

    var systemIconName: String {
        switch self {
        case .dayShift: return "sun.max.fill"
        case .nightShift: return "moon.fill"
        case .swingShift: return "sun.and.horizon.fill"
        case .dayOff: return "bed.double.fill"
        case .kellyDay: return "star.fill"
        case .court: return "building.columns.fill"
        case .detail: return "shield.fill"
        case .training: return "book.fill"
        case .overtime: return "clock.fill"
        case .vacation: return "palm.tree.fill"
        case .sick: return "cross.case.fill"
        case .personal: return "person.fill"
        case .compTime: return "arrow.triangle.2.circlepath"
        case .custom: return "square.fill"
        }
    }
}
