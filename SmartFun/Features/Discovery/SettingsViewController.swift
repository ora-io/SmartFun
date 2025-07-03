//
//  SettingsViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-15.
//

import UIKit

class SettingsViewController: SFBaseViewController {
    
    private let navBar = AppNavigationBar(type: .back, title: "Settings".localized())
    
    private lazy var logoutBtn: UIButton = {
        let btn = UIButton(type: .custom)
        btn.setTitleColor(.systemBackground, for: .normal)
        btn.backgroundColor = .label
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = 10.0
        btn.addAction(UIAction { _ in
            
            PrivyManager.shared.privy.user?.logout()
            
            guard let sceneDelegate = UIApplication.shared.connectedScenes
                .first(where: { $0.activationState == .foregroundActive })?.delegate as? SceneDelegate else {
                return
            }

            let loginVC = LoginViewController()
            let nav = UINavigationController(rootViewController: loginVC)
            sceneDelegate.window?.rootViewController = nav
            sceneDelegate.window?.makeKeyAndVisible()

            // 3. 可选动画（淡出淡入）
            UIView.transition(with: sceneDelegate.window!, duration: 0.3, options: [.transitionCrossDissolve], animations: {}, completion: nil)
            
        }, for: .touchUpInside)
        return btn
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func setupViews() {
        super.setupViews()
        
        view.addSubview(navBar)
        navBar.leftButton.addAction(UIAction { _ in
            self.navigationController?.popViewController(animated: true)
        }, for: .touchUpInside)
        navBar.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.left.right.equalToSuperview()
            make.height.equalTo(UIConstants.navBarHeight)
        }
        
        view.addSubview(logoutBtn)
        logoutBtn.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(100)
            make.height.equalTo(50)
        }
    }
    
    override func updateLocalizedText() {
        super.updateLocalizedText()
        navBar.titleLabel.text = "Settings".localized()
        logoutBtn.setTitle("Logout".localized(), for: .normal)
    }
}
