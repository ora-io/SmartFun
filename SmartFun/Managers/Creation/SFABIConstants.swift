//
//  SFABIConstants.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-07.
//


enum SFABIConstants {
    
    static let approve_JSON = """
    [
        {
            "constant": false,
            "inputs": [
                {
                    "name": "spender",
                    "type": "address"
                },
                {
                    "name": "amount",
                    "type": "uint256"
                }
            ],
            "name": "approve",
            "outputs": [
                {
                    "name": "",
                    "type": "bool"
                }
            ],
            "payable": false,
            "stateMutability": "nonpayable",
            "type": "function"
        }
    ]
    """
    
    static let buyExactIn_JSON = """
    [
      {
        "type": "function",
        "name": "buyExactIn",
        "inputs": [
          {
            "name": "_token",
            "type": "address",
            "internalType": "address"
          },
          {
            "name": "_amountOutMin",
            "type": "uint256",
            "internalType": "uint256"
          },
          {
            "name": "_collateralAmount",
            "type": "uint256",
            "internalType": "uint256"
          },
          {
            "name": "_tokenIn",
            "type": "address",
            "internalType": "address"
          },
          {
            "name": "_amountIn",
            "type": "uint256",
            "internalType": "uint256"
          }
        ],
        "outputs": [],
        "stateMutability": "payable"
      }
    ]
    """
    
    static let sellExactIn_JSON = """
    [
      {
        "type": "function",
        "name": "sellExactIn",
        "inputs": [
          {
            "name": "_token",
            "type": "address",
            "internalType": "address"
          },
          {
            "name": "_tokenAmount",
            "type": "uint256",
            "internalType": "uint256"
          },
          {
            "name": "_amountCollateralMin",
            "type": "uint256",
            "internalType": "uint256"
          }
        ],
        "outputs": [],
        "stateMutability": "payable"
      }
    ]
    """
    
    /// EIP712 - Ora token data
    static let eip712_JSON = """
            [
              {
                "inputs": [],
                "name": "eip712Domain",
                "outputs": [
                  {
                    "internalType": "bytes1",
                    "name": "fields",
                    "type": "bytes1"
                  },
                  {
                    "internalType": "string",
                    "name": "name",
                    "type": "string"
                  },
                  {
                    "internalType": "string",
                    "name": "version",
                    "type": "string"
                  },
                  {
                    "internalType": "uint256",
                    "name": "chainId",
                    "type": "uint256"
                  },
                  {
                    "internalType": "address",
                    "name": "verifyingContract",
                    "type": "address"
                  },
                  {
                    "internalType": "bytes32",
                    "name": "salt",
                    "type": "bytes32"
                  },
                  {
                    "internalType": "uint256[]",
                    "name": "extensions",
                    "type": "uint256[]"
                  }
                ],
                "stateMutability": "view",
                "type": "function"
              },
              {
                "inputs": [
                  {
                    "internalType": "address",
                    "name": "owner",
                    "type": "address"
                  }
                ],
                "name": "nonces",
                "outputs": [
                  {
                    "internalType": "uint256",
                    "name": "",
                    "type": "uint256"
                  }
                ],
                "stateMutability": "view",
                "type": "function"
              }
            ]
            """
    
    static let creationFee_JSON = """
        [
          {
            "constant": true,
            "inputs": [],
            "name": "creationFee",
            "outputs": [
              {
                "name": "",
                "type": "uint256"
              }
            ],
            "payable": false,
            "stateMutability": "view",
            "type": "function"
          }
        ]
        """
    
    static let getInitCode_JSON = """
        [
          {
            "name": "getInitCode",
            "type": "function",
            "inputs": [
              {
                "name": "_tokenConfig",
                "type": "tuple",
                "components": [
                  { "name": "name", "type": "string" },
                  { "name": "symbol", "type": "string" },
                  { "name": "ticker", "type": "string" },
                  { "name": "systemPrompt", "type": "string" },
                  { "name": "description", "type": "string" },
                  { "name": "ID", "type": "uint256" },
                  { "name": "creator", "type": "address" }
                ]
              }
            ],
            "outputs": [
              { "name": "", "type": "bytes" }
            ],
            "stateMutability": "view"
          }
        ]
        """

