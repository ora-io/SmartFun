//
//  TransferViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-09.
//

import UIKit

class TransferViewController: SFBaseViewController {
    private lazy var navBar: AppNavigationBar = {
        let view = AppNavigationBar(type: .presentModal, title: "")
        return view
    }()
    
    private lazy var label1: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.font = UIFont.appBody
        return l
    }()
    
    private lazy var selector = SelectorView(frame: .zero, type: .large)
    
    private lazy var label2: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.font = UIFont.appBody
        return l
    }()
    
    private lazy var addressView: LabelButtonView = {
        let view = LabelButtonView()
        return view
    }()
    
    private var textField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "$100"
        tf.textColor = .label
        tf.font = UIFont.appFont(size: 50, weight: .semibold)
        tf.textAlignment = .center
        tf.keyboardType = .decimalPad
        tf.tintColor = .label
        return tf
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.textField.becomeFirstResponder()
    }
    
    override func setupViews() {
        super.setupViews()
        
        view.addSubview(navBar)
        navBar.rightButton.addAction(UIAction { _ in
            self.dismiss(animated: true)
        }, for: .touchUpInside)
        navBar.snp.makeConstraints { make in
            make.width.equalToSuperview()
            make.height.equalTo(44)
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
        }
        
        //
        view.addSubview(label1)
        label1.snp.makeConstraints { make in
            make.top.equalTo(navBar.snp.bottom).offset(20)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(20)
        }
        
        //
        view.addSubview(selector)
        selector.snp.makeConstraints { make in
            make.top.equalTo(label1.snp.bottom).offset(5)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(50)
        }
        selector.label.text = "ORA on Base"
        
        view.addSubview(label2)
        label2.snp.makeConstraints { make in
            make.top.equalTo(selector.snp.bottom).offset(30)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(20)
        }
        
        //
        view.addSubview(addressView)
        addressView.snp.makeConstraints { make in
            make.top.equalTo(label2.snp.bottom).offset(5)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(LabelButtonView.height)
        }
        
        //
        view.addSubview(textField)
        textField.snp.makeConstraints { make in
            make.width.equalTo(200)
            make.height.equalTo(50)
            make.top.equalTo(addressView.snp.bottom).offset(30)
            make.centerX.equalToSuperview()
        }
    }
    
    override func updateLocalizedText() {
        label1.text = "Token".localized()
        label2.text = "Receiver Address".localized()
        addressView.button.setTitle("Paste".localized(), for: .normal)
    }
}
