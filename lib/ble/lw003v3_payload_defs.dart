import 'lw003v3_param_key.dart';

class Lw003V3PayloadFlagOption {
  const Lw003V3PayloadFlagOption({required this.mask, required this.label});

  final int mask;
  final String label;
}

class Lw003V3PayloadContentDef {
  const Lw003V3PayloadContentDef({
    required this.title,
    required this.key,
    required this.byteCount,
    required this.options,
  });

  final String title;
  final Lw003V3ParamKey key;
  final int byteCount;
  final List<Lw003V3PayloadFlagOption> options;
}

class Lw003V3PayloadDefs {
  Lw003V3PayloadDefs._();

  static const iBeacon = Lw003V3PayloadContentDef(
    title: 'iBeacon Content',
    key: Lw003V3ParamKey.payloadIbeaconContent,
    byteCount: 2,
    options: [
      Lw003V3PayloadFlagOption(mask: 0x01, label: 'MAC'),
      Lw003V3PayloadFlagOption(mask: 0x02, label: 'RSSI'),
      Lw003V3PayloadFlagOption(mask: 0x04, label: 'Timestamp'),
      Lw003V3PayloadFlagOption(mask: 0x08, label: 'UUID'),
      Lw003V3PayloadFlagOption(mask: 0x10, label: 'Major'),
      Lw003V3PayloadFlagOption(mask: 0x20, label: 'Minor'),
      Lw003V3PayloadFlagOption(mask: 0x40, label: 'RSSI@1m'),
      Lw003V3PayloadFlagOption(mask: 0x80, label: 'Raw Data(ADV)'),
      Lw003V3PayloadFlagOption(mask: 0x100, label: 'Raw Data(RESP)'),
    ],
  );

  static const eddystoneUid = Lw003V3PayloadContentDef(
    title: 'Eddystone-UID Content',
    key: Lw003V3ParamKey.payloadEddystoneUidContent,
    byteCount: 1,
    options: [
      Lw003V3PayloadFlagOption(mask: 0x01, label: 'MAC'),
      Lw003V3PayloadFlagOption(mask: 0x02, label: 'RSSI'),
      Lw003V3PayloadFlagOption(mask: 0x04, label: 'Timestamp'),
      Lw003V3PayloadFlagOption(mask: 0x08, label: 'RSSI@0m'),
      Lw003V3PayloadFlagOption(mask: 0x10, label: 'Namespace'),
      Lw003V3PayloadFlagOption(mask: 0x20, label: 'Instance'),
      Lw003V3PayloadFlagOption(mask: 0x40, label: 'Raw Data(ADV)'),
      Lw003V3PayloadFlagOption(mask: 0x80, label: 'Raw Data(RESP)'),
    ],
  );

  static const eddystoneUrl = Lw003V3PayloadContentDef(
    title: 'Eddystone-URL Content',
    key: Lw003V3ParamKey.payloadEddystoneUrlContent,
    byteCount: 1,
    options: [
      Lw003V3PayloadFlagOption(mask: 0x01, label: 'MAC'),
      Lw003V3PayloadFlagOption(mask: 0x02, label: 'RSSI'),
      Lw003V3PayloadFlagOption(mask: 0x04, label: 'Timestamp'),
      Lw003V3PayloadFlagOption(mask: 0x08, label: 'RSSI@0m'),
      Lw003V3PayloadFlagOption(mask: 0x10, label: 'URL'),
      Lw003V3PayloadFlagOption(mask: 0x20, label: 'Raw Data(ADV)'),
      Lw003V3PayloadFlagOption(mask: 0x40, label: 'Raw Data(RESP)'),
    ],
  );

  static const eddystoneTlm = Lw003V3PayloadContentDef(
    title: 'Eddystone-TLM Content',
    key: Lw003V3ParamKey.payloadEddystoneTlmContent,
    byteCount: 2,
    options: [
      Lw003V3PayloadFlagOption(mask: 0x01, label: 'MAC'),
      Lw003V3PayloadFlagOption(mask: 0x02, label: 'RSSI'),
      Lw003V3PayloadFlagOption(mask: 0x04, label: 'Timestamp'),
      Lw003V3PayloadFlagOption(mask: 0x08, label: 'TLM Version'),
      Lw003V3PayloadFlagOption(mask: 0x10, label: 'Battery Voltage'),
      Lw003V3PayloadFlagOption(mask: 0x20, label: 'Temperature'),
      Lw003V3PayloadFlagOption(mask: 0x40, label: 'ADV Count'),
      Lw003V3PayloadFlagOption(mask: 0x80, label: 'SEC Count'),
      Lw003V3PayloadFlagOption(mask: 0x100, label: 'Raw Data(ADV)'),
      Lw003V3PayloadFlagOption(mask: 0x200, label: 'Raw Data(RESP)'),
    ],
  );

