import 'lw004pb_ble_client.dart';
import 'lw004pb_param_helpers.dart';
import 'lw004pb_param_key.dart';
import 'lw004pb_protocol_api.dart';

extension Lw004PbProtocolNamedReadApi on Lw004PbProtocolApi {
  Future<Lw004PbParamResult> readVoltage() => readParam(Lw004PbParamKey.voltage);
  Future<Lw004PbParamResult> readButtonCloseEnable() => readParam(Lw004PbParamKey.buttonCloseEnable);
  Future<Lw004PbParamResult> readLowPowerPercent() => readParam(Lw004PbParamKey.lowPowerPercent);
  Future<Lw004PbParamResult> readLowPowerReportEnable() => readParam(Lw004PbParamKey.lowPowerReportEnable);
  Future<Lw004PbParamResult> readAdvName() => readParam(Lw004PbParamKey.advName);
  Future<Lw004PbParamResult> readAdvInterval() => readParam(Lw004PbParamKey.advInterval);
  Future<Lw004PbParamResult> readAdvTxPower() => readParam(Lw004PbParamKey.advTxPower);
  Future<Lw004PbParamResult> readAdvTimeout() => readParam(Lw004PbParamKey.advTimeout);
  Future<Lw004PbParamResult> readPasswordVerifyEnable() => readParam(Lw004PbParamKey.passwordVerifyEnable);
  Future<Lw004PbParamResult> readPassword() => readParam(Lw004PbParamKey.password);
  Future<Lw004PbParamResult> readTimeZone() => readParam(Lw004PbParamKey.timeZone);
  Future<Lw004PbParamResult> readAccWakeupThreshold() => readParam(Lw004PbParamKey.accWakeupThreshold);
  Future<Lw004PbParamResult> readAccWakeupDuration() => readParam(Lw004PbParamKey.accWakeupDuration);
  Future<Lw004PbParamResult> readAccMotionThreshold() => readParam(Lw004PbParamKey.accMotionThreshold);
  Future<Lw004PbParamResult> readAccMotionDuration() => readParam(Lw004PbParamKey.accMotionDuration);
  Future<Lw004PbParamResult> readAccMotionEndTimeout() => readParam(Lw004PbParamKey.accMotionEndTimeout);
  Future<Lw004PbParamResult> readMac() => readParam(Lw004PbParamKey.mac);
  Future<Lw004PbParamResult> readPcbaStatus() => readParam(Lw004PbParamKey.pcbaStatus);
  Future<Lw004PbParamResult> readSelftestStatus() => readParam(Lw004PbParamKey.selftestStatus);
  Future<Lw004PbParamResult> readShutdownPayloadEnable() => readParam(Lw004PbParamKey.shutdownPayloadEnable);
  Future<Lw004PbParamResult> readDeviceMode() => readParam(Lw004PbParamKey.deviceMode);
  Future<Lw004PbParamResult> readHeartbeatInterval() => readParam(Lw004PbParamKey.heartbeatInterval);
  Future<Lw004PbParamResult> readPeriodicModeReportInterval() => readParam(Lw004PbParamKey.periodicModeReportInterval);
  Future<Lw004PbParamResult> readPeriodicModePosStrategy() => readParam(Lw004PbParamKey.periodicModePosStrategy);
  Future<Lw004PbParamResult> readTimeModeReportTimePoint() => readParam(Lw004PbParamKey.timeModeReportTimePoint);
  Future<Lw004PbParamResult> readTimeModePosStrategy() => readParam(Lw004PbParamKey.timeModePosStrategy);
  Future<Lw004PbParamResult> readMotionModeEvent() => readParam(Lw004PbParamKey.motionModeEvent);
  Future<Lw004PbParamResult> readMotionModeStartPosStrategy() => readParam(Lw004PbParamKey.motionModeStartPosStrategy);
  Future<Lw004PbParamResult> readMotionModeStartNumber() => readParam(Lw004PbParamKey.motionModeStartNumber);
  Future<Lw004PbParamResult> readMotionModeTripPosStrategy() => readParam(Lw004PbParamKey.motionModeTripPosStrategy);
  Future<Lw004PbParamResult> readMotionModeTripReportInterval() => readParam(Lw004PbParamKey.motionModeTripReportInterval);
  Future<Lw004PbParamResult> readMotionModeEndPosStrategy() => readParam(Lw004PbParamKey.motionModeEndPosStrategy);
  Future<Lw004PbParamResult> readMotionModeEndNumber() => readParam(Lw004PbParamKey.motionModeEndNumber);
  Future<Lw004PbParamResult> readMotionModeEndReportInterval() => readParam(Lw004PbParamKey.motionModeEndReportInterval);
  Future<Lw004PbParamResult> readDownLinkPosStrategy() => readParam(Lw004PbParamKey.downLinkPosStrategy);
  Future<Lw004PbParamResult> readManDownDetectionEnable() => readParam(Lw004PbParamKey.manDownDetectionEnable);
  Future<Lw004PbParamResult> readManDownPosStrategy() => readParam(Lw004PbParamKey.manDownPosStrategy);
  Future<Lw004PbParamResult> readManDownDetectionTimeout() => readParam(Lw004PbParamKey.manDownDetectionTimeout);
  Future<Lw004PbParamResult> readManDownReportInterval() => readParam(Lw004PbParamKey.manDownReportInterval);
  Future<Lw004PbParamResult> readManDownStartEventNotifyEnable() => readParam(Lw004PbParamKey.manDownStartEventNotifyEnable);
  Future<Lw004PbParamResult> readManDownEndEventNotifyEnable() => readParam(Lw004PbParamKey.manDownEndEventNotifyEnable);
  Future<Lw004PbParamResult> readVibrationIntensity() => readParam(Lw004PbParamKey.vibrationIntensity);
  Future<Lw004PbParamResult> readAlarmType() => readParam(Lw004PbParamKey.alarmType);
  Future<Lw004PbParamResult> readAlarmExitPressDuration() => readParam(Lw004PbParamKey.alarmExitPressDuration);
  Future<Lw004PbParamResult> readAlarmSosStartEventNotifyEnable() => readParam(Lw004PbParamKey.alarmSosStartEventNotifyEnable);
  Future<Lw004PbParamResult> readAlarmSosEndEventNotifyEnable() => readParam(Lw004PbParamKey.alarmSosEndEventNotifyEnable);
  Future<Lw004PbParamResult> readAlarmSosPosStrategy() => readParam(Lw004PbParamKey.alarmSosPosStrategy);
  Future<Lw004PbParamResult> readAlarmSosReportInterval() => readParam(Lw004PbParamKey.alarmSosReportInterval);
  Future<Lw004PbParamResult> readAlarmSosTriggerMode() => readParam(Lw004PbParamKey.alarmSosTriggerMode);
  Future<Lw004PbParamResult> readAlarmAlertStartEventNotifyEnable() => readParam(Lw004PbParamKey.alarmAlertStartEventNotifyEnable);
  Future<Lw004PbParamResult> readAlarmAlertEndEventNotifyEnable() => readParam(Lw004PbParamKey.alarmAlertEndEventNotifyEnable);
  Future<Lw004PbParamResult> readAlarmAlertPosStrategy() => readParam(Lw004PbParamKey.alarmAlertPosStrategy);
  Future<Lw004PbParamResult> readAlarmAlertTriggerMode() => readParam(Lw004PbParamKey.alarmAlertTriggerMode);
  Future<Lw004PbParamResult> readGpsPosTimeout() => readParam(Lw004PbParamKey.gpsPosTimeout);
  Future<Lw004PbParamResult> readGpsPdopLimit() => readParam(Lw004PbParamKey.gpsPdopLimit);
  Future<Lw004PbParamResult> readBlePosTimeout() => readParam(Lw004PbParamKey.blePosTimeout);
  Future<Lw004PbParamResult> readBlePosMacNumber() => readParam(Lw004PbParamKey.blePosMacNumber);
  Future<Lw004PbParamResult> readFilterRssi() => readParam(Lw004PbParamKey.filterRssi);
  Future<Lw004PbParamResult> readFilterRelationship() => readParam(Lw004PbParamKey.filterRelationship);
  Future<Lw004PbParamResult> readFilterMacPrecise() => readParam(Lw004PbParamKey.filterMacPrecise);
  Future<Lw004PbParamResult> readFilterMacReverse() => readParam(Lw004PbParamKey.filterMacReverse);
  Future<Lw004PbParamResult> readFilterMacRules() => readParam(Lw004PbParamKey.filterMacRules);
  Future<Lw004PbParamResult> readFilterNamePrecise() => readParam(Lw004PbParamKey.filterNamePrecise);
  Future<Lw004PbParamResult> readFilterNameReverse() => readParam(Lw004PbParamKey.filterNameReverse);
  Future<Lw004PbParamResult> readFilterNameRules() =>
      readParam(Lw004PbParamKey.filterNameRules, packet: true);
  Future<Lw004PbParamResult> readFilterRawData() => readParam(Lw004PbParamKey.filterRawData);
  Future<Lw004PbParamResult> readFilterIbeaconEnable() => readParam(Lw004PbParamKey.filterIbeaconEnable);
  Future<Lw004PbParamResult> readFilterIbeaconMajorRange() => readParam(Lw004PbParamKey.filterIbeaconMajorRange);
  Future<Lw004PbParamResult> readFilterIbeaconMinorRange() => readParam(Lw004PbParamKey.filterIbeaconMinorRange);
  Future<Lw004PbParamResult> readFilterIbeaconUuid() => readParam(Lw004PbParamKey.filterIbeaconUuid);
  Future<Lw004PbParamResult> readFilterMkIbeaconEnable() => readParam(Lw004PbParamKey.filterMkIbeaconEnable);
  Future<Lw004PbParamResult> readFilterMkIbeaconMajorRange() => readParam(Lw004PbParamKey.filterMkIbeaconMajorRange);
  Future<Lw004PbParamResult> readFilterMkIbeaconMinorRange() => readParam(Lw004PbParamKey.filterMkIbeaconMinorRange);
  Future<Lw004PbParamResult> readFilterMkIbeaconUuid() => readParam(Lw004PbParamKey.filterMkIbeaconUuid);
  Future<Lw004PbParamResult> readFilterMkIbeaconAccEnable() => readParam(Lw004PbParamKey.filterMkIbeaconAccEnable);
  Future<Lw004PbParamResult> readFilterMkIbeaconAccMajorRange() => readParam(Lw004PbParamKey.filterMkIbeaconAccMajorRange);
  Future<Lw004PbParamResult> readFilterMkIbeaconAccMinorRange() => readParam(Lw004PbParamKey.filterMkIbeaconAccMinorRange);
  Future<Lw004PbParamResult> readFilterMkIbeaconAccUuid() => readParam(Lw004PbParamKey.filterMkIbeaconAccUuid);
  Future<Lw004PbParamResult> readFilterEddystoneUidEnable() => readParam(Lw004PbParamKey.filterEddystoneUidEnable);
  Future<Lw004PbParamResult> readFilterEddystoneUidNamespace() => readParam(Lw004PbParamKey.filterEddystoneUidNamespace);
  Future<Lw004PbParamResult> readFilterEddystoneUidInstance() => readParam(Lw004PbParamKey.filterEddystoneUidInstance);
  Future<Lw004PbParamResult> readFilterEddystoneUrlEnable() => readParam(Lw004PbParamKey.filterEddystoneUrlEnable);
  Future<Lw004PbParamResult> readFilterEddystoneUrl() => readParam(Lw004PbParamKey.filterEddystoneUrl);
  Future<Lw004PbParamResult> readFilterEddystoneTlmEnable() => readParam(Lw004PbParamKey.filterEddystoneTlmEnable);
  Future<Lw004PbParamResult> readFilterEddystoneTlmVersion() => readParam(Lw004PbParamKey.filterEddystoneTlmVersion);
  Future<Lw004PbParamResult> readFilterBxpAcc() => readParam(Lw004PbParamKey.filterBxpAcc);
  Future<Lw004PbParamResult> readFilterBxpTh() => readParam(Lw004PbParamKey.filterBxpTh);
  Future<Lw004PbParamResult> readFilterOtherEnable() => readParam(Lw004PbParamKey.filterOtherEnable);
  Future<Lw004PbParamResult> readFilterOtherRelationship() => readParam(Lw004PbParamKey.filterOtherRelationship);
  Future<Lw004PbParamResult> readFilterOtherRules() => readParam(Lw004PbParamKey.filterOtherRules);
  Future<Lw004PbParamResult> readLoraRegion() => readParam(Lw004PbParamKey.loraRegion);
  Future<Lw004PbParamResult> readLoraMode() => readParam(Lw004PbParamKey.loraMode);
  Future<Lw004PbParamResult> readLoraNetworkStatus() => readParam(Lw004PbParamKey.loraNetworkStatus);
  Future<Lw004PbParamResult> readLoraDevEui() => readParam(Lw004PbParamKey.loraDevEui);
  Future<Lw004PbParamResult> readLoraAppEui() => readParam(Lw004PbParamKey.loraAppEui);
  Future<Lw004PbParamResult> readLoraAppKey() => readParam(Lw004PbParamKey.loraAppKey);
  Future<Lw004PbParamResult> readLoraDevAddr() => readParam(Lw004PbParamKey.loraDevAddr);
  Future<Lw004PbParamResult> readLoraAppSkey() => readParam(Lw004PbParamKey.loraAppSkey);
  Future<Lw004PbParamResult> readLoraNwkSkey() => readParam(Lw004PbParamKey.loraNwkSkey);
  Future<Lw004PbParamResult> readLoraMessageType() => readParam(Lw004PbParamKey.loraMessageType);
  Future<Lw004PbParamResult> readLoraCh() => readParam(Lw004PbParamKey.loraCh);
  Future<Lw004PbParamResult> readLoraDr() => readParam(Lw004PbParamKey.loraDr);
  Future<Lw004PbParamResult> readLoraUplinkStrategy() => readParam(Lw004PbParamKey.loraUplinkStrategy);
  Future<Lw004PbParamResult> readLoraDutycycle() => readParam(Lw004PbParamKey.loraDutycycle);
  Future<Lw004PbParamResult> readLoraTimeSyncInterval() => readParam(Lw004PbParamKey.loraTimeSyncInterval);
  Future<Lw004PbParamResult> readLoraNetworkCheckInterval() => readParam(Lw004PbParamKey.loraNetworkCheckInterval);
  Future<Lw004PbParamResult> readLoraMaxRetransmissionTimes() => readParam(Lw004PbParamKey.loraMaxRetransmissionTimes);
  Future<Lw004PbParamResult> readLoraAdrAckLimit() => readParam(Lw004PbParamKey.loraAdrAckLimit);
  Future<Lw004PbParamResult> readLoraAdrAckDelay() => readParam(Lw004PbParamKey.loraAdrAckDelay);

