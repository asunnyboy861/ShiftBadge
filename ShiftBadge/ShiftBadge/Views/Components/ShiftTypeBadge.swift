import SwiftUI

struct ShiftTypeBadge: View {
    let shiftType: ShiftType
    var customLabel: String = ""

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: shiftType.systemIconName)
                .font(.caption2)
            Text(customLabel.isEmpty ? shiftType.abbreviation : customLabel)
                .font(.caption2)
                .fontWeight(.semibold)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(Color(hex: shiftType.defaultColorHex).opacity(0.2))
        .foregroundColor(Color(hex: shiftType.defaultColorHex))
        .cornerRadius(4)
    }
}
