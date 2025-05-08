//
//  UIFont+Extensions.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//
import UIKit

extension UIFont {
    static var appTitle: UIFont {
        return UIFont.systemFont(ofSize: 20, weight: .semibold)
    }
    
    static var appBody: UIFont {
        return UIFont.systemFont(ofSize: 16)
    }
    
    static var appCaption: UIFont {
        return UIFont.systemFont(ofSize: 14)
    }
    
    static func appFont(size: CGFloat, weight: Weight = .regular) -> UIFont {
        return UIFont.systemFont(ofSize: size, weight: weight)
    }
}
