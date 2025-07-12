//
//  TokenDetailViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-09.
//

import UIKit
import LightweightCharts
import WebKit

class TokenDetailViewController: SFBaseViewController {
    
    var currentToken: TokenItem!
    private var currentTokenPosition: String?
    
    /// 外盘使用GeckoTerminal
    private var poolObj: GeckoTerminalPoolObj?
    private var ohlcvList: [GeckoOhlcvObj]?
    
    /// 内盘使用自己的数据
    private var domesticOhlcvList: [DomesticOhlcvObj]?
    private var webSocket: KLineWebSocket!
    
    private var priceSeries: SeriesObject?  // 保存添加的 series
    
    private var holders: String = ""
    
    private lazy var navBar = AppNavigationBar(type: .back, title: "")
    private lazy var tokenHeaderView: IconTitleSubtitleView = {
        let view = IconTitleSubtitleView()
//        view.isSkeletonable = true
        return view
    }()
    
    private lazy var scrollView: UIScrollView = {
        let sc = UIScrollView()
        sc.showsVerticalScrollIndicator = false
        return sc
    }()
    private lazy var contentView = UIView()
    
    private lazy var priceLabel: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.font = UIFont.appFont(size: 44, weight: .semibold)
        l.numberOfLines = 1
        l.isSkeletonable = true
        return l
    }()
    private var changeLabel: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.font = UIFont.appCaption
        l.textColor = UIConstants.colorUpGreen
        l.numberOfLines = 1
        l.isSkeletonable = true
        return l
    }()
    
    private lazy var chart: LightweightCharts = {
        let view = LightweightCharts()
        view.isHidden = true
        return view
    }()
    
    private var webView = WKWebView()
    
    private lazy var balanceTitleLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.appTitle
        l.textColor = .label
        l.numberOfLines = 1
        l.isSkeletonable = true
        return l
    }()
    private lazy var balanceValueLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.appFont(size: 20)
        l.textColor = .label
        l.numberOfLines = 1
        l.isSkeletonable = true
        return l
    }()
    
    private lazy var aboutLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.appTitle
        l.textColor = .label
        l.isSkeletonable = true
        return l
    }()
    private lazy var marketcapView = IconTitleSubtitleView(imageWidth: 20, type: .horizontal)
    private lazy var fdvView = IconTitleSubtitleView(imageWidth: 20, type: .horizontal)
    private lazy var progressView = IconTitleSubtitleView(imageWidth: 20, type: .horizontal)
    private lazy var hodersView = IconTitleSubtitleView(imageWidth: 20, type: .horizontal)
    private lazy var createdView = IconTitleSubtitleView(imageWidth: 20, type: .horizontal)
    
    private lazy var buyBtn: UIButton = {
        let btn = UIButton()
        btn.backgroundColor = UIConstants.colorUpGreen
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = UIFont.appBody
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = 8.0
        btn.isHidden = true
        return btn
    }()
    private lazy var sellBtn: UIButton = {
        let btn = UIButton()
        btn.backgroundColor = UIConstants.colorDownRed
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = UIFont.appBody
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = 10.0
        btn.isHidden = true
        return btn
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.isSkeletonable = true
                
        self.showLoading()

        if self.currentToken.is_migrate ?? false {
  
            Task {
//                self.poolObj = await TokenAssetService.shared.fetchPoolByTokenAddress(self.currentToken.address)
//                guard let pool = self.poolObj, let poolAddr = pool.address else { return }
                guard let poolAddr = self.currentToken.pool else { return }
                
                // 填充一些数据
                await MainActor.run {
                    self.hideLoading()
                    self.updateTokenInfo()
                }
                
                // 拉token持有者数量
                TokenManager.shared.fetchTokenHoldersCount(address: self.currentToken.address, chainId: TokenChain.base.rawValue) { result, error in
                    if let result = result {
                        self.holders = "\(result.holders)"
                        self.updateTokenInfo()
                    }
                }
                    
                self.ohlcvList = await TokenAssetService.shared.fetchOhlcvByPoolAddress(poolAddr)
                await MainActor.run {
                    self.setupChart()
                }
                
                await self.fetchTokenPosition()
                await MainActor.run {
                    self.updateTokenInfo()
                }
            }
            
        } else {  // 取内盘数据
            TokenManager.shared.fetchDomesticKLine(address: self.currentToken.address, chainId: TokenChain.base.rawValue) { [weak self] list, error in
                guard let self = self else { return }
                
                if error != nil {    // 没数据
                    print(error!.localizedDescription)
                } else {
                    self.domesticOhlcvList = list
                    self.setupChart()
                }
                
                // 拉token持有者数量
                TokenManager.shared.fetchTokenHoldersCount(address: self.currentToken.address, chainId: TokenChain.base.rawValue) { result, error in
                    if let result = result {
                        self.holders = "\(result.holders)"
                    }
                    
                    self.hideLoading()
                    self.updateTokenInfo()
                    
                    Task {
                        await self.fetchTokenPosition()
                        await MainActor.run {
                            self.updateTokenInfo()
                        }
                    }
                }
            }
        }
    }
    
    override func setupViews() {
        super.setupViews()
        let gap: CGFloat = 20
        
        //
        view.addSubview(navBar)
        navBar.leftButton.addAction(UIAction { _ in
            self.navigationController?.popViewController(animated: true)
        }, for: .touchUpInside)
        navBar.backgroundColor = .systemBackground
        navBar.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.left.equalToSuperview()
            make.right.equalToSuperview()
            make.height.equalTo(UIConstants.navBarHeight)
        }
        
        // scrollview container
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(navBar.snp.bottom).offset(gap)
            make.left.right.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom)
        }
        // contentView 决定 scrollView 的 contentSize
        scrollView.addSubview(contentView)
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }
        
        //
        contentView.addSubview(tokenHeaderView)
        tokenHeaderView.titleLabel.font = UIFont.appFont(size: 16, weight: .semibold)
        tokenHeaderView.subtitleLabel.font = UIFont.appCaption
        tokenHeaderView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(44)
        }
        
        // price label
        contentView.addSubview(priceLabel)
        priceLabel.snp.makeConstraints { make in
            make.top.equalTo(tokenHeaderView.snp.bottom).offset(gap)
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(50)
        }
        
        // 在那时隐藏吧
        contentView.addSubview(changeLabel)
        changeLabel.snp.makeConstraints { make in
            make.top.equalTo(priceLabel.snp.bottom).offset(10)
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
//            make.height.equalTo(20)
            make.height.equalTo(0)
        }
        
        // chart
        contentView.addSubview(chart)
        chart.isSkeletonable = true
        chart.snp.makeConstraints { make in
            make.top.equalTo(changeLabel.snp.bottom).offset(0)
            make.left.right.equalToSuperview().inset(0)
            make.height.equalTo(chart.snp.width)
//            make.height.equalTo(300)
        }
        chart.delegate = self
        chart.subscribeCrosshairMove()
        
