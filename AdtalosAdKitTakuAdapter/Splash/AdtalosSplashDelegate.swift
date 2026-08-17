//
//  AdtalosSplashDelegate.swift
//  AdtalosAdKitTakuAdapter
//
//  Created by 赵言 on 2026/1/15.
//

import AdtalosAdKit
import AnyThinkSDK
import Foundation
import UIKit

public class AdtalosSplashDelegate: NSObject, Listener {

  @objc public var adStatusBridge: ATSplashAdStatusBridge?
  @objc public weak var splashAd: SplashAd?
  @objc public weak var bottomView: UIView?

  // MARK: - Listener
  public func onBeforeRequest() {}

  public func onLoaded() {

    if let splashAd = self.splashAd {
      // 使用基类方法生成 C2S 竞价信息
      let infoDic = AdtalosTakuBaseAdapter.generateC2SBidPriceInfo(price: splashAd.price)
      // 传递价格给聚合 SDK
      adStatusBridge?.at(onSplashAdLoadedExtra: infoDic)
    }
    adStatusBridge?.at(onAdMetaLoadFinish: [:])
  }

  public func onFailedToLoad(_ error: Error) {
    adStatusBridge?.at(onAdLoadFailed: error, adExtra: [:])
  }

  public func onRendered() {
    adStatusBridge?.at(onAdDetailWillShow: [:])
  }

  public func onShown() {
    AdtalosTakuBaseAdapter.reportTakuEvent(.takuShow, ad: splashAd)
    adStatusBridge?.at(onAdShow: [:])
  }

  public func onClicked() {
    adStatusBridge?.at(onAdClick: [:])
  }

  public func onLeftApplication() {
    adStatusBridge?.at(onAdDeeplinkOrJumpResult: true)
  }

  public func onClosed() {
    let closingBottomView = bottomView
    bottomView = nil
    DispatchQueue.main.async {
      closingBottomView?.removeFromSuperview()
    }
    adStatusBridge?.at(onAdWillClosed: [:])
    adStatusBridge?.at(onAdClosed: [:])
  }
}
