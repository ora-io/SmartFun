//
//  ValidationViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-13.
//

import UIKit

class ValidationViewController: SFBaseViewController {
    private var navBar = AppNavigationBar(type: .presentModal)
    
    var emailAddr: String?
    
    private var titleLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.appTitle
        l.numberOfLines = 1
        l.textAlignment = .center
        l.textColor = .label
        return l
    }()
    
    private var descLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.appBody
        l.numberOfLines = 2
        l.textAlignment = .center
        l.textColor = .label
        return l
    }()
    
    private lazy var textField: UITextField = {
        let tf = UITextField()
        tf.keyboardType = .numberPad
        tf.textAlignment = .center
        tf.font = UIFont.appTitle
        return tf
    }()
    
    private lazy var submitBtn: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = .label
        btn.titleLabel?.textColor = .systemBackground
        btn.addAction(UIAction { _ in
            Task {
                await self.emailLogin()
            }
        }, for: .touchUpInside)
        return btn
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    override func setupViews() {
        super.setupViews()
        
        view.addSubview(navBar)
        navBar.titleLabel.font = UIFont.appBody
        navBar.rightButton.addAction(UIAction { _ in
            self.dismiss(animated: true)
        }, for: .touchUpInside)
        navBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.height.equalTo(44)
        }
        
        view.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(50)
            make.top.equalTo(navBar.snp.bottom).offset(30)
        }
        
        view.addSubview(descLabel)
        descLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(50)
            make.top.equalTo(titleLabel.snp.bottom).offset(40)
        }
        
        view.addSubview(textField)
        textField.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(50)
            make.top.equalTo(descLabel.snp.bottom).offset(50)
        }
        textField.addBottomLine()
        
        view.addSubview(submitBtn)
        submitBtn.snp.makeConstraints { make in
            make.height.equalTo(50)
            make.top.equalTo(textField.snp.bottom).offset(30)
            make.width.equalTo(200)
            make.centerX.equalToSuperview()
        }
        
        textField.becomeFirstResponder()
    }
    
    override func updateLocalizedText() {
        titleLabel.text = "Enter confirmation code".localized()
        descLabel.text = "Please check \(emailAddr ?? "") for an email from privy.io and enter your code below."
        textField.placeholder = "Code".localized()
        submitBtn.setTitle("Submit".localized(), for: .normal)
    }
    
    // MARK: -    
    private func emailLogin() async {
        if let code = self.textField.text {
            do {
                let user = try await PrivyManager.shared.privy.email.loginWithCode(code, sentTo: emailAddr!)
                PrivyManager.shared.privyUser = user
                print("登录成功: \(user)")
                await MainActor.run {
                    self.toMain()
                }
            } catch {
                await MainActor.run {
                    self.view.makeToast(error.localizedDescription)
                }
            }
        }
    }
    
    private func toMain() {
        if let presentingVC = self.presentingViewController?.presentingViewController {
            presentingVC.dismiss(animated: false) {
                let mainVC = MainTabViewController()
                mainVC.modalPresentationStyle = .fullScreen
                presentingVC.present(mainVC, animated: true)
            }
        }
    }
}
