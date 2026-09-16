//
//  AdtalosSplashAdapter.swift
//  AdtalosAdKitTakuAdapter
//
//  Created by 赵言 on 2026/1/15.
//

import AdtalosAdKit
import AnyThinkSDK
import Foundation
import UIKit

@objc(AdtalosSplashAdapter)
public class AdtalosSplashAdapter: AdtalosTakuBaseAdapter, ATBaseSplashAdapterProtocol {

  private var splashAd: SplashAd?
  private var bottomView: UIView?
  public var adStatusBridge: ATSplashAdStatusBridge!

  public override init() {
    super.init()
  }

  private lazy var splashDelegate: AdtalosSplashDelegate = {
    let delegate = AdtalosSplashDelegate()
    delegate.adStatusBridge = self.adStatusBridge
    return delegate
  }()

  // MARK: - Ad Load

  @MainActor
  public override func loadAD(with argument: ATAdMediationArgument) {

    let serverContentDic = argument.serverContentDic
    let slotId = serverContentDic["slot_id"] as? String ?? ""
    bottomView?.removeFromSuperview()
    bottomView = argument.localInfoDic[kATSplashExtraContainerViewKey] as? UIView
    splashDelegate.bottomView = bottomView

    splashAd = SplashAd(unitID: slotId)
    splashDelegate.splashAd = splashAd
    splashAd?.listener = splashDelegate
    splashAd?.autoRetry = 0
    Self.reportTakuEvent(.takuLoad, ad: splashAd)

    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      self.splashAd?.load()
    }
  }

  deinit {
    let ad = splashAd
    DispatchQueue.main.async {
      Self.destroySplashAdOnMainUnsafe(ad)
    }
  }

  @MainActor
  private static func destroySplashAdOnMainUnsafe(_ ad: SplashAd?) {
    Self.reportTakuEvent(.takuDestroy, ad: ad)
    ad?.destroy()
  }

  public override class func getLoadAdAdapter(_ argument: ATAdMediationArgument)
    -> ATBaseMediationAdapter?
  {
    return AdtalosSplashAdapter()
  }

  // MARK: - Ad Show
  public func showSplashAd(
    in window: UIWindow, in inViewController: UIViewController, parameter: [AnyHashable: Any]
  ) {
    DispatchQueue.main.async { [weak self, weak window, weak bottomView] in
      guard let self, let ad = self.splashAd else { return }
      guard let window = window else {
        ad.show()
        return
      }
      // 聚合接口仍需要 Window 用于广告展示和跳转，但广告视图统一放入 VC 层级。
      let viewController = inViewController
      if let bottomView = bottomView {
        // 底部自定义 View 与广告使用同一个控制器容器，避免被后续模态落地页遮挡关系打乱。
        viewController.view.addSubview(bottomView)
        let size =
          bottomView.bounds.size == .zero ? CGSize(width: window.bounds.width, height: 0)
          : bottomView.bounds.size
        bottomView.frame = CGRect(
          x: 0,
          y: viewController.view.bounds.height - size.height,
          width: window.bounds.width,
          height: size.height
        )
        // 通过 VC 展示广告，使落地页可以继续从该控制器向上 present。
        _ = ad.show(viewController: viewController, frame: CGRect(
          x: 0,
          y: 0,
          width: window.bounds.width,
          height: viewController.view.bounds.height - bottomView.frame.height
        ))
      } else {
        ad.show()
      }
    }
  }

  // MARK: - Ad Ready
  public func adReadySplash(withInfo info: [AnyHashable: Any]) -> Bool {
    return splashAd?.isLoaded ?? false
  }

  // MARK: - Bidding

  public override var currentAd: BaseAd? {
    return splashAd
  }
}
