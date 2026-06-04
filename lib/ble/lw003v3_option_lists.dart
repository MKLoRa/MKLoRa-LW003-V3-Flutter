class Lw003V3OptionLists {
  Lw003V3OptionLists._();

  static const loraUploadMode = ['ABP', 'OTAA'];
  static const loraRegions = [
    'AS923',
    'AU915',
    'CN470',
    'CN779',
    'EU433',
    'EU868',
    'KR920',
    'IN865',
    'US915',
    'RU864',
  ];

  static const scanReportStrategies = [
    'No scan no report',
    'Timing scan & Immediately report',
    'Periodic scan & Immediately report',
    'Scan always & Periodic report',
    'Periodic scan & Periodic report',
    'Scan always & Timing report',
    'Timing scan & Timing report',
    'Periodic scan & Timing report',
  ];

  static const dataRetentionStrategies = [
    'Next Cycle Priority',
    'Current Cycle Priority',
    'Discard New Data',
  ];

  static const reportDataMaxLengths = [
    'Level 1',
    'Level 2',
    'Level 3',
    'Level 4',
    'Level 5',
  ];

  static const defaultOperatingModes = [
    'OFF',
    'ON',
    'Revert to last mode',
  ];

  static const lowPowerPercents = ['10%', '20%', '30%', '40%', '50%'];
  static const duplicateDataFilters = ['No', 'MAC', 'MAC+Data Type', 'MAC+Raw Data'];
  static const bleScanPhyTypes = [
    '1M PHY(BLE 4.x)',
    '1M PHY(BLE 5)',
    '1M PHY(BLE 4.x + BLE 5)',
    'Coded PHY(BLE 5)',
  ];

  static const filterRelationship = [
    'Null',
    'Only MAC',
    'Only ADV Name',
    'Only Raw Data',
    'ADV Name&Raw Data',
    'MAC&ADV Name&Raw Data',
    'ADV Name | Raw Data',
  ];

  static const txPowerLevels = [-40, -20, -16, -12, -8, -4, 0, 3, 4];

  static List<String> timeZones() {
    final zones = <String>[];
    for (var i = -24; i <= 28; i++) {
      if (i < 0) {
        if (i % 2 == 0) {
          zones.add('UTC${i ~/ 2}');
        } else {
          zones.add(i < -1 ? 'UTC${(i + 1) ~/ 2}:30' : 'UTC-0:30');
        }
      } else if (i == 0) {
        zones.add('UTC');
      } else if (i % 2 == 0) {
        zones.add('UTC+${i ~/ 2}');
      } else {
        zones.add('UTC+${(i - 1) ~/ 2}:30');
      }
    }
    return zones;
  }

  static int regionPickerToDevice(int index) => index;
  static int regionDeviceToPicker(int value) => value;
}
