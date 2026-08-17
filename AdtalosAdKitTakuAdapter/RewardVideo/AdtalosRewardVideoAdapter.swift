//
//  AdtalosRewardVideoAdapter.swift
//  AdtalosAdKitTakuAdapter
//
//  Created by 赵言 on 2026/1/21.
//

import AdtalosAdKit
import AnyThinkSDK
import UIKit

@objc(AdtalosRewardVideoAdapter)
class AdtalosRewardVideoAdapter: AdtalosTakuBaseAdapter, ATBaseRewardedAdapterProtocol {

  private var rewardVideoAd: RewardVideoAd?
  public var adStatusBridge: ATRewardedAdStatusBridge!

  public override init() {
    super.init()
  }

  private lazy var rewardVideoDelegate: AdtalosRewardVideoDelegate = {
    let delegate = AdtalosRewardVideoDelegate()
    delegate.adStatusBridge = self.adStatusBridge
    return delegate
  }()

  // MARK: - Ad Load

  public override func loadAD(with argument: ATAdMediationArgument) {

    let serverContentDic = argument.serverContentDic
    let slotId = serverContentDic["slot_id"] as? String ?? ""

    rewardVideoAd = RewardVideoAd(unitID: slotId)
    rewardVideoDelegate.rewardVideoAd = rewardVideoAd
    rewardVideoAd?.listener = rewardVideoDelegate
    rewardVideoAd?.videoListener = rewardVideoDelegate
    rewardVideoAd?.autoRetry = 0
    Self.reportTakuEvent(.takuLoad, ad: rewardVideoAd)

    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      self.rewardVideoAd?.load()
    }
  }

  deinit {
    let ad = rewardVideoAd
    DispatchQueue.main.async {
      Self.destroyRewardVideoAdOnMainUnsafe(ad)
    }
  }

  @MainActor
  private static func destroyRewardVideoAdOnMainUnsafe(_ ad: RewardVideoAd?) {
    Self.reportTakuEvent(.takuDestroy, ad: ad)
    ad?.destroy()
  }

  public override class func getLoadAdAdapter(_ argument: ATAdMediationArgument)
    -> ATBaseMediationAdapter?
  {
    return AdtalosRewardVideoAdapter()
  }

  func showRewardedVideo(in viewController: UIViewController) {
    DispatchQueue.main.async { [weak self] in
      guard let self = self, let rewardVideoAd = self.rewardVideoAd else { return }
      rewardVideoAd.show()
    }
  }

  func adReadyRewarded(withInfo info: [AnyHashable: Any]) -> Bool {
    return rewardVideoAd?.isLoaded ?? false
  }

  // MARK: - Bidding

  public override var currentAd: BaseAd? {
    return rewardVideoAd
  }
}
