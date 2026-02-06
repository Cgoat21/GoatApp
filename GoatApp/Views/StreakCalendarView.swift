//
//  StreakCalendarView.swift
//  GoatApp
//
//  Calendar view for premium users to track streak completion by day.
//

import SwiftUI

struct StreakCalendarView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState
    
    @State private var displayedMonth: Date = Date()
    
    private let calendar = Calendar.current
    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = TimeZone.current
        return f
    }()
    
    private var monthYearTitle: String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f.string(from: displayedMonth)
    }
    
    private var weekdaySymbols: [String] {
        calendar.shortWeekdaySymbols
    }
    
    private func dateString(for date: Date) -> String {
        dateFormatter.string(from: date)
    }
    
    private func isCompleted(_ date: Date) -> Bool {
        appState.streakCompletedDates.contains(dateString(for: date))
    }
    
    private var monthDays: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: displayedMonth),
              let first = calendar.date(from: calendar.dateComponents([.year, .month], from: displayedMonth)) else {
            return []
        }
        let firstWeekday = calendar.component(.weekday, from: first) // 1 = Sunday
        let leadingBlanks = firstWeekday - 1
        var days: [Date?] = (0..<leadingBlanks).map { _ in nil }
        for day in range {
            if let d = calendar.date(byAdding: .day, value: day - 1, to: first) {
                days.append(d)
            }
        }
        return days
    }
    
    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    // Header with streak summary
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Streak Calendar")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.white)
                            Spacer()
                        }
                        Text("Days you swiped through a fact")
                            .font(.system(size: 15, weight: .regular))
                            .foregroundColor(.white.opacity(0.85))
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    
                    // Current streak pill
                    HStack(spacing: 8) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.orange, Color(red: 1.0, green: 0.5, blue: 0.2)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        Text("\(appState.streakCount) day streak")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(Color.white.opacity(0.15))
                    )
                    .padding(.horizontal, 20)
                    
                    // Calendar card
                    VStack(spacing: 16) {
                        // Month navigation
                        HStack {
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    displayedMonth = calendar.date(byAdding: .month, value: -1, to: displayedMonth) ?? displayedMonth
                                }
                            } label: {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Theme.darkGreenIcon)
                                    .frame(width: 44, height: 44)
                            }
                            .buttonStyle(.plain)
                            
                            Spacer()
                            Text(monthYearTitle)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Theme.buttonTextDark)
                            Spacer()
                            
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    displayedMonth = calendar.date(byAdding: .month, value: 1, to: displayedMonth) ?? displayedMonth
                                }
                            } label: {
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Theme.darkGreenIcon)
                                    .frame(width: 44, height: 44)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 8)
                        
                        // Go to today button - one tap to jump to current month
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                displayedMonth = Date()
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "flame.fill")
                                    .font(.system(size: 12))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color.orange, Color(red: 1.0, green: 0.5, blue: 0.2)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                Text("Today")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Theme.darkGreenIcon)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(Theme.darkGreenIcon.opacity(0.15))
                            )
                        }
                        .buttonStyle(.plain)
                        .frame(maxWidth: .infinity)
                        
                        // Weekday headers
                        HStack(spacing: 0) {
                            ForEach(weekdaySymbols, id: \.self) { symbol in
                                Text(symbol)
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(Theme.buttonTextDark.opacity(0.7))
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .padding(.bottom, 8)
                        
                        // Days grid
                        let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)
                        LazyVGrid(columns: columns, spacing: 10) {
                            ForEach(Array(monthDays.enumerated()), id: \.offset) { _, date in
                                if let date = date {
                                    DayCell(
                                        day: calendar.component(.day, from: date),
                                        isCompleted: isCompleted(date),
                                        isToday: calendar.isDateInToday(date)
                                    )
                                } else {
                                    Color.clear
                                        .frame(height: 44)
                                }
                            }
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(Color.white)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color.black.opacity(0.06), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
                    .padding(.horizontal, 20)
                    
                    // Legend
                    HStack(spacing: 20) {
                        HStack(spacing: 6) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Theme.darkGreenIcon.opacity(0.35))
                                .frame(width: 20, height: 20)
                            Text("Completed")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))
                        }
                        HStack(spacing: 6) {
                            Circle()
                                .stroke(Theme.darkGreenIcon, lineWidth: 2)
                                .frame(width: 20, height: 20)
                            Text("Today")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 4)
                    
                    Spacer(minLength: 32)
                }
                .padding(.bottom, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Streak")
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
    }
}

// MARK: - Day Cell

private struct DayCell: View {
    let day: Int
    let isCompleted: Bool
    let isToday: Bool
    
    var body: some View {
        ZStack {
            if isCompleted {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Theme.darkGreenIcon.opacity(0.2))
            }
            if isToday {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Theme.darkGreenIcon, lineWidth: 2)
            }
            VStack(spacing: 2) {
                Text("\(day)")
                    .font(.system(size: 14, weight: isToday ? .bold : .medium))
                    .foregroundColor(Theme.buttonTextDark)
                if isCompleted {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.orange, Color(red: 1.0, green: 0.5, blue: 0.2)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
            }
        }
        .frame(height: 44)
    }
}

#Preview {
    NavigationStack {
        StreakCalendarView()
            .environmentObject(Router())
            .environmentObject(AppState())
    }
}
