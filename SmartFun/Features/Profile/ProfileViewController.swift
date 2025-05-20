//
//  ProfileViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit
import Tabman
import Pageboy

class ProfileViewController: SFBaseViewController {
    private let navBar = AppNavigationBar(type: .profile)
    
    private lazy var assetHeader: TotalAssetView = {
        let view = TotalAssetView(frame: .zero, bShowBottomLine: false)
        return view
    }()
    
    private lazy var buttonsView: ThreeButtonsView = {
        let v = ThreeButtonsView()
        v.button1.addAction(UIAction { _ in
            let dst = ReceiveViewController()
            self.present(dst, animated: true)
        }, for: .touchUpInside)
        v.button2.addAction(UIAction { _ in
            let dst = TransferViewController()
            self.present(dst, animated: true)
        }, for: .touchUpInside)
        v.button3.addAction(UIAction { _ in
            let dst = TopupViewController()
            self.present(dst, animated: true)
        }, for: .touchUpInside)
        return v
    }()
    
    private lazy var profileTabVC = ProfileTabViewController()
    
    private var assetsObserver: NSObjectProtocol?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        assetsObserver = AppNotificationCenter.shared.observe(.totalAssetsUpdated, using: { [weak self] noti in
            guard let self = self else { return }
            if let value = noti.userInfo?["value"] as? Double {
                self.assetHeader.label1.text = "Total Value".localized()
                self.assetHeader.label2.text = "$\(String(format: "%.2f", value))"
            }
        })
    }
    
    deinit {
        if let assetsObserver = assetsObserver {
            AppNotificationCenter.shared.remove(assetsObserver)
        }
    }
    
    override func setupViews() {
        super.setupViews()
        
        view.addSubview(navBar)
        navBar.backgroundColor = .systemBackground
        navBar.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.left.equalToSuperview()
            make.right.equalToSuperview()
            make.height.equalTo(UIConstants.navBarHeight)
        }
        
        //
        view.addSubview(assetHeader)
        assetHeader.snp.makeConstraints { make in
            make.top.equalTo(navBar.snp.bottom)
            make.left.equalToSuperview()
            make.right.equalToSuperview()
            make.height.equalTo(TotalAssetView.height)
        }
        
        //
        view.addSubview(buttonsView)
        buttonsView.snp.makeConstraints { make in
            make.top.equalTo(assetHeader.snp.bottom)
            make.left.equalToSuperview()
            make.right.equalToSuperview()
            make.height.equalTo(ThreeButtonsView.height)
        }
        buttonsView.addBottomLine()
        
        // tabs
        addChild(profileTabVC)
        view.addSubview(profileTabVC.view)
        profileTabVC.didMove(toParent: self)

        profileTabVC.view.snp.makeConstraints { make in
            make.top.equalTo(buttonsView.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }
    }
}

private class ThreeButtonsView: UIView {
    static let height: CGFloat = 40 + 20
    var button1 = UIButton(type: .custom)
    var button2 = UIButton(type: .custom)
    var button3 = UIButton(type: .custom)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func commonInit() {
        self.backgroundColor = .systemBackground
        addSubview(button1)
        addSubview(button2)
        addSubview(button3)
        
        let margin = (UIScreen.main.bounds.width - 300 - 2 * UIConstants.marginLeft) / 3
        
        button2.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(0)
            make.centerX.equalToSuperview()
            make.width.equalTo(100)
            make.height.equalTo(40)
        }
        button1.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(0)
            make.right.equalTo(button2.snp.left).offset(-margin)
            make.width.equalTo(100)
            make.height.equalTo(40)
        }
        button3.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(0)
            make.left.equalTo(button2.snp.right).offset(margin)
            make.width.equalTo(100)
            make.height.equalTo(40)
        }
        
        button1.setTitle("Receive".localized(), for: .normal)
        button2.setTitle("Transfer".localized(), for: .normal)
        button3.setTitle("Top Up".localized(), for: .normal)
        
        setupButton(button1)
        setupButton(button2)
        setupButton(button3)
    }
    
    private func setupButton(_ btn: UIButton) {
        btn.backgroundColor = .label
        btn.setTitleColor(.systemBackground, for: .normal)
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = UIConstants.mediumBtnRadius
        btn.titleLabel?.font = UIFont.appFont(size: 14)
    }
}
