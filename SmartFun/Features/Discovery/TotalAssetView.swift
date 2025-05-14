//
//  TotalAssetView.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class TotalAssetView: UIView {
    
    static let height: CGFloat = 111
    private var bShowBottomLine = true
    
    lazy var label1: UILabel = {
        let label = UILabel()
        label.textColor = .label
//        label.text = "Total Value".localized()
        label.isSkeletonable = true
        return label
    }()
    
    lazy var label2: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = UIFont.appFont(size: 30, weight: .semibold)
//        label.text = "$123,000,245"
        label.isSkeletonable = true
        return label
    }()
    
    private lazy var line: UIView = {
        let v = UIView()
        v.backgroundColor = UIConstants.seperatorLineColor
        v.isSkeletonable = true
        return v
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    init(frame: CGRect, bShowBottomLine: Bool) {
        super.init(frame: frame)
        self.bShowBottomLine = bShowBottomLine
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func commonInit() {
        backgroundColor = .systemBackground
        self.isSkeletonable = true
        self.addSubview(label1)
        self.addSubview(label2)
        
        
        label1.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(25)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(24)
        }
        
        label2.snp.makeConstraints { make in
            make.top.equalTo(label1.snp.bottom).offset(0)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(36)
        }
        
        if bShowBottomLine {
            self.addSubview(line)
            line.snp.makeConstraints { make in
                make.top.equalTo(label2.snp.bottom).offset(25)
                make.left.equalToSuperview()
                make.height.equalTo(1)
                make.right.equalToSuperview()
                make.bottom.equalToSuperview()
            }
        }
    }
}