//        contentView.addSubview(webView)
//        webView.snp.makeConstraints { make in
//            make.top.equalTo(changeLabel.snp.bottom).offset(gap)
//            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
//            make.height.equalTo(webView.snp.width)
//        }
//        let urlStr = "https://www.geckoterminal.com/base/pools/\(self.currentToken.address)?embed=1&info=0&swaps=0&grayscale=0&chart=1&light_chart=1"
//        if let url = URL(string: urlStr) {
//            webView.load(URLRequest(url: url))
//        }
        
        // balance
        contentView.addSubview(balanceTitleLabel)
        balanceTitleLabel.snp.makeConstraints { make in
            make.top.equalTo(chart.snp.bottom).offset(gap)
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(30)
        }
        contentView.addSubview(balanceValueLabel)
        balanceValueLabel.snp.makeConstraints { make in
            make.top.equalTo(balanceTitleLabel.snp.bottom).offset(10)
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(24)
        }
        
        // seperator line
        let line = UIView()
        line.backgroundColor = .secondarySystemBackground
        contentView.addSubview(line)
        line.snp.makeConstraints { make in
            make.top.equalTo(balanceValueLabel.snp.bottom).offset(30)
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(1)
        }
        
        //
        contentView.addSubview(aboutLabel)
        aboutLabel.snp.makeConstraints { make in
            make.top.equalTo(line.snp.bottom).offset(30)
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(24)
        }
        // 市值
        contentView.addSubview(marketcapView)
        marketcapView.snp.makeConstraints { make in
            make.top.equalTo(aboutLabel.snp.bottom).offset(gap)
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(20)
        }
        // FDV - 先隐藏
