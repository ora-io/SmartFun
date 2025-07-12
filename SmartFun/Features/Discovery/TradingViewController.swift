//
//  TradingViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-28.
//

import UIKit
import BigInt

class TradingViewController: SFBaseViewController {
    
    enum TradingType {
        case topup
        case buy
        case sell
    }

    private lazy var navBar: AppNavigationBar = {
        let view = AppNavigationBar(type: .presentModal, title: "")
        view.isSkeletonable = true
        return view
    }()
    private lazy var confirmBtn: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = .label
        btn.setTitleColor(.systemBackground, for: .normal)
        btn.alpha = 0.7    // 表示disabled状态
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = 10.0
        btn.isSkeletonable = true
        btn.isEnabled = false
        btn.addAction(UIAction { _ in
            guard let balance = Double(self.tokenBalance), let text = self.textField.text, let amount = Double(text) else {
                self.view.makeToast("Failed to convert amount.")
                return
            }
            if self.targetToken.is_migrate ?? false {
                self.swap()
            } else {
                if balance < amount {
                    self.view.makeToast("Not enough token.", position: .center)
                } else {
                    if self.opType == .buy {
                        
                        self.internalBuy()
                    } else {
                        self.internalSell()
                    }
                }
            }
        }, for: .touchUpInside)
        return btn
    }()
    private lazy var textField: UITextField = {
        let tf = UITextField()
        tf.textColor = .label
        tf.font = UIFont.appFont(size: 50, weight: .semibold)
        tf.textAlignment = .center
        tf.keyboardType = .decimalPad
        tf.isSkeletonable = true
        tf.delegate = self
        return tf
    }()
    private lazy var srcButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = .clear
        btn.setTitleColor(.label, for: .normal)
        if self.opType == .buy {
            btn.setTitle("ORA", for: .normal)
        } else {
            btn.setTitle(self.targetToken.symbol, for: .normal)
        }
        btn.titleLabel?.adjustsFontSizeToFitWidth = true
        btn.isSkeletonable = true
        btn.addAction(UIAction { _ in

        }, for: .touchUpInside)
        return btn
    }()
    
    private var balanceLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = UIFont.appFont(size: 15)
        label.textAlignment = .right
        label.isSkeletonable = true
        return label
    }()
    
    private var rateView: UIView = {
        let view = UIView()
        view.isSkeletonable = true
        return view
    }()
    private var exchangeRateView = IconTitleSubtitleView(type: .horizontal, bShowImage: false)
    private var slippageView = IconTitleSubtitleView(type: .horizontal, bShowImage: false)
    private var amountView = IconTitleSubtitleView(type: .horizontal, bShowImage: false)
    
    //
    var opType: TradingType = .buy
    var targetToken: TokenItem!
    
    var parentVC: TokenDetailViewController!
    var callback: (() -> Void)?
    
    /// 买时保存ORA的数量，卖时保存token的数量
    private var tokenBalance: String!
    /// 外盘（uniswap）汇率
    private var exchangeRate: String = "0"
    /// 内盘汇率
    private var internalRate: EstimateTokenAmountResponse?
    /// 内盘卖时用到
    private var amountCollateralMin: BigUInt?
    private let contract = SFContractAttrModel(chain: .base)
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.showLoading()
        
        Task {
            do {
                guard let walletAddrs = PrivyManager.shared.privyWalletAddress else { return }
                
                // 获得ORA或token的余额
                let balances = try await TokenAssetService.shared.fetchRawTokenBalancesAsync(for: walletAddrs, chain: TokenChain.base, bUseDefaultList: false)
                for obj in balances {
                    if self.opType == .buy {
                        if obj.contractAddress?.lowercased().lowercased() == contract.oraToken.lowercased() {
                            self.tokenBalance = obj.readableBalance
                        }
                    } else {
                        if obj.contractAddress?.lowercased() == self.targetToken.address.lowercased() {
                            self.tokenBalance = obj.readableBalance
                        }
                    }
                }
                
                if self.tokenBalance == nil {    // 没有余额
                    self.tokenBalance = "0"
                }
                
                if self.targetToken.is_migrate ?? false {    // 外盘
                    let rate = try await TokenTradingService.shared.estimateTokenNeeded(tokenIn: self.targetToken.address,
                                                                             tokenOut: contract.oraToken,
                                                                             amountOut: Utils.amountToWei(1)!)
                    self.exchangeRate = rate.description.formatTokenAmount(rate)
                }
                else {    // 内盘
                    self.internalRate = try await TokenTradingService.shared.estimateTokenAmount(tokenAddr: self.targetToken.address,
                                                                                                 tokenIn: contract.oraToken,
                                                                                                 amount: Utils.amountToWei(1)!
                    )
                }
                
                self.textField.becomeFirstResponder()
                self.confirmBtn.isEnabled = true
                self.confirmBtn.alpha = 1.0
            } catch {
                self.view.makeToast(error.localizedDescription, position: .center)
            }
            await MainActor.run {
                self.hideLoading()
            }
        }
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
        
        
        // -----------------------------------------------------------------------------------
        view.addSubview(srcButton)
        srcButton.titleLabel?.font = UIFont.appFont(size: 40, weight: .semibold)
        srcButton.snp.makeConstraints { make in
            make.height.equalTo(50)
            make.top.equalTo(navBar.snp.bottom).offset(40)
            make.width.equalTo(100)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft * 2)
        }
        
        //
        view.addSubview(textField)
        textField.snp.makeConstraints { make in
            make.height.equalTo(50)
            make.top.equalTo(navBar.snp.bottom).offset(40)
            make.left.equalToSuperview().offset(UIConstants.marginLeft * 2)
            make.right.equalTo(srcButton.snp.left).offset(-5)
        }
        
        // -----------------------------------------------------------------------------------
        view.addSubview(balanceLabel)
        balanceLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft * 2)
            make.top.equalTo(textField.snp.bottom).offset(5)
            make.height.equalTo(20)
        }
        
        // -----------------------------------------------------------------------------------
        let feeViewHeight: CGFloat = 40.0
        view.addSubview(rateView)
        rateView.isSkeletonable = true
        rateView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft * 2)
            make.top.equalTo(balanceLabel.snp.bottom).offset(25)
            make.height.equalTo(feeViewHeight * 3)
        }
        
        rateView.addSubview(exchangeRateView)
        exchangeRateView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalToSuperview()
            make.height.equalTo(feeViewHeight)
        }
        
        rateView.addSubview(slippageView)
        slippageView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(exchangeRateView.snp.bottom)
            make.height.equalTo(feeViewHeight)
        }
        
        rateView.addSubview(amountView)
        amountView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(slippageView.snp.bottom)
            make.height.equalTo(feeViewHeight)
        }
        if self.opType == .buy {
            self.amountView.subtitleLabel.text = "0 \(self.targetToken.symbol)"
        } else {
            self.amountView.subtitleLabel.text = "0 ORA"
        }
        
        // setup color
        setupFeeFont([exchangeRateView.titleLabel, exchangeRateView.subtitleLabel])
        setupFeeFont([slippageView.titleLabel, slippageView.subtitleLabel])
        setupFeeFont([amountView.titleLabel, amountView.subtitleLabel])
        

        // ------------------------------------------------------------------------------------
        // Confirm button
        view.addSubview(confirmBtn)
        confirmBtn.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft * 2)
            make.height.equalTo(50)
            make.top.equalTo(rateView.snp.bottom).offset(40)
        }
    }
    
    override func updateLocalizedText() {
        super.updateLocalizedText()
        if self.opType == .buy {
            self.confirmBtn.setTitle("Buy".localized(), for: .normal)
        } else {
            self.confirmBtn.setTitle("Sell".localized(), for: .normal)
        }
        
        self.navBar.titleLabel.text = self.targetToken.name
        
        exchangeRateView.titleLabel.text = "Exchange Rate".localized()
        slippageView.titleLabel.text = "Slippage".localized()
        amountView.titleLabel.text = "You Will Get".localized()
//        balanceLabel.text = "Balance:".localized()
    }
    
    private func setupFeeFont(_ label: [UILabel]) {
        for obj in label {
            obj.textColor = .secondaryLabel
        }
    }
    
    // MARK: - Loaing
    override func showLoading() {
        self.navBar.showAnimatedGradientSkeleton()
        self.srcButton.showAnimatedGradientSkeleton()
        self.rateView.showAnimatedGradientSkeleton()
        self.textField.showAnimatedGradientSkeleton()
        self.confirmBtn.showAnimatedGradientSkeleton()
    }
    
    override func hideLoading() {
        self.navBar.hideSkeleton()
        self.srcButton.hideSkeleton()
        self.rateView.hideSkeleton()
        self.textField.hideSkeleton()
        self.confirmBtn.hideSkeleton()
        
        //
        rateView.layer.masksToBounds = true
        rateView.layer.cornerRadius = 8.0
        rateView.layer.borderWidth = 1.0
        rateView.layer.borderColor = UIColor.quaternaryLabel.cgColor
        
        textField.placeholder = "0"
        if let balance = self.tokenBalance {
            balanceLabel.text = "Balance: ".localized() + "\(balance.formattedPrice())"
        } else {
            balanceLabel.text = "Failed to get ORA balance."
        }
        
        // 更新汇率信息
        if self.targetToken.is_migrate ?? false {    // 外盘
            let tmp = "1 ORA ≈ \(self.exchangeRate) \(self.targetToken.symbol)"
            self.exchangeRateView.subtitleLabel.text = tmp
        } else {    // 内盘
            if let rate = self.internalRate, let tokensOut = rate.tokensOut, let decimal = self.targetToken.token_decimal {
                let value = Double(tokensOut) / pow(10.0, Double(decimal))
                let tmp = String(format: "%.4f", value)
                self.exchangeRateView.subtitleLabel.text = "1 ORA ≈ \(tmp) \(self.targetToken.symbol)"
            }
        }

        self.slippageView.subtitleLabel.text = "Audo".localized()
    }
    
    // 外盘(uniswap)买卖
    private func swap() {
        if let text = self.textField.text, let o1 = Double(text), let o2 = Double(self.exchangeRate), let balance = Double(self.tokenBalance) {
            let amount = self.opType == .buy ? o1 * o2 : o1 / o2
            let symbol = self.targetToken.symbol
                        
            if balance < o1 {
                self.view.makeToast("Not enough token.", position: .center)
                return
            }

            self.confirmBtn.showLoadingWithTitle()
            self.textField.isEnabled = false
            Task {
                do {
                    let to = self.opType == .buy ? contract.oraToken : self.targetToken.address
                    let _ = try await TokenCreationService.shared.approve(spender: contract.uniswapV3_RouterAddress, to: to)
                    
                    let tokenIn = self.opType == .buy ? contract.oraToken : self.targetToken.address
                    let tokenOut = self.opType == .buy ? self.targetToken.address : contract.oraToken
                    let tx = try await TokenTradingService.shared.swap(tokenIn: tokenIn, tokenOut: tokenOut, amountOut: amount)
                    let success = await TokenTradingService.shared.waitForTransactionConfirmed(chain: TokenChain.base, txHash: tx)
                    await MainActor.run {
                        self.confirmBtn.hideLoadingWithTitle()
                        self.textField.isEnabled = true
                        if success {
                            let msg: String
                            if self.opType == .buy {
                                msg = "You have bought \(amount) \(symbol)."
                            } else {
                                msg = "You have sold \(o1) \(symbol)."
                            }
                            self.backToParent(msg: msg)
                        } else {
                            self.view.makeToast("Transaction failed.")
                        }
                    }
                    
                } catch {
                    await MainActor.run {
                        self.confirmBtn.hideLoadingWithTitle()
                        self.textField.isEnabled = true
                        self.view.makeToast(error.localizedDescription, position: .center)
                    }
                }
            }
        } else {
            self.view.makeToast("Failed to convert amount.")
        }
    }
    
    // 内盘买
    private func internalBuy() {
        guard let text = self.textField.text, let collaterAmount = Double(text) else {
            return
        }
        guard let obj = self.internalRate else {
            return
        }
        self.confirmBtn.showLoadingWithTitle()
        Task {
            do {
                let _ = try await TokenCreationService.shared.approve(spender: contract.aiMemeFactoryProxy, to: contract.oraToken)
                let tx = try await TokenTradingService.shared.buyExactIn(targetToken: self.targetToken.address,
                                                                         collateralAmount: collaterAmount,
                                                                         estimateObj: obj)
                let success = await TokenTradingService.shared.waitForTransactionConfirmed(chain: TokenChain.base, txHash: tx)
                
                await MainActor.run {
                    self.confirmBtn.hideLoadingWithTitle()
                    self.textField.isEnabled = true
                    if success {
                        let msg = "Your transaction executed successfully."
                        self.backToParent(msg: msg)
                    } else {
                        self.view.makeToast("Transaction failed.")
                    }
                }
            } catch {
                await MainActor.run {
                    self.view.makeToast(error.localizedDescription, position: .center)
                }
            }
            await MainActor.run {
                self.confirmBtn.hideLoadingWithTitle()
            }
        }
    }
    
    // 内盘卖
    private func internalSell() {
        guard let text = self.textField.text, let collaterAmount = Double(text) else {
            return
        }
        guard let min = self.amountCollateralMin else {
            return
        }
        self.confirmBtn.showLoadingWithTitle()
        Task {
            do {
                let _ = try await TokenCreationService.shared.approve(spender: contract.aiMemeFactoryProxy, to: self.targetToken.address)
                let tx = try await TokenTradingService.shared.sellExactIn(targetToken: self.targetToken.address, tokenAmount: collaterAmount, amountCollateralMin: min)
                let success = await TokenTradingService.shared.waitForTransactionConfirmed(chain: TokenChain.base, txHash: tx)
                
                await MainActor.run {
                    self.confirmBtn.hideLoadingWithTitle()
                    self.textField.isEnabled = true
                    
                    if success {
                        let msg = "Your transaction executed successfully."
                        self.backToParent(msg: msg)
                    } else {
                        self.view.makeToast("Transaction failed.")
                    }
                }
            } catch {
                await MainActor.run {
                    self.view.makeToast(error.localizedDescription, position: .center)
                }
            }
            await MainActor.run {
                self.confirmBtn.hideLoadingWithTitle()
            }
        }
    }
    
    private func backToParent(msg: String) {
        
        // 刷新持仓
        self.parentVC.updateTokenPosition()
       
        self.dismiss(animated: true) {
            let vc = ConfirmSheetVC()
            vc.modalPresentationStyle = .pageSheet
            if let sheet = vc.sheetPresentationController {
                sheet.detents = [.custom(resolver: { _ in return 250 })]
                sheet.preferredCornerRadius = 0  // 去掉圆角
            }
            vc.descLabel.text = msg
            vc.button.addAction(UIAction { _ in
                vc.dismiss(animated: true)
            }, for: .touchUpInside)
            vc.button.setTitle("Done".localized(), for: .normal)
            self.parentVC.present(vc, animated: true)
        }
    }
}

