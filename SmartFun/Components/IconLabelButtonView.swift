//
//  IconLabelButtonView.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-15.
//

import UIKit

class IconLabelButtonView: UIView {
    
    var imageView = UIImageView()
    var textField: UITextField = {
        let tf = UITextField()
        tf.textColor = .label
        tf.font = UIFont.appBody
        tf.isEnabled = false
        return tf
    }()
    var button = UIButton(type: .custom)
    
    private var iconImage: UIImage?
    private var title: String?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    init(frame: CGRect, image: UIImage? = nil, title: String? = nil) {
        super.init(frame: frame)
        self.iconImage = image
        self.title = title
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }
    
    private func commonInit() {
        self.backgroundColor = .systemBackground
        
        addSubview(imageView)
        addSubview(textField)
        addSubview(button)
        
        imageView.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.width.height.equalTo(24)
        }
        imageView.image = self.iconImage?.withRenderingMode(.alwaysTemplate)
        imageView.tintColor = .label
        
        textField.snp.makeConstraints { make in
            make.left.equalTo(imageView.snp.right).offset(10)
            make.right.equalTo(button.snp.left).offset(-10)
            make.top.bottom.equalToSuperview()
        }
        textField.text = self.title
        
        button.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.width.equalTo(70)
            make.height.equalTo(30)
        }
        button.titleLabel?.font = UIFont.appFont(size: 16)
        button.setTitleColor(.label, for: .normal)
    }
}
