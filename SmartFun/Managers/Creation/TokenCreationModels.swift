//
//  TokenCreationModels.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-07-10.
//

import Foundation
import BigInt

struct CreationInitCodeHashModel: Decodable {
    var task_id: String?
    var salt: String?
}

struct PermitSignature {
    let deadline: BigUInt
    let r: Data
    let s: Data
    let v: UInt8
}

struct EIP712Domain: Codable {
    let name: String
    let version: String
    let chainId: BigUInt
    let verifyingContract: String
    
    enum CodingKeys: String, CodingKey {
        case name, version, chainId, verifyingContract
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(version, forKey: .version)
        try container.encodeNumeric(chainId, forKey: .chainId)
        try container.encode(verifyingContract, forKey: .verifyingContract)
    }
}

struct PermitMessage: Codable {
    let owner: String
    let spender: String
    let value: BigUInt
    let nonce: BigUInt
    let deadline: BigUInt
    
    enum CodingKeys: String, CodingKey {
        case owner, spender, value, nonce, deadline
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(owner, forKey: .owner)
        try container.encode(spender, forKey: .spender)
        try container.encodeNumeric(value, forKey: .value)
        try container.encodeNumeric(nonce, forKey: .nonce)
        try container.encodeNumeric(deadline, forKey: .deadline)
    }
}

struct TypedPermitData: Codable {
    let types: [String: [[String: String]]]
    let primaryType: String
    let domain: EIP712Domain
    let message: PermitMessage
}

struct OraTokenData: Codable {
    let nonce: BigUInt
    let eip712Domain: EIP712Domain
}
