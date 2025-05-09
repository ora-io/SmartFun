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
    
    lazy var textView: GrowingTextView = {
        let tf = GrowingTextView()
        tf.placeholder = "Name".localized()
        tf.font = UIFont.appBody
        tf.textColor = .label
        tf.backgroundColor = .secondarySystemBackground
        tf.delegate = self
        tf.layer.masksToBounds = true
//        tf.layer.borderWidth = 1.0
//        tf.layer.borderColor = UIColor.label.cgColor
        tf.layer.cornerRadius = 8.0
//        tf.placeholderColor = .lightText
        return tf
    }()
    
    private var bSingleLine = true
    
    init(frame: CGRect, bSingleLine: Bool, labelHeight: CGFloat = 20, gap: CGFloat = 5, textViewHeight: CGFloat = 50.0) {
        super.init(frame: frame)
        self.backgroundColor = .systemBackground
        
        self.bSingleLine = bSingleLine
        
        self.addSubview(label)
        self.addSubview(textView)
        
        label.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.left.equalToSuperview()
            make.right.equalToSuperview()
            make.height.equalTo(labelHeight)
        }
        textView.snp.makeConstraints { make in
            make.top.equalTo(label.snp.bottom).offset(gap)
            make.left.equalToSuperview()
            make.right.equalToSuperview()
            make.height.equalTo(textViewHeight)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

extension VerticalInputView: GrowingTextViewDelegate {
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        if bSingleLine {
            if text.contains("\n") {
                return false
            }
            return true
        }
        return true
    }
}
