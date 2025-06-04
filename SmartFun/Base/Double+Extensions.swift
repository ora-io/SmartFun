//
//  Double+Extensions.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-04.
//

import Foundation

extension Double {
    func formattedWithCommasAndTwoDecimals() -> String? {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        if self.truncatingRemainder(dividingBy: 1) == 0 {
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = 0
        } else {
            formatter.minimumFractionDigits = 2
            formatter.maximumFractionDigits = 2
        }
        return formatter.string(from: NSNumber(value: self))
    }
}
