//
//  SceneDelegate.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        guard let scene = (scene as? UIWindowScene) else { return }
        
        Task {
            await PrivyManager.shared.awaitReady()
            print("Privy SDK is ready!")
            
            let window = UIWindow(windowScene: scene)
            if case .authenticated(let user) = PrivyManager.shared.authState {
                PrivyManager.shared.privyUser = user
                window.rootViewController = MainTabViewController()
                
                // Init privy access token
                do {
                    PrivyManager.shared.privyAccessToken = try await PrivyManager.shared.privyUser.getAccessToken()
                } catch {
                    print("Failed to get privy access token!!!")
                }
                
                // Init Privy wallet address
                PrivyManager.shared.privyWalletAddress = await PrivyManager.shared.embeddedWalletAddress()
                
                
//                if let token = KeychainHelper.shared.readToken() {
//                    SFUserManager.shared.sfJWT = SFJWTResult(
//                        access_token: token,
//                        token_type: "Bearer"
//                    )
//                } else {
//                    // 获取JWT
//                    if let addr = await PrivyManager.shared.embeddedWalletAddress() {
//                        SFUserManager.shared.fetchSignContent(address: addr) { tokenObj, error in
//                            if error != nil {
//                                print("JWT Error: \(error!.localizedDescription)")
//                            } else {
//                                if let token = tokenObj {
//                                    KeychainHelper.shared.saveToken(token.access_token)
//                                }
//                            }
//                        }
//                    }
//                }
            } else {
                window.rootViewController = UINavigationController(rootViewController: LoginViewController())
            }
            self.window = window
            window.makeKeyAndVisible()
        }
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let url = URLContexts.first?.url else { return }

        // 检查是不是我们期望的回调地址
        if url.scheme == "smartfun", url.host == "auth-callback" {
            print("✅ 收到回调 URL: \(url.absoluteString)")

            Task {
                await PrivyManager.shared.awaitReady()

                if case .authenticated(let user) = PrivyManager.shared.authState {
                    print("🎉 登录成功，用户ID")

                    // 跳转主页面
                    if let rootVC = window?.rootViewController {
                        rootVC.dismiss(animated: true) {
                            let mainVC = MainTabViewController()
                            mainVC.modalPresentationStyle = .fullScreen
                            rootVC.present(mainVC, animated: true)
                        }
                    }
                } else {
                    print("❌ 登录失败或取消")
                }
            }
        }
    }

}

