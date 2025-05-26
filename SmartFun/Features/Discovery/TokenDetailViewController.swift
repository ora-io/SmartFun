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
    
    /// 外盘使用GeckoTerminal
    var poolObj: GeckoTerminalPoolObj?
    var ohlcvList: [GeckoOhlcvObj]?
    
    /// 内盘使用自己的数据
    private var webSocket: KLineWebSocket!
    
    private lazy var navBar = AppNavigationBar(type: .back, title: "")
    private lazy var tokenHeaderView = IconTitleSubtitleView()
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
    
    private lazy var chart = LightweightCharts()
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
        l.font = UIFont.appBody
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
    private lazy var hodersView = IconTitleSubtitleView(imageWidth: 20, type: .horizontal)
    private lazy var createdView = IconTitleSubtitleView(imageWidth: 20, type: .horizontal)
    
    private lazy var buyBtn: UIButton = {
        let btn = UIButton()
        btn.backgroundColor = UIConstants.colorUpGreen
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = UIFont.appBody
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = 8.0
        return btn
    }()
    private lazy var sellBtn: UIButton = {
        let btn = UIButton()
        btn.backgroundColor = UIConstants.colorDownRed
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = UIFont.appBody
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = 10.0
        return btn
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.isSkeletonable = true
        
        self.tokenHeaderView.titleLabel.text = self.currentToken.name
        self.tokenHeaderView.subtitleLabel.text = self.currentToken.symbol
        self.priceLabel.text = "$\(self.currentToken.coin_price_usd ?? "")"
        self.changeLabel.text = "0.001% - mock data"
        
//        TokenManager.shared.fetchTokenDetail(currentToken.address)
        if self.currentToken.is_migrate {
            
            Task {
                self.poolObj = await TokenAssetService.shared.fetchPoolByTokenAddress(self.currentToken.address)
                guard let pool = self.poolObj, let poolAddr = pool.address else { return }
                
                self.ohlcvList = await TokenAssetService.shared.fetchOhlcvByPoolAddress(poolAddr)
                print()
            }
            
        } else {  // 取内盘数据
//            webSocket = KLineWebSocket()
//            webSocket.connect(coinAddress: self.currentToken.address, chainID: "8453")
            TokenManager.shared.fetchKLine(address: self.currentToken.address)
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
//        self.showLoading()
        
        tokenHeaderView.imageView.kf.setImage(with: currentToken.buildAvatarUrl())
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        TokenManager.shared.fetchCoinMarketHolders(address: self.currentToken.address)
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
        
        contentView.addSubview(changeLabel)
        changeLabel.snp.makeConstraints { make in
            make.top.equalTo(priceLabel.snp.bottom).offset(10)
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(20)
        }
        
        // chart
//        contentView.addSubview(chart)
//        chart.isSkeletonable = true
//        setupChart()
//        chart.snp.makeConstraints { make in
//            make.top.equalTo(changeLabel.snp.bottom).offset(gap)
//            make.left.right.equalToSuperview().inset(0)
//            make.height.equalTo(chart.snp.width)
//        }
        contentView.addSubview(webView)
        webView.snp.makeConstraints { make in
            make.top.equalTo(changeLabel.snp.bottom).offset(gap)
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(webView.snp.width)
        }
        let urlStr = "https://www.geckoterminal.com/base/pools/\(self.currentToken.address)?embed=1&info=0&swaps=0&grayscale=0&chart=1&light_chart=1"
        if let url = URL(string: urlStr) {
            webView.load(URLRequest(url: url))
        }
        
        // balance
        contentView.addSubview(balanceTitleLabel)
        balanceTitleLabel.snp.makeConstraints { make in
            make.top.equalTo(webView.snp.bottom).offset(gap)
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(24)
        }
        contentView.addSubview(balanceValueLabel)
        balanceValueLabel.snp.makeConstraints { make in
            make.top.equalTo(balanceTitleLabel.snp.bottom).offset(10)
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(20)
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
        // FDV
        contentView.addSubview(fdvView)
        fdvView.snp.makeConstraints { make in
            make.top.equalTo(marketcapView.snp.bottom).offset(gap)
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.height.equalTo(20)
        }
        contentView.addSubview(hodersView)
        hodersView.snp.makeConstraints { make in
            make.top.equalTo(fdvView.snp.bottom).offset(gap)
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
            let dst = TopupViewController()
            dst.opType = .buy
            self.present(dst, animated: true)
        }, for: .touchUpInside)
        sellBtn.addAction(UIAction { _ in
            let dst = TopupViewController()
            dst.opType = .sell
            self.present(dst, animated: true)
        }, for: .touchUpInside)
    }
    
    override func updateLocalizedText() {
        super.updateLocalizedText()
        tokenHeaderView.titleLabel.text = "BRO Coin"
        tokenHeaderView.subtitleLabel.text = "BRO"
        
        balanceTitleLabel.text = "Your balance"
        balanceValueLabel.text = "1000 BRO ($12345.67)"
        
        aboutLabel.text = "About"
        
        marketcapView.titleLabel.text = "Market cap"
        marketcapView.subtitleLabel.text = "$1.4B"
        
        fdvView.titleLabel.text = "FDV"
        fdvView.subtitleLabel.text = "$112M"
        
        hodersView.titleLabel.text = "Holders"
        hodersView.subtitleLabel.text = "9k"
        
        createdView.titleLabel.text = "Created"
        createdView.subtitleLabel.text = "6mo ago"
        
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

        // 🟩 构造过去 7 天内，每小时一条数据（168 条）
        let calendar = Calendar.current
        let now = Date()
        var data: [AreaData] = []
        
        var baseValue: Double = 1.30  // 初始价格
        for i in 0..<168 {
            if let date = calendar.date(byAdding: .hour, value: -i, to: now) {
                let time = Time.utc(timestamp: date.timeIntervalSince1970)
                
                // 模拟价格变化：加入轻微上下波动和周期性趋势
                let noise = Double.random(in: -0.01...0.01)
                let trend = sin(Double(i) / 24.0 * .pi) * 0.02  // 每天一个小周期
                baseValue += noise + trend * 0.1  // 控制变化幅度
                baseValue = max(0.5, min(5.0, baseValue)) // 限制价格在合理范围内

                data.append(AreaData(time: time, value: baseValue))
            }
        }

        areaSeries.setData(data: data.reversed())
    }
    
    override func showLoading() {
        contentView.isSkeletonable = true
        contentView.showAnimatedGradientSkeleton()
        
        tokenHeaderView.isSkeletonable = true
        tokenHeaderView.showSkeleton()
        
        marketcapView.isSkeletonable = true
        fdvView.isSkeletonable = true
        hodersView.isSkeletonable = true
        createdView.isSkeletonable = true
        
        marketcapView.showAnimatedSkeleton()
        fdvView.showAnimatedSkeleton()
        hodersView.showAnimatedSkeleton()
        createdView.showAnimatedSkeleton()
    }
    
    override func hideLoading() {
        tokenHeaderView.hideSkeleton()
        contentView.hideSkeleton()
        
        marketcapView.hideSkeleton()
        fdvView.hideSkeleton()
        hodersView.hideSkeleton()
        createdView.hideSkeleton()
    }
}
