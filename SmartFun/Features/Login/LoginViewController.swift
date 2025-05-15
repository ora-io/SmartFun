//
//  ViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit
import SafariServices

class LoginViewController: SFBaseViewController {
    
    private lazy var label: UILabel = {
        let v = UILabel()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.font = UIFont.appBody
        v.textAlignment = .center
        return v
    }()
    
    private lazy var newAccBtn: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = .label
        btn.setTitleColor(.systemBackground, for: .normal)
        btn.addAction(UIAction { _ in
            self.toValid()
        }, for: .touchUpInside)
        return btn
    }()
    
    private lazy var importBtn: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = .systemBackground
        btn.setTitleColor(.black, for: .normal)
        btn.layer.masksToBounds = true
        btn.layer.borderColor = UIColor.label.cgColor
        btn.layer.borderWidth = UIConstants.borderWidth
        btn.addTarget(self, action: #selector(toMain), for: .touchUpInside)
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        
    }

    override func setupViews() {
        let imageView = UIImageView(image: UIImage(named: "logo"))
        view.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.width.equalTo(76)
            make.height.equalTo(81)
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset((self.view.frame.height - 81) / 2 - 150)
        }
        
        view.addSubview(label)
        label.snp.makeConstraints { make in
            make.width.equalTo(200)
            make.height.equalTo(30)
            make.centerX.equalToSuperview()
            make.top.equalTo(imageView.snp.bottom).offset(30)
        }
        
        view.addSubview(newAccBtn)
        view.addSubview(importBtn)
        
        newAccBtn.snp.makeConstraints { make in
            make.width.equalTo(UIConstants.buttonWidth1)
            make.height.equalTo(UIConstants.buttonHeight1)
            make.centerX.equalToSuperview()
            make.top.equalTo(label.snp.bottom).offset(30)
        }
        importBtn.snp.makeConstraints { make in
            make.width.equalTo(UIConstants.buttonWidth1)
            make.height.equalTo(UIConstants.buttonHeight1)
            make.centerX.equalToSuperview()
            make.top.equalTo(newAccBtn.snp.bottom).offset(30)
        }
    }
    
    override func updateLocalizedText() {
        label.text = "smart.fun".localized()
        newAccBtn.setTitle("New Account".localized(), for: .normal)
        importBtn.setTitle("Import Account", for: .normal)
    }
    
    @objc private func toMain() {
        let vc = MainTabViewController()
        vc.modalPresentationStyle = .fullScreen
        self.present(vc, animated: true)
    }
    
    @objc private func showPrivyHostedLogin() {
//        if let url = URL(string: "https://auth.privy.io") {
//            let safariVC = SFSafariViewController(url: url)
//            present(safariVC, animated: true, completion: nil)
//        }
        if let url = URL(string: "https://auth.privy.io") {
            UIApplication.shared.open(url) // 打开系统 Safari，而不是内嵌 WebView
        }
    }
    
    @objc private func toValid() {
        let dst = AuthMethodsViewController()
        self.present(dst, animated: true)
    }
}

