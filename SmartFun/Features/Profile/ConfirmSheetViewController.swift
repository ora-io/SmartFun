//
//  ConfirmSheetViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-21.
//

import UIKit

class ConfirmSheetVC: SFBaseViewController {
    
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .systemBackground
        label.font = UIFont.appTitle
        label.numberOfLines = 1
        label.textAlignment = .center
        return label
    }()
    
    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.textColor = .systemBackground
        label.font = UIFont.appCaption
        label.numberOfLines = 0
        return label
    }()
    
    lazy var button: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = .systemBackground
        btn.setTitleColor(.label, for: .normal)
        btn.titleLabel?.font = UIFont.appBody
        return btn
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .label
    }
    
    override func setupViews() {
        super.setupViews()
        
        view.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(200)
            make.top.equalToSuperview().offset(20)
            make.height.equalTo(40)
        }
        
        //
        view.addSubview(descLabel)
        descLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(titleLabel.snp.bottom).offset(20)
            make.height.equalTo(60)
        }
        
        //
        view.addSubview(button)
        button.snp.makeConstraints { make in
            make.top.equalTo(descLabel.snp.bottom).offset(20)
            make.width.equalTo(200)
            make.height.equalTo(50)
            make.centerX.equalToSuperview()
        }
    }
    
    override func updateLocalizedText() {
        self.titleLabel.text = "Transaction".localized()
        self.button.setTitle("Confirm".localized(), for: .normal)
    }
}
