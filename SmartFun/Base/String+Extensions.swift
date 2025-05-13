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
}

func convertTokenHexToDecimal(_ hex: String, decimals: Int = 18) -> Decimal {
    let hexStr = hex.stripHexPrefix()
    guard let bigInt = BigUInt(hexStr, radix: 16) else { return 0 }

    let base = pow(10.0, decimals)
    let balanceDecimal = Decimal(string: bigInt.description) ?? 0
    return balanceDecimal / base
}
