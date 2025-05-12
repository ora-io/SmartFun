//
//  LoadingManager.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-12.
//

import MBProgressHUD
import UIKit

class LoadingManager {
    
    /// 显示 loading
    static func show(in view: UIView, text: String? = nil) {
        // 如果已有 HUD，避免重复添加
        if MBProgressHUD.forView(view) != nil { return }
        
        let hud = MBProgressHUD.showAdded(to: view, animated: true)
        hud.label.text = text ?? "Loading..."
        hud.contentColor = .label
        hud.backgroundView.style = .solidColor
        hud.backgroundView.color = UIColor(white: 0, alpha: 0.1)
    }
    
    /// 隐藏 loading
    static func hide(from view: UIView) {
        MBProgressHUD.hide(for: view, animated: true)
    }
}
