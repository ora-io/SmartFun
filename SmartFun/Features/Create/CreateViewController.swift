//
//  CreateViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit
import YPImagePicker

class CreateViewController: SFBaseViewController {
    
    private var tokenImage: UIImage?
    
    private lazy var tokenIV: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(named: "icon_gallery")?.resized(to: CGSize(width: 36, height: 36))
        iv.layer.masksToBounds = true
        iv.layer.cornerRadius = 60.0
        iv.contentMode = .center
        iv.backgroundColor = .secondarySystemBackground
        iv.isUserInteractionEnabled = true
        iv.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(onTokenIVTapped)))
        return iv
    }()
    
    private lazy var chainSelector = SelectorView(frame: .zero, type: .large)
    private lazy var nameInputView = VerticalInputView(frame: .zero, bSingleLine: true)
    private lazy var tickerInputView = VerticalInputView(frame: .zero, bSingleLine: true)
    private lazy var descInputView = VerticalInputView(frame: .zero, bSingleLine: false, textViewHeight: 100)
    private lazy var submitBtn: UIButton = {
        let btn = UIButton(type: .custom)
        btn.setTitleColor(.systemBackground, for: .normal)
        btn.backgroundColor = .label
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = 10.0
        btn.addAction(UIAction { _ in
            self.launch()
        }, for: .touchUpInside)
        return btn
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        addDismissKeyboard()
        
//        TokenCreationService.shared.checkCoinExist(chainId: 84532,
//                                                   addr: "0xb88477e6cfb0f4f52a0a9dd2ca4f33415076c0d9ea3b2747ce8c60108e73a31f") { data, error in
//            if error == nil {
//                
//            } else {
//                
//            }
//        }
    }
    
    override func setupViews() {
        super.setupViews()
        
        let gap: CGFloat = 30
        
        view.addSubview(tokenIV)
        tokenIV.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(gap - 10 + 44)
            make.centerX.equalToSuperview()
            make.width.height.equalTo(120)
            make.height.equalTo(120)
        }
        
        //
        view.addSubview(chainSelector)
        chainSelector.snp.makeConstraints { make in
            make.height.equalTo(SelectorView.size(type: .large).height)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.top.equalTo(tokenIV.snp.bottom).offset(gap)
        }
        
        //
        view.addSubview(nameInputView)
        view.addSubview(tickerInputView)
        
        nameInputView.snp.makeConstraints { make in
            make.top.equalTo(chainSelector.snp.bottom).offset(gap)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalTo(tickerInputView.snp.left).offset(-20)
            make.height.equalTo(VerticalInputView.height)
            make.width.equalTo(tickerInputView)
        }
        nameInputView.textView.maxHeight = 50.0
        nameInputView.textView.minHeight = 50.0
        
        tickerInputView.snp.makeConstraints { make in
            make.top.equalTo(chainSelector.snp.bottom).offset(gap)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(VerticalInputView.height)
        }
        tickerInputView.textView.maxHeight = 50.0
        tickerInputView.textView.minHeight = 50.0
        
        //
        view.addSubview(descInputView)
        descInputView.snp.makeConstraints { make in
            make.top.equalTo(nameInputView.snp.bottom).offset(gap)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(20+5+100)
        }
        descInputView.textView.maxHeight = 100
        descInputView.textView.minHeight = 100
        
        //
        view.addSubview(submitBtn)
        submitBtn.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(descInputView.snp.bottom).offset(30)
            make.height.equalTo(50)
        }
    }
    
    override func updateLocalizedText() {
        nameInputView.label.text = "Name".localized()
        nameInputView.textView.placeholder = "Name".localized()
        tickerInputView.label.text = "Ticker".localized()
        tickerInputView.textView.placeholder = "Ticker".localized()
        descInputView.label.text = "Description".localized()
//        descInputView.textView.placeholder = "Description".localized()
        submitBtn.setTitle("Launch".localized(), for: .normal)
    }
    
    @objc private func onTokenIVTapped() {
        var config = YPImagePickerConfiguration()
        config.screens = [.photo, .library]
        config.startOnScreen = .library
        config.showsCrop = .circle
        config.library.maxNumberOfItems = 1
        config.library.mediaType = .photo
        config.shouldSaveNewPicturesToAlbum = false
        config.onlySquareImagesFromCamera = false

        let picker = YPImagePicker(configuration: config)
        picker.didFinishPicking { [unowned picker] items, _ in
            if let photo = items.singlePhoto {
                self.tokenIV.image = photo.image.resized(to: CGSize(width: 120, height: 120))
                self.tokenImage = photo.image
            }
            picker.dismiss(animated: true, completion: nil)
        }

        present(picker, animated: true, completion: nil)
    }
    
    private func launch() {
//        let api = API.postCoinCreate(chainId: 84532, hash: "0x4fda09c511f50e040fb7a6530d299d5f08184ea33b348db3e614d262c8157e73", name: "ImageTest", symbol: "ITC", description: "Testing")
//        NetworkManager.shared.uploadImage(api, image: self.tokenImage!, type: ResponseObj<UploadImageResponse>.self) { result in
//            switch result {
//            case .success(let response):
//                print("✅ 上传成功: \(response.data)")
//            case .failure(let error):
//                print("❌ 上传失败: \(error.localizedDescription)")
//            }
//        }
        
//        Task {
//            let _ = try await TokenTradingService.shared.waitForTransactionConfirmed(chain: TokenChain.base, txHash: "0xb06259412274c56839b16243ebfc6380a443a318a0f7bc97d161ede87d610ec0")
//        }
        
        guard let name = self.nameInputView.textView.text,
              let ticker = self.tickerInputView.textView.text,
                  let desc = self.descInputView.textView.text else{
            self.view.makeToast("Name, ticker and description are required.", position: .center)
            return
        }
        if name.isEmpty || ticker.isEmpty || desc.isEmpty {
            self.view.makeToast("Name, ticker and description are required.", position: .center)
            return
        }
        let dst = CreateDetailViewController()
        dst.tokenName = name
        dst.tokenTicker = ticker
        dst.tokenDesc = desc
        dst.parentVC = self
        self.present(dst, animated: true)
        
//        Task {
//            do {
//                try await TokenCreationService.shared.approve(spender: SFContractAttrModel(chain: .base).uniswapV3_RouterAddress, to: "0x3767df90b5BcFC1637288a2f7f0391085611475e")
////                try await TokenTradingService.shared.swap(
////                    tokenIn: SFContractAttrModel(chain: .base).oraToken,
////                    tokenOut: "0x3767df90b5BcFC1637288a2f7f0391085611475e",
////                    amountOut: 100000)
////                try await TokenTradingService.shared.buyExactIn(targetToken: "", collateralAmount: 22)
////                try await TokenTradingService.shared.sellExactIn(targetToken: "", tokenAmount: 1300000)
//                
//                try await TokenTradingService.shared.swap(
//                    tokenIn: "0x3767df90b5BcFC1637288a2f7f0391085611475e",
//                    tokenOut: SFContractAttrModel(chain: .base).oraToken,
//                    amountOut: 10)
//                
//            } catch {
//                print("Failed to buy: \(error.localizedDescription)")
//            }
//        }
        
    }
}
