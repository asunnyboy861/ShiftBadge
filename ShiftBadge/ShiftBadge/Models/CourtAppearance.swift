import SwiftData
import Foundation

@Model
final class CourtAppearance {
    var id: UUID = UUID()
    var date: Date = Date()
    var caseNumber: String = ""
    var courtName: String = ""
    var startTime: Date = Date()
    var durationHours: Double = 4.0
    var notes: String = ""
    var isConflictDetected: Bool = false

    init(date: Date, caseNumber: String = "", courtName: String = "",
         startTime: Date = Date(), durationHours: Double = 4.0) {
        self.id = UUID()
        self.date = date
        self.caseNumber = caseNumber
        self.courtName = courtName
        self.startTime = startTime
        self.durationHours = durationHours
        self.notes = ""
        self.isConflictDetected = false
    }
}
