//
//  TopupViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class BuyOrSellViewController: SFBaseViewController {
    
    enum OpType {
        case topup
        case buy
        case sell
    }
    var opType: OpType = .topup
    var targetToken: TokenItem!
    private var bLoading = false
    private var tokenAmount: Double?
    
    private lazy var navBar: AppNavigationBar = {
        let view = AppNavigationBar(type: .presentModal, title: "Top Up")
        return view
    }()
    
    private let selector = SelectorView(frame: .zero, type: .small)
    private var textField: UITextField = {
        let tf = UITextField()
        tf.isEnabled = false
        tf.placeholder = "100"
        tf.textColor = .label
        tf.font = UIFont.appFont(size: 50, weight: .semibold)
        tf.textAlignment = .center
        return tf
    }()
    private let numPad = NumericKeyboardView()
    private var strValue = ""
    
    private lazy var slider: MTSlideToOpenView = {
        let view = MTSlideToOpenView()
        view.delegate = self
        view.sliderViewTopDistance = 0
        view.sliderCornerRadius = 28
        view.textColor = .systemBackground
        view.thumbnailColor = .systemBackground
        view.slidingColor = .label
        view.sliderBackgroundColor = .quaternaryLabel
        return view
    }()
    
    private lazy var confirmBtn: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = .label
        btn.setTitleColor(.systemBackground, for: .normal)
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = 10.0
        btn.isSkeletonable = true
        btn.addAction(UIAction { _ in
            self.confirmPressed()
        }, for: .touchUpInside)
        return btn
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func setupViews() {
        super.setupViews()

        //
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
        view.addSubview(selector)
        selector.snp.makeConstraints { make in
            make.width.equalTo(SelectorView.size(type: .small).width)
            make.height.equalTo(SelectorView.size(type: .small).height)
            make.top.equalTo(navBar.snp.bottom).offset(40)
            make.centerX.equalToSuperview()
        }
        
        //
        view.addSubview(textField)
        textField.snp.makeConstraints { make in
            make.width.equalTo(200)
            make.height.equalTo(50)
            make.top.equalTo(selector.snp.bottom).offset(40)
            make.centerX.equalToSuperview()
        }
        
        //
        view.addSubview(numPad)
        numPad.backgroundColor = .red
        numPad.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(30)
            make.right.equalToSuperview().offset(-30)
            make.top.equalTo(textField.snp.bottom).offset(20)
            make.height.equalTo(numPad.snp.width)
        }
        numPad.onNumberTapped = { str in
            self.strValue += str
            self.textField.text = "\(self.strValue)"
        }
        numPad.onDeleteTapped = {
            if !self.strValue.isEmpty {
                self.strValue.removeLast()
                self.textField.text = "\(self.strValue)"
                if self.strValue.isEmpty { self.textField.text = "" }
            } else {
                self.textField.text = ""
            }
        }
        
        //
//        view.addSubview(slider)
//        slider.snp.makeConstraints { make in
//            make.top.equalTo(numPad.snp.bottom).offset(20)
//            make.width.equalTo(317)
//            make.height.equalTo(56)
//            make.centerX.equalToSuperview()
//        }
        // Confirm button
        view.addSubview(confirmBtn)
        confirmBtn.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft * 2)
            make.height.equalTo(50)
            make.top.equalTo(numPad.snp.bottom).offset(20)
        }
    }
    
    override func updateLocalizedText() {
        super.updateLocalizedText()
        if self.opType == .topup {
            self.navBar.titleLabel.text = "Top Up".localized()
            slider.labelText = "Swipe to Top Up".localized()
        }
        else if self.opType == .buy {
            self.navBar.titleLabel.text = "Buy".localized() + " - \(self.targetToken.name)"
            slider.labelText = "Swipe to Buy".localized()
        }
        else if self.opType == .sell {
            self.navBar.titleLabel.text = "Sell".localized() + " - \(self.targetToken.name)"
            slider.labelText = "Swipe to Sell".localized()
        }
        self.confirmBtn.setTitle("Confirm".localized(), for: .normal)
    }
    
    //
    private func confirmPressed() {
        guard let text = self.textField.text, let amount = Double(text), amount > 0 else {
            self.view.makeToast("Invalid amount.")
            return
        }
        self.tokenAmount = amount
        
        self.confirmBtn.showLoadingWithTitle()
        self.bLoading = true
        Task {
            do {
                
                if self.opType == .buy {
                    if self.targetToken.is_migrate ?? false {    // 外盘走uniswap
                        
                    } else {    // 内盘走合约
                        let _ = try await TokenCreationService.shared.approve(spender: SFContractAttrModel(chain: .base).aiMemeFactoryProxy, to: SFContractAttrModel(chain: .base).oraToken)
//                        try await TokenTradingService.shared.buyExactIn(targetToken: self.targetToken.address, collateralAmount: amount)
                    }
                } else {
//                    try await TokenTradingService.shared.sellExactIn(targetToken: self.targetToken.address, tokenAmount: amount)
                }
                
                await MainActor.run {
                    self.confirmBtn.hideLoadingWithTitle()
                    self.bLoading = false
                    self.showDoneView()
                }
                
            } catch {
                await MainActor.run {
                    self.bLoading = false
                    self.confirmBtn.hideLoadingWithTitle()
                    self.view.makeToast(error.localizedDescription)
                }
                print("Failed to trade: \(error.localizedDescription)")
            }
        }
    }
    
    private func showDoneView() {
        let vc = ConfirmSheetVC()
        vc.modalPresentationStyle = .pageSheet
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [.custom(resolver: { _ in return 250 })]
            sheet.preferredCornerRadius = 0  // 去掉圆角
//            sheet.delegate = self
        }
        if self.opType == .buy {
            vc.descLabel.text = "Your successfully bought \(self.tokenAmount ?? 0) \(self.targetToken.name)"
        } else {
            vc.descLabel.text = "Your successfully sold \(self.tokenAmount ?? 0) \(self.targetToken.name)"
        }
        vc.button.addAction(UIAction { _ in
            vc.dismiss(animated: true)
        }, for: .touchUpInside)
        vc.button.setTitle("Done".localized(), for: .normal)
        self.present(vc, animated: true)
    }
}

//extension TopupViewController: UISheetPresentationControllerDelegate {
//    func presentationControllerShouldDismiss(_ presentationController: UIPresentationController) -> Bool {
//        return !bLoading
//    }
//}

extension BuyOrSellViewController: MTSlideToOpenDelegate {
    func mtSlideToOpenDelegateDidFinish(_ sender: MTSlideToOpenView) {
        print("fjkdlsfjldjfldsjfkldjfksldfjdlskfjdlk")
    }
}