    static let estimateTokenAmount_JSON = """
    [
      {
        "type": "function",
        "name": "estimateTokenAmount",
        "inputs": [
          {
            "name": "tokenAddr",
            "type": "address",
            "internalType": "address"
          },
          {
            "name": "tokenIn",
            "type": "address",
            "internalType": "address"
          },
          {
            "name": "amountCollateral",
            "type": "uint256",
            "internalType": "uint256"
          }
        ],
        "outputs": [
          {
            "name": "tokensOut",
            "type": "uint256",
            "internalType": "uint256"
          },
          {
            "name": "oraAmount",
            "type": "uint256",
            "internalType": "uint256"
          },
          {
            "name": "creationFeeAmount",
            "type": "uint256",
            "internalType": "uint256"
          },
          {
            "name": "helioFee",
            "type": "uint256",
            "internalType": "uint256"
          },
          {
            "name": "dexFee",
            "type": "uint256",
            "internalType": "uint256"
          }
        ],
        "stateMutability": "view"
      }
    ]
    """
    
    static let estimateCollateralAmount_JSON = """
    [
      {
        "type": "function",
        "name": "estimateCollateralAmount",
        "inputs": [
          {
            "name": "tokenAddr",
            "type": "address",
            "internalType": "address"
          },
          {
            "name": "tokenAmount",
            "type": "uint256",
            "internalType": "uint256"
          }
        ],
        "outputs": [
          {
            "name": "collateralOut",
            "type": "uint256",
            "internalType": "uint256"
          },
          {
            "name": "helioFee",
            "type": "uint256",
            "internalType": "uint256"
          },
          {
            "name": "dexFee",
            "type": "uint256",
            "internalType": "uint256"
          }
        ],
        "stateMutability": "view"
      }
    ]
    """
    
    static let createSmartTokenWithPermit_JSON = """
    [
      {
        "type": "function",
        "name": "createSmartToken",
        "inputs": [
          {
            "name": "_tokenConfig",
            "type": "tuple",
            "internalType": "struct DataTypes.TokenConfig",
            "components": [
              { "name": "name", "type": "string", "internalType": "string" },
              { "name": "symbol", "type": "string", "internalType": "string" },
              { "name": "ticker", "type": "string", "internalType": "string" },
              { "name": "systemPrompt", "type": "string", "internalType": "string" },
              { "name": "description", "type": "string", "internalType": "string" },
              { "name": "ID", "type": "uint256", "internalType": "uint256" },
              { "name": "creator", "type": "address", "internalType": "address" }
            ]
          },
          { "name": "_tokenIn", "type": "address", "internalType": "address" },
          { "name": "_tokenInAmount", "type": "uint256", "internalType": "uint256" },
          { "name": "_salt", "type": "bytes32", "internalType": "bytes32" }
        ],
        "outputs": [
          { "name": "tokenAddress", "type": "address", "internalType": "address" }
        ],
        "stateMutability": "payable"
      },
      {
        "type": "function",
        "name": "createSmartTokenWithPermit",
        "inputs": [
          {
            "name": "_tokenConfig",
            "type": "tuple",
            "internalType": "struct DataTypes.TokenConfig",
            "components": [
              { "name": "name", "type": "string", "internalType": "string" },
              { "name": "symbol", "type": "string", "internalType": "string" },
              { "name": "ticker", "type": "string", "internalType": "string" },
              { "name": "systemPrompt", "type": "string", "internalType": "string" },
              { "name": "description", "type": "string", "internalType": "string" },
              { "name": "ID", "type": "uint256", "internalType": "uint256" },
              { "name": "creator", "type": "address", "internalType": "address" }
            ]
          },
          { "name": "_tokenIn", "type": "address", "internalType": "address" },
          { "name": "_tokenInAmount", "type": "uint256", "internalType": "uint256" },
          { "name": "_permitDeadline", "type": "uint256", "internalType": "uint256" },
          { "name": "_v", "type": "uint8", "internalType": "uint8" },
          { "name": "_r", "type": "bytes32", "internalType": "bytes32" },
          { "name": "_s", "type": "bytes32", "internalType": "bytes32" },
          { "name": "_salt", "type": "bytes32", "internalType": "bytes32" }
        ],
        "outputs": [
          { "name": "tokenAddress", "type": "address", "internalType": "address" }
        ],
        "stateMutability": "payable"
      },
      {
        "type": "function",
        "name": "createSmartTokenAndBuy",
        "inputs": [
          {
            "name": "_tokenConfig",
            "type": "tuple",
            "internalType": "struct DataTypes.TokenConfig",
            "components": [
              { "name": "name", "type": "string", "internalType": "string" },
              { "name": "symbol", "type": "string", "internalType": "string" },
              { "name": "ticker", "type": "string", "internalType": "string" },
              { "name": "systemPrompt", "type": "string", "internalType": "string" },
              { "name": "description", "type": "string", "internalType": "string" },
              { "name": "ID", "type": "uint256", "internalType": "uint256" },
              { "name": "creator", "type": "address", "internalType": "address" }
            ]
          },
          { "name": "_tokenAmountMin", "type": "uint256", "internalType": "uint256" },
          { "name": "_collateralAmount", "type": "uint256", "internalType": "uint256" },
          { "name": "_tokenIn", "type": "address", "internalType": "address" },
          { "name": "_tokenInAmount", "type": "uint256", "internalType": "uint256" },
          { "name": "_salt", "type": "bytes32", "internalType": "bytes32" }
        ],
        "outputs": [
          { "name": "tokenAddress", "type": "address", "internalType": "address" }
        ],
        "stateMutability": "payable"
      }
    ]
    """
    
