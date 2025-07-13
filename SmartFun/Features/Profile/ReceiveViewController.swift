//
//  ReceiveViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-09.
//

import UIKit

class ReceiveViewController: SFBaseViewController {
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
    
    private lazy var label3: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.textAlignment = .center
        l.font = UIFont.appFont(size: 18)
        return l
    }()
    private lazy var qrIV = UIImageView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        Task {
            let addr = await PrivyManager.shared.embeddedWalletAddress()
            await MainActor.run {
                self.addressView.label.text = addr
            }
        }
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
            make.top.equalTo(navBar.snp.bottom).offset(30)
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
        #if DEBUG
        selector.label.text = "Base Sepolia Testnet"
        #else
        selector.label.text = "Base"
        #endif
        selector.onClicked = {
            
        }
        selector.rightIV.isHidden = true
        selector.imageView.image = UIImage(named: "base")
        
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
        addressView.button.addAction(UIAction { _ in
            UIPasteboard.general.string = self.addressView.label.text
            self.view.makeToast("Copied", position: .center)
        }, for: .touchUpInside)
        
        //
        view.addSubview(label3)
        label3.snp.makeConstraints { make in
            make.top.equalTo(addressView.snp.bottom).offset(30)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(20)
        }
        
        //
        view.addSubview(qrIV)
        qrIV.snp.makeConstraints { make in
            make.top.equalTo(label3.snp.bottom).offset(10)
            make.centerX.equalToSuperview()
            make.width.equalTo(240)
            make.height.equalTo(240)
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if qrIV.image == nil {
            if let walletAddr = PrivyManager.shared.privyWalletAddress {
                qrIV.image = self.generateQRCode(from: walletAddr)
            } else {
                self.view.makeToast("Failed to get wallet address.", position: .center)
            }
        }
    }
    
    override func updateLocalizedText() {
        label1.text = "Network"
        label2.text = "Your Address"
        label3.text = "QR Code"
        addressView.button.setTitle("Paste", for: .normal)
    }
    
    func generateQRCode(from string: String) -> UIImage? {
        let data = string.data(using: String.Encoding.ascii)

        if let filter = CIFilter(name: "CIQRCodeGenerator") {
            filter.setValue(data, forKey: "inputMessage")
            filter.setValue("M", forKey: "inputCorrectionLevel") // L/M/Q/H

            if let outputImage = filter.outputImage {
                let scaled = outputImage.transformed(by: CGAffineTransform(scaleX: 10, y: 10))
                return UIImage(ciImage: scaled)
            }
        }
        return nil
    }
}
