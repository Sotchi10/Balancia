import 'package:device_preview/device_preview.dart';
import 'package:device_preview/presets.dart';
import 'package:flutter/material.dart';

import 'services/balancia_session.dart';
import 'ui/onboarding/income_setup_screen.dart';
import 'ui/navigation/overview_screen.dart';
import 'ui/theme/app_theme.dart';

void main() async {
  DevicePreview.enable();

  await DevicePreview.maybeController?.applyPreset(DevicePresets.iPhone16);

  runApp(const BalanciaApp());
}

class BalanciaApp extends StatelessWidget {
  const BalanciaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Balancia',
      debugShowCheckedModeBanner: false,
      theme: balanciaTheme(),
      home: const IncomeSetupScreen(),
      routes: {
        '/overview': (context) => OverviewScreen(
          session:
              ModalRoute.settingsOf(context)?.arguments as BalanciaSession?,
        ),
      },
    );
  }
}
