//
//  TokenDetailViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-09.
//

import UIKit

class TokenDetailViewController: SFBaseViewController {
    
    private lazy var navBar = AppNavigationBar(type: .justBack, title: "")
    private lazy var tokenHeaderView = IconTitleSubtitleView()
    
    private lazy var priceLabel: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.font = UIFont.appFont(size: 44, weight: .semibold)
        l.text = "$123456.78"
        return l
    }()
    private lazy var changeLabel: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.font = UIFont.appCaption
        l.text = "▲ $100.13(1.13%)"
        l.textColor = UIConstants.colorUpGreen
        return l
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    override func setupViews() {
        super.setupViews()
        let gap: CGFloat = 20
        
        //
        view.addSubview(navBar)
        navBar.leftButton.addAction(UIAction { _ in
            self.navigationController?.popViewController(animated: true)
        }, for: .touchUpInside)
        navBar.backgroundColor = .systemBackground
        navBar.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.left.equalToSuperview()
            make.right.equalToSuperview()
            make.height.equalTo(UIConstants.navBarHeight)
        }
        
        //
        view.addSubview(tokenHeaderView)
        tokenHeaderView.titleLabel.font = UIFont.appFont(size: 16, weight: .semibold)
        tokenHeaderView.subtitleLabel.font = UIFont.appCaption
        tokenHeaderView.snp.makeConstraints { make in
            make.top.equalTo(navBar.snp.bottom).offset(gap)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(44)
        }
        
        // price label
        view.addSubview(priceLabel)
        priceLabel.snp.makeConstraints { make in
            make.top.equalTo(tokenHeaderView.snp.bottom).offset(gap)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(50)
        }
        
        view.addSubview(changeLabel)
        changeLabel.snp.makeConstraints { make in
            make.top.equalTo(priceLabel.snp.bottom).offset(10)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(20)
        }
    }
    
    override func updateLocalizedText() {
        super.updateLocalizedText()
        tokenHeaderView.titleLabel.text = "BRO Coin"
        tokenHeaderView.subtitleLabel.text = "BRO"
    }
}
