//
//  UIButton+Extensions.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-19.
//

import UIKit

extension UIButton {
    private static let indicatorTag = 9999

    func showLoadingWithTitle() {
        isEnabled = false
        alpha = 0.7
        
        // 避免重复添加
        if viewWithTag(UIButton.indicatorTag) != nil { return }

        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .white
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.startAnimating()
        indicator.tag = UIButton.indicatorTag
        addSubview(indicator)

        // 放在文字右边（trailing）
        NSLayoutConstraint.activate([
            indicator.centerYAnchor.constraint(equalTo: centerYAnchor),
            indicator.leadingAnchor.constraint(equalTo: titleLabel!.trailingAnchor, constant: 8)
        ])
    }

    func hideLoadingWithTitle() {
        isEnabled = true
        alpha = 1.0
        viewWithTag(UIButton.indicatorTag)?.removeFromSuperview()
    }
}
