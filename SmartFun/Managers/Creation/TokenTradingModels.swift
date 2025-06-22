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

struct BuyUniswapV3OutputSingleConfig: ABIEncodable {
    let tokenIn: String
    let tokenOut: String
    let fee: BigUInt
    let recipient: String
    let amountOut: BigUInt
    let amountInMaximum: BigUInt
    let sqrtPriceLimitX96: BigUInt
    
    func abiEncode(dynamic: Bool) -> String? {
        do {
            let addr1 = try EthereumAddress(hex: tokenIn, eip55: false)
            let addr2 = try EthereumAddress(hex: tokenOut, eip55: false)
            let addr3 = try EthereumAddress(hex: recipient, eip55: false)
            let args = SolidityTuple(
                .address(addr1),
                .address(addr2),
                .uint(fee),
                .address(addr3),
                .uint(amountOut),
                .uint(amountInMaximum),
                .uint(sqrtPriceLimitX96)
            )
                
            return args.abiEncode(dynamic: dynamic)
            }
        catch {
            print("UniswapV3 Output Single ABI encoding error: \(error)")
            return nil
        }
    }
}


struct BuyUniswapV3InputSingleConfig: ABIEncodable {
    let tokenIn: String
    let tokenOut: String
    let fee: BigUInt
    let recipient: String
    let amountIn: BigUInt
    let amountOutMinimum: BigUInt
    let sqrtPriceLimitX96: BigUInt
    
    func abiEncode(dynamic: Bool) -> String? {
        do {
            let addr1 = try EthereumAddress(hex: tokenIn, eip55: false)
            let addr2 = try EthereumAddress(hex: tokenOut, eip55: false)
            let addr3 = try EthereumAddress(hex: recipient, eip55: false)
            let args = SolidityTuple(
                .address(addr1),
                .address(addr2),
                .uint(fee),
                .address(addr3),
                .uint(amountIn),
                .uint(amountOutMinimum),
                .uint(sqrtPriceLimitX96)
            )
                
            return args.abiEncode(dynamic: dynamic)
            }
        catch {
            print("UniswapV3 Input Single ABI encoding error: \(error)")
            return nil
        }
    }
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

// MARK: - UniswapV3
struct UniswapV3QuoteConfig: ABIEncodable {
    let tokenIn: String
    let tokenOut: String
    let fee: UInt32
    let amountIn: BigUInt
    let sqrtPriceLimitX96: BigUInt
    
    func abiEncode(dynamic: Bool) -> String? {
        do {
            let tokenInAddr = try EthereumAddress(hex: tokenIn, eip55: false)
            let tokenOutAddr = try EthereumAddress(hex: tokenOut, eip55: false)
            let args = SolidityTuple(
                .address(tokenInAddr),
                .address(tokenOutAddr),
                .uint(fee),
                .uint(amountIn),
                .uint(sqrtPriceLimitX96)
            )
                
            return args.abiEncode(dynamic: dynamic)
        } catch {
            print("UniswapV3QuoteConfig ABI encoding error: \(error)")
            return nil
        }
    }
}

struct UniswapV3QuoteOutputConfig: ABIEncodable {
    let tokenIn: String
    let tokenOut: String
    let fee: UInt32
    let amountOut: BigUInt
    let sqrtPriceLimitX96: BigUInt
    
    func abiEncode(dynamic: Bool) -> String? {
        do {
            let tokenInAddr = try EthereumAddress(hex: tokenIn, eip55: false)
            let tokenOutAddr = try EthereumAddress(hex: tokenOut, eip55: false)
            let args = SolidityTuple(
                .address(tokenInAddr),
                .address(tokenOutAddr),
                .uint(fee),
                .uint(amountOut),
                .uint(sqrtPriceLimitX96)
            )
                
            return args.abiEncode(dynamic: dynamic)
        } catch {
            print("UniswapV3QuoteOutputConfig ABI encoding error: \(error)")
            return nil
        }
    }
}

struct UniswapV3SwapConfig: ABIEncodable {
    let tokenIn: String
    let tokenOut: String
    let fee: UInt32
    let recipient: String
    let deadline: BigUInt
    let amountIn: BigUInt
    let amountOutMinimum: BigUInt
    let sqrtPriceLimitX96: BigUInt
    
    func abiEncode(dynamic: Bool) -> String? {
        do {
            let tokenInAddr = try EthereumAddress(hex: tokenIn, eip55: false)
            let tokenOutAddr = try EthereumAddress(hex: tokenOut, eip55: false)
            let recipientAddr = try EthereumAddress(hex: recipient, eip55: false)
            
            let paramsTuple: SolidityWrappedValue = .tuple(
                .address(tokenInAddr),
                .address(tokenOutAddr),
                .uint(fee),
                .address(recipientAddr),
                .uint(deadline),
                .uint(amountIn),
                .uint(amountOutMinimum),
                .uint(sqrtPriceLimitX96)
            )
            
            let args = SolidityTuple(paramsTuple)
            return args.abiEncode(dynamic: dynamic)
        } catch {
            print("UniswapV3SwapConfig ABI encoding error: \(error)")
            return nil
        }
    }
}

struct UniswapV3SwapOutputConfig: ABIEncodable {
    let tokenIn: String
    let tokenOut: String
    let fee: UInt32
    let recipient: String
    let deadline: BigUInt
    let amountOut: BigUInt
    let amountInMaximum: BigUInt
    let sqrtPriceLimitX96: BigUInt
    
    func abiEncode(dynamic: Bool) -> String? {
        do {
            let tokenInAddr = try EthereumAddress(hex: tokenIn, eip55: false)
            let tokenOutAddr = try EthereumAddress(hex: tokenOut, eip55: false)
            let recipientAddr = try EthereumAddress(hex: recipient, eip55: false)
            
            let paramsTuple: SolidityWrappedValue = .tuple(
                .address(tokenInAddr),
                .address(tokenOutAddr),
                .uint(fee),
                .address(recipientAddr),
                .uint(deadline),
                .uint(amountOut),
                .uint(amountInMaximum),
                .uint(sqrtPriceLimitX96)
            )
            
            let args = SolidityTuple(paramsTuple)
            return args.abiEncode(dynamic: dynamic)
        } catch {
            print("UniswapV3SwapOutputConfig ABI encoding error: \(error)")
            return nil
        }
    }
}

struct UniswapV3QuoteResponse {
    let amountOut: BigUInt
    
    init?(from dict: [String: Any]) {
        guard let amountOut = dict["amountOut"] as? BigUInt else {
            return nil
        }
        self.amountOut = amountOut
    }
}

struct UniswapV3QuoteOutputResponse {
    let amountIn: BigUInt
    
    init?(from dict: [String: Any]) {
        guard let amountIn = dict["amountIn"] as? BigUInt else {
            return nil
        }
        self.amountIn = amountIn
    }
}

struct UniswapV3SwapResponse {
    let amountOut: BigUInt
    
    init?(from dict: [String: Any]) {
        guard let amountOut = dict["amountOut"] as? BigUInt else {
            return nil
        }
        self.amountOut = amountOut
    }
}

struct UniswapV3SwapOutputResponse {
    let amountIn: BigUInt
    
    init?(from dict: [String: Any]) {
        guard let amountIn = dict["amountIn"] as? BigUInt else {
            return nil
        }
        self.amountIn = amountIn
    }
}
