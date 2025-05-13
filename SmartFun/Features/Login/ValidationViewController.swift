//
//  ValidationViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-13.
//

import UIKit

class ValidationViewController: SFBaseViewController {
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
        
        Task {
            await self.sendEmailOTP()
        }
    }
    
    override func setupViews() {
        super.setupViews()
        
        view.addSubview(textField)
        textField.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(50)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(50)
        }
        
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
        textField.placeholder = "Code".localized()
        submitBtn.setTitle("Submit".localized(), for: .normal)
    }
    
    // MARK: -
    private func sendEmailOTP() async {
        
        let success = await PrivyManager.shared.privy.email.sendCode(to: "bossa.lee@gmail.com")
            
        if !success {
            print("❌ 发送验证码失败")
        }
    }
    
    private func emailLogin() async {
        if let code = self.textField.text {
            do {
                let user = try await PrivyManager.shared.privy.email.loginWithCode(code, sentTo: "bossa.lee@gmail.com")
                // ✅ 登录成功，user 是 PrivyUser 对象
                print("登录成功: \(user)")
            } catch {
                print("❌ 验证码错误或登录失败: \(error)")
                // 提示用户“验证码无效”或“请重新获取验证码”
            }
        }
    }
}
