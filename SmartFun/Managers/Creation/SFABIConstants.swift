//
//  SFABIConstants.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-07.
//


enum SFABIConstants {
    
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
}
