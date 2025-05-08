//
//  PrivyManager.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import Foundation
import PrivySDK

final class PrivyManager {
    
    static let shared = PrivyManager()
    private var privy: Any!
    
    private init() {}
    
    /// 初始化 SDK（建议在 AppDelegate 调用）
    func initPrivy() {
#if DEBUG
        let logConf = PrivyLoggingConfig(logLevel: .debug)
#else
        let logConf = PrivyLoggingConfig(logLevel: .none)
#endif
        
        let config = PrivyConfig(appId: "cm982zto600a7jp0l8xaamuw3",
                                 appClientId: "client-WY5iji5t5ivA6Rg2Z6zt7v8Pn27Egzcph9ZFn8xe1G617",
                                 loggingConfig: logConf)
        privy = PrivySdk.initialize(config: config)
    }
}
