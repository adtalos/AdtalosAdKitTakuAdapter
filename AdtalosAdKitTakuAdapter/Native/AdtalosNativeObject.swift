//
//  AdtalosNativeObject.swift
//  AdtalosAdKitTakuAdapter
//
//  Created by 赵言 on 2026/1/22.
//

import AdtalosAdKit
import AnyThinkSDK
import UIKit

class AdtalosNativeObject: ATCustomNetworkNativeAd {
  @objc public weak var feedAd: FeedAd?
  @objc public weak var nativeAd: NativeAd?
  var configuration: ATNativeAdRenderConfig?
  private weak var container: UIView?
  private var frameObserver: NSKeyValueObservation?
  private var didDestroy = false

  override func setNativeADConfiguration(_ configuration: ATNativeAdRenderConfig) {
    self.configuration = configuration
  }

  override func registerClickableViews(
    _ clickableViews: [UIView], withContainer container: UIView,
    registerArgument: ATNativeRegisterArgument?
  ) {

    if self.nativeAdRenderType == .express {
      DispatchQueue.main.async { [weak self] in
        guard let self = self else { return }

        if let feedAd = self.feedAd, feedAd.isLoaded, let feedView = feedAd.view {

          // 保存 container 引用
          self.container = container

          // 移除旧的观察者
          self.frameObserver?.invalidate()
          self.frameObserver = nil

          // 确保 feedView 被添加到 container 中
          if feedView.superview != container {
            feedView.removeFromSuperview()
            container.addSubview(feedView)
          }

          // 设置初始 frame，宽度填满 container，高度自适应
          let containerWidth =
            container.frame.size.width > 0 ? container.frame.size.width : UIScreen.main.bounds.width
          let currentHeight = feedView.frame.size.height > 0 ? feedView.frame.size.height : 0
          feedView.frame = CGRect(x: 0, y: 0, width: containerWidth, height: currentHeight)

          // 如果 feedView 有高度，更新 container 的高度
          if currentHeight > 0 {
            var containerFrame = container.frame
            containerFrame.size.height = currentHeight
            container.frame = containerFrame
          }

          // 添加 KVO 监听 feedView 的高度变化
          self.frameObserver = feedView.observe(\.frame, options: [.new, .initial]) {
            [weak self] (view, change) in
            guard let self = self, let container = self.container else { return }
            if let newFrame = change.newValue {
              DispatchQueue.main.async {
                // 更新 container 的高度，保持宽度不变
                var containerFrame = container.frame
                let newHeight = newFrame.size.height

                // 只在高度变化且大于0时更新
                if newHeight > 0 && abs(containerFrame.size.height - newHeight) > 0.1 {
                  containerFrame.size.height = newHeight

                  container.frame = containerFrame

                  // 确保 feedView 的宽度始终与 container 一致
                  if abs(feedView.frame.size.width - containerFrame.size.width) > 0.1 {
                    var feedFrame = feedView.frame
                    feedFrame.size.width = containerFrame.size.width
                    feedFrame.origin.x = 0
                    feedView.frame = feedFrame
                  }
                }
              }
            }
          }
        }
      }
    } else {

      let dislikeButton = registerArgument?.dislikeButton
      let closeViews = dislikeButton != nil ? [dislikeButton!] : []
      DispatchQueue.main.async { [weak self] in
        guard let self = self, let nativeAd = self.nativeAd,
          let nativeResponse = nativeAd.nativeResponse
        else { return }
        nativeResponse.registerViews(
          container,
          clickViews: clickableViews,
          closeViews: closeViews
        )
      }
    }
  }

  @MainActor
  override func destroyNative() {
    if didDestroy { return }
    didDestroy = true

    AdtalosTakuBaseAdapter.reportTakuEvent(.takuDestroy, ad: nativeAd ?? feedAd)

    if self.nativeAdRenderType == .express {
      // 移除 KVO 观察者
      frameObserver?.invalidate()
      frameObserver = nil
      container = nil

      self.feedAd?.listener = nil
      self.feedAd?.videoListener = nil
      DispatchQueue.main.async { [weak self] in
        guard let self = self, let feedAd = self.feedAd else { return }
        feedAd.destroy()
      }
    } else {
      self.nativeAd?.nativeResponse?.unregisterViews()
      self.nativeAd?.listener = nil
      self.nativeAd?.videoListener = nil
      DispatchQueue.main.async { [weak self] in
        guard let self = self, let nativeAd = self.nativeAd else { return }
        nativeAd.destroy()
      }
    }
  }
}
