//
//  AdtalosInterstitialAdapter.swift
//  AdtalosAdKitTakuAdapter
//
//  Created by 赵言 on 2026/1/21.
//

import AdtalosAdKit
import AnyThinkSDK
import UIKit

@objc(AdtalosInterstitialAdapter)
class AdtalosInterstitialAdapter: AdtalosTakuBaseAdapter, ATBaseInterstitialAdapterProtocol {

  private var interstitialAd: InterstitialAd?
  public var adStatusBridge: ATInterstitialAdStatusBridge!

  public override init() {
    super.init()
  }

  private lazy var interstitialDelegate: AdtalosInterstitialDelegate = {
    let delegate = AdtalosInterstitialDelegate()
    delegate.adStatusBridge = self.adStatusBridge
    return delegate
  }()

  // MARK: - Ad Load

  public override func loadAD(with argument: ATAdMediationArgument) {

    DispatchQueue.main.async { [weak self] in
      guard let self else { return }
      let serverContentDic = argument.serverContentDic
      let slotId = serverContentDic["slot_id"] as? String ?? ""

      let ad = InterstitialAd(unitID: slotId)
      self.interstitialAd = ad
      interstitialDelegate.interstitialAd = ad
      ad.listener = interstitialDelegate
      ad.autoRetry = 0
      Self.reportTakuEvent(.takuLoad, ad: ad)
      ad.load()
    }
  }

  deinit {
    let ad = interstitialAd
    DispatchQueue.main.async {
      Self.destroyInterstitialAdOnMainUnsafe(ad)
    }
  }

  @MainActor
  private static func destroyInterstitialAdOnMainUnsafe(_ ad: InterstitialAd?) {
    Self.reportTakuEvent(.takuDestroy, ad: ad)
    ad?.destroy()
  }

  public override class func getLoadAdAdapter(_ argument: ATAdMediationArgument)
    -> ATBaseMediationAdapter?
  {
    return AdtalosInterstitialAdapter()
  }

  func showInterstitial(in viewController: UIViewController) {
    DispatchQueue.main.async { [weak self] in
      guard let self = self, let interstitialAd = self.interstitialAd else { return }
      interstitialAd.show()
    }
  }

  func adReadyInterstitial(withInfo info: [AnyHashable: Any]) -> Bool {
    return interstitialAd?.isLoaded ?? false
  }

  // MARK: - Bidding

  public override var currentAd: BaseAd? {
    return interstitialAd
  }
}
