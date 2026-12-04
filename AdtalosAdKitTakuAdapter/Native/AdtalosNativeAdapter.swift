//
//  AdtalosNativeAdapter.swift
//  AdtalosAdKitTakuAdapter
//
//  Created by 赵言 on 2026/1/22.
//

import AdtalosAdKit
import AnyThinkSDK
import UIKit

@objc(AdtalosNativeAdapter)
class AdtalosNativeAdapter: AdtalosTakuBaseAdapter, ATBaseNativeAdapterProtocol {

  private var feedAd: FeedAd?
  private var nativeAd: NativeAd?
  private var didDestroy = false
  public var adStatusBridge: ATNativeAdStatusBridge!

  public override init() {
    super.init()
  }

  private lazy var feedDelegate: AdtalosNativeDelegate = {
    let delegate = AdtalosNativeDelegate()
    delegate.adStatusBridge = self.adStatusBridge
    return delegate
  }()

  // MARK: - Ad Load

  public override func loadAD(with argument: ATAdMediationArgument) {

    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }

      let serverContentDic = argument.serverContentDic
      let slotId = serverContentDic["slot_id"] as? String ?? ""

      if let isExpress = serverContentDic["isExpress"] as? String, isExpress.lowercased() == "false"
      {

        self.feedAd = nil
        self.nativeAd = NativeAd(unitID: slotId)
        self.feedDelegate.nativeAd = self.nativeAd
        self.feedDelegate.feedAd = nil
        self.nativeAd?.listener = self.feedDelegate
        self.nativeAd?.videoListener = self.feedDelegate
        self.nativeAd?.autoRetry = 0

        Self.reportTakuEvent(.takuLoad, ad: self.nativeAd)
        self.nativeAd?.load()
      } else {

        self.nativeAd = nil
        let requestedSize = argument.nativeSize
        // App 配置通过 Taku 官方自定义数据键传入 JSON，避免与后台同名配置混淆。
        var appUseFixedHeight: Any?
        if let mediaExtra = argument.localInfoDic[kATAdLoadingExtraMediaExtraKey] as? String {
          // 可选配置解析失败时忽略 App 覆盖，不影响广告加载。
          appUseFixedHeight = (try? JSONSerialization.jsonObject(with: Data(mediaExtra.utf8))
            as? [String: Any])?["adtalos_use_fixed_height"]
        }
        // App 显式配置优先于后台配置，未配置时默认使用自适应高度。
        let useFixedHeight: Bool
        switch appUseFixedHeight
          ?? serverContentDic["adtalos_use_fixed_height"]
        {
        case let value as Bool:
          useFixedHeight = value
        case let value as String:
          useFixedHeight = value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "true"
        default:
          useFixedHeight = false
        }
        self.feedAd = FeedAd(
          frame: CGRect(
            x: 0, y: 0,
            width: requestedSize.width > 0 ? requestedSize.width : UIScreen.main.bounds.width,
            height: useFixedHeight && requestedSize.height > 0 ? requestedSize.height : 0
          ),
          unitID: slotId
        )
        self.feedDelegate.feedAd = self.feedAd
        self.feedDelegate.nativeAd = nil
        self.feedAd?.listener = self.feedDelegate
        self.feedAd?.videoListener = self.feedDelegate
        self.feedAd?.autoRetry = 0

        Self.reportTakuEvent(.takuLoad, ad: self.feedAd)
        self.feedAd?.load()
      }
    }
  }

  deinit {
    if didDestroy { return }
    didDestroy = true
    let nativeAd = self.nativeAd
    let feedAd = self.feedAd
    DispatchQueue.main.async {
      Self.destroyNativeAdsOnMainUnsafe(nativeAd: nativeAd, feedAd: feedAd)
    }
  }

  @MainActor
  private static func destroyNativeAdsOnMainUnsafe(nativeAd: NativeAd?, feedAd: FeedAd?) {
    guard nativeAd != nil || feedAd != nil else { return }
    let ad = (nativeAd ?? feedAd) as BaseAd?
    Self.reportTakuEvent(.takuDestroy, ad: ad)
    feedAd?.destroy()
    nativeAd?.destroy()
  }

  public override class func getLoadAdAdapter(_ argument: ATAdMediationArgument)
    -> ATBaseMediationAdapter?
  {
    return AdtalosNativeAdapter()
  }

  // MARK: - Bidding

  public override var currentAd: BaseAd? {
    return nativeAd ?? feedAd
  }
}
