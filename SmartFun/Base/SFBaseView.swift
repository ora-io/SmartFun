//
//  SFBaseView.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-12.
//

import UIKit
import SkeletonView

class SFBaseView: UIView {
    
    override init(frame: CGRect) {
        super.init(frame: frame)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    /// 设置 skeleton 可用性（递归设置所有 subview）
    func setupSkeleton() {
        self.isSkeletonable = true
        self.subviews.forEach { $0.isSkeletonable = true }
    }
    
//    func showSkeleton(animated: Bool = true) {
//        if animated {
//            self.subviews.forEach { $0.showAnimatedGradientSkeleton() }
//        } else {
//            self.subviews.forEach { $0.showSkeleton() }
//        }
//    }
//    
//    func hideSkeleton() {
//        self.subviews.forEach { $0.hideSkeleton() }
//    }
}
