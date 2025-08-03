//
//  CreationDetailViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-06-01.
//

import UIKit
import Web3

class CreateDetailViewController: SFBaseViewController {
    
    private var navBar = AppNavigationBar(type: .back)
    private var balanceView = TokenBalanceView()
    
    private var feeView = UIView()
    private var creationFeeView = IconTitleSubtitleView(type: .horizontal, bShowImage: false)
    private var initialBuyFeeView = IconTitleSubtitleView(type: .horizontal, bShowImage: false)
    private var gasFeeView = IconTitleSubtitleView(type: .horizontal, bShowImage: false)
    private var totalFeeView = IconTitleSubtitleView(type: .horizontal, bShowImage: false)
    
    private var bLoading = true    // 一上来就需要加载数据，所以默认值为true
    private var ethBalance: Double?
    private var oraBalance: Double?
    private var creationFee: Double?
    private var gas: BigUInt?
    private var gasFee: Double?
    private var initialBuy: Double = 0
    
    private var tokenRandomId: String!
    private var tokenPrompt: String!
    
    private var tokenInitCode: String?
    private var tokenInitCodeHash: String?
    private var tokenSalt: String?
    
    private var oraTokenData: OraTokenData?
    
    private var signPermit: PermitSignature?
    
    private var creationTransactionHash: String?    // 成功创建后返回的结果
    
    var tokenImage: UIImage?
    var tokenName: String!
    var tokenTicker: String!
    var tokenDesc: String!
    
    let useApprove = true
    
    var parentVC: CreateViewController!
    