  Future<Lw004PbParamResult> readAccWakeupCondition() async {
    final results = await Future.wait([
      readAccWakeupThreshold(),
      readAccWakeupDuration(),
    ]);
    return Lw004PbParamResult(
      key: Lw004PbParamKey.accWakeupThreshold.key,
      data: [
        Lw004PbParamHelpers.uint8(results[0].data),
        Lw004PbParamHelpers.uint8(results[1].data),
      ],
      raw: [...results[0].raw, ...results[1].raw],
    );
  }

  Future<Lw004PbParamResult> readAccMotionCondition() async {
    final results = await Future.wait([
      readAccMotionThreshold(),
      readAccMotionDuration(),
    ]);
    return Lw004PbParamResult(
      key: Lw004PbParamKey.accMotionThreshold.key,
      data: [
        Lw004PbParamHelpers.uint8(results[0].data),
        Lw004PbParamHelpers.uint8(results[1].data),
      ],
      raw: [...results[0].raw, ...results[1].raw],
    );
  }

  Future<Lw004PbParamResult> readAlarmAlertNotifyEnable() async {
    final results = await Future.wait([
      readAlarmAlertStartEventNotifyEnable(),
      readAlarmAlertEndEventNotifyEnable(),
    ]);
    final start = Lw004PbParamHelpers.uint8(results[0].data);
    final end = Lw004PbParamHelpers.uint8(results[1].data);
    return Lw004PbParamResult(
      key: Lw004PbParamKey.alarmAlertStartEventNotifyEnable.key,
      data: [(start & 0x01) | ((end & 0x01) << 1)],
      raw: [...results[0].raw, ...results[1].raw],
    );
  }

