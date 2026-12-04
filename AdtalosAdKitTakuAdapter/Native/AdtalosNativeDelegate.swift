//
//  AdtalosNativeDelegate.swift
//  AdtalosAdKitTakuAdapter
//
//  Created by 赵言 on 2026/1/22.
//

import AdtalosAdKit
import AnyThinkSDK
import UIKit

class AdtalosNativeDelegate: NSObject, Listener, VideoListener {

  @objc public var adStatusBridge: ATNativeAdStatusBridge?
  @objc public weak var feedAd: FeedAd?
  @objc public weak var nativeAd: NativeAd?
  weak var nativeObject: AdtalosNativeObject?

  // MARK: - Listener
  public func onBeforeRequest() {}

  public func onLoaded() {

    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      if let feedAd = self.feedAd, feedAd.isLoaded, let feedView = feedAd.view {
        // 使用基类方法生成 C2S 竞价信息
        let infoDic = AdtalosTakuBaseAdapter.generateC2SBidPriceInfo(price: feedAd.price)

        // 传递价格给聚合 SDK
        let nativeObject = AdtalosNativeObject()
        nativeObject.feedAd = feedAd
        nativeObject.templateView = feedView
        nativeObject.nativeAdRenderType = .express
        nativeObject.nativeExpressAdViewWidth = feedView.frame.size.width
        nativeObject.nativeExpressAdViewHeight = feedView.frame.size.height

        adStatusBridge?.at(onNativeAdLoadedArray: [nativeObject], adExtra: infoDic)
      } else if let nativeAd = self.nativeAd, nativeAd.isLoaded,
        let nativeResponse = nativeAd.nativeResponse
      {

        // 使用基类方法生成 C2S 竞价信息
        let infoDic = AdtalosTakuBaseAdapter.generateC2SBidPriceInfo(price: nativeAd.price)

        let nativeObject = AdtalosNativeObject()
        nativeObject.nativeAd = nativeAd
        nativeObject.nativeAdRenderType = .selfRender
        nativeObject.advertiser = nativeResponse.developer
        nativeObject.title = nativeResponse.title
        nativeObject.mainText = nativeResponse.desc
        nativeObject.ctaText = nativeResponse.buttonText
        nativeObject.logoUrl = nativeResponse.logoURL
        let videoURL = nativeResponse.videoURL
        nativeObject.videoUrl = videoURL
        nativeObject.iconUrl = nativeResponse.iconURL
        nativeObject.imageUrl = nativeResponse.imageURL.isEmpty
          ? nativeResponse.imageURLList.first : nativeResponse.imageURL
        nativeObject.mainImageWidth = CGFloat(nativeResponse.imageWidth)
        nativeObject.mainImageHeight = CGFloat(nativeResponse.imageHeight)
        if nativeResponse.hasVideo,
          !videoURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
          let videoView = nativeResponse.videoView
        {
          nativeObject.mediaView = videoView
        }
        nativeObject.imageList = nativeResponse.imageURLList

        if let videoMetadata = nativeResponse.videoMetadata {
          nativeObject.videoDuration = CGFloat(videoMetadata.duration)
          nativeObject.videoAspectRatio = CGFloat(
            videoMetadata.videoWidth / videoMetadata.videoHeight)
          nativeObject.isVideoMuted = videoMetadata.muted
          nativeObject.didSetVideoMuted = videoMetadata.muted
        }

        nativeObject.commentNum = -1
        nativeObject.imageList = nativeResponse.imageURLList
        nativeObject.isVideoContents = nativeResponse.hasVideo

        self.nativeObject = nativeObject

        adStatusBridge?.at(onNativeAdLoadedArray: [nativeObject], adExtra: infoDic)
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
    AdtalosTakuBaseAdapter.reportTakuEvent(.takuShow, ad: nativeAd ?? feedAd)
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

  // MARK: - VideoListener
  @MainActor func onVideoLoad(_ metadata: VideoMetadata) {
    guard let nativeObject = self.nativeObject else {
      return
    }
    nativeObject.videoDuration = CGFloat(metadata.duration)
    nativeObject.videoAspectRatio = CGFloat(metadata.videoWidth / metadata.videoHeight)
    nativeObject.isVideoMuted = metadata.muted
    nativeObject.didSetVideoMuted = metadata.muted

    // 视频元数据就绪后，native 自渲染视图会根据宽高比更新布局
    // 在主线程调一次刷新，更新摇一摇提示视图的位置
    if let nativeResponse = self.nativeAd?.nativeResponse {
      DispatchQueue.main.async { [weak nativeResponse] in
        nativeResponse?.refreshMotionHintViewPosition()
      }
    }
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