extension TradingViewController: UITextFieldDelegate {

    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            if !updatedText.isEmpty {
                if let o1 = Double(updatedText), let o2 = Double(self.exchangeRate) {
                    if self.targetToken.is_migrate ?? false {    //  外盘
                        if self.opType == .buy {
                            let res = String(format: "%.4f", o1 * o2)
                            self.amountView.subtitleLabel.text = "\(res) \(self.targetToken.symbol)"
                        } else {
                            let res = String(format: "%.4f", o1 / o2)
                            self.amountView.subtitleLabel.text = "\(res) ORA"
                        }
                    }
                    else {    // 内盘
                        guard let internalRate = self.internalRate else { return }
                        let tmp = pow(10, Double(self.targetToken.decimals ?? 18))
                        let tmp2 = Double(internalRate.tokensOut!) / tmp
                        if self.opType == .buy {
                            let res = String(format: "%.4f", o1 * tmp2)
                            self.amountView.subtitleLabel.text = "\(res) \(self.targetToken.symbol)"
                        } else {
                            
                            let res = String(format: "%.4f", o1 / tmp2)
                            self.amountView.subtitleLabel.text = "\(res) ORA"
                            self.amountCollateralMin = Utils.amountToWei(o1 / tmp2)
                        }
                    }
                }
            }
            else {
                if self.opType == .buy {
                    self.amountView.subtitleLabel.text = "0 \(self.targetToken.symbol)"
                } else {
                    self.amountView.subtitleLabel.text = "0 ORA"
                }
            }
        }
        return true
    }
}