  Future<Lw004PbParamResult> readAlarmSosNotifyEnable() async {
    final results = await Future.wait([
      readAlarmSosStartEventNotifyEnable(),
      readAlarmSosEndEventNotifyEnable(),
    ]);
    final start = Lw004PbParamHelpers.uint8(results[0].data);
    final end = Lw004PbParamHelpers.uint8(results[1].data);
    return Lw004PbParamResult(
      key: Lw004PbParamKey.alarmSosStartEventNotifyEnable.key,
      data: [(start & 0x01) | ((end & 0x01) << 1)],
      raw: [...results[0].raw, ...results[1].raw],
    );
  }

  // UI compatibility aliases
  Future<Lw004PbParamResult> readChipMac() => readMac();
  Future<Lw004PbParamResult> readBatteryPower() => readVoltage();
  Future<Lw004PbParamResult> readOffByButton() => readButtonCloseEnable();
  Future<Lw004PbParamResult> readLowPowerPayloadEnable() => readLowPowerReportEnable();
  Future<Lw004PbParamResult> readManDownDetectionReportInterval() => readManDownReportInterval();
  Future<Lw004PbParamResult> readAlarmExitTime() => readAlarmExitPressDuration();
  Future<Lw004PbParamResult> readAlarmAlertTriggerType() => readAlarmAlertTriggerMode();
  Future<Lw004PbParamResult> readAlarmSosTriggerType() => readAlarmSosTriggerMode();
  Future<Lw004PbParamResult> readGpsPosTimeoutL76C() => readGpsPosTimeout();
  Future<Lw004PbParamResult> readGpsPdopLimitL76C() => readGpsPdopLimit();
  Future<Lw004PbParamResult> readFilterBxpDevice() => readFilterBxpAcc();
  Future<Lw004PbParamResult> readFilterBxpIbeaconEnable() => readFilterMkIbeaconEnable();
  Future<Lw004PbParamResult> readFilterBxpIbeaconMajorRange() => readFilterMkIbeaconMajorRange();
  Future<Lw004PbParamResult> readFilterBxpIbeaconMinorRange() => readFilterMkIbeaconMinorRange();
  Future<Lw004PbParamResult> readFilterBxpIbeaconUuid() => readFilterMkIbeaconUuid();
}

