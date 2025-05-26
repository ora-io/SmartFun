//
//  IconTitleSubtitleView.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-09.
//

import UIKit
import SnapKit

class IconTitleSubtitleView: SFBaseView {
    
    enum LabelType {
        case vertical    // 两个label垂直
        case horizontal
    }
    
    let imageView = UIImageView()
    let titleLabel = UILabel()
    let subtitleLabel = UILabel()
    
    private let imageWidth: CGFloat
    private var type: LabelType = .vertical
    
    init(imageWidth: CGFloat = 44, type: LabelType = .vertical) {
        self.imageWidth = imageWidth
        self.type = type
        super.init(frame: .zero)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        self.imageWidth = 44
        super.init(coder: coder)
        setupViews()
    }
    
    private func setupViews() {
        self.isSkeletonable = true
        imageView.contentMode = .scaleAspectFill
        imageView.layer.cornerRadius = imageWidth / 2
        imageView.clipsToBounds = true
        imageView.isSkeletonable = true
        
        titleLabel.font = UIFont.appBody
        titleLabel.textColor = .label
        titleLabel.numberOfLines = 1
        titleLabel.isSkeletonable = true
        
        subtitleLabel.font = UIFont.appCaption
        subtitleLabel.textColor = .label
        subtitleLabel.numberOfLines = 1
        subtitleLabel.isSkeletonable = true
        
        addSubview(imageView)
        addSubview(titleLabel)
        addSubview(subtitleLabel)
        
        imageView.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.centerY.equalToSuperview()
            make.width.height.equalTo(imageWidth)
        }
        
        if type == .vertical {
            titleLabel.snp.makeConstraints { make in
                make.left.equalTo(imageView.snp.right).offset(12)
                make.top.equalTo(imageView.snp.top)
                make.right.equalToSuperview()
            }
            
            subtitleLabel.snp.makeConstraints { make in
                make.left.equalTo(titleLabel)
                make.top.equalTo(titleLabel.snp.bottom).offset(4)
                make.right.equalToSuperview()
            }
            titleLabel.font = UIFont.appFont(size: 20, weight: .semibold)
            subtitleLabel.font = UIFont.appCaption
        } else {
            titleLabel.snp.makeConstraints { make in
                make.left.equalTo(imageView.snp.right).offset(12)
                make.top.equalTo(imageView.snp.top)
                make.bottom.equalTo(imageView.snp.bottom)
                make.width.equalTo(150)
            }
            
            subtitleLabel.snp.makeConstraints { make in
                make.top.equalTo(imageView.snp.top)
                make.bottom.equalTo(imageView.snp.bottom)
                make.left.equalTo(titleLabel.snp.right).offset(5)
                make.right.equalToSuperview()
            }
            
            titleLabel.font = UIFont.appFont(size: 14, weight: .semibold)
            subtitleLabel.font = UIFont.appFont(size: 14, weight: .semibold)
            subtitleLabel.textAlignment = .right
        }
    }
}
