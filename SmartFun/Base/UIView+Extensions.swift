//
//  UIView+Extensions.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

extension UIView {
    func addBottomLine() {
        let v = UIView()
        v.backgroundColor = UIConstants.seperatorLineColor
        v.frame = CGRect(x: 0, y: self.frame.height - 1, width: self.frame.width, height: 1)
        self.addSubview(v)
    }
}
