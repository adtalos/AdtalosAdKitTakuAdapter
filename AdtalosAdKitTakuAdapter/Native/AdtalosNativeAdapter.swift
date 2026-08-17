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
        self.feedAd = FeedAd(unitID: slotId)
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
