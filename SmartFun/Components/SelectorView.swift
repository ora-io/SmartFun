//
//  SelectorView.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class SelectorView: UIView {
    
    var onClicked: (() -> Void)?
    
    enum SelectorType {
        case small
        case large
    }
    
    static func size(type: SelectorType) -> CGSize {
        return type == .small ? CGSizeMake(160, 30) : CGSizeMake(320, 50)
    }
    
    private lazy var imageView: UIImageView = {
        let iv = UIImageView()
        return iv
    }()
    
    lazy var label: UILabel = {
        let l = UILabel()
        return l
    }()
    
    lazy var rightIV: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(named: "icon_arrow_down")?.withRenderingMode(.alwaysTemplate)
        iv.tintColor = .label
        return iv
    }()
    
    init(frame: CGRect, type: SelectorType) {
        super.init(frame: frame)
        commonInit(type: type)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func commonInit(type: SelectorType) {
        self.backgroundColor = .secondarySystemBackground
        self.layer.masksToBounds = true
        self.layer.cornerRadius = 25
        
        addSubview(imageView)
        addSubview(label)
        addSubview(rightIV)
        
        if type == .small {
            self.layer.cornerRadius = 15.0
            imageView.backgroundColor = .red
            imageView.layer.masksToBounds = true
            imageView.layer.cornerRadius = 10.0
            imageView.snp.makeConstraints { make in
                make.width.equalTo(20)
                make.height.equalTo(20)
                make.centerY.equalToSuperview()
                make.left.equalToSuperview().offset(10)
            }
            
            rightIV.snp.makeConstraints { make in
                make.width.equalTo(16)
                make.height.equalTo(16)
                make.centerY.equalToSuperview()
                make.right.equalToSuperview().offset(-10)
            }
            
            label.snp.makeConstraints { make in
                make.centerY.equalToSuperview()
                make.height.equalTo(20)
                make.left.equalTo(imageView.snp.right).offset(10)
                make.right.equalTo(rightIV.snp.left).offset(-10)
            }
        } else if type == .large {
            imageView.backgroundColor = .red
            imageView.layer.masksToBounds = true
            imageView.layer.cornerRadius = 15.0
            imageView.snp.makeConstraints { make in
                make.width.equalTo(30)
                make.height.equalTo(30)
                make.centerY.equalToSuperview()
                make.left.equalToSuperview().offset(10)
            }
            
            rightIV.snp.makeConstraints { make in
                make.width.equalTo(20)
                make.height.equalTo(20)
                make.centerY.equalToSuperview()
                make.right.equalToSuperview().offset(-20)
            }
            
            label.snp.makeConstraints { make in
                make.centerY.equalToSuperview()
                make.height.equalTo(24)
                make.left.equalTo(imageView.snp.right).offset(10)
                make.right.equalTo(rightIV.snp.left).offset(-10)
            }
        }
        
        let gesture = UITapGestureRecognizer(target: self, action: #selector(pressed))
        self.isUserInteractionEnabled = true
        self.addGestureRecognizer(gesture)
    }
    
    @objc private func pressed() {
        self.onClicked?()
    }
}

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