extension Lw004PbProtocolNamedWriteApi on Lw004PbProtocolApi {
  Future<bool> writeClose(List<int> data) => writeParam(Lw004PbParamKey.close, data);
  Future<bool> writeCloseEmpty() => writeParam(Lw004PbParamKey.close, const []);
  Future<bool> writeReboot(List<int> data) => writeParam(Lw004PbParamKey.reboot, data);
  Future<bool> writeRebootEmpty() => writeParam(Lw004PbParamKey.reboot, const []);
  Future<bool> writeReset(List<int> data) => writeParam(Lw004PbParamKey.reset, data);
  Future<bool> writeResetEmpty() => writeParam(Lw004PbParamKey.reset, const []);
  Future<bool> writeTimeUtc(List<int> data) => writeParam(Lw004PbParamKey.timeUtc, data);
  Future<bool> writeTimeUtcEmpty() => writeParam(Lw004PbParamKey.timeUtc, const []);
  Future<bool> writeStartAdv(List<int> data) => writeParam(Lw004PbParamKey.startAdv, data);
  Future<bool> writeStartAdvEmpty() => writeParam(Lw004PbParamKey.startAdv, const []);
  Future<bool> writeButtonCloseEnable(List<int> data) => writeParam(Lw004PbParamKey.buttonCloseEnable, data);
  Future<bool> writeLowPowerPercent(List<int> data) => writeParam(Lw004PbParamKey.lowPowerPercent, data);
  Future<bool> writeLowPowerReportEnable(List<int> data) => writeParam(Lw004PbParamKey.lowPowerReportEnable, data);
  Future<bool> writeAdvName(List<int> data) => writeParam(Lw004PbParamKey.advName, data);
  Future<bool> writeAdvInterval(List<int> data) => writeParam(Lw004PbParamKey.advInterval, data);
  Future<bool> writeAdvTxPower(List<int> data) => writeParam(Lw004PbParamKey.advTxPower, data);
  Future<bool> writeAdvTimeout(List<int> data) => writeParam(Lw004PbParamKey.advTimeout, data);
  Future<bool> writePasswordVerifyEnable(List<int> data) => writeParam(Lw004PbParamKey.passwordVerifyEnable, data);
  Future<bool> writePassword(List<int> data) => writeParam(Lw004PbParamKey.password, data);
  Future<bool> changePassword(List<int> data) => writePassword(data);
  Future<bool> writeTimeZone(List<int> data) => writeParam(Lw004PbParamKey.timeZone, data);
  Future<bool> writeAccWakeupThreshold(List<int> data) => writeParam(Lw004PbParamKey.accWakeupThreshold, data);
  Future<bool> writeAccWakeupDuration(List<int> data) => writeParam(Lw004PbParamKey.accWakeupDuration, data);
  Future<bool> writeAccMotionThreshold(List<int> data) => writeParam(Lw004PbParamKey.accMotionThreshold, data);
  Future<bool> writeAccMotionDuration(List<int> data) => writeParam(Lw004PbParamKey.accMotionDuration, data);
  Future<bool> writeAccMotionEndTimeout(List<int> data) => writeParam(Lw004PbParamKey.accMotionEndTimeout, data);
  Future<bool> writePcbaStatus(List<int> data) => writeParam(Lw004PbParamKey.pcbaStatus, data);
  Future<bool> writeShutdownPayloadEnable(List<int> data) => writeParam(Lw004PbParamKey.shutdownPayloadEnable, data);
  Future<bool> writeDeviceMode(List<int> data) => writeParam(Lw004PbParamKey.deviceMode, data);
  Future<bool> writeHeartbeatInterval(List<int> data) => writeParam(Lw004PbParamKey.heartbeatInterval, data);
  Future<bool> writePeriodicModeReportInterval(List<int> data) => writeParam(Lw004PbParamKey.periodicModeReportInterval, data);
  Future<bool> writePeriodicModePosStrategy(List<int> data) => writeParam(Lw004PbParamKey.periodicModePosStrategy, data);
  Future<bool> writeTimeModeReportTimePoint(List<int> data) => writeParam(Lw004PbParamKey.timeModeReportTimePoint, data);
  Future<bool> writeTimeModePosStrategy(List<int> data) => writeParam(Lw004PbParamKey.timeModePosStrategy, data);
  Future<bool> writeMotionModeEvent(List<int> data) => writeParam(Lw004PbParamKey.motionModeEvent, data);
  Future<bool> writeMotionModeStartPosStrategy(List<int> data) => writeParam(Lw004PbParamKey.motionModeStartPosStrategy, data);
  Future<bool> writeMotionModeStartNumber(List<int> data) => writeParam(Lw004PbParamKey.motionModeStartNumber, data);
  Future<bool> writeMotionModeTripPosStrategy(List<int> data) => writeParam(Lw004PbParamKey.motionModeTripPosStrategy, data);
  Future<bool> writeMotionModeTripReportInterval(List<int> data) => writeParam(Lw004PbParamKey.motionModeTripReportInterval, data);
  Future<bool> writeMotionModeEndPosStrategy(List<int> data) => writeParam(Lw004PbParamKey.motionModeEndPosStrategy, data);
  Future<bool> writeMotionModeEndNumber(List<int> data) => writeParam(Lw004PbParamKey.motionModeEndNumber, data);
  Future<bool> writeMotionModeEndReportInterval(List<int> data) => writeParam(Lw004PbParamKey.motionModeEndReportInterval, data);
  Future<bool> writeDownLinkPosStrategy(List<int> data) => writeParam(Lw004PbParamKey.downLinkPosStrategy, data);
  Future<bool> writeManDownDetectionEnable(List<int> data) => writeParam(Lw004PbParamKey.manDownDetectionEnable, data);
  Future<bool> writeManDownPosStrategy(List<int> data) => writeParam(Lw004PbParamKey.manDownPosStrategy, data);
  Future<bool> writeManDownDetectionTimeout(List<int> data) => writeParam(Lw004PbParamKey.manDownDetectionTimeout, data);
  Future<bool> writeManDownReportInterval(List<int> data) => writeParam(Lw004PbParamKey.manDownReportInterval, data);
  Future<bool> writeManDownStartEventNotifyEnable(List<int> data) => writeParam(Lw004PbParamKey.manDownStartEventNotifyEnable, data);
  Future<bool> writeManDownEndEventNotifyEnable(List<int> data) => writeParam(Lw004PbParamKey.manDownEndEventNotifyEnable, data);
  Future<bool> writeVibrationIntensity(List<int> data) => writeParam(Lw004PbParamKey.vibrationIntensity, data);
  Future<bool> writeAlarmType(List<int> data) => writeParam(Lw004PbParamKey.alarmType, data);
  Future<bool> writeAlarmExitPressDuration(List<int> data) => writeParam(Lw004PbParamKey.alarmExitPressDuration, data);
  Future<bool> writeAlarmSosStartEventNotifyEnable(List<int> data) => writeParam(Lw004PbParamKey.alarmSosStartEventNotifyEnable, data);
  Future<bool> writeAlarmSosEndEventNotifyEnable(List<int> data) => writeParam(Lw004PbParamKey.alarmSosEndEventNotifyEnable, data);
  Future<bool> writeAlarmSosPosStrategy(List<int> data) => writeParam(Lw004PbParamKey.alarmSosPosStrategy, data);
  Future<bool> writeAlarmSosReportInterval(List<int> data) => writeParam(Lw004PbParamKey.alarmSosReportInterval, data);
  Future<bool> writeAlarmSosTriggerMode(List<int> data) => writeParam(Lw004PbParamKey.alarmSosTriggerMode, data);
  Future<bool> writeAlarmAlertStartEventNotifyEnable(List<int> data) => writeParam(Lw004PbParamKey.alarmAlertStartEventNotifyEnable, data);
  Future<bool> writeAlarmAlertEndEventNotifyEnable(List<int> data) => writeParam(Lw004PbParamKey.alarmAlertEndEventNotifyEnable, data);
  Future<bool> writeAlarmAlertPosStrategy(List<int> data) => writeParam(Lw004PbParamKey.alarmAlertPosStrategy, data);
  Future<bool> writeAlarmAlertTriggerMode(List<int> data) => writeParam(Lw004PbParamKey.alarmAlertTriggerMode, data);
  Future<bool> writeGpsPosTimeout(List<int> data) => writeParam(Lw004PbParamKey.gpsPosTimeout, data);
  Future<bool> writeGpsPdopLimit(List<int> data) => writeParam(Lw004PbParamKey.gpsPdopLimit, data);
  Future<bool> writeBlePosTimeout(List<int> data) => writeParam(Lw004PbParamKey.blePosTimeout, data);
  Future<bool> writeBlePosMacNumber(List<int> data) => writeParam(Lw004PbParamKey.blePosMacNumber, data);
  Future<bool> writeFilterRssi(List<int> data) => writeParam(Lw004PbParamKey.filterRssi, data);
  Future<bool> writeFilterRelationship(List<int> data) => writeParam(Lw004PbParamKey.filterRelationship, data);
  Future<bool> writeFilterMacPrecise(List<int> data) => writeParam(Lw004PbParamKey.filterMacPrecise, data);
  Future<bool> writeFilterMacReverse(List<int> data) => writeParam(Lw004PbParamKey.filterMacReverse, data);
  Future<bool> writeFilterMacRules(List<int> data) => writeParam(Lw004PbParamKey.filterMacRules, data);
  Future<bool> writeFilterNamePrecise(List<int> data) => writeParam(Lw004PbParamKey.filterNamePrecise, data);
  Future<bool> writeFilterNameReverse(List<int> data) => writeParam(Lw004PbParamKey.filterNameReverse, data);
  Future<bool> writeFilterNameRules(List<int> data) =>
      writePacketParam(Lw004PbParamKey.filterNameRules, data);
  Future<bool> writeFilterRawData(List<int> data) => writeParam(Lw004PbParamKey.filterRawData, data);
  Future<bool> writeFilterIbeaconEnable(List<int> data) => writeParam(Lw004PbParamKey.filterIbeaconEnable, data);
  Future<bool> writeFilterIbeaconMajorRange(List<int> data) => writeParam(Lw004PbParamKey.filterIbeaconMajorRange, data);
  Future<bool> writeFilterIbeaconMinorRange(List<int> data) => writeParam(Lw004PbParamKey.filterIbeaconMinorRange, data);
  Future<bool> writeFilterIbeaconUuid(List<int> data) => writeParam(Lw004PbParamKey.filterIbeaconUuid, data);
  Future<bool> writeFilterMkIbeaconEnable(List<int> data) => writeParam(Lw004PbParamKey.filterMkIbeaconEnable, data);
  Future<bool> writeFilterMkIbeaconMajorRange(List<int> data) => writeParam(Lw004PbParamKey.filterMkIbeaconMajorRange, data);
  Future<bool> writeFilterMkIbeaconMinorRange(List<int> data) => writeParam(Lw004PbParamKey.filterMkIbeaconMinorRange, data);
  Future<bool> writeFilterMkIbeaconUuid(List<int> data) => writeParam(Lw004PbParamKey.filterMkIbeaconUuid, data);
  Future<bool> writeFilterMkIbeaconAccEnable(List<int> data) => writeParam(Lw004PbParamKey.filterMkIbeaconAccEnable, data);
  Future<bool> writeFilterMkIbeaconAccMajorRange(List<int> data) => writeParam(Lw004PbParamKey.filterMkIbeaconAccMajorRange, data);
  Future<bool> writeFilterMkIbeaconAccMinorRange(List<int> data) => writeParam(Lw004PbParamKey.filterMkIbeaconAccMinorRange, data);
  Future<bool> writeFilterMkIbeaconAccUuid(List<int> data) => writeParam(Lw004PbParamKey.filterMkIbeaconAccUuid, data);
  Future<bool> writeFilterEddystoneUidEnable(List<int> data) => writeParam(Lw004PbParamKey.filterEddystoneUidEnable, data);
  Future<bool> writeFilterEddystoneUidNamespace(List<int> data) => writeParam(Lw004PbParamKey.filterEddystoneUidNamespace, data);
  Future<bool> writeFilterEddystoneUidInstance(List<int> data) => writeParam(Lw004PbParamKey.filterEddystoneUidInstance, data);
  Future<bool> writeFilterEddystoneUrlEnable(List<int> data) => writeParam(Lw004PbParamKey.filterEddystoneUrlEnable, data);
  Future<bool> writeFilterEddystoneUrl(List<int> data) => writeParam(Lw004PbParamKey.filterEddystoneUrl, data);
  Future<bool> writeFilterEddystoneTlmEnable(List<int> data) => writeParam(Lw004PbParamKey.filterEddystoneTlmEnable, data);
  Future<bool> writeFilterEddystoneTlmVersion(List<int> data) => writeParam(Lw004PbParamKey.filterEddystoneTlmVersion, data);
  Future<bool> writeFilterBxpAcc(List<int> data) => writeParam(Lw004PbParamKey.filterBxpAcc, data);
  Future<bool> writeFilterBxpTh(List<int> data) => writeParam(Lw004PbParamKey.filterBxpTh, data);
  Future<bool> writeFilterOtherEnable(List<int> data) => writeParam(Lw004PbParamKey.filterOtherEnable, data);
  Future<bool> writeFilterOtherRelationship(List<int> data) => writeParam(Lw004PbParamKey.filterOtherRelationship, data);
  Future<bool> writeFilterOtherRules(List<int> data) => writeParam(Lw004PbParamKey.filterOtherRules, data);
  Future<bool> writeLoraRegion(List<int> data) => writeParam(Lw004PbParamKey.loraRegion, data);
  Future<bool> writeLoraMode(List<int> data) => writeParam(Lw004PbParamKey.loraMode, data);
  Future<bool> writeLoraDevEui(List<int> data) => writeParam(Lw004PbParamKey.loraDevEui, data);
  Future<bool> writeLoraAppEui(List<int> data) => writeParam(Lw004PbParamKey.loraAppEui, data);
  Future<bool> writeLoraAppKey(List<int> data) => writeParam(Lw004PbParamKey.loraAppKey, data);
  Future<bool> writeLoraDevAddr(List<int> data) => writeParam(Lw004PbParamKey.loraDevAddr, data);
  Future<bool> writeLoraAppSkey(List<int> data) => writeParam(Lw004PbParamKey.loraAppSkey, data);
  Future<bool> writeLoraNwkSkey(List<int> data) => writeParam(Lw004PbParamKey.loraNwkSkey, data);
  Future<bool> writeLoraMessageType(List<int> data) => writeParam(Lw004PbParamKey.loraMessageType, data);
  Future<bool> writeLoraCh(List<int> data) => writeParam(Lw004PbParamKey.loraCh, data);
  Future<bool> writeLoraDr(List<int> data) => writeParam(Lw004PbParamKey.loraDr, data);
  Future<bool> writeLoraUplinkStrategy(List<int> data) => writeParam(Lw004PbParamKey.loraUplinkStrategy, data);
  Future<bool> writeLoraDutycycle(List<int> data) => writeParam(Lw004PbParamKey.loraDutycycle, data);
  Future<bool> writeLoraTimeSyncInterval(List<int> data) => writeParam(Lw004PbParamKey.loraTimeSyncInterval, data);
  Future<bool> writeLoraNetworkCheckInterval(List<int> data) => writeParam(Lw004PbParamKey.loraNetworkCheckInterval, data);
  Future<bool> writeLoraMaxRetransmissionTimes(List<int> data) => writeParam(Lw004PbParamKey.loraMaxRetransmissionTimes, data);
  Future<bool> writeLoraAdrAckLimit(List<int> data) => writeParam(Lw004PbParamKey.loraAdrAckLimit, data);
  Future<bool> writeLoraAdrAckDelay(List<int> data) => writeParam(Lw004PbParamKey.loraAdrAckDelay, data);