//        contentView.addSubview(fdvView)
//        fdvView.snp.makeConstraints { make in
//            make.top.equalTo(marketcapView.snp.bottom).offset(gap)
//            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
//            make.height.equalTo(20)
//        }
        
        // Progress
        contentView.addSubview(progressView)
        progressView.snp.makeConstraints { make in
//            make.top.equalTo(fdvView.snp.bottom).offset(gap)
            make.top.equalTo(marketcapView.snp.bottom).offset(gap)
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(20)
        }
        
        contentView.addSubview(hodersView)
        hodersView.snp.makeConstraints { make in
            make.top.equalTo(progressView.snp.bottom).offset(gap)
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(20)
        }
        contentView.addSubview(createdView)
        createdView.snp.makeConstraints { make in
            make.top.equalTo(hodersView.snp.bottom).offset(gap)
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(20)
            
            // 👇 关键：最后一个元素要撑 contentView 的底部
            make.bottom.equalToSuperview().offset(-gap - 15 - 40)
        }
        
        // buttons
        let btnsView = UIView()
        view.addSubview(btnsView)
        btnsView.snp.makeConstraints { make in
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom)
            make.left.right.equalToSuperview()
            make.height.equalTo(15 + 40)    // 底部距离+按钮高度+顶部
        }
        btnsView.addSubview(buyBtn)
        btnsView.addSubview(sellBtn)
        buyBtn.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.top.equalToSuperview()
            make.height.equalTo(40)
        }
        sellBtn.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.top.equalToSuperview()
            make.height.equalTo(40)
            make.left.equalTo(buyBtn.snp.right).offset(20)
            make.width.equalTo(buyBtn)
        }
        
        buyBtn.addAction(UIAction { _ in
            self.toTradingVC(bBuy: true)
        }, for: .touchUpInside)
        sellBtn.addAction(UIAction { _ in
            self.toTradingVC(bBuy: false)
        }, for: .touchUpInside)
    }
    
    private func toTradingVC(bBuy: Bool) {
        let dst = TradingViewController()
        dst.targetToken = self.currentToken
        dst.parentVC = self
        dst.opType = bBuy ? .buy : .sell
        self.present(dst, animated: true)
    }
    
    override func updateLocalizedText() {
        super.updateLocalizedText()
        
        balanceTitleLabel.text = "Your balance".localized()
        balanceValueLabel.text = ""
        
        
        hodersView.titleLabel.text = "Holders".localized()
        
        progressView.titleLabel.text = "Progress".localized()
        if let bps = self.currentToken.curve_progress_bps {
            progressView.subtitleLabel.text = "\(Double(bps) / 100)%"
        } else {
            progressView.subtitleLabel.text = "0%"
        }
        
        buyBtn.setTitle("Buy".localized(), for: .normal)
        sellBtn.setTitle("Sell".localized(), for: .normal)
    }
    
    private func setupChart() {
        let gridOptions = GridOptions(
            verticalLines: GridLineOptions(visible: false),
            horizontalLines: GridLineOptions(visible: false)
        )

        chart.applyOptions(options: ChartOptions(
            layout: LayoutOptions(
                background: .solid(color: "white"),
                textColor: "black"
            ),
            rightPriceScale: VisiblePriceScaleOptions(visible: false),
            timeScale: TimeScaleOptions(visible: false),
            grid: gridOptions
        ))

        let areaSeries = chart.addAreaSeries(options: AreaSeriesOptions(
            topColor: "rgba(0, 200, 5, 0.4)",
            bottomColor: "rgba(0, 200, 5, 0.0)",
            lineColor: "rgb(0, 200, 5)",
            lineWidth: LineWidth(rawValue: 2),
            crosshairMarkerVisible: true
        ))

        if self.currentToken.is_migrate ?? false {    // 外盘数据
            guard let list = self.ohlcvList else { return }
            let sorted = list.sorted { $0.date ?? 0 < $1.date ?? 0 }
            var data: [AreaData] = []
            
            for obj in sorted {
                if let close = obj.close, let dateStr = obj.formattedDate {
                    data.append(AreaData(time: Time.string(dateStr), value: close))
                }
            }
            areaSeries.setData(data: data)
            
            self.priceSeries = areaSeries
        }
        else {    // 内盘数据
            guard let list = self.domesticOhlcvList else { return }
            var data: [AreaData] = []
            
            for obj in list {
                if let secStr = obj.timestamp,
                    let closeStr = obj.close,
                   let close = Double(closeStr)
                {
                    let time = Time.utc(timestamp: Double(secStr)!)
                    let obj = AreaData(time: time, value: close)
                    data.append(obj)
                }
            }
            areaSeries.setData(data: data)
            self.priceSeries = areaSeries
        }
        chart.timeScale().fitContent()
        self.chart.isHidden = false
    }
    
    private func updateTokenInfo(pool: GeckoTerminalPoolObj? = nil) {
        self.navBar.titleLabel.text = self.currentToken.symbol
        self.tokenHeaderView.imageView.kf.setImage(with: currentToken.buildAvatarUrl(), placeholder: UIImage(named: "logo"))
        self.tokenHeaderView.titleLabel.text = self.currentToken.name
        self.tokenHeaderView.subtitleLabel.text = self.currentToken.symbol
        
        self.aboutLabel.text = "About".localized()
        self.marketcapView.titleLabel.text = "Market cap".localized()
        self.fdvView.titleLabel.text = "FDV".localized()
        self.createdView.titleLabel.text = "Created".localized()
        
        self.sellBtn.isHidden = false
        self.buyBtn.isHidden = false
        
        if let pool = pool {   // 外盘数据源
            //
            if let price = pool.tokenPriceUSD?.formattedPrice() {
                self.priceLabel.text = "$\(price)"
            } else {
                self.priceLabel.text = ""
            }
            
            if let fdv = pool.fdvUSD?.formattedMarketCap() {
                self.fdvView.subtitleLabel.text = "$\(fdv)"
            } else {
                self.fdvView.subtitleLabel.text = ""
            }
            self.createdView.subtitleLabel.text = pool.created
        }
        else {
            self.priceLabel.text = self.currentToken.coin_price_usd == nil ? "" : "$\(self.currentToken.coin_price_usd!.formattedPrice())"
            self.marketcapView.subtitleLabel.text = currentToken.market_cap_usd == nil ? "" : "$\(currentToken.market_cap_usd!.formattedMarketCap())"
            if let timestamp = self.currentToken.timestamp, let value = Double(timestamp) {
                self.createdView.subtitleLabel.text = "\(Utils.formatTimestamp(value))"
            }
            
        }
        
        //
        self.hodersView.subtitleLabel.text = self.holders
        
        //
        if self.currentTokenPosition == nil {
            self.balanceValueLabel.text = "0 \(self.currentToken.symbol)"
        } else {
            self.balanceValueLabel.text = "\(self.currentTokenPosition!.formattedPrice())"
        }
    }
    
    override func showLoading() {
        contentView.isSkeletonable = true
        contentView.showAnimatedGradientSkeleton()
    }
    
    override func hideLoading() {
        contentView.hideSkeleton()
    }
    
    //
    private func fetchTokenPosition() async {
        if let wallet = PrivyManager.shared.privyWalletAddress {
            let balances = try? await TokenAssetService.shared.fetchRawTokenBalancesAsync(for: wallet, chain: TokenChain.base, bUseDefaultList: false)
            guard let balances = balances else { return }
            for obj in balances {
                if let tmp = obj.contractAddress {
                    if self.currentToken.address.lowercased() == tmp.lowercased() {
                        self.currentTokenPosition = obj.readableBalance
                    }
                }
            }
        }
    }
    
    func updateTokenPosition() {
        Task {
            await self.fetchTokenPosition()
            await MainActor.run {
                self.updateTokenInfo()
            }
        }
    }
}

extension TokenDetailViewController: ChartDelegate {
    func didClick(onChart chart: any ChartApi, parameters: MouseEventParams) {
        
    }
    
    func didCrosshairMove(onChart chart: any ChartApi, parameters: MouseEventParams) {
        guard let series = self.priceSeries else { return }
        
        guard let time = parameters.time else {
            // 说明用户鼠标/手指移出图表，没有焦点了
            if let pool = self.poolObj, let price = pool.tokenPriceUSD {
                self.priceLabel.text = "$\(price.formattedPrice())"
            } else {
                if let price = self.currentToken.coin_price_usd {
                    self.priceLabel.text = "$\(price.formattedPrice())"
                }
            }
            return
        }
            
        if let obj = parameters.price(forSeries: series) {
            switch obj {
            case .barData(_):
                break
            case .lineData(let line):
                if let price = line.value {
                    self.priceLabel.text = "$\(String(format: "%f", price).formattedPrice())"
                    print("chart close price: \(price)")
                }
            case .none:
                break
            }
        }
    }

}