    /// UniswapV3 Swap ABI
    static let uniswapV3Swap_JSON = """
    [
          {
            "inputs": [
              {
                "components": [
                  { "internalType": "address", "name": "tokenIn", "type": "address" },
                  { "internalType": "address", "name": "tokenOut", "type": "address" },
                  { "internalType": "uint256", "name": "amount", "type": "uint256" },
                  { "internalType": "uint24", "name": "fee", "type": "uint24" },
                  { "internalType": "uint160", "name": "sqrtPriceLimitX96", "type": "uint160" }
                ],
                "internalType": "struct IQuoterV2.QuoteExactOutputSingleParams",
                "name": "params",
                "type": "tuple"
              }
            ],
            "name": "quoteExactOutputSingle",
            "outputs": [
              { "internalType": "uint256", "name": "amountIn", "type": "uint256" },
              { "internalType": "uint160", "name": "sqrtPriceX96After", "type": "uint160" },
              { "internalType": "uint32", "name": "initializedTicksCrossed", "type": "uint32" },
              { "internalType": "uint256", "name": "gasEstimate", "type": "uint256" }
            ],
            "stateMutability": "view",
            "type": "function"
          },
    {
      "name": "exactOutputSingle",
      "type": "function",
      "stateMutability": "payable",
      "inputs": [
        {
          "internalType": "struct IV3SwapRouter.ExactOutputSingleParams",
          "name": "params",
          "type": "tuple",
          "components": [
            { "name": "tokenIn", "type": "address" },
            { "name": "tokenOut", "type": "address" },
            { "name": "fee", "type": "uint24" },
            { "name": "recipient", "type": "address" },
            { "name": "amountOut", "type": "uint256" },
            { "name": "amountInMaximum", "type": "uint256" },
            { "name": "sqrtPriceLimitX96", "type": "uint160" }
          ]
        }
      ],
      "outputs": [
        { "name": "amountIn", "type": "uint256" }
      ]
    },
        {
          "name": "exactInputSingle",
          "type": "function",
          "stateMutability": "payable",
          "inputs": [
            {
              "internalType": "struct IV3SwapRouter.ExactInputSingleParams",
              "name": "params",
              "type": "tuple",
              "components": [
                { "name": "tokenIn", "type": "address" },
                { "name": "tokenOut", "type": "address" },
                { "name": "fee", "type": "uint24" },
                { "name": "recipient", "type": "address" },
                { "name": "amountIn", "type": "uint256" },
                { "name": "amountOutMinimum", "type": "uint256" },
                { "name": "sqrtPriceLimitX96", "type": "uint160" }
              ]
            }
          ],
          "outputs": [
            { "name": "amountOut", "type": "uint256" }
          ]
        }
        ]
    """
}

