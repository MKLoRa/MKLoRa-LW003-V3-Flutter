import 'package:flutter/material.dart';

import '../../../../ble/lw003v3.dart';
import '../../../widgets/device_detail/settings_widgets.dart';
import 'payload_flag_settings_page.dart';
import 'payload_other_type_page.dart';

class PayloadContentSelectionPage extends StatelessWidget {
  const PayloadContentSelectionPage({super.key, required this.session});

  final Lw003V3DeviceSession session;

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Payload Content Selection',
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          for (final def in Lw003V3PayloadDefs.hubItems)
            SettingsCard(
              child: SettingsNavRow(
                title: def.title,
                onTap: () {
                  final page = def == Lw003V3PayloadDefs.otherType
                      ? PayloadOtherTypePage(session: session)
                      : PayloadFlagSettingsPage(session: session, def: def);
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
                },
              ),
            ),
        ],
      ),
    );
  }
}