  Future<bool> writeAccWakeupCondition(List<int> data) async {
    if (data.length < 2) {
      return false;
    }
    final results = await Future.wait([
      writeAccWakeupThreshold([data[0]]),
      writeAccWakeupDuration([data[1]]),
    ]);
    return results.every((result) => result);
  }

  Future<bool> writeAccMotionCondition(List<int> data) async {
    if (data.length < 2) {
      return false;
    }
    final results = await Future.wait([
      writeAccMotionThreshold([data[0]]),
      writeAccMotionDuration([data[1]]),
    ]);
    return results.every((result) => result);
  }

  Future<bool> writeAlarmAlertNotifyEnable(List<int> data) async {
    final notify = data.isNotEmpty ? data[0] : 0;
    final results = await Future.wait([
      writeAlarmAlertStartEventNotifyEnable([notify & 0x01]),
      writeAlarmAlertEndEventNotifyEnable([(notify & 0x02) != 0 ? 1 : 0]),
    ]);
    return results.every((result) => result);
  }

  Future<bool> writeAlarmSosNotifyEnable(List<int> data) async {
    final notify = data.isNotEmpty ? data[0] : 0;
    final results = await Future.wait([
      writeAlarmSosStartEventNotifyEnable([notify & 0x01]),
      writeAlarmSosEndEventNotifyEnable([(notify & 0x02) != 0 ? 1 : 0]),
    ]);
    return results.every((result) => result);
  }

