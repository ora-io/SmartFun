//
//  TokenBalanceView.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-05.
//

import UIKit

class TokenBalanceView: UIView {
    
    static let height: CGFloat = 10 + 30 + 4 + 20 + 10
    
    var onNameTapped: (() -> Void)?
    
    lazy var amountTf: UITextField = {
        let tf = UITextField()
        tf.textColor = .label
        tf.font = UIFont.appFont(size: 18, weight: .semibold)
        tf.keyboardType = .decimalPad
        tf.isSkeletonable = true
        return tf
    }()
    
    lazy var balanceLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.appCaption
        l.textColor = .secondaryLabel
        l.isSkeletonable = true
        return l
    }()
    
    lazy var iconIV: UIImageView = {
        let iv = UIImageView()
        iv.isSkeletonable = true
        return iv
    }()
    
    lazy var nameLabel: UILabel = {
        let l = UILabel()
        l.textAlignment = .left
        l.textColor = .label
        l.font = UIFont.appFont(size: 16, weight: .semibold)
        l.isSkeletonable = true
        return l
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }
    
    private func commonInit() {
        self.isSkeletonable = true
        // name label
        addSubview(nameLabel)
        nameLabel.setContentHuggingPriority(.required, for: .horizontal)
        nameLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        nameLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(20)
//            make.width.equalTo(100)
            make.width.lessThanOrEqualTo(80)
        }
        
        //
        addSubview(iconIV)
        iconIV.snp.makeConstraints { make in
            make.width.height.equalTo(24)
            make.centerY.equalToSuperview()
            make.right.equalTo(nameLabel.snp.left).offset(-5)
        }
        
        // balance label
        addSubview(balanceLabel)
        balanceLabel.snp.makeConstraints { make in
//            make.top.equalTo(amountTf.snp.bottom)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.height.equalTo(20)
//            make.width.equalTo(200)
            make.bottom.equalToSuperview().offset(-10)
            make.right.equalTo(iconIV.snp.left).offset(-30)
        }
        
        // textfield
        addSubview(amountTf)
        amountTf.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(10)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.height.equalTo(30)
            make.right.equalTo(iconIV.snp.left).offset(-30)
            
        }
        
        //
        let gesture1 = UITapGestureRecognizer(target: self, action: #selector(nameOrIvTapped))
        nameLabel.isUserInteractionEnabled = true
        nameLabel.addGestureRecognizer(gesture1)
        let gesture2 = UITapGestureRecognizer(target: self, action: #selector(nameOrIvTapped))
        iconIV.isUserInteractionEnabled = true
        iconIV.addGestureRecognizer(gesture2)
        
    }
    
    @objc private func nameOrIvTapped() {
        self.onNameTapped?()
    }
}

