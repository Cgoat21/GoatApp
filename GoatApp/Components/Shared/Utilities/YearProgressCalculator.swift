//
//  YearProgressCalculator.swift
//  GoatApp
//
//  Calculates year progress percentage
//

import Foundation

struct YearProgressCalculator {
    static func calculate() -> Double {
        let calendar = Calendar.current
        let now = Date()
        
        guard let startOfYear = calendar.date(from: calendar.dateComponents([.year], from: now)),
              let endOfYear = calendar.date(byAdding: .year, value: 1, to: startOfYear),
              let daysInYear = calendar.dateComponents([.day], from: startOfYear, to: endOfYear).day,
              let daysPassed = calendar.dateComponents([.day], from: startOfYear, to: now).day else {
            return 0.0
        }
        
        return Double(daysPassed) / Double(daysInYear)
    }
}