    private lazy var confirmBtn: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = .label
        btn.setTitleColor(.systemBackground, for: .normal)
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = 10.0
        btn.isSkeletonable = true
        btn.addAction(UIAction { _ in
            self.create()
        }, for: .touchUpInside)
        return btn
    }()
    
    private lazy var feeLabel: UILabel = {
        let l = UILabel()
        l.isSkeletonable = true
        l.textColor = .label
        l.font = UIFont.appFont(size: 16, weight: .semibold)
        return l
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.balanceView.amountTf.becomeFirstResponder()
        
        
        // 首先查询ETH余额
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.showLoading()
            Task {
                guard let wallAddr = await PrivyManager.shared.embeddedWalletAddress() else {
                    return
                }
                
                self.oraBalance = await TokenCreationService.shared.checkOraOrEthBalance()
                
                // 1. 计算creation fee
                self.creationFee = try? await TokenCreationService.shared.fetchAIMemeFactoryData()
                guard let creationFee = self.creationFee else {
                    await MainActor.run {
                        self.view.makeToast("Failed to get creation fee.")
                    }
                    return
                }
                
                // 2. 计算gas fee
                do {
                    self.gas = try await TokenCreationService.shared.estimateGas()
                    guard let _ = self.gas else {
                        throw NSError(domain: "TokenCreationError", code: 1003, userInfo: [NSLocalizedDescriptionKey: "estimated gas is nil"])
                    }
                } catch {
                    await MainActor.run {
                        self.handleRequestError(error, prefix: "Failed to estimate gas:")
                    }
                }
                do {
                    self.gasFee = try await TokenCreationService.shared.calculateTotalGasFee(gasLimit: self.gas!)
                    guard let _ = self.gasFee else {
                        throw NSError(domain: "TokenCreationError", code: 1004, userInfo: [NSLocalizedDescriptionKey: "gas fee is nil"])
                    }
                } catch {
                    await MainActor.run {
                        self.handleRequestError(error, prefix: "Failed to calculate gas fee:")
                    }
                }
                
                let prices = await TokenAssetService.shared.fetchDexScreenerPrices(for: [TokenAttr.ora.address(for: .base), "0x4200000000000000000000000000000000000006"])
                
                let oraPrice = prices[TokenAttr.ora.address(for: .base).lowercased()]
                let ethPrice = prices["0x4200000000000000000000000000000000000006"]
                if let ePrice = ethPrice, let oPrice = oraPrice {
                    let ratio = ePrice / oPrice
                    self.gasFee = (self.gasFee ?? 0) * ratio
                    self.gasFee = round((self.gasFee ?? 0) * 1_000_000) / 1_000_000
                }
                
                // 3. 生成随机ID & prompt
                self.tokenRandomId = TokenCreationService.shared.generateRandomHex()
                self.tokenPrompt = TokenCreationService.shared.buildPrompt(name: self.tokenName, description:self.tokenTicker, additionPrompt: self.tokenDesc ?? "")
                
                // 4. 从合约获取InitCode
                self.tokenInitCode = try? await TokenCreationService.shared.fetchInitCode(name: self.tokenName,
                                                                                          ticker: self.tokenTicker,
                                                                                          prompt: self.tokenPrompt,
                                                                                          desc: self.tokenDesc ?? "",
                                                                                          id: self.tokenRandomId,
                                                                                          creator: wallAddr)
                if let code = self.tokenInitCode {
                    self.tokenInitCodeHash = "0x" + code.hexToBytes().sha3(.keccak256).toHexString()
                } else {
                    await MainActor.run {
                        self.handleRequestError(nil, prefix: "Failed to get init code.")
                    }
                    return
                }

         
                // 后续步骤在create()中
                await MainActor.run {
                    self.bLoading = false
                    self.hideLoading()
                    self.updateLocalizedText()
                    self.updateTokenInfo()
                }
            }
        }
        
        self.addDismissKeyboard()
    }
    
    override func setupViews() {
        super.setupViews()
        
        //
        view.addSubview(navBar)
        navBar.leftButton.addAction(UIAction { _ in
            self.dismiss(animated: true)
        }, for: .touchUpInside)
        navBar.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.left.right.equalToSuperview()
            make.height.equalTo(UIConstants.navBarHeight)
        }
        
        //
        view.addSubview(balanceView)
        balanceView.isSkeletonable = true
        balanceView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(navBar.snp.bottom).offset(20)
            make.height.equalTo(TokenBalanceView.height)
        }
        balanceView.onNameTapped = {
            self.showTokenList()
        }
        balanceView.amountTf.delegate = self
        
        // Trading fee
        view.addSubview(feeLabel)
        feeLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(balanceView.snp.bottom).offset(30)
            make.height.equalTo(20)
        }
        
        //
        let feeViewHeight: CGFloat = 40.0
        view.addSubview(feeView)
        feeView.isSkeletonable = true
        feeView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(feeLabel.snp.bottom).offset(20)
            make.height.equalTo(feeViewHeight * 4)
        }
        
        // Creation fee
        feeView.addSubview(creationFeeView)
        creationFeeView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalToSuperview()
            make.height.equalTo(feeViewHeight)
        }
        
        // Initial Buy
        feeView.addSubview(initialBuyFeeView)
        initialBuyFeeView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(creationFeeView.snp.bottom)
            make.height.equalTo(feeViewHeight)
        }
        
        // Gas fee
        feeView.addSubview(gasFeeView)
        gasFeeView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(initialBuyFeeView.snp.bottom)
            make.height.equalTo(feeViewHeight)
        }
        
        feeView.addSubview(totalFeeView)
        totalFeeView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(gasFeeView.snp.bottom)
            make.height.equalTo(feeViewHeight)
        }
        
        // setup color
        setupFeeFont([creationFeeView.titleLabel, creationFeeView.subtitleLabel])
        setupFeeFont([initialBuyFeeView.titleLabel, initialBuyFeeView.subtitleLabel])
        setupFeeFont([gasFeeView.titleLabel, gasFeeView.subtitleLabel])
        
        // Confirm button
        view.addSubview(confirmBtn)
        confirmBtn.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(50)
            make.top.equalTo(feeView.snp.bottom).offset(40)
        }
    }
    
    override func updateLocalizedText() {
        if bLoading { return }
        
        self.feeLabel.text = "Trading fee".localized()
        self.confirmBtn.setTitle("Confirm".localized(), for: .normal)
        creationFeeView.titleLabel.text = "Creation Fee".localized()
        initialBuyFeeView.titleLabel.text = "Initial Buy".localized()
        gasFeeView.titleLabel.text = "Gas Fee".localized()
        totalFeeView.titleLabel.text = "Total".localized()
    }
    
    private func setupFeeFont(_ label: [UILabel]) {
        for obj in label {
            obj.textColor = .secondaryLabel
        }
    }
    
    override func showLoading() {
        self.feeLabel.showAnimatedGradientSkeleton()
        self.balanceView.showAnimatedGradientSkeleton()
        self.feeView.showAnimatedGradientSkeleton()
        self.confirmBtn.showAnimatedGradientSkeleton()
    }
    
    override func hideLoading() {
        //
        feeView.layer.masksToBounds = true
        feeView.layer.cornerRadius = 8.0
        feeView.layer.borderWidth = 1.0
        feeView.layer.borderColor = UIColor.quaternaryLabel.cgColor
        
        balanceView.layer.masksToBounds = true
        balanceView.layer.cornerRadius = 8.0
        balanceView.layer.borderWidth = 1.0
        balanceView.layer.borderColor = UIColor.quaternaryLabel.cgColor
        
        balanceView.amountTf.placeholder = "0.00"
        balanceView.balanceLabel.text = ""//"Balance: 1,444,444.48574839 ORA"
        
        self.feeLabel.hideSkeleton()
        self.balanceView.hideSkeleton()
        self.feeView.hideSkeleton()
        self.confirmBtn.hideSkeleton()
    }
    
    // MARK: -
    private func updateTokenInfo() {
        self.balanceView.iconIV.image = UIImage(named: "ora")
        self.balanceView.nameLabel.text = "ORA"
        if let balance = self.oraBalance?.formattedWithCommasAndTwoDecimals() {
#if DEBUG
            self.balanceView.balanceLabel.text = "\(balance) ORA -> Base sepolia"
#else
            self.balanceView.balanceLabel.text = "\(balance) ORA"
#endif
        }
        if let fee = self.creationFee {
            self.creationFeeView.subtitleLabel.text = "\(fee) ORA"
        }
        if let gasFee = self.gasFee {
//            self.gasFeeView.subtitleLabel.text = "\(gasFee) ORA"
            if let formatted = formatGasFee(gasFee) {
                self.gasFeeView.subtitleLabel.text = "\(formatted) ORA"
            }
        }
        self.initialBuyFeeView.subtitleLabel.text = "\(self.initialBuy) ORA"
        
        if let fee = self.creationFee, let gasFee = self.gasFee {
            
            if let formatted = formatGasFee(fee + gasFee + self.initialBuy) {
                self.totalFeeView.subtitleLabel.text = "\(formatted) ORA"
            }
        }
    }
    
    private func formatGasFee(_ gasFee: CGFloat) -> String? {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 8
        formatter.maximumFractionDigits = 12
        formatter.usesGroupingSeparator = false

        if let formatted = formatter.string(from: NSNumber(value: gasFee)) {
            return formatted
        }
        return nil
    }

    private func showTokenList() {
        let vc = AvailableTokensViewController()
        vc.modalPresentationStyle = .pageSheet
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [.medium()]
            sheet.preferredCornerRadius = 0  // 去掉圆角
            sheet.prefersGrabberVisible = true
        }
        self.present(vc, animated: true)
    }
    
    // MARK: -
    private func create() {
        
        if let text = self.balanceView.amountTf.text, let amount = Double(text) {
            self.initialBuy = amount
        }
        
        Task {
            if let hash = self.tokenInitCodeHash {
                await MainActor.run {
                    self.confirmBtn.showLoadingWithTitle()
                }
                // 1. 从服务器拉取salt
                self.tokenSalt = await TokenCreationService.shared.fetchInitCodeSalt(initCode: hash)
                // 保护机制？
                if self.tokenSalt == nil {
                    self.tokenSalt = "0x00000000000000000000000000000000000000008f639bcad910ff0303338172"
                }
                
                    
                if self.useApprove {
                    do {
                        // 2. Approve
                        let _ = try await TokenCreationService.shared.approve(spender: SFContractAttrModel(chain: .base).aiMemeFactoryProxy, to: SFContractAttrModel(chain: .base).oraToken)
                        
                        // 3. Create, totalAmount不需要gasFee
                        let totalAmount = BigUInt((self.creationFee! + self.initialBuy) * pow(10.0, 18))
                        self.creationTransactionHash = try await TokenCreationService.shared.createAIMemeTokenWithApprove(
                            memeName: tokenName,
                            memeTicker: tokenTicker,
                            prompt: tokenPrompt,
                            memeDescription: tokenDesc ?? "",
                            id: tokenRandomId,
                            isInitialBuy: (self.initialBuy > 0.0),
                            initialBuyAmount: Utils.amountToWei(self.initialBuy),
                            totalAmount: totalAmount,
                            salt: self.tokenSalt!)
                        let success = await TokenTradingService.shared.waitForTransactionConfirmed(chain: TokenChain.base, txHash: self.creationTransactionHash!)
                        if !success {
                            await MainActor.run {
                                //                            self.handleRequestError(nil, prefix: "Failed to create token.")
                                self.bLoading = false
                                self.confirmBtn.hideLoadingWithTitle()
                            }
                            throw NSError(domain: "TokenCreationError", code: 1002, userInfo: [NSLocalizedDescriptionKey: "creation error"])
                        }
                    } catch {
                        await MainActor.run {
                            self.handleRequestError(error, prefix: "Failed to create token: ")
                        }
                        return
                    }
                } else {    // 走 Permit
                    // 2. 获取OraTokenData
                    do {
                        self.oraTokenData = try await TokenCreationService.shared.fetchOraTokenData()
                        guard let _ = self.oraTokenData else {
                            throw NSError(domain: "TokenCreationError", code: 1001, userInfo: [NSLocalizedDescriptionKey: "data is nil"])
                        }
                    } catch {
                        print("Failed to get ora data: \(error)")
                        await MainActor.run {
                            self.handleRequestError(error, prefix: "Failed to get ora data:")
                        }
                        return
                    }
                    
                    // 3. Premit
                    let total = self.initialBuy + self.gasFee! //+ creationFee
                    let totalWei = BigUInt(total * pow(10.0, 18))
                    let creationFeeWei = BigUInt((self.creationFee! + self.gasFee!) * pow(10.0, 18))
                    do {
                        self.signPermit = try await TokenCreationService.shared.signPermit(oraTokenData: self.oraTokenData!, totalPayOraAmount: creationFeeWei)
                        guard let _ = self.signPermit else {
                            throw NSError(domain: "TokenCreationError", code: 1002, userInfo: [NSLocalizedDescriptionKey: "permit is nil"])
                        }
                        
                        // 4. Create
                        self.creationTransactionHash = try await TokenCreationService.shared.createAIMemeTokenWithPermit(memeName: tokenName,
                                                                                                                memeTicker: tokenTicker,
                                                                                                                prompt: tokenPrompt,
                                                                                                                memeDescription: tokenDesc ?? "",
                                                                                                                id: tokenRandomId,
                                                                                                                isInitialBuy: false,
                                                                                                                initialBuyAmount: nil,
                                                                                                                totalAmount: creationFeeWei,
                                                                                                                signature: self.signPermit!,
                                                                                                                salt: self.tokenSalt!,
                                                                                                                nonce: self.oraTokenData!.nonce)
                    } catch {
                        print("Failed to sign permit: \(error)")
                        await MainActor.run {
                            self.handleRequestError(error, prefix: "Failed to sign permit:")
                        }
                        return
                    }
                }
                await MainActor.run {
                    // 上传图片
                    if let txHash = self.creationTransactionHash {
                        self.updateTokenImageWithTxHash(txHash)
                    } else {
                        self.dismiss(animated: true) {
                            self.parentVC.showConfirmSheet(msg: "Your smart token is created successfully.")
                        }
                    }
                    
//                    self.confirmBtn.hideLoadingWithTitle()
//                    // 回到父页面进行图片处理逻辑
//                    if let hash = self.creationTransactionHash, let image = self.parentVC.tokenImage {
//                        self.dismiss(animated: true) {
//                            self.parentVC.updateTokenImageWithTxHash(hash)
//                        }
//                    } else {
//                        self.dismiss(animated: true) {
//                            let vc = ConfirmSheetVC()
//                            vc.modalPresentationStyle = .pageSheet
//                            if let sheet = vc.sheetPresentationController {
//                                sheet.detents = [.custom(resolver: { _ in return 250 })]
//                                sheet.preferredCornerRadius = 0  // 去掉圆角
//                                sheet.delegate = self
//                            }
//                            if let hash = self.creationTransactionHash {
//                                vc.descLabel.text = "Your smart token is created successfully."//"\(hash)"
//                            } else {
//                                vc.descLabel.text = "Your smart token is created successfully."
//                            }
//                            vc.button.addAction(UIAction { _ in
//                                vc.dismiss(animated: true)
//                            }, for: .touchUpInside)
//                            vc.button.setTitle("Done".localized(), for: .normal)
//                            self.parentVC.present(vc, animated: true)
//                        }
//                    }
                }
            }
        }
    }
    
    private func handleRequestError(_ error: Error?, prefix: String) {
        self.bLoading = false
        self.hideLoading()
        self.confirmBtn.hideLoadingWithTitle()
        if error != nil {
            self.view.makeToast("\(prefix): \(error!)", position: .center)
        } else {
            self.view.makeToast("\(prefix)", position: .center)
        }
    }
}

