//
//  AdtalosTakuBaseAdapter.swift
//  AdtalosAdKitTakuAdapter
//
//  Created by 赵言 on 2026/1/14.
//

import AdtalosAdKit
import AnyThinkSDK
import Foundation

/// Taku 适配器事件码，避免直接依赖 AdtalosAdKit.EventType 中的 taku 段。
enum TakuAdapterEvent: Int32 {
  case takuLoad = 400
  case takuShow = 401
  case takuDestroy = 402
}

@objc(AdtalosTakuBaseAdapter)
public class AdtalosTakuBaseAdapter: ATBaseMediationAdapter {
  @objc public static let adapterSDKVersion: String = "1.0.2"

  public override func initializeClassName() -> AnyClass {
    return AdtalosTakuInfoAdapter.self
  }

  // MARK: - C2S Price Info

  /// 生成 C2S 竞价信息字典
  public static func generateC2SBidPriceInfo(price: Int64) -> [String: Any] {
    let priceStr = price < 0 ? "0" : String(price)

    var infoDic: [String: Any] = [:]
    infoDic[ATAdSendC2SBidPriceKey] = priceStr
    infoDic[ATAdSendC2SCurrencyTypeKey] = ATBiddingCurrencyType.cnyCents.rawValue

    return infoDic
  }

  // MARK: - Bidding

  /// 获取当前广告对象，子类需要重写此属性
  /// - Returns: 当前的广告对象，如果不存在则返回 nil
  public var currentAd: BaseAd? {
    return nil
  }

  /// 将 ATBiddingLossType 转换为 LossReason
  private func convertLossReason(from lossType: ATBiddingLossType) -> LossReason {
    switch lossType {
    case .withFloorFilter:
      // 因未达到广告底价被过滤 -> 底价过滤
      return .bidPriceFilter

    case .withLowPriceInNormal, .withLowPriceInHB:
      // 普通竞价中由于出价过低导致的竞价失败 / Header Bidding 中由于出价过低导致的竞价失败 -> 竞价出价低于最高价
      return .priceLowFilter

    case .withBiddingTimeOut, .withExpire:
      // 竞价超时导致的失败 / 已过期 -> 超时过滤
      return .timeoutFilter

    case .withKSClickOrShow:
      // 向快手广告平台发送竞价失败的 Loss 通知 -> 其他过滤
      return .otherFilter

    @unknown default:
      // 默认使用其他过滤
      return .otherFilter
    }
  }

  /// 处理竞价结果
  public override func didReceiveBid(_ result: ATBidWinLossResult) {
    guard let ad = currentAd else { return }

    if result.bidResultType == .win {
      // 优先使用 winPriceKey（从 userInfoDic 获取）
      if let winPriceKey = result.userInfoDic[kATWinLossAdTypekeyWinPrice] as? String,
        let keyValue = Int64(winPriceKey)
      {
        ad.sendWinNotice(keyValue)
      } else {
        // 如果 winPriceKey 不存在或转换失败
        ad.sendWinNotice()
      }
    } else {
      let lossReason = convertLossReason(from: result.lossReasonType)
      ad.sendLossNotice(lossReason)
      DispatchQueue.main.async {
        ad.destroy()
      }
    }
  }

  // MARK: - Taku mediation event reporting

  static func reportTakuEvent(_ eventType: TakuAdapterEvent, ad: BaseAd?) {
    DispatchQueue.main.async {
      EventReporter.apply(
        eventType: eventType.rawValue,
        adToken: ad?.unitID ?? "",
        eventID: ad?.adResponseEventID ?? "",
        requestID: ad?.adResponseRequestID ?? ""
      )
    }
  }
}
