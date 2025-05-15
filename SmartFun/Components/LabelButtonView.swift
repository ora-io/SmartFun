//
//  Untitled.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-15.
//

import UIKit

class LabelButtonView: UIView {
    
    static let height: CGFloat = 50.0
    
    lazy var label: UILabel = {
        let l = UILabel()
        l.text = "0x1234456677889483295732894732984"
        return l
    }()
    
    lazy var button: UIButton = {
        let btn = UIButton(type: .custom)
        btn.setTitleColor(.systemBackground, for: .normal)
        btn.backgroundColor = .label
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = 8.0
        btn.titleLabel?.font = UIFont.appCaption
        return btn
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func commonInit() {
        
        self.backgroundColor = .secondarySystemBackground
        self.layer.masksToBounds = true
        self.layer.cornerRadius = 25
        
        addSubview(label)
        addSubview(button)
        
        button.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-10)
            make.width.equalTo(80)
            make.height.equalTo(30)
            make.centerY.equalToSuperview()
        }
        
        label.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(10)
            make.height.equalTo(30)
            make.centerY.equalToSuperview()
            make.right.equalTo(button.snp.left).offset(-15)
        }
    }
}
