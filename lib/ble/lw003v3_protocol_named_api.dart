import 'lw003v3_ble_client.dart';
import 'lw003v3_param_helpers.dart';
import 'lw003v3_param_key.dart';
import 'lw003v3_protocol_api.dart';

extension Lw003V3ProtocolNamedReadApi on Lw003V3ProtocolApi {
  Future<Lw003V3ParamResult> readBatteryPower() => readParam(Lw003V3ParamKey.batteryPower);
  Future<Lw003V3ParamResult> readBatteryExpend() => readParam(Lw003V3ParamKey.batteryExpend);
  Future<Lw003V3ParamResult> readPcbaStatus() => readParam(Lw003V3ParamKey.pcbaStatus);
  Future<Lw003V3ParamResult> readSelftestStatus() => readParam(Lw003V3ParamKey.selftestStatus);
  Future<Lw003V3ParamResult> readTimeZone() => readParam(Lw003V3ParamKey.timeZone);
  Future<Lw003V3ParamResult> readLowPowerPercent() => readParam(Lw003V3ParamKey.lowPowerPercent);
  Future<Lw003V3ParamResult> readLowPowerPayloadEnable() =>
      readParam(Lw003V3ParamKey.lowPowerPayloadEnable);
  Future<Lw003V3ParamResult> readLowPowerReportEnable() => readLowPowerPayloadEnable();
  Future<Lw003V3ParamResult> readOffByButton() => readParam(Lw003V3ParamKey.offByButton);
  Future<Lw003V3ParamResult> readShutdownPayloadEnable() =>
      readParam(Lw003V3ParamKey.shutdownPayloadEnable);
  Future<Lw003V3ParamResult> readBleEventNotifyEnable() =>
      readParam(Lw003V3ParamKey.bleEventNotifyEnable);
  Future<Lw003V3ParamResult> readDefaultMode() => readParam(Lw003V3ParamKey.defaultMode);
  Future<Lw003V3ParamResult> readContinuityTransferEnable() =>
      readParam(Lw003V3ParamKey.continuityTransferEnable);
  Future<Lw003V3ParamResult> readThSampleEnable() => readParam(Lw003V3ParamKey.thSampleEnable);
  Future<Lw003V3ParamResult> readThSampleRate() => readParam(Lw003V3ParamKey.thSampleRate);
  Future<Lw003V3ParamResult> readHeartbeatInterval() => readParam(Lw003V3ParamKey.heartbeatInterval);
  Future<Lw003V3ParamResult> readIndicatorStatus() => readParam(Lw003V3ParamKey.indicatorStatus);
  Future<Lw003V3ParamResult> readChipMac() => readParam(Lw003V3ParamKey.chipMac);
  Future<Lw003V3ParamResult> readAdvName() => readParam(Lw003V3ParamKey.advName);
  Future<Lw003V3ParamResult> readAdvInterval() => readParam(Lw003V3ParamKey.advInterval);
  Future<Lw003V3ParamResult> readAdvTxPower() => readParam(Lw003V3ParamKey.advTxPower);
  Future<Lw003V3ParamResult> readAdvTimeout() => readParam(Lw003V3ParamKey.advTimeout);
  Future<Lw003V3ParamResult> readPasswordVerifyEnable() =>
      readParam(Lw003V3ParamKey.passwordVerifyEnable);
  Future<Lw003V3ParamResult> readPassword() => readParam(Lw003V3ParamKey.password);
  Future<Lw003V3ParamResult> readLoraRegion() => readParam(Lw003V3ParamKey.loraRegion);
  Future<Lw003V3ParamResult> readLoraMode() => readParam(Lw003V3ParamKey.loraMode);
  Future<Lw003V3ParamResult> readLoraNetworkStatus() => readParam(Lw003V3ParamKey.loraNetworkStatus);
  Future<Lw003V3ParamResult> readLoraDevEui() => readParam(Lw003V3ParamKey.loraDevEui);
  Future<Lw003V3ParamResult> readLoraAppEui() => readParam(Lw003V3ParamKey.loraAppEui);
  Future<Lw003V3ParamResult> readLoraAppKey() => readParam(Lw003V3ParamKey.loraAppKey);
  Future<Lw003V3ParamResult> readLoraDevAddr() => readParam(Lw003V3ParamKey.loraDevAddr);
  Future<Lw003V3ParamResult> readLoraAppSkey() => readParam(Lw003V3ParamKey.loraAppSkey);
  Future<Lw003V3ParamResult> readLoraNwkSkey() => readParam(Lw003V3ParamKey.loraNwkSkey);
  Future<Lw003V3ParamResult> readLoraCh() => readParam(Lw003V3ParamKey.loraCh);
  Future<Lw003V3ParamResult> readLoraDr() => readParam(Lw003V3ParamKey.loraDr);
  Future<Lw003V3ParamResult> readLoraUplinkStrategy() => readParam(Lw003V3ParamKey.loraUplinkStrategy);
  Future<Lw003V3ParamResult> readLoraDutycycle() => readParam(Lw003V3ParamKey.loraDutycycle);
  Future<Lw003V3ParamResult> readLoraTimeSyncInterval() =>
      readParam(Lw003V3ParamKey.loraTimeSyncInterval);
  Future<Lw003V3ParamResult> readLoraNetworkCheckInterval() =>
      readParam(Lw003V3ParamKey.loraNetworkCheckInterval);
  Future<Lw003V3ParamResult> readLoraAdrAckLimit() => readParam(Lw003V3ParamKey.loraAdrAckLimit);
  Future<Lw003V3ParamResult> readLoraAdrAckDelay() => readParam(Lw003V3ParamKey.loraAdrAckDelay);
  Future<Lw003V3ParamResult> readScanReportStrategies() =>
      readParam(Lw003V3ParamKey.scanReportStrategies);
  Future<Lw003V3ParamResult> readDataRetentionStrategy() =>
      readParam(Lw003V3ParamKey.dataRetentionStrategy);
  Future<Lw003V3ParamResult> readReportDataMaxLength() =>
      readParam(Lw003V3ParamKey.reportDataMaxLength);
  Future<Lw003V3ParamResult> readFilterDuplicateData() =>
      readParam(Lw003V3ParamKey.filterDuplicateData);
  Future<Lw003V3ParamResult> readFilterBleScanPhy() => readParam(Lw003V3ParamKey.filterBleScanPhy);
  Future<Lw003V3ParamResult> readFilterRssi() => readParam(Lw003V3ParamKey.filterRssi);
  Future<Lw003V3ParamResult> readFilterRelationship() =>
      readParam(Lw003V3ParamKey.filterRelationship);
  Future<Lw003V3ParamResult> readFilterMacPrecise() => readParam(Lw003V3ParamKey.filterMacPrecise);
  Future<Lw003V3ParamResult> readFilterMacReverse() => readParam(Lw003V3ParamKey.filterMacReverse);
  Future<Lw003V3ParamResult> readFilterMacRules() => readParam(Lw003V3ParamKey.filterMacRules);
  Future<Lw003V3ParamResult> readFilterNamePrecise() => readParam(Lw003V3ParamKey.filterNamePrecise);
  Future<Lw003V3ParamResult> readFilterNameReverse() => readParam(Lw003V3ParamKey.filterNameReverse);
  Future<Lw003V3ParamResult> readFilterNameRules() =>
      readParam(Lw003V3ParamKey.filterNameRules, packet: true);
  Future<Lw003V3ParamResult> readFilterRawData() => readParam(Lw003V3ParamKey.filterRawData);
  Future<Lw003V3ParamResult> readFilterIbeaconEnable() =>
      readParam(Lw003V3ParamKey.filterIbeaconEnable);
  Future<Lw003V3ParamResult> readFilterIbeaconMajorRange() =>
      readParam(Lw003V3ParamKey.filterIbeaconMajorRange);
  Future<Lw003V3ParamResult> readFilterIbeaconMinorRange() =>
      readParam(Lw003V3ParamKey.filterIbeaconMinorRange);
  Future<Lw003V3ParamResult> readFilterIbeaconUuid() => readParam(Lw003V3ParamKey.filterIbeaconUuid);
  Future<Lw003V3ParamResult> readFilterEddystoneUidEnable() =>
      readParam(Lw003V3ParamKey.filterEddystoneUidEnable);
  Future<Lw003V3ParamResult> readFilterEddystoneUidNamespace() =>
      readParam(Lw003V3ParamKey.filterEddystoneUidNamespace);
  Future<Lw003V3ParamResult> readFilterEddystoneUidInstance() =>
      readParam(Lw003V3ParamKey.filterEddystoneUidInstance);
  Future<Lw003V3ParamResult> readFilterEddystoneUrlEnable() =>
      readParam(Lw003V3ParamKey.filterEddystoneUrlEnable);
  Future<Lw003V3ParamResult> readFilterEddystoneUrl() => readParam(Lw003V3ParamKey.filterEddystoneUrl);
  Future<Lw003V3ParamResult> readFilterEddystoneTlmEnable() =>
      readParam(Lw003V3ParamKey.filterEddystoneTlmEnable);
  Future<Lw003V3ParamResult> readFilterEddystoneTlmVersion() =>
      readParam(Lw003V3ParamKey.filterEddystoneTlmVersion);
  Future<Lw003V3ParamResult> readFilterBxpIbeaconEnable() =>
      readParam(Lw003V3ParamKey.filterBxpIbeaconEnable);
  Future<Lw003V3ParamResult> readFilterBxpIbeaconMajorRange() =>
      readParam(Lw003V3ParamKey.filterBxpIbeaconMajorRange);
  Future<Lw003V3ParamResult> readFilterBxpIbeaconMinorRange() =>
      readParam(Lw003V3ParamKey.filterBxpIbeaconMinorRange);
  Future<Lw003V3ParamResult> readFilterBxpIbeaconUuid() =>
      readParam(Lw003V3ParamKey.filterBxpIbeaconUuid);
  Future<Lw003V3ParamResult> readFilterBxpDevice() => readParam(Lw003V3ParamKey.filterBxpDevice);
  Future<Lw003V3ParamResult> readFilterBxpAcc() => readParam(Lw003V3ParamKey.filterBxpAcc);
  Future<Lw003V3ParamResult> readFilterBxpTh() => readParam(Lw003V3ParamKey.filterBxpTh);
  Future<Lw003V3ParamResult> readFilterBxpButtonEnable() =>
      readParam(Lw003V3ParamKey.filterBxpButtonEnable);
  Future<Lw003V3ParamResult> readFilterBxpButtonRules() =>
      readParam(Lw003V3ParamKey.filterBxpButtonRules);
  Future<Lw003V3ParamResult> readFilterBxpTagEnable() =>
      readParam(Lw003V3ParamKey.filterBxpTagEnable);
  Future<Lw003V3ParamResult> readFilterBxpTagPrecise() =>
      readParam(Lw003V3ParamKey.filterBxpTagPrecise);
  Future<Lw003V3ParamResult> readFilterBxpTagReverse() =>
      readParam(Lw003V3ParamKey.filterBxpTagReverse);
  Future<Lw003V3ParamResult> readFilterBxpTagRules() =>
      readParam(Lw003V3ParamKey.filterBxpTagRules);
  Future<Lw003V3ParamResult> readFilterOtherEnable() => readParam(Lw003V3ParamKey.filterOtherEnable);
  Future<Lw003V3ParamResult> readFilterOtherRelationship() =>
      readParam(Lw003V3ParamKey.filterOtherRelationship);
  Future<Lw003V3ParamResult> readFilterOtherRules() => readParam(Lw003V3ParamKey.filterOtherRules);
  Future<Lw003V3ParamResult> readSyncEnable() => readParam(Lw003V3ParamKey.syncEnable);
  Future<Lw003V3ParamResult> readMulticastGroupEnable() =>
      readParam(Lw003V3ParamKey.multicastGroupEnable);
  Future<Lw003V3ParamResult> readMulticastGroupAddr() =>
      readParam(Lw003V3ParamKey.multicastGroupAddr);
  Future<Lw003V3ParamResult> readMulticastAppSkey() => readParam(Lw003V3ParamKey.multicastAppSkey);
  Future<Lw003V3ParamResult> readMulticastNwkSkey() => readParam(Lw003V3ParamKey.multicastNwkSkey);
  Future<Lw003V3ParamResult> readDeviceInfoPayloadSettings() =>
      readParam(Lw003V3ParamKey.deviceInfoPayloadSettings);
  Future<Lw003V3ParamResult> readEventPayloadSettings() =>
      readParam(Lw003V3ParamKey.eventPayloadSettings);
  Future<Lw003V3ParamResult> readBeaconPayloadSettings() =>
      readParam(Lw003V3ParamKey.beaconPayloadSettings);
  Future<Lw003V3ParamResult> readHeartbeatPayloadSettings() =>
      readParam(Lw003V3ParamKey.heartbeatPayloadSettings);
  Future<Lw003V3ParamResult> readTimingScanImmediatelyReportDuration() =>
      readParam(Lw003V3ParamKey.timingScanImmediatelyReportDuration);
  Future<Lw003V3ParamResult> readTimingScanImmediatelyReportTimePoint() =>
      readParam(Lw003V3ParamKey.timingScanImmediatelyReportTimePoint);
  Future<Lw003V3ParamResult> readPeriodicScanImmediatelyReportParams() =>
      readParam(Lw003V3ParamKey.periodicScanImmediatelyReportParams);
  Future<Lw003V3ParamResult> readScanAlwaysPeriodicReportParams() =>
      readParam(Lw003V3ParamKey.scanAlwaysPeriodicReportParams);
  Future<Lw003V3ParamResult> readPeriodicScanPeriodicReportParams() =>
      readParam(Lw003V3ParamKey.periodicScanPeriodicReportParams);
  Future<Lw003V3ParamResult> readScanAlwaysTimingReportTimePoint() =>
      readParam(Lw003V3ParamKey.scanAlwaysTimingReportTimePoint);
  Future<Lw003V3ParamResult> readTimingScanTimingReportParams() =>
      readParam(Lw003V3ParamKey.timingScanTimingReportParams);
  Future<Lw003V3ParamResult> readTimingScanTimingReportScanTimePoint() =>
      readParam(Lw003V3ParamKey.timingScanTimingReportScanTimePoint);
  Future<Lw003V3ParamResult> readTimingScanTimingReportReportTimePoint() =>
      readParam(Lw003V3ParamKey.timingScanTimingReportReportTimePoint);
  Future<Lw003V3ParamResult> readPeriodicScanTimingReportParams() =>
      readParam(Lw003V3ParamKey.periodicScanTimingReportParams);
  Future<Lw003V3ParamResult> readPeriodicScanTimingReportReportTimePoint() =>
      readParam(Lw003V3ParamKey.periodicScanTimingReportReportTimePoint);
  Future<Lw003V3ParamResult> readPayloadParam(Lw003V3ParamKey key) => readParam(key);
  Future<Lw003V3ParamResult> readPayloadOtherDataBlock() =>
      readParam(Lw003V3ParamKey.payloadOtherDataBlock);

