//
//  VerticalInputView.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-09.
//

import UIKit

class VerticalInputView: UIView {
    static let height: CGFloat = 75
    var label: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.font = UIFont.appCaption
        return l
    }()
    
    var textField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Name".localized()
        tf.font = UIFont.appBody
        tf.layer.masksToBounds = true
        tf.layer.borderWidth = 1.0
        tf.layer.borderColor = UIColor.label.cgColor
        return tf
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        self.backgroundColor = .systemBackground
        self.addSubview(label)
        self.addSubview(textField)
        
        label.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.left.equalToSuperview()
            make.right.equalToSuperview()
            make.height.equalTo(20)
        }
        textField.snp.makeConstraints { make in
            make.top.equalTo(label.snp.bottom).offset(5)
            make.left.equalToSuperview()
            make.right.equalToSuperview()
            make.height.equalTo(50)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}
