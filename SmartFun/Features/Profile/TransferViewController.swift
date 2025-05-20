//
//  TransferViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-09.
//

import UIKit

class TransferViewController: SFBaseViewController {
    
    private var currentToken: HoldingTokenModel?
    
    private lazy var navBar: AppNavigationBar = {
        let view = AppNavigationBar(type: .presentModal, title: "")
        return view
    }()
    
    private lazy var label1: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.font = UIFont.appBody
        return l
    }()
    
    private lazy var selector = SelectorView(frame: .zero, type: .large)
    
    private lazy var label2: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.font = UIFont.appBody
        return l
    }()
    
    private lazy var addressView: LabelButtonView = {
        let view = LabelButtonView()
        return view
    }()
    
    private lazy var textField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "0.0"
        tf.textColor = .label
        tf.font = UIFont.appFont(size: 50, weight: .semibold)
        tf.textAlignment = .center
        tf.keyboardType = .decimalPad
        tf.tintColor = .label
        tf.delegate = self
        return tf
    }()
    
    private lazy var submitBtn: StateAwareButton = {
        let btn = StateAwareButton(type: .custom)
        btn.backgroundColor = .label
        btn.isEnabled = false
        btn.setTitleColor(.systemBackground, for: .normal)
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = 10.0
        btn.addAction(UIAction { _ in
            if let value = self.textField.text,
               let address = self.addressView.label.text,
               let token = self.currentToken,
               let symbol = token.tokenAttr?.nameAndSymbol().1
            {
                let vc = ConfirmSheetVC()
                vc.modalPresentationStyle = .pageSheet
                if let sheet = vc.sheetPresentationController {
                    sheet.detents = [.custom(resolver: { _ in return 250 })]
                    sheet.preferredCornerRadius = 0  // 去掉圆角
                }
                let text = "You are transferring \(value) \(symbol) to \(address). This is an ERC-20 transer transaction."
                vc.descLabel.text = text
                vc.button.addAction(UIAction { _ in
                    
                    vc.button.setTitle("Processing......", for: .normal)
                    let timer = Utils.startProcessingAnimation(on: vc.button)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
                        timer.invalidate()
                        vc.button.setTitle("Done".localized(), for: .normal)
                    }
                    
                }, for: .touchUpInside)
                self.present(vc, animated: true)
            }
            
        }, for: .touchUpInside)
        return btn
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.textField.becomeFirstResponder()
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
    
    override func setupViews() {
        super.setupViews()
        
        view.addSubview(navBar)
        navBar.rightButton.addAction(UIAction { _ in
            self.dismiss(animated: true)
        }, for: .touchUpInside)
        navBar.snp.makeConstraints { make in
            make.width.equalToSuperview()
            make.height.equalTo(44)
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
        }
        
        //
        view.addSubview(label1)
        label1.snp.makeConstraints { make in
            make.top.equalTo(navBar.snp.bottom).offset(20)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(20)
        }
        
        //
        view.addSubview(selector)
        selector.snp.makeConstraints { make in
            make.top.equalTo(label1.snp.bottom).offset(5)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(50)
        }
        selector.imageView.image = UIImage(named: "ora")
        selector.label.text = "ORA on Base"
        selector.onClicked = {
            let vc = HoldingViewController()
            vc.bSheetPresentation = true
            vc.modalPresentationStyle = .pageSheet
            if let sheet = vc.sheetPresentationController {
                sheet.detents = [.medium()]
                sheet.preferredCornerRadius = 0  // 去掉圆角
                sheet.prefersGrabberVisible = true
            }
            vc.onTokenSelected = { [weak self] token in
                guard let self = self else { return }
                self.currentToken = token
                if let tokenAttr = token.tokenAttr {
                    self.selector.label.text = "\(tokenAttr.nameAndSymbol().1) on Base"
                    self.selector.imageView.image = UIImage(named: "\(tokenAttr.nameAndSymbol().1)".lowercased())
                }
                vc.dismiss(animated: true)
            }
            self.present(vc, animated: true)
        }
        
        view.addSubview(label2)
        label2.snp.makeConstraints { make in
            make.top.equalTo(selector.snp.bottom).offset(30)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(20)
        }
        
        //
        view.addSubview(addressView)
        addressView.snp.makeConstraints { make in
            make.top.equalTo(label2.snp.bottom).offset(5)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(LabelButtonView.height)
        }
        
        //
        view.addSubview(textField)
        textField.snp.makeConstraints { make in
            make.width.equalTo(200)
            make.height.equalTo(50)
            make.top.equalTo(addressView.snp.bottom).offset(30)
            make.centerX.equalToSuperview()
        }
        
        //
        view.addSubview(submitBtn)
        submitBtn.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(textField.snp.bottom).offset(50)
            make.height.equalTo(50)
        }
    }
    
    override func updateLocalizedText() {
        label1.text = "Token".localized()
        label2.text = "Receiver Address".localized()
        addressView.button.setTitle("Paste".localized(), for: .normal)
        submitBtn.setTitle("Send".localized(), for: .normal)
        
        addressView.label.text = "0x0629F68B96248931E5dB692d0F0CEC2db5d954dE"
    }
    
    // MARK: -
    func send() {
        if let token = self.currentToken,
           let amount = Double(self.textField.text ?? "") {
            
            // 原生ETH
            if token.tokenAttr == .eth {
                Task {
                    let from = await PrivyManager.shared.embeddedWalletAddress()
                    if let from = from {
                        let txHash = try await PrivyManager.shared.sendNativeETH(
                            to: self.addressView.label.text!,
                            amount: String(format: "%f", amount))
                        print(txHash)
                    }
                }
            }
        } else {
            self.view.makeToast("No token selected")
        }
    }
}

extension TransferViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        if let stringRange = Range(range, in: currentText) {
            let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
            print("当前输入内容：\(updatedText)")
            if !updatedText.isEmpty {
                if let amount = Double(updatedText) {
                    self.submitBtn.isEnabled = true
                } else {
                    self.submitBtn.isEnabled = false
                }
            } else {
                self.submitBtn.isEnabled = false
            }
        }
        return true
    }
}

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
