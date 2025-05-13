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
}


