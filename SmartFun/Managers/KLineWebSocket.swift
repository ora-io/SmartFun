//
//  KLineWebSocket.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-26.
//

import Foundation

struct KLineData: Codable {
    let timestamp: Int
    let open: String
    let close: String
    let high: String
    let low: String
    let volume: String
}

class KLineWebSocket {
    private var webSocketTask: URLSessionWebSocketTask?
    private let urlSession = URLSession(configuration: .default)
    
    deinit {
        disconnect()
    }

    func connect(coinAddress: String, chainID: String) {
        let interval = "1m"
#if DEBUG
        let host = "api.smart.fun"    //"https://test.washai.co" // 替换成你的后端地址
#else
        let host = "api.smart.fun"
#endif
        

        let urlString = "wss://\(host)/ws/trade/\(coinAddress)/\(interval)/\(chainID)"
//        let urlString = "wss://\(host)/ws/trade/0x4200000000000000000000000000000000000006/\(interval)/\(chainID)"
        
        guard let url = URL(string: urlString) else {
            print("URL 构建失败")
            return
        }

        webSocketTask = urlSession.webSocketTask(with: url)
        webSocketTask?.resume()
        
        print("WebSocket 已连接：\(urlString)")
        receiveMessage()
    }

    private func receiveMessage() {
        webSocketTask?.receive { [weak self] result in
            switch result {
            case .failure(let error):
                print("接收失败: \(error)")
            case .success(let message):
                switch message {
                case .string(let text):
                    self?.handleMessage(text)
                case .data(let data):
                    if let text = String(data: data, encoding: .utf8) {
                        self?.handleMessage(text)
                    }
                @unknown default:
                    break
                }
                // 继续监听
                self?.receiveMessage()
            }
        }
    }

    private func handleMessage(_ text: String) {
        if let jsonData = text.data(using: .utf8) {
            do {
                let kline = try JSONDecoder().decode(KLineData.self, from: jsonData)
                print("📈 收到 K 线数据：")
                print("时间戳: \(kline.timestamp)")
                print("开盘价: \(kline.open)")
                print("收盘价: \(kline.close)")
                print("最高价: \(kline.high)")
                print("最低价: \(kline.low)")
                print("交易量: \(kline.volume)")
            } catch {
                print("JSON 解析失败: \(error)")
            }
        }
    }

    func disconnect() {
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        print("WebSocket 已断开")
    }
}
