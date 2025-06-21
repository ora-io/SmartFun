//
//  TokenTradingModels.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-18.
//

import Web3
import Web3ContractABI

// MARK: - buy
struct BuyExactInConfig: ABIEncodable {
    let token: String
    let amountOutMin: BigUInt
    let collateralAmount: BigUInt
    let tokenIn: String
    let amountIn: BigUInt
    
    func abiEncode(dynamic: Bool) -> String? {
        do {
            let addr1 = try EthereumAddress(hex: token, eip55: false)
            let addr2 = try EthereumAddress(hex: tokenIn, eip55: false)
            let args = SolidityTuple(
                .address(addr1),
                .uint(amountOutMin),
                .uint(collateralAmount),
                .address(addr2),
                .uint(amountIn)
            )
                
            return args.abiEncode(dynamic: dynamic)
            }
        catch {
            print("BuyExactInConfig ABI encoding error: \(error)")
            return nil
        }
    }
}

struct BuyExactInResponse {
    
}

// MARK: Sell
struct SellExactInConfig: ABIEncodable {
    let token: String
    let tokenAmount: BigUInt
    let amountCollateralMin: BigUInt
    
    func abiEncode(dynamic: Bool) -> String? {
        do {
            let addr1 = try EthereumAddress(hex: token, eip55: false)
            let args = SolidityTuple(
                .address(addr1),
                .uint(tokenAmount),
                .uint(amountCollateralMin)
            )
                
            return args.abiEncode(dynamic: dynamic)
            }
        catch {
            print("SellExactInConfig ABI encoding error: \(error)")
            return nil
        }
    }
}

struct SellExactInResponse {
    
}

// MARK: - EstimateTokenAmount
struct EstimateTokenAmountConfig: ABIEncodable {
    let tokenAddr: String
    let tokenIn: String
    let amountCollateral: BigUInt
    
    func abiEncode(dynamic: Bool) -> String? {
        do {
            let addr1 = try EthereumAddress(hex: tokenAddr, eip55: false)
            let addr2 = try EthereumAddress(hex: tokenIn, eip55: false)
            let args = SolidityTuple(
                .address(addr1),
                .address(addr2),
                .uint(amountCollateral)
            )
                
            return args.abiEncode(dynamic: dynamic)
            }
        catch {
            print("EstimateTokenAmountConfig ABI encoding error: \(error)")
            return nil
        }
    }
}

struct EstimateTokenAmountResponse {
    var tokensOut: BigUInt?
    var oraAmount: BigUInt?
    var creationFeeAmount: BigUInt?
    var helioFee: BigUInt?
    var dexFee: BigUInt?
    
    init?(from dict: [String: Any]) {
        guard
            let tokensOut = dict["tokensOut"] as? BigUInt,
            let oraAmount = dict["oraAmount"] as? BigUInt,
            let creationFeeAmount = dict["creationFeeAmount"] as? BigUInt,
            let helioFee = dict["helioFee"] as? BigUInt,
            let dexFee = dict["dexFee"] as? BigUInt
        else {
            return nil
        }
        self.tokensOut = tokensOut
        self.oraAmount = oraAmount
        self.creationFeeAmount = creationFeeAmount
        self.helioFee = helioFee
        self.dexFee = dexFee
    }
}

// MARK: - EstimateCollateralAmount
struct EstimateCollateralConfig: ABIEncodable {
    let tokenAddr: String
    let tokenAmount: BigUInt
    
    func abiEncode(dynamic: Bool) -> String? {
        do {
            let addr1 = try EthereumAddress(hex: tokenAddr, eip55: false)
            let args = SolidityTuple(
                .address(addr1),
                .uint(tokenAmount)
            )
            return args.abiEncode(dynamic: dynamic)
        }
        catch {
            print("EstimateCollateralConfig ABI encoding error: \(error)")
            return nil
        }
    }
}

/// 合约返回结果
struct EstimateCollateralAmountResponse {
    var collateralOut: BigUInt?
    var helioFee: BigUInt?
    var dexFee: BigUInt?
    
    init?(from dict: [String: Any]) {
        guard
            let collateralOut = dict["collateralOut"] as? BigUInt,
            let helioFee = dict["helioFee"] as? BigUInt,
            let dexFee = dict["dexFee"] as? BigUInt
        else {
            return nil
        }
        self.collateralOut = collateralOut
        self.helioFee = helioFee
        self.dexFee = dexFee
    }
}
