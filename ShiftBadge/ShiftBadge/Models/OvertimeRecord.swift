import SwiftData
import Foundation

@Model
final class OvertimeRecord {
    var id: UUID = UUID()
    var date: Date = Date()
    var hours: Double = 0
    var rate: Double = 1.5
    var isFLSA7k: Bool = false
    var flsaPeriodStart: Date = Date()
    var flsaPeriodEnd: Date = Date()
    var flsaThreshold: Double = 171
    var notes: String = ""

    init(date: Date, hours: Double, rate: Double = 1.5, isFLSA7k: Bool = false,
         flsaPeriodStart: Date = Date(), flsaPeriodEnd: Date = Date(),
         flsaThreshold: Double = 171) {
        self.id = UUID()
        self.date = date
        self.hours = hours
        self.rate = rate
        self.isFLSA7k = isFLSA7k
        self.flsaPeriodStart = flsaPeriodStart
        self.flsaPeriodEnd = flsaPeriodEnd
        self.flsaThreshold = flsaThreshold
        self.notes = ""
    }
}
