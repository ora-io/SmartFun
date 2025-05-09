//
//  TopupViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class TopupViewController: SFBaseViewController {
    
    private lazy var closeBtn: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = .quaternaryLabel
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = 20
        btn.addAction(UIAction { _ in
            self.dismiss(animated: true)
        }, for: .touchUpInside)
        return btn
    }()
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = UIFont.appTitle
        label.textAlignment = .center
        return label
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    override func setupViews() {
        super.setupViews()
        
        //
        view.addSubview(closeBtn)
        closeBtn.snp.makeConstraints { make in
            make.width.equalTo(40)
            make.height.equalTo(40)
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
        }
        
        //
        view.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.width.equalTo(120)
            make.height.equalTo(40)
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
            make.centerX.equalToSuperview()
        }
    }
    
    override func updateLocalizedText() {
        super.updateLocalizedText()
        titleLabel.text = "Top Up".localized()
    }
}