  static const bxpIBeacon = Lw003V3PayloadContentDef(
    title: 'BXP-iBeacon Content',
    key: Lw003V3ParamKey.payloadBxpIbeaconContent,
    byteCount: 2,
    options: [
      Lw003V3PayloadFlagOption(mask: 0x01, label: 'MAC'),
      Lw003V3PayloadFlagOption(mask: 0x02, label: 'RSSI'),
      Lw003V3PayloadFlagOption(mask: 0x04, label: 'Timestamp'),
      Lw003V3PayloadFlagOption(mask: 0x08, label: 'UUID'),
      Lw003V3PayloadFlagOption(mask: 0x10, label: 'Major'),
      Lw003V3PayloadFlagOption(mask: 0x20, label: 'Minor'),
      Lw003V3PayloadFlagOption(mask: 0x40, label: 'RSSI@1m'),
      Lw003V3PayloadFlagOption(mask: 0x80, label: 'TX Power'),
      Lw003V3PayloadFlagOption(mask: 0x100, label: 'ADV Interval'),
      Lw003V3PayloadFlagOption(mask: 0x200, label: 'Raw Data(ADV)'),
      Lw003V3PayloadFlagOption(mask: 0x400, label: 'Raw Data(RESP)'),
    ],
  );

  static const bxpDeviceInfo = Lw003V3PayloadContentDef(
    title: 'BXP-DeviceInfo Content',
    key: Lw003V3ParamKey.payloadBxpDeviceInfoContent,
    byteCount: 2,
    options: [
      Lw003V3PayloadFlagOption(mask: 0x01, label: 'MAC'),
      Lw003V3PayloadFlagOption(mask: 0x02, label: 'RSSI'),
      Lw003V3PayloadFlagOption(mask: 0x04, label: 'Timestamp'),
      Lw003V3PayloadFlagOption(mask: 0x08, label: 'TX Power'),
      Lw003V3PayloadFlagOption(mask: 0x10, label: 'Ranging Data'),
      Lw003V3PayloadFlagOption(mask: 0x20, label: 'ADV Interval'),
      Lw003V3PayloadFlagOption(mask: 0x40, label: 'Battery Voltage'),
      Lw003V3PayloadFlagOption(mask: 0x80, label: 'Device Property'),
      Lw003V3PayloadFlagOption(mask: 0x100, label: 'Switch Status'),
      Lw003V3PayloadFlagOption(mask: 0x200, label: 'Firmware Version'),
      Lw003V3PayloadFlagOption(mask: 0x400, label: 'Device Name'),
      Lw003V3PayloadFlagOption(mask: 0x800, label: 'Raw Data(ADV)'),
      Lw003V3PayloadFlagOption(mask: 0x1000, label: 'Raw Data(RESP)'),
    ],
  );

  static const bxpAcc = Lw003V3PayloadContentDef(
    title: 'BXP-ACC Content',
    key: Lw003V3ParamKey.payloadBxpAccContent,
    byteCount: 2,
    options: [
      Lw003V3PayloadFlagOption(mask: 0x01, label: 'MAC'),
      Lw003V3PayloadFlagOption(mask: 0x02, label: 'RSSI'),
      Lw003V3PayloadFlagOption(mask: 0x04, label: 'Timestamp'),
      Lw003V3PayloadFlagOption(mask: 0x08, label: 'TX Power'),
      Lw003V3PayloadFlagOption(mask: 0x10, label: 'Ranging Data'),
      Lw003V3PayloadFlagOption(mask: 0x20, label: 'ADV Interval'),
      Lw003V3PayloadFlagOption(mask: 0x40, label: 'Battery Voltage'),
      Lw003V3PayloadFlagOption(mask: 0x80, label: 'Sample Rate'),
      Lw003V3PayloadFlagOption(mask: 0x100, label: 'Full Scale'),
      Lw003V3PayloadFlagOption(mask: 0x200, label: 'Motion Threshold'),
      Lw003V3PayloadFlagOption(mask: 0x400, label: '3-Axis Data'),
      Lw003V3PayloadFlagOption(mask: 0x800, label: 'Raw Data(ADV)'),
      Lw003V3PayloadFlagOption(mask: 0x1000, label: 'Raw Data(RESP)'),
    ],
  );

  static const bxpTh = Lw003V3PayloadContentDef(
    title: 'BXP-T&H Content',
    key: Lw003V3ParamKey.payloadBxpThContent,
    byteCount: 2,
    options: [
      Lw003V3PayloadFlagOption(mask: 0x01, label: 'MAC'),
      Lw003V3PayloadFlagOption(mask: 0x02, label: 'RSSI'),
      Lw003V3PayloadFlagOption(mask: 0x04, label: 'Timestamp'),
      Lw003V3PayloadFlagOption(mask: 0x08, label: 'TX Power'),
      Lw003V3PayloadFlagOption(mask: 0x10, label: 'Ranging Data'),
      Lw003V3PayloadFlagOption(mask: 0x20, label: 'ADV Interval'),
      Lw003V3PayloadFlagOption(mask: 0x40, label: 'Battery Voltage'),
      Lw003V3PayloadFlagOption(mask: 0x80, label: 'Temperature'),
      Lw003V3PayloadFlagOption(mask: 0x100, label: 'Humidity'),
      Lw003V3PayloadFlagOption(mask: 0x200, label: 'Raw Data(ADV)'),
      Lw003V3PayloadFlagOption(mask: 0x400, label: 'Raw Data(RESP)'),
    ],
  );

