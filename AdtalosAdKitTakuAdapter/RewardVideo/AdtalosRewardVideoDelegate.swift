//
//  AdtalosRewardVideoDelegate.swift
//  AdtalosAdKitTakuAdapter
//
//  Created by 赵言 on 2026/1/21.
//

import AdtalosAdKit
import AnyThinkSDK
import UIKit

class AdtalosRewardVideoDelegate: NSObject, Listener, RewardVideoListener, VideoListener {

  @objc public var adStatusBridge: ATRewardedAdStatusBridge?
  @objc public weak var rewardVideoAd: RewardVideoAd?

  // MARK: - Listener
  public func onBeforeRequest() {}

  public func onLoaded() {

    if let rewardVideoAd = self.rewardVideoAd {
      // 使用基类方法生成 C2S 竞价信息
      let infoDic = AdtalosTakuBaseAdapter.generateC2SBidPriceInfo(price: rewardVideoAd.price)
      // 传递价格给聚合 SDK
      adStatusBridge?.at(onRewardedAdLoadedExtra: infoDic)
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
    AdtalosTakuBaseAdapter.reportTakuEvent(.takuShow, ad: rewardVideoAd)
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

  // MARK: - RewardVideoListener
  func onRewarded(_ data: String) {
    adStatusBridge?.atOnRewardedVideoAdRewarded()
  }

  // MARK: - VideoListener
  func onVideoLoad(_ metadata: VideoMetadata) {

  }

  func onVideoStart() {
    adStatusBridge?.at(onAdVideoStart: [:])
  }

  func onVideoPlay() {
  }

  func onVideoPause() {
  }

  func onVideoEnd() {
    adStatusBridge?.at(onAdVideoEnd: [:])
  }

  func onVideoVolumeChange(_ volume: Double, muted: Bool) {
  }

  func onVideoTimeUpdate(_ currentTime: Double, duration: Double) {

  }

  func onVideoError() {
    adStatusBridge?.atOnAdDidFail(
      toPlayVideo: NSError(
        domain: "com.adtalos.takuAdapter.RewardVideoErrorDomain",
        code: -1,
        userInfo: [
          NSLocalizedDescriptionKey: "Reward video playback failed"
        ]
      ), extra: [:])
  }

  func onVideoBreak() {
  }
}
