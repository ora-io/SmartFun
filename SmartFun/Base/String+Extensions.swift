//
//  String+Extensions.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-13.
//

import Foundation
import BigInt

extension String {
    func stripHexPrefix() -> String {
        hasPrefix("0x") ? String(dropFirst(2)) : self
    }
    
    func convertTokenHexToDecimal(decimals: Int = 18, precision: Int = 6) -> String? {
        let hexStr = self.stripHexPrefix()
        guard let bigInt = BigUInt(hexStr, radix: 16) else { return nil }

        let base = pow(10.0, decimals)
        let balanceDecimal = Decimal(string: bigInt.description) ?? 0
        let result = balanceDecimal / base
        
        return String(format: "%.\(precision)f", (result as NSDecimalNumber).doubleValue)
    }
    
    var isValidEmail: Bool {
        guard !self.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return false
        }
        let pattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        let regex = try! NSRegularExpression(pattern: pattern, options: [])
        let range = NSRange(location: 0, length: self.utf16.count)
        return regex.firstMatch(in: self, range: range) != nil
    }
}


