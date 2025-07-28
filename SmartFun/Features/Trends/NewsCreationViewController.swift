//
//  NewsCreationViewController.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-07-27.
//

import Foundation
import UIKit
import Kingfisher


class NewsCreationViewController: SFBaseViewController {
    
    var dataList: [NewsCreateCoinModel]!
    
    private var pageControl = UIPageControl()
    private var pageViewController: UIPageViewController!
    
    private var pages: [UIViewController] = []
    private var currentIndex = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupPages()
        setupPageViewController()
        setupPageControl()
    }
    
    private func setupPages() {
        for obj in self.dataList {
            let vc = CreateViewController()
            vc.nameInputView.textView.text = obj.title
            vc.tickerInputView.textView.text = obj.ticker
            vc.descInputView.textView.text = obj.description
            self.pages.append(vc)
        }
        
        for (idx, obj) in self.dataList.enumerated() {
            
            if let tmp = obj.cover_media_url, let url = URL(string: tmp) {
                KingfisherManager.shared.retrieveImage(with: url) { result in
                    switch result {
                    case .success(let value):
                        print()
                        DispatchQueue.main.async {
                            (self.pages[idx] as! CreateViewController).tokenIV.image = value.image
                            (self.pages[idx] as! CreateViewController).tokenImage = value.image
                        }
                    case .failure(let error):
                        DispatchQueue.main.async {
                            self.view.makeToast(error.localizedDescription, position: .center)
                        }
                    }
                }
            }  
        }
    }
    
    private func setupPageViewController() {
        pageViewController = UIPageViewController(transitionStyle: .scroll, navigationOrientation: .horizontal, options: nil)
        pageViewController.dataSource = self
        pageViewController.delegate = self

        if let firstVC = pages.first {
            pageViewController.setViewControllers([firstVC], direction: .forward, animated: true, completion: nil)
        }

        addChild(pageViewController)
        view.addSubview(pageViewController.view)
        pageViewController.didMove(toParent: self)

        // layout
        pageViewController.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            pageViewController.view.topAnchor.constraint(equalTo: view.topAnchor),
            pageViewController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            pageViewController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            pageViewController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -40) // 给 PageControl 留空间
        ])
    }
    
    private func setupPageControl() {
        pageControl.numberOfPages = pages.count
        pageControl.currentPage = 0
        pageControl.pageIndicatorTintColor = .tertiaryLabel
        pageControl.currentPageIndicatorTintColor = .label

        view.addSubview(pageControl)
        pageControl.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            pageControl.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -8),
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
}

extension NewsCreationViewController: UIPageViewControllerDataSource, UIPageViewControllerDelegate {

    
    // MARK: UIPageViewControllerDataSource

    func pageViewController(_ pageViewController: UIPageViewController,
                            viewControllerBefore viewController: UIViewController) -> UIViewController? {
        guard let index = pages.firstIndex(of: viewController), index > 0 else {
            return nil
        }
        return pages[index - 1]
    }

    func pageViewController(_ pageViewController: UIPageViewController,
                            viewControllerAfter viewController: UIViewController) -> UIViewController? {
        guard let index = pages.firstIndex(of: viewController), index < pages.count - 1 else {
            return nil
        }
        return pages[index + 1]
    }

    // MARK: UIPageViewControllerDelegate

    func pageViewController(_ pageViewController: UIPageViewController,
                            didFinishAnimating finished: Bool,
                            previousViewControllers: [UIViewController],
                            transitionCompleted completed: Bool) {
        if completed, let currentVC = pageViewController.viewControllers?.first,
           let index = pages.firstIndex(of: currentVC) {
            currentIndex = index
            pageControl.currentPage = index
        }
    }
}
