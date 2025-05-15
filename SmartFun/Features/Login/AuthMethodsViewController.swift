//
//  AuthMethodsViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-15.
//

import UIKit

class AuthMethodsViewController: SFBaseViewController {
    
    private var navBar = AppNavigationBar(type: .presentModal)
    
    private var emailView = IconLabelButtonView(frame: .zero, image: UIImage(named: "icon_mail"))
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func setupViews() {
        super.setupViews()
        
        view.addSubview(navBar)
        navBar.titleLabel.font = UIFont.appBody
        navBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.height.equalTo(44)
        }
        
        let height: CGFloat = 50
        // Email
        view.addSubview(emailView)
        configView(emailView)
        emailView.textField.placeholder = "your@email.com"
        emailView.textField.isEnabled = true
        emailView.button.addAction(UIAction { _ in
            Task {
                await self.sendEmailOTP()
            }
        }, for: .touchUpInside)
        emailView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(navBar.snp.bottom).offset(30)
            make.height.equalTo(height)
        }
    }
    
    private func configView(_ view: UIView) {
        view.layer.masksToBounds = true
        view.layer.borderWidth = UIConstants.borderWidth
        view.layer.borderColor = UIColor.secondaryLabel.cgColor
        view.layer.cornerRadius = 10.0
    }
    
    override func updateLocalizedText() {
        super.updateLocalizedText()
        navBar.titleLabel.text = "Login or sign up".localized()
        emailView.button.setTitle("Submit".localized(), for: .normal)
    }
    
    // MARK: - email
    private func sendEmailOTP() async {
        if let email = emailView.textField.text?.isValidEmail {
            let success = await PrivyManager.shared.privy.email.sendCode(to: "bossa.lee@gmail.com")
            if !success {
                self.view.makeToast("Failed to send OTP") }
            else {
                
            }
        }
        else {
            self.view.makeToast("Invalid Email")
        }
    }
}