  // Legacy aliases used by copied LW004 filter UI pages.
  Future<Lw003V3ParamResult> readFilterMkIbeaconEnable() => readFilterBxpIbeaconEnable();
  Future<Lw003V3ParamResult> readFilterMkIbeaconMajorRange() => readFilterBxpIbeaconMajorRange();
  Future<Lw003V3ParamResult> readFilterMkIbeaconMinorRange() => readFilterBxpIbeaconMinorRange();
  Future<Lw003V3ParamResult> readFilterMkIbeaconUuid() => readFilterBxpIbeaconUuid();
  Future<Lw003V3ParamResult> readFilterMkIbeaconAccEnable() => readFilterBxpAcc();
  Future<Lw003V3ParamResult> readFilterMkIbeaconAccMajorRange() => readFilterBxpIbeaconMajorRange();
  Future<Lw003V3ParamResult> readFilterMkIbeaconAccMinorRange() => readFilterBxpIbeaconMinorRange();
  Future<Lw003V3ParamResult> readFilterMkIbeaconAccUuid() => readFilterBxpIbeaconUuid();
  Future<Lw003V3ParamResult> readFilterBxpIbeaconEnableAlias() => readFilterBxpIbeaconEnable();
}

extension Lw003V3ProtocolNamedWriteApi on Lw003V3ProtocolApi {
  Future<bool> writeCloseEmpty() => writeParam(Lw003V3ParamKey.close, const []);
  Future<bool> writeRebootEmpty() => writeParam(Lw003V3ParamKey.reboot, const []);
  Future<bool> writeResetEmpty() => writeParam(Lw003V3ParamKey.reset, const []);
  Future<bool> writeTimeZone(List<int> data) => writeParam(Lw003V3ParamKey.timeZone, data);
  Future<bool> writeLowPowerPercent(List<int> data) => writeParam(Lw003V3ParamKey.lowPowerPercent, data);
  Future<bool> writeLowPowerPayloadEnable(List<int> data) =>
      writeParam(Lw003V3ParamKey.lowPowerPayloadEnable, data);
  Future<bool> writeLowPowerReportEnable(List<int> data) => writeLowPowerPayloadEnable(data);
  Future<bool> writeOffByButton(List<int> data) => writeParam(Lw003V3ParamKey.offByButton, data);
  Future<bool> writeShutdownPayloadEnable(List<int> data) =>
      writeParam(Lw003V3ParamKey.shutdownPayloadEnable, data);
  Future<bool> writeBleEventNotifyEnable(List<int> data) =>
      writeParam(Lw003V3ParamKey.bleEventNotifyEnable, data);
  Future<bool> writeDefaultMode(List<int> data) => writeParam(Lw003V3ParamKey.defaultMode, data);
  Future<bool> writeContinuityTransferEnable(List<int> data) =>
      writeParam(Lw003V3ParamKey.continuityTransferEnable, data);
  Future<bool> writeThSampleEnable(List<int> data) => writeParam(Lw003V3ParamKey.thSampleEnable, data);
  Future<bool> writeThSampleRate(List<int> data) => writeParam(Lw003V3ParamKey.thSampleRate, data);
  Future<bool> writeHeartbeatInterval(List<int> data) =>
      writeParam(Lw003V3ParamKey.heartbeatInterval, data);
  Future<bool> writeIndicatorStatus(List<int> data) =>
      writeParam(Lw003V3ParamKey.indicatorStatus, data);
  Future<bool> writeAdvName(List<int> data) => writeParam(Lw003V3ParamKey.advName, data);
  Future<bool> writeAdvInterval(List<int> data) => writeParam(Lw003V3ParamKey.advInterval, data);
  Future<bool> writeAdvTxPower(List<int> data) => writeParam(Lw003V3ParamKey.advTxPower, data);
  Future<bool> writeAdvTimeout(List<int> data) => writeParam(Lw003V3ParamKey.advTimeout, data);
  Future<bool> writePasswordVerifyEnable(List<int> data) =>
      writeParam(Lw003V3ParamKey.passwordVerifyEnable, data);
  Future<bool> writePassword(List<int> data) => writeParam(Lw003V3ParamKey.password, data);
  Future<bool> changePassword(List<int> data) => writePassword(data);
  Future<bool> writeDataRetentionStrategy(List<int> data) =>
      writeParam(Lw003V3ParamKey.dataRetentionStrategy, data);
  Future<bool> writeReportDataMaxLength(List<int> data) =>
      writeParam(Lw003V3ParamKey.reportDataMaxLength, data);
  Future<bool> writeScanReportStrategies(List<int> data) =>
      writeParam(Lw003V3ParamKey.scanReportStrategies, data);
  Future<bool> writeFilterDuplicateData(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterDuplicateData, data);
  Future<bool> writeFilterBleScanPhy(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterBleScanPhy, data);
  Future<bool> writeFilterRssi(List<int> data) => writeParam(Lw003V3ParamKey.filterRssi, data);
  Future<bool> writeFilterRelationship(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterRelationship, data);
  Future<bool> writeFilterMacPrecise(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterMacPrecise, data);
  Future<bool> writeFilterMacReverse(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterMacReverse, data);
  Future<bool> writeFilterMacRules(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterMacRules, data);
  Future<bool> writeFilterNamePrecise(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterNamePrecise, data);
  Future<bool> writeFilterNameReverse(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterNameReverse, data);
  Future<bool> writeFilterNameRules(List<int> data) =>
      writePacketParam(Lw003V3ParamKey.filterNameRules, data);
  Future<bool> writeFilterRawData(List<int> data) => writeParam(Lw003V3ParamKey.filterRawData, data);
  Future<bool> writeFilterIbeaconEnable(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterIbeaconEnable, data);
  Future<bool> writeFilterIbeaconMajorRange(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterIbeaconMajorRange, data);
  Future<bool> writeFilterIbeaconMinorRange(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterIbeaconMinorRange, data);
  Future<bool> writeFilterIbeaconUuid(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterIbeaconUuid, data);
  Future<bool> writeFilterEddystoneUidEnable(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterEddystoneUidEnable, data);
  Future<bool> writeFilterEddystoneUidNamespace(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterEddystoneUidNamespace, data);
  Future<bool> writeFilterEddystoneUidInstance(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterEddystoneUidInstance, data);
  Future<bool> writeFilterEddystoneUrlEnable(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterEddystoneUrlEnable, data);
  Future<bool> writeFilterEddystoneUrl(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterEddystoneUrl, data);
  Future<bool> writeFilterEddystoneTlmEnable(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterEddystoneTlmEnable, data);
  Future<bool> writeFilterEddystoneTlmVersion(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterEddystoneTlmVersion, data);
  Future<bool> writeFilterBxpIbeaconEnable(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterBxpIbeaconEnable, data);
  Future<bool> writeFilterBxpIbeaconMajorRange(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterBxpIbeaconMajorRange, data);
  Future<bool> writeFilterBxpIbeaconMinorRange(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterBxpIbeaconMinorRange, data);
  Future<bool> writeFilterBxpIbeaconUuid(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterBxpIbeaconUuid, data);
  Future<bool> writeFilterBxpDevice(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterBxpDevice, data);
  Future<bool> writeFilterBxpAcc(List<int> data) => writeParam(Lw003V3ParamKey.filterBxpAcc, data);
  Future<bool> writeFilterBxpTh(List<int> data) => writeParam(Lw003V3ParamKey.filterBxpTh, data);
  Future<bool> writeFilterBxpButtonEnable(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterBxpButtonEnable, data);
  Future<bool> writeFilterBxpButtonRules(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterBxpButtonRules, data);
  Future<bool> writeFilterBxpTagEnable(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterBxpTagEnable, data);
  Future<bool> writeFilterBxpTagPrecise(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterBxpTagPrecise, data);
  Future<bool> writeFilterBxpTagReverse(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterBxpTagReverse, data);
  Future<bool> writeFilterBxpTagRules(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterBxpTagRules, data);
  Future<bool> writeFilterOtherEnable(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterOtherEnable, data);
  Future<bool> writeFilterOtherRelationship(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterOtherRelationship, data);
  Future<bool> writeFilterOtherRules(List<int> data) =>
      writeParam(Lw003V3ParamKey.filterOtherRules, data);
  Future<bool> writeLoraRegion(List<int> data) => writeParam(Lw003V3ParamKey.loraRegion, data);
  Future<bool> writeLoraMode(List<int> data) => writeParam(Lw003V3ParamKey.loraMode, data);
  Future<bool> writeLoraDevEui(List<int> data) => writeParam(Lw003V3ParamKey.loraDevEui, data);
  Future<bool> writeLoraAppEui(List<int> data) => writeParam(Lw003V3ParamKey.loraAppEui, data);
  Future<bool> writeLoraAppKey(List<int> data) => writeParam(Lw003V3ParamKey.loraAppKey, data);
  Future<bool> writeLoraDevAddr(List<int> data) => writeParam(Lw003V3ParamKey.loraDevAddr, data);
  Future<bool> writeLoraAppSkey(List<int> data) => writeParam(Lw003V3ParamKey.loraAppSkey, data);
  Future<bool> writeLoraNwkSkey(List<int> data) => writeParam(Lw003V3ParamKey.loraNwkSkey, data);
  Future<bool> writeLoraCh(List<int> data) => writeParam(Lw003V3ParamKey.loraCh, data);
  Future<bool> writeLoraDr(List<int> data) => writeParam(Lw003V3ParamKey.loraDr, data);
  Future<bool> writeLoraUplinkStrategy(List<int> data) =>
      writeParam(Lw003V3ParamKey.loraUplinkStrategy, data);
  Future<bool> writeLoraDutycycle(List<int> data) => writeParam(Lw003V3ParamKey.loraDutycycle, data);
  Future<bool> writeLoraTimeSyncInterval(List<int> data) =>
      writeParam(Lw003V3ParamKey.loraTimeSyncInterval, data);
  Future<bool> writeLoraNetworkCheckInterval(List<int> data) =>
      writeParam(Lw003V3ParamKey.loraNetworkCheckInterval, data);
  Future<bool> writeLoraAdrAckLimit(List<int> data) =>
      writeParam(Lw003V3ParamKey.loraAdrAckLimit, data);
  Future<bool> writeLoraAdrAckDelay(List<int> data) =>
      writeParam(Lw003V3ParamKey.loraAdrAckDelay, data);
  Future<bool> writeSyncEnable(List<int> data) => writeParam(Lw003V3ParamKey.syncEnable, data);
  Future<bool> writeReadStorageData(List<int> data) =>
      writeParam(Lw003V3ParamKey.readStorageData, data);
  Future<bool> writeClearStorageData() => writeParam(Lw003V3ParamKey.clearStorageData, const []);
  Future<bool> writeClearStorageDataEmpty() => writeClearStorageData();

