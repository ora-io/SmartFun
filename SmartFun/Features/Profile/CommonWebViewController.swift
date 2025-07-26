//
//  CommonWebViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-29.
//

import UIKit
import WebKit

class CommonWebViewController: SFBaseViewController, WKUIDelegate, WKNavigationDelegate {
    
    private var webView: WKWebView = WKWebView()
    private var navBar: AppNavigationBar = AppNavigationBar(type: .back)
    var dstUrl: URL!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        
    }
    
    override func setupViews() {
        super.setupViews()
        
        view.addSubview(navBar)
        navBar.leftButton.addAction(UIAction { _ in
            self.navigationController?.popViewController(animated: true)
        }, for: .touchUpInside)
        navBar.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.left.right.equalToSuperview()
            make.height.equalTo(UIConstants.navBarHeight)
        }
        
        // init WebView
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default() // 使用共享 Cookie 存储
        config.defaultWebpagePreferences.allowsContentJavaScript = true // 启用 JS
        webView = WKWebView(frame: .zero, configuration: config)
        webView.uiDelegate = self
        webView.navigationDelegate = self

        view.addSubview(webView)
        webView.snp.makeConstraints { make in
            make.top.equalTo(navBar.snp.bottom).offset(0)
            make.left.right.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide)
        }
        
        if dstUrl != nil {
            webView.load(URLRequest(url: dstUrl))
            return
        }
        
        
        Task {
            if let addr = await PrivyManager.shared.embeddedWalletAddress() {
//                let apiKey = "pk_test_01JWDFFAZBZ653SX0NHRA3F9DH"
                let devStr = "https://buy.onramper.dev"
                let apiKey = "pk_prod_01JXF0F5Y5HKQGTY6Y5X344P7K"
                let urlStr = "https://buy.onramper.com?apiKey=\(apiKey)&wallets=btc:\(addr)&mode=buy&redirectAtCheckout=true"
                guard let url = URL(string: urlStr) else { return }
                
                let _ = await MainActor.run {
//                    let config = WKWebViewConfiguration()
//                    config.websiteDataStore = .default() // 使用共享 Cookie 存储
//                    config.defaultWebpagePreferences.allowsContentJavaScript = true // 启用 JS
//                    webView = WKWebView(frame: .zero, configuration: config)
//
//                    view.addSubview(webView)
//                    webView.snp.makeConstraints { make in
//                        make.top.equalTo(navBar.snp.bottom).offset(0)
//                        make.left.right.equalToSuperview()
//                        make.bottom.equalTo(view.safeAreaLayoutGuide)
//                    }
                    
                    // 不设置 customUserAgent（保持原生 UA）
                    
//                    webView.uiDelegate = self
//                    webView.navigationDelegate = self
                    webView.load(URLRequest(url: url))
                }
            }
        }
    }
    
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        decisionHandler(.allow)
    }
    
    func webView(_ webView: WKWebView,
                 createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction,
                 windowFeatures: WKWindowFeatures) -> WKWebView? {
        if navigationAction.targetFrame == nil {
            webView.load(navigationAction.request)
        }
        return nil
    }
}
