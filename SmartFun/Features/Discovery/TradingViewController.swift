//
//  TradingViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-28.
//

import UIKit

class TradingViewController: SFBaseViewController {
    
    enum TradingType {
        case topup
        case buy
        case sell
    }
    
    private lazy var navBar: AppNavigationBar = {
        let view = AppNavigationBar(type: .presentModal, title: "")
        return view
    }()
    private lazy var confirmBtn: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = .label
        btn.setTitleColor(.systemBackground, for: .normal)
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = 10.0
        btn.isSkeletonable = true
        btn.addAction(UIAction { _ in

        }, for: .touchUpInside)
        return btn
    }()
    private var textField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "0"
        tf.textColor = .label
        tf.font = UIFont.appFont(size: 50, weight: .semibold)
        tf.textAlignment = .center
        tf.keyboardType = .numbersAndPunctuation
        return tf
    }()
    private var srcButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = .clear
        btn.setTitleColor(.label, for: .normal)
        btn.setTitle("ORA", for: .normal)
        btn.isSkeletonable = true
        btn.addAction(UIAction { _ in

        }, for: .touchUpInside)
        return btn
    }()
    
    var opType: TradingType = .buy
    var targetToken: TokenItem!
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func setupViews() {
        super.setupViews()
        
        //
        view.addSubview(navBar)
        navBar.rightButton.addAction(UIAction { _ in
            self.dismiss(animated: true)
        }, for: .touchUpInside)
        navBar.snp.makeConstraints { make in
            make.width.equalToSuperview()
            make.height.equalTo(44)
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
        }
        
        
        // -----------------------------------------------------------------------------------
        view.addSubview(srcButton)
        srcButton.titleLabel?.font = UIFont.appFont(size: 40, weight: .semibold)
        srcButton.snp.makeConstraints { make in
            make.height.equalTo(50)
            make.top.equalTo(navBar.snp.bottom).offset(40)
            make.width.equalTo(100)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft * 2)
        }
        
        //
        view.addSubview(textField)
        textField.snp.makeConstraints { make in
            make.height.equalTo(50)
            make.top.equalTo(navBar.snp.bottom).offset(40)
            make.left.equalToSuperview().offset(UIConstants.marginLeft * 2)
            make.right.equalTo(srcButton.snp.left).offset(-5)
        }
        

        
        // ------------------------------------------------------------------------------------
        // Confirm button
        view.addSubview(confirmBtn)
        confirmBtn.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft * 2)
            make.height.equalTo(50)
            make.top.equalTo(textField.snp.bottom).offset(20)
        }
    }
    
    override func updateLocalizedText() {
        super.updateLocalizedText()
        if self.opType == .buy {
            self.confirmBtn.setTitle("Buy".localized(), for: .normal)
        } else {
            self.confirmBtn.setTitle("Sell".localized(), for: .normal)
        }
        
        self.navBar.titleLabel.text = self.targetToken.name
    }
}
