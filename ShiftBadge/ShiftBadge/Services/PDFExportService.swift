import UIKit
import PDFKit

struct PDFExportService {
    static func generateShiftReport(shifts: [Shift], month: Date) -> Data? {
        let pageWidth: CGFloat = 612
        let pageHeight: CGFloat = 792
        let margin: CGFloat = 50
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight))

        let data = renderer.pdfData { context in
            context.beginPage()

            var y: CGFloat = margin

            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 24),
                .foregroundColor: UIColor.black
            ]

            let headerAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 14),
                .foregroundColor: UIColor.darkGray
            ]

            let bodyAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12),
                .foregroundColor: UIColor.black
            ]

            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "MMMM yyyy"
            let title = "ShiftBadge Report — \(dateFormatter.string(from: month))"
            title.draw(at: CGPoint(x: margin, y: y), withAttributes: titleAttributes)
            y += 40

            let headers = "Date          Type        Start    End        Hours    OT"
            headers.draw(at: CGPoint(x: margin, y: y), withAttributes: headerAttributes)
            y += 25

            let sortedShifts = shifts.sorted { $0.date < $1.date }
            dateFormatter.dateFormat = "MM/dd/yyyy"

            for shift in sortedShifts {
                if y > pageHeight - margin {
                    context.beginPage()
                    y = margin
                }

                let startTime = Date().timeString(hour: shift.startHour, minute: shift.startMinute)
                let endTime = Date().timeString(hour: shift.endHour, minute: shift.endMinute)
                let line = String(format: "%-12s  %-10s  %-7s  %-9s  %5.1f    %@",
                                  dateFormatter.string(from: shift.date),
                                  shift.shiftType.rawValue,
                                  startTime,
                                  endTime,
                                  shift.hoursWorked,
                                  shift.isOvertime ? "Yes" : "No")
                line.draw(at: CGPoint(x: margin, y: y), withAttributes: bodyAttributes)
                y += 20
            }

            y += 20
            let totalHours = sortedShifts.reduce(0.0) { $0 + $1.hoursWorked }
            let otHours = sortedShifts.filter { $0.isOvertime }.reduce(0.0) { $0 + $1.hoursWorked }
            let summary = String(format: "Total Hours: %.1f   |   Overtime Hours: %.1f", totalHours, otHours)
            summary.draw(at: CGPoint(x: margin, y: y), withAttributes: headerAttributes)
        }

        return data
    }

    static func sharePDF(data: Data, month: Date) -> UIActivityViewController {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM"
        let fileName = "ShiftBadge_\(dateFormatter.string(from: month)).pdf"

        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        try? data.write(to: tempURL)

        return UIActivityViewController(activityItems: [tempURL], applicationActivities: nil)
    }
}
