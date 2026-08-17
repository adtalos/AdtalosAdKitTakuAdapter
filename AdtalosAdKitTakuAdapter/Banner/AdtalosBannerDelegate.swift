//
//  AdtalosBannerDelegate.swift
//  AdtalosAdKitTakuAdapter
//
//  Created by 赵言 on 2026/1/22.
//

import AdtalosAdKit
import AnyThinkSDK
import UIKit

class AdtalosBannerDelegate: NSObject, Listener {

  @objc public var adStatusBridge: ATBannerAdStatusBridge?
  @objc public weak var bannerAd: BannerAd?

  // MARK: - Listener
  public func onBeforeRequest() {}

  public func onLoaded() {

    if let bannerAd = self.bannerAd, bannerAd.isLoaded {
      // 使用基类方法生成 C2S 竞价信息
      let infoDic = AdtalosTakuBaseAdapter.generateC2SBidPriceInfo(price: bannerAd.price)

      DispatchQueue.main.async { [weak self] in
        guard let self = self else {
          return
        }
        // 传递价格给聚合 SDK
        adStatusBridge?.atOnBannerAdLoaded(with: bannerAd.view, adExtra: infoDic)
      }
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
    AdtalosTakuBaseAdapter.reportTakuEvent(.takuShow, ad: bannerAd)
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
