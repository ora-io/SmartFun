//
//  IconTitleSubtitleView.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-09.
//

import UIKit
import SnapKit

class IconTitleSubtitleView: UIView {
    
    let imageView = UIImageView()
    let titleLabel = UILabel()
    let subtitleLabel = UILabel()
    
    private let imageWidth: CGFloat
    
    init(imageWidth: CGFloat = 44) {
        self.imageWidth = imageWidth
        super.init(frame: .zero)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        self.imageWidth = 44
        super.init(coder: coder)
        setupViews()
    }
    
    private func setupViews() {
        imageView.contentMode = .scaleAspectFill
        imageView.layer.cornerRadius = imageWidth / 2
        imageView.clipsToBounds = true
//        imageView.backgroundColor = .secondarySystemBackground
        imageView.backgroundColor = .red
        
        titleLabel.font = UIFont.appBody
        titleLabel.textColor = .label
        
        subtitleLabel.font = UIFont.appCaption
        subtitleLabel.textColor = .label
        
        addSubview(imageView)
        addSubview(titleLabel)
        addSubview(subtitleLabel)
        
        imageView.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.centerY.equalToSuperview()
            make.width.height.equalTo(imageWidth)
        }
        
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
    }
}
