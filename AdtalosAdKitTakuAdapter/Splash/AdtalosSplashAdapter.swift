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
      if let bottomView = bottomView, let window = window {
        window.addSubview(bottomView)
        let size =
          bottomView.bounds.size == .zero
          ? CGSize(width: window.bounds.width, height: 0)
          : bottomView.bounds.size
        bottomView.frame = CGRect(
          x: 0,
          y: window.bounds.height - size.height,
          width: window.bounds.width,
          height: size.height
        )
        _ = ad.show(view: window, frame: CGRect(
          x: 0,
          y: 0,
          width: window.bounds.width,
          height: window.bounds.height - bottomView.frame.height
        ))
        return
      }
      ad.show()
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
