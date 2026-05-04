import SwiftUI
import SwiftData

struct CalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Shift.date) private var shifts: [Shift]
    @State private var viewModel = CalendarViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                monthHeader
                weekdayHeader
                calendarGrid
                shiftList
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text(viewModel.displayedMonth.monthName + " " + viewModel.displayedMonth.yearString)
                        .font(.title2.bold())
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button { viewModel.today() } label: {
                        Image(systemName: "circle.fill")
                    }
                    Button { viewModel.previousMonth() } label: {
                        Image(systemName: "chevron.left")
                    }
                    Button { viewModel.nextMonth() } label: {
                        Image(systemName: "chevron.right")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingShiftDetail) {
                if let shift = viewModel.selectedShift {
                    ShiftDetailView(shift: shift)
                }
            }
        }
    }

    private var monthHeader: some View {
        HStack {
            Spacer()
        }
        .padding(.horizontal)
    }

    private var weekdayHeader: some View {
        HStack(spacing: 0) {
            ForEach(Calendar.current.shortWeekdaySymbols, id: \.self) { symbol in
                Text(symbol)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
    }

    private var calendarGrid: some View {
        let days = viewModel.calendarGridDays(for: viewModel.displayedMonth)
        let rows = days.count / 7

        return VStack(spacing: 2) {
            ForEach(0..<rows, id: \.self) { rowIndex in
                HStack(spacing: 2) {
                    ForEach(0..<7, id: \.self) { colIndex in
                        let index = rowIndex * 7 + colIndex
                        if index < days.count, let date = days[index] {
                            CalendarDayCell(
                                date: date,
                                shifts: viewModel.shiftsForDate(date, allShifts: shifts),
                                isSelected: date.isSameDay(as: viewModel.selectedDate),
                                isToday: date.isSameDay(as: Date()),
                                isCurrentMonth: date.isSameDay(as: viewModel.displayedMonth.startOfMonth) ||
                                    (date >= viewModel.displayedMonth.startOfMonth && date <= viewModel.displayedMonth.endOfMonth)
                            )
                            .onTapGesture {
                                viewModel.selectedDate = date
                            }
                        } else {
                            Color.clear
                                .frame(maxWidth: .infinity)
                                .aspectRatio(1, contentMode: .fit)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 8)
    }

    private var shiftList: some View {
        let dayShifts = viewModel.shiftsForDate(viewModel.selectedDate, allShifts: shifts)

        return List {
            Section {
                if dayShifts.isEmpty {
                    Text("No shifts scheduled")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(dayShifts) { shift in
                        Button {
                            viewModel.selectedShift = shift
                            viewModel.showingShiftDetail = true
                        } label: {
                            ShiftRow(shift: shift)
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            modelContext.delete(dayShifts[index])
                        }
                    }
                }
            } header: {
                Text(viewModel.selectedDate, style: .date)
            }
        }
        .listStyle(.plain)
        .frame(maxHeight: 300)
    }
}

struct CalendarDayCell: View {
    let date: Date
    let shifts: [Shift]
    let isSelected: Bool
    let isToday: Bool
    let isCurrentMonth: Bool

    var body: some View {
        VStack(spacing: 2) {
            Text("\(date.dayNumber)")
                .font(.caption)
                .fontWeight(isToday ? .bold : .regular)
                .foregroundColor(isSelected ? .white : (isCurrentMonth ? .primary : .secondary))

            if shifts.isEmpty {
                Circle()
                    .fill(Color.clear)
                    .frame(width: 4, height: 4)
            } else {
                HStack(spacing: 1) {
                    ForEach(shifts.prefix(3)) { shift in
                        Circle()
                            .fill(Color(hex: shift.colorHex))
                            .frame(width: 4, height: 4)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(1, contentMode: .fit)
        .background(isSelected ? Color.accentColor : (isToday ? Color.accentColor.opacity(0.1) : Color.clear))
        .cornerRadius(8)
    }
}

struct ShiftRow: View {
    let shift: Shift

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(hex: shift.colorHex))
                .frame(width: 4, height: 40)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    ShiftTypeBadge(shiftType: shift.shiftType, customLabel: shift.customLabel)
                    if shift.isOvertime {
                        Text("OT")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.orange)
                    }
                }
                Text("\(Date().timeString(hour: shift.startHour, minute: shift.startMinute)) — \(Date().timeString(hour: shift.endHour, minute: shift.endMinute))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Text(String(format: "%.1fh", shift.hoursWorked))
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}