extension CreateDetailViewController: UISheetPresentationControllerDelegate {
    func presentationControllerShouldDismiss(_ presentationController: UIPresentationController) -> Bool {
            return !bLoading
        }
}

extension CreateDetailViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        if let stringRange = Range(range, in: currentText) {
            let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
            
            if !updatedText.isEmpty {
                if let amount = Double(updatedText) {
                    self.initialBuy = amount
                } else {
                    self.initialBuy = 0
                }
                self.updateTokenInfo()
            } else {
                self.initialBuy = 0
                self.updateTokenInfo()
            }
        }
        return true
    }
}

extension CreateDetailViewController {
    func updateTokenImageWithTxHash(_ hash: String) {
        guard let image = self.tokenImage else {
            DispatchQueue.main.async {
                self.confirmBtn.hideLoadingWithTitle()
                self.dismiss(animated: true) {
                    self.parentVC.showConfirmSheet(msg: "Your smart token is created successfully.")
                }
            }
            return
        }
        
        var counter = 0
        let maxRetries = 20
        let delaySeconds: TimeInterval = 2.0  // 每次重试间隔

        func tryCheckAndUpload() {
            TokenCreationService.shared.checkCoinExist(chainId: SFContractAttrModel(chain: .base).chainId, txHash: hash) { [weak self] result, error in
                guard let self = self else { return }

                if let res = result, let _ = res.token, let chainId = res.chain_id {
                    let api = API.postCoinCreate(chainId: chainId,
                                                 hash: hash,
                                                 name: self.tokenName,
                                                 symbol: self.tokenTicker,
                                                 description: self.tokenDesc!)
                    
                    NetworkManager.shared.uploadImage(api, image: image, type: ResponseObj<UploadImageResponse>.self) { result in
                        switch result {
                        case .success(let response):
                            DLog("✅ 上传成功: \(response.data)")
                        case .failure(let error):
                            DLog("❌ 上传失败: \(error.localizedDescription)")
                        }
                        
                        DispatchQueue.main.async {
                            self.confirmBtn.hideLoadingWithTitle()
                            self.dismiss(animated: true) {
                                self.parentVC.showConfirmSheet(msg: "Your smart token is created successfully.")
                            }
                        }
                    }
                } else {
                    counter += 1
                    if counter >= maxRetries {
                        DispatchQueue.main.async {
                            self.confirmBtn.hideLoadingWithTitle()
                            self.dismiss(animated: true) {
                                self.parentVC.showConfirmSheet(msg: "Your smart token is created successfully.")
                            }
                        }
                    } else {
                        DispatchQueue.main.asyncAfter(deadline: .now() + delaySeconds) {
                            DLog("Check coin exist: \(counter + 1)")
                            tryCheckAndUpload()
                        }
                    }
                }
            }
        }

        // 启动第一次尝试
        tryCheckAndUpload()
    }
}