// MARK: - 
class SFContractAttrModel {
    var oraToken: String
    var aiMemeFactoryProxy: String
    var smartFunSwapAddress: String
    var baseRpcUrl: String
    let chainId: Int
    let chainIdHex: String
    let uniswapV3_FactoryAddress: String
    let uniswapV3_RouterAddress: String
    let uniswapV3_QuoterV2Address: String
    let poolFee = 10000
    
    init(chain: TokenChain) {
        if chain == .base {
#if DEBUG
            oraToken = "0xfCdb7D436faE3D330c408d1187eef1E9a5419a5A"
            aiMemeFactoryProxy = "0x0c80C8fb030460729E679DBC7F48F641A8ECEE12"
            smartFunSwapAddress = "0xE3E5C04B4A6d558713f49db96690FD1c369e694F"
//            baseRpcUrl = "https://lb.drpc.org/ogrpc?network=base-sepolia&dkey=AqTKRtjQfEHgnl0jc4_FXZrnjBq4JMMR8IHkEjfP07KJ"//
            baseRpcUrl = "https://base-sepolia.drpc.org"
//            baseRpcUrl = "https://base-sepolia-rpc.publicnode.com/"
            chainId = 84532
            chainIdHex = "0x14A34"
            uniswapV3_FactoryAddress = "0x4752ba5DBc23f44D87826276BF6Fd6b1C372aD24"
            uniswapV3_RouterAddress = "0x94cC0AaC535CCDB3C01d6787D6413C739ae12bc4"
            uniswapV3_QuoterV2Address = "0xC5290058841028F1614F3A6F0F5816cAd0df5E27"
            
#else
            oraToken = "0x333333C465a19C85f85c6CfbED7B16b0B26E3333"
            aiMemeFactoryProxy = "0x8cF81185eA58436843Cf76aA9d02AfA7a330b6B2"
            uniswapV3Swap = "0xf5583eE54af403409193a0C0caE83b4FF61706Ba"
            baseRpcUrl = "https://mainnet.base.org"
            chainId = 8453
            chainIdHex = "0x2105"
            uniswapV3_FactoryAddress = "0x33128a8fC17869897dcE68Ed026d694621f6FDfD"
            uniswapV3_RouterAddress = "0x2626664c2603336E57B271c5C0b26F421741e481"
            uniswapV3_QuoterV2Address = "0x3d4e44Eb1374240CE5F1B871ab261CD16335B76a"
#endif
        } else {
#if DEBUG
            oraToken = "0xfCdb7D436faE3D330c408d1187eef1E9a5419a5A"
            aiMemeFactoryProxy = "0x2C7fc9c0e3c7afBB6AF598F8eE6370ae9a2088E7"
            smartFunSwapAddress = "0x7d4E81589fE0F01fADc117ae5108B34e97160354"
            baseRpcUrl = "https://sepolia.base.org"
            chainId = TokenChain.base.rawValue
            chainIdHex = "0x14A34"
            uniswapV3_FactoryAddress = "0x4752ba5DBc23f44D87826276BF6Fd6b1C372aD24"
            uniswapV3_RouterAddress = "0x94cC0AaC535CCDB3C01d6787D6413C739ae12bc4"
            uniswapV3_QuoterV2Address = "0xC5290058841028F1614F3A6F0F5816cAd0df5E27"
#else
            oraToken = "0x333333C465a19C85f85c6CfbED7B16b0B26E3333"
            aiMemeFactoryProxy = "0xecF3331C75803634408F876b155648c47503643f"
            uniswapV3Swap = "0xf5583eE54af403409193a0C0caE83b4FF61706Ba"
            baseRpcUrl = "https://mainnet.base.org"
            chainId = TokenChain.base.rawValue
            chainIdHex = "0x2105"
            uniswapV3_FactoryAddress = "0x33128a8fC17869897dcE68Ed026d694621f6FDfD"
            uniswapV3_RouterAddress = "0x2626664c2603336E57B271c5C0b26F421741e481"
            uniswapV3_QuoterV2Address = "0x3d4e44Eb1374240CE5F1B871ab261CD16335B76a"
#endif
        }
    }
}