  Future<bool> startStorageDataRead(int days) =>
      writeReadStorageData(Lw003V3ParamHelpers.uint16Bytes(days));

  Future<bool> setStorageSyncEnabled(bool enabled) => writeSyncEnable([enabled ? 1 : 0]);
  Future<bool> writeMulticastGroupEnable(List<int> data) =>
      writeParam(Lw003V3ParamKey.multicastGroupEnable, data);
  Future<bool> writeMulticastGroupAddr(List<int> data) =>
      writeParam(Lw003V3ParamKey.multicastGroupAddr, data);
  Future<bool> writeMulticastAppSkey(List<int> data) =>
      writeParam(Lw003V3ParamKey.multicastAppSkey, data);
  Future<bool> writeMulticastNwkSkey(List<int> data) =>
      writeParam(Lw003V3ParamKey.multicastNwkSkey, data);
  Future<bool> writeDeviceInfoPayloadSettings(List<int> data) =>
      writeParam(Lw003V3ParamKey.deviceInfoPayloadSettings, data);
  Future<bool> writeEventPayloadSettings(List<int> data) =>
      writeParam(Lw003V3ParamKey.eventPayloadSettings, data);
  Future<bool> writeBeaconPayloadSettings(List<int> data) =>
      writeParam(Lw003V3ParamKey.beaconPayloadSettings, data);
  Future<bool> writeHeartbeatPayloadSettings(List<int> data) =>
      writeParam(Lw003V3ParamKey.heartbeatPayloadSettings, data);
  Future<bool> writeTimingScanImmediatelyReportDuration(List<int> data) =>
      writeParam(Lw003V3ParamKey.timingScanImmediatelyReportDuration, data);
  Future<bool> writeTimingScanImmediatelyReportTimePoint(List<int> data) =>
      writeParam(Lw003V3ParamKey.timingScanImmediatelyReportTimePoint, data);
  Future<bool> writePeriodicScanImmediatelyReportParams(List<int> data) =>
      writeParam(Lw003V3ParamKey.periodicScanImmediatelyReportParams, data);
  Future<bool> writeScanAlwaysPeriodicReportParams(List<int> data) =>
      writeParam(Lw003V3ParamKey.scanAlwaysPeriodicReportParams, data);
  Future<bool> writePeriodicScanPeriodicReportParams(List<int> data) =>
      writeParam(Lw003V3ParamKey.periodicScanPeriodicReportParams, data);
  Future<bool> writeScanAlwaysTimingReportTimePoint(List<int> data) =>
      writeParam(Lw003V3ParamKey.scanAlwaysTimingReportTimePoint, data);
  Future<bool> writeTimingScanTimingReportParams(List<int> data) =>
      writeParam(Lw003V3ParamKey.timingScanTimingReportParams, data);
  Future<bool> writeTimingScanTimingReportScanTimePoint(List<int> data) =>
      writeParam(Lw003V3ParamKey.timingScanTimingReportScanTimePoint, data);
  Future<bool> writeTimingScanTimingReportReportTimePoint(List<int> data) =>
      writeParam(Lw003V3ParamKey.timingScanTimingReportReportTimePoint, data);
  Future<bool> writePeriodicScanTimingReportParams(List<int> data) =>
      writeParam(Lw003V3ParamKey.periodicScanTimingReportParams, data);
  Future<bool> writePeriodicScanTimingReportReportTimePoint(List<int> data) =>
      writeParam(Lw003V3ParamKey.periodicScanTimingReportReportTimePoint, data);
  Future<bool> writePayloadParam(Lw003V3ParamKey key, List<int> data) => writeParam(key, data);
  Future<bool> writePayloadOtherDataBlock(List<int> data) =>
      writeParam(Lw003V3ParamKey.payloadOtherDataBlock, data);

  Future<bool> writeFilterMkIbeaconEnable(List<int> data) => writeFilterBxpIbeaconEnable(data);
  Future<bool> writeFilterMkIbeaconMajorRange(List<int> data) =>
      writeFilterBxpIbeaconMajorRange(data);
  Future<bool> writeFilterMkIbeaconMinorRange(List<int> data) =>
      writeFilterBxpIbeaconMinorRange(data);
  Future<bool> writeFilterMkIbeaconUuid(List<int> data) => writeFilterBxpIbeaconUuid(data);
  Future<bool> writeFilterMkIbeaconAccEnable(List<int> data) => writeFilterBxpAcc(data);
  Future<bool> writeFilterMkIbeaconAccMajorRange(List<int> data) =>
      writeFilterBxpIbeaconMajorRange(data);
  Future<bool> writeFilterMkIbeaconAccMinorRange(List<int> data) =>
      writeFilterBxpIbeaconMinorRange(data);
  Future<bool> writeFilterMkIbeaconAccUuid(List<int> data) => writeFilterBxpIbeaconUuid(data);
  Future<bool> writeFilterBxpIbeaconEnableAlias(List<int> data) => writeFilterBxpIbeaconEnable(data);
}
