//
//  Data+Extensions.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-07.
//

import CryptoSwift
import Foundation

extension Data {
    func keccak256() -> Data {
        let bytes = SHA3(variant: .keccak256).calculate(for: [UInt8](self))
        return Data(bytes)
    }
}
