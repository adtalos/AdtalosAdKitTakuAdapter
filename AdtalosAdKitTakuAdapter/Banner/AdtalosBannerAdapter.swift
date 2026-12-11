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

    DispatchQueue.main.async { [weak self] in
      guard let self else { return }
      let serverContentDic = argument.serverContentDic
      let slotId = serverContentDic["slot_id"] as? String ?? ""

      let ad = BannerAd(
        frame: CGRectMake(0, 0, argument.bannerSize.width, argument.bannerSize.height), unitID: slotId
      )
      self.bannerAd = ad
      bannerDelegate.bannerAd = ad
      ad.listener = bannerDelegate
      ad.autoRetry = 0
      Self.reportTakuEvent(.takuLoad, ad: ad)
      ad.load()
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