  static const bxpButton = Lw003V3PayloadContentDef(
    title: 'BXP-Button Content',
    key: Lw003V3ParamKey.payloadBxpButtonContent,
    byteCount: 3,
    options: [
      Lw003V3PayloadFlagOption(mask: 0x01, label: 'MAC'),
      Lw003V3PayloadFlagOption(mask: 0x02, label: 'RSSI'),
      Lw003V3PayloadFlagOption(mask: 0x04, label: 'Timestamp'),
      Lw003V3PayloadFlagOption(mask: 0x08, label: 'Frame Type'),
      Lw003V3PayloadFlagOption(mask: 0x10, label: 'Status Flag'),
      Lw003V3PayloadFlagOption(mask: 0x20, label: 'Trigger Count'),
      Lw003V3PayloadFlagOption(mask: 0x40, label: 'Device ID'),
      Lw003V3PayloadFlagOption(mask: 0x80, label: 'Firmware Type'),
      Lw003V3PayloadFlagOption(mask: 0x100, label: 'Device Name'),
      Lw003V3PayloadFlagOption(mask: 0x200, label: 'Full Scale'),
      Lw003V3PayloadFlagOption(mask: 0x400, label: 'Motion Threshold'),
      Lw003V3PayloadFlagOption(mask: 0x800, label: '3-axis Data'),
      Lw003V3PayloadFlagOption(mask: 0x1000, label: 'Temperature'),
      Lw003V3PayloadFlagOption(mask: 0x2000, label: 'Ranging Data'),
      Lw003V3PayloadFlagOption(mask: 0x4000, label: 'Battery Voltage'),
      Lw003V3PayloadFlagOption(mask: 0x8000, label: 'TX Power'),
      Lw003V3PayloadFlagOption(mask: 0x10000, label: 'Raw Data(ADV)'),
      Lw003V3PayloadFlagOption(mask: 0x20000, label: 'Raw Data(RESP)'),
    ],
  );

  static const bxpTag = Lw003V3PayloadContentDef(
    title: 'BXP-Tag Content',
    key: Lw003V3ParamKey.payloadBxpTagContent,
    byteCount: 2,
    options: [
      Lw003V3PayloadFlagOption(mask: 0x01, label: 'MAC'),
      Lw003V3PayloadFlagOption(mask: 0x02, label: 'RSSI'),
      Lw003V3PayloadFlagOption(mask: 0x04, label: 'Timestamp'),
      Lw003V3PayloadFlagOption(mask: 0x08, label: 'Sensor Status'),
      Lw003V3PayloadFlagOption(mask: 0x10, label: 'Hall Trigger Count'),
      Lw003V3PayloadFlagOption(mask: 0x20, label: 'Motion Trigger Count'),
      Lw003V3PayloadFlagOption(mask: 0x40, label: '3-Axis Data'),
      Lw003V3PayloadFlagOption(mask: 0x80, label: 'Battery Voltage'),
      Lw003V3PayloadFlagOption(mask: 0x100, label: 'Tag ID'),
      Lw003V3PayloadFlagOption(mask: 0x200, label: 'Device Name'),
      Lw003V3PayloadFlagOption(mask: 0x400, label: 'Raw Data(ADV)'),
      Lw003V3PayloadFlagOption(mask: 0x800, label: 'Raw Data(RESP)'),
    ],
  );

  static const otherType = Lw003V3PayloadContentDef(
    title: 'Other Type Content',
    key: Lw003V3ParamKey.payloadOtherContent,
    byteCount: 1,
    options: [
      Lw003V3PayloadFlagOption(mask: 0x01, label: 'MAC Address'),
      Lw003V3PayloadFlagOption(mask: 0x02, label: 'RSSI'),
      Lw003V3PayloadFlagOption(mask: 0x04, label: 'Timestamp'),
      Lw003V3PayloadFlagOption(mask: 0x08, label: 'Raw data - Advertising'),
      Lw003V3PayloadFlagOption(mask: 0x10, label: 'Raw data - Response'),
    ],
  );

  static const hubItems = [
    iBeacon,
    eddystoneUid,
    eddystoneUrl,
    eddystoneTlm,
    bxpIBeacon,
    bxpDeviceInfo,
    bxpAcc,
    bxpTh,
    bxpButton,
    bxpTag,
    otherType,
  ];
}