  // UI compatibility aliases
  Future<bool> writeOffByButton(List<int> data) => writeButtonCloseEnable(data);
  Future<bool> writeLowPowerPayloadEnable(List<int> data) => writeLowPowerReportEnable(data);
  Future<bool> writeManDownDetectionReportInterval(List<int> data) => writeManDownReportInterval(data);
  Future<bool> writeAlarmExitTime(List<int> data) => writeAlarmExitPressDuration(data);
  Future<bool> writeAlarmAlertTriggerType(List<int> data) => writeAlarmAlertTriggerMode(data);
  Future<bool> writeAlarmSosTriggerType(List<int> data) => writeAlarmSosTriggerMode(data);
  Future<bool> writeGpsPosTimeoutL76C(List<int> data) => writeGpsPosTimeout(data);
  Future<bool> writeGpsPdopLimitL76C(List<int> data) => writeGpsPdopLimit(data);
  Future<bool> writeFilterBxpDevice(List<int> data) => writeFilterBxpAcc(data);
  Future<bool> writeFilterBxpIbeaconEnable(List<int> data) => writeFilterMkIbeaconEnable(data);
  Future<bool> writeFilterBxpIbeaconMajorRange(List<int> data) => writeFilterMkIbeaconMajorRange(data);
  Future<bool> writeFilterBxpIbeaconMinorRange(List<int> data) => writeFilterMkIbeaconMinorRange(data);
  Future<bool> writeFilterBxpIbeaconUuid(List<int> data) => writeFilterMkIbeaconUuid(data);
}
