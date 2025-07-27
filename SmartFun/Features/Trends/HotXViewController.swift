//
//  HotXViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-07-26.
//

import WebKit


class HotXViewController: SFBaseViewController
{
    private var webView: WKWebView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        
        if let url = URL(string: "https://dev.smart.fun/trends?tab=hot-x") {
            webView.load(URLRequest(url: url))
        }
    }
    
    override func setupViews() {
        super.setupViews()
        
        let js = """
        (function removeHeaderAndTabs() {
          const header = document.querySelector('header.sticky');
          const tabs = document.querySelector('div[role="tablist"]');

          if (header) header.remove();
          if (tabs) tabs.remove();

          if (!header || !tabs) {
            let retries = window.__sf_remove_retry || 0;
            if (retries < 10) {
              window.__sf_remove_retry = retries + 1;
              setTimeout(removeHeaderAndTabs, 300);
            }
          }
        })();
        """

        let userScript = WKUserScript(source: js, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
        let contentController = WKUserContentController()
        contentController.addUserScript(userScript)

        let config = WKWebViewConfiguration()
        config.userContentController = contentController
                
        // 2. 创建 WebView
        webView = WKWebView(frame: view.bounds, configuration: config)
//                webView.navigationDelegate = self
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        // -----
        
        
        
        view.addSubview(webView)
        webView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.bottom.equalTo(view.safeAreaLayoutGuide)
        }
    }
}
