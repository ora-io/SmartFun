//
//  HoldingViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit
import SkeletonView

class HoldingViewController: SFBaseViewController {
    
    private var bLoading = false
    private var myHoldingList = Array<TokenItem>()
    
    private lazy var tableView: UITableView = {
        let v = UITableView()
        v.showsVerticalScrollIndicator = false
        v.separatorStyle = .none
        v.delegate = self
        v.dataSource = self
        v.register(TokenCell.self, forCellReuseIdentifier: "token cell")
        v.isSkeletonable = true
        return v
    }()
    
    private var holdingAssets = Array<HoldingTokenModel>()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
//        if let walletAddr = PrivyManager.shared.embeddedWalletAddress() {
//            TokenAssetService.shared.fetchRawTokenBalances(for: walletAddr, bETH: false) { [weak self] result in
//                guard let self = self else { return }
//                switch result {
//                case .success(let obj):
//                    print(obj)
//                    
//                case .failure(let error):
//                    self.view.makeToast(error.localizedDescription)
//                }
//            }
//        }
        
  
//        if let user = PrivyManager.shared.privyUser {
//            if let walletAddr = PrivyManager.shared.embeddedWalletAddress() {
//                
//                // 先单独查ETH
//                TokenAssetService.shared.fetchRawTokenBalances(for: walletAddr, bETH: true) { [weak self] result in
//                    guard let self = self else { return }
//                    switch result {
//                    case .success(let obj):
//                        self.holdingAssets.append(obj[0])
//                        
//                        // 再查其他合约
//                        TokenAssetService.shared.fetchRawTokenBalances(for: walletAddr, bETH: false) { [weak self] result in
//                            guard let self = self else { return }
//                            switch result {
//                            case .success(let obj):
//                                for tmp in obj {
//                                    self.holdingAssets.append(tmp)
//                                }
//                                print(self.holdingAssets)
//                                
//                            case .failure(let error):
//                                self.view.makeToast(error.localizedDescription)
//                            }
//                        }
//                        
//                    case .failure(let error):
//                        self.view.makeToast(error.localizedDescription)
//                    }
//                }
//            }
//        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.tableView.showAnimatedGradientSkeleton()
            
            if let addr = PrivyManager.shared.embeddedWalletAddress() {
                TokenManager.shared.fetchTokenList(pageSize: 100, creatorAddr: "0xD371D7ABDd7514cbF1C8fc06F26B73341bCCaa91") { [weak self] data, error in
                    guard let self = self else { return }
                    self.tableView.hideSkeleton()
                    
                    if error != nil {
                        self.view.makeToast(error?.localizedDescription)
                    } else {
                        if let list = data?.items {
                            
                        }
                    }
                }
            }
        }
    }
    
    override func setupViews() {
        self.view.backgroundColor = .systemBackground
        
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }
    }
}

extension HoldingViewController: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.myHoldingList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "token cell", for: indexPath) as! TokenCell
        if indexPath.row < self.myHoldingList.count {
            let token = self.myHoldingList[indexPath.row]
            cell.updateCell(token)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return TokenCell.height
    }
}

extension HoldingViewController: SkeletonTableViewDataSource {
    
    func numSections(in collectionSkeletonView: UITableView) -> Int {
        return 1
    }
    
    func collectionSkeletonView(_ skeletonView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 10
    }
    
    func collectionSkeletonView(_ skeletonView: UITableView, cellIdentifierForRowAt indexPath: IndexPath) -> ReusableCellIdentifier {
        return "token cell"
    }
}
