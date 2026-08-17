//
//  AdtalosBannerAdapter.swift
//  AdtalosAdKitTakuAdapter
//
//  Created by 赵言 on 2026/1/22.
//

import AdtalosAdKit
import AnyThinkSDK
import UIKit

@objc(AdtalosBannerAdapter)
class AdtalosBannerAdapter: AdtalosTakuBaseAdapter, ATBaseBannerAdapterProtocol {

  private var bannerAd: BannerAd?
  public var adStatusBridge: ATBannerAdStatusBridge!

  public override init() {
    super.init()
  }

  private lazy var bannerDelegate: AdtalosBannerDelegate = {
    let delegate = AdtalosBannerDelegate()
    delegate.adStatusBridge = self.adStatusBridge
    return delegate
  }()

  // MARK: - Ad Load

  public override func loadAD(with argument: ATAdMediationArgument) {

    let serverContentDic = argument.serverContentDic
    let slotId = serverContentDic["slot_id"] as? String ?? ""

    bannerAd = BannerAd(
      frame: CGRectMake(0, 0, argument.bannerSize.width, argument.bannerSize.height), unitID: slotId
    )
    bannerDelegate.bannerAd = bannerAd
    bannerAd?.listener = bannerDelegate
    bannerAd?.autoRetry = 0
    Self.reportTakuEvent(.takuLoad, ad: bannerAd)

    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      self.bannerAd?.load()
    }
  }

  deinit {
    let ad = bannerAd
    DispatchQueue.main.async {
      Self.destroyBannerAdOnMainUnsafe(ad)
    }
  }

  @MainActor
  private static func destroyBannerAdOnMainUnsafe(_ ad: BannerAd?) {
    Self.reportTakuEvent(.takuDestroy, ad: ad)
    ad?.destroy()
  }

  public override class func getLoadAdAdapter(_ argument: ATAdMediationArgument)
    -> ATBaseMediationAdapter?
  {
    return AdtalosBannerAdapter()
  }

  // MARK: - Bidding

  public override var currentAd: BaseAd? {
    return bannerAd
  }
}
