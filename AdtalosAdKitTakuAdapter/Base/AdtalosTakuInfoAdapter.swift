//
//  AdtalosTakuInfoAdapter.swift
//  AdtalosAdKitTakuAdapter
//
//  Created by 赵言 on 2026/1/14.
//

import AdtalosAdKit
import AnyThinkSDK
import Foundation

@objc(AdtalosTakuInfoAdapter)
public class AdtalosTakuInfoAdapter: ATBaseInitAdapter {

  // MARK: - Static Properties

  /// 采集相关配置，默认全部开启，外部可通过静态方法修改
  private static var presetIdfa: String = ""
  private static var acquireIDFA: Bool = true
  private static var acquireIDFV: Bool = true
  private static var acquireUserAgent: Bool = true
  private static var acquireGeoInfo: Bool = true
  private static var acquireInstalledApps: Bool = true
  private static var enableLocalLog: Bool = true
  private static var presetJoinKey: JoinKey? = nil
  private static var presetJoinKey2: JoinKey? = nil

  // MARK: - Public Methods

  /// 设置 IDFA，在初始化 SDK 之前调用
  /// - Parameter idfa: IDFA 字符串
  @objc public static func setIdfa(_ idfa: String) {
    presetIdfa = idfa
  }

  /// 设置是否采集 IDFA，默认 true，在初始化 SDK 之前调用
  @objc public static func setAcquireIDFA(_ enabled: Bool) {
    acquireIDFA = enabled
  }

  /// 设置是否采集 IDFV，默认 true，在初始化 SDK 之前调用
  @objc public static func setAcquireIDFV(_ enabled: Bool) {
    acquireIDFV = enabled
  }

  /// 设置是否采集 UserAgent，默认 true，在初始化 SDK 之前调用
  @objc public static func setAcquireUserAgent(_ enabled: Bool) {
    acquireUserAgent = enabled
  }

  /// 设置是否采集地理位置信息，默认 true，在初始化 SDK 之前调用
  @objc public static func setAcquireGeoInfo(_ enabled: Bool) {
    acquireGeoInfo = enabled
  }

  /// 设置是否采集已安装应用信息，默认 true，在初始化 SDK 之前调用
  @objc public static func setAcquireInstalledApps(_ enabled: Bool) {
    acquireInstalledApps = enabled
  }

  /// 设置是否开启本地日志，默认 true，在初始化 SDK 之前调用
  @objc public static func setEnableLocalLog(_ enabled: Bool) {
    enableLocalLog = enabled
  }

  /// 设置 joinKey 参数，在初始化 SDK 之前调用
  /// - Parameter joinKey: JoinKey 对象，如果传入 nil 则使用默认值
  @objc public static func setJoinKey(_ joinKey: JoinKey?) {
    presetJoinKey = joinKey
  }

  /// 获取当前设置的 joinKey 参数
  /// - Returns: 当前设置的 joinKey 对象，如果未设置则返回 nil
  @objc public static func getJoinKey() -> JoinKey? {
    return presetJoinKey
  }

  /// 设置 joinKey2 参数，在初始化 SDK 之前调用
  /// - Parameter joinKey2: JoinKey 对象，如果传入 nil 则使用默认值
  @objc public static func setJoinKey2(_ joinKey2: JoinKey?) {
    presetJoinKey2 = joinKey2
  }

  /// 获取当前设置的 joinKey2 参数
  /// - Returns: 当前设置的 joinKey2 对象，如果未设置则返回 nil
  @objc public static func getJoinKey2() -> JoinKey? {
    return presetJoinKey2
  }

  // MARK: - Initialization

  public override func initWith(_ adInitArgument: ATAdInitArgument) {
    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      let serverContentDic = adInitArgument.serverContentDic
      let token = serverContentDic["AdtalosToken"] as? String ?? ""
      let appToken = serverContentDic["AdtalosAppToken"] as? String ?? ""

      SDK.setAdnInfo(
        platform: "taku",
        version: AdtalosTakuBaseAdapter.adapterSDKVersion
      )

      // 优先使用预设的 joinKey/joinKey2，如果没有设置则使用默认空对象
      let joinKey = AdtalosTakuInfoAdapter.presetJoinKey ?? JoinKey()
      let joinKey2 = AdtalosTakuInfoAdapter.presetJoinKey2 ?? JoinKey()

      let config = Configuration(
        token: token,
        appToken: appToken,
        idfa: AdtalosTakuInfoAdapter.presetIdfa,
        acquireIDFA: AdtalosTakuInfoAdapter.acquireIDFA,
        acquireIDFV: AdtalosTakuInfoAdapter.acquireIDFV,
        acquireUserAgent: AdtalosTakuInfoAdapter.acquireUserAgent,
        acquireGeoInfo: AdtalosTakuInfoAdapter.acquireGeoInfo,
        acquireInstalledApps: AdtalosTakuInfoAdapter.acquireInstalledApps,
        enableLocalLog: AdtalosTakuInfoAdapter.enableLocalLog,
        joinKey: joinKey,
        joinKey2: joinKey2
      )

      SDK.initialize(config)

      self.notificationNetworkInitSuccess()
    }
  }

  public override class func sdkVersion() -> String? {
    return SDK.sdkVersion
  }

  public override class func adapterVersion() -> String? {
    return AdtalosTakuBaseAdapter.adapterSDKVersion
  }
}
