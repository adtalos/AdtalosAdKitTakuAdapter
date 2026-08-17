//
//  AdtalosInterstitialDelegate.swift
//  AdtalosAdKitTakuAdapter
//
//  Created by 赵言 on 2026/1/21.
//

import AdtalosAdKit
import AnyThinkSDK
import UIKit

class AdtalosInterstitialDelegate: NSObject, Listener {

  @objc public var adStatusBridge: ATInterstitialAdStatusBridge?
  @objc public weak var interstitialAd: InterstitialAd?

  // MARK: - Listener
  public func onBeforeRequest() {}

  public func onLoaded() {

    if let interstitialAd = self.interstitialAd {
      // 使用基类方法生成 C2S 竞价信息
      let infoDic = AdtalosTakuBaseAdapter.generateC2SBidPriceInfo(price: interstitialAd.price)

      // 传递价格给聚合 SDK
      adStatusBridge?.at(onInterstitialAdLoadedExtra: infoDic)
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
    AdtalosTakuBaseAdapter.reportTakuEvent(.takuShow, ad: interstitialAd)
    adStatusBridge?.at(onAdShow: [:])
  }

  public func onClicked() {
    adStatusBridge?.at(onAdClick: [:])
  }

  public func onLeftApplication() {
    adStatusBridge?.at(onAdDeeplinkOrJumpResult: true)
  }

  public func onClosed() {
    adStatusBridge?.at(onAdWillClosed: [:])
    adStatusBridge?.at(onAdClosed: [:])
  }
}
