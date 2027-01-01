import 'package:flutter/widgets.dart';

import 'sample_screens.dart';

/// One manually registered preview. No auto-detect in M0/V1:
/// the developer lists screens here with sample data.
class PreviewEntry {
  const PreviewEntry(this.name, this.builder);
  final String name;
  final WidgetBuilder builder;
}

// One screen, several sample-data states: register each state as its
// own entry (empty / loading / error / success) so they are one tap
// apart in the preview. No auto-detect — this list is the register.
const previewRegistry = <PreviewEntry>[
  PreviewEntry('Home (sample data)', _home),
  PreviewEntry('Home (empty)', _empty),
  PreviewEntry('Home (loading)', _loading),
  PreviewEntry('Home (error)', _error),
  PreviewEntry('Sale (success)', _success),
  PreviewEntry('Settings', _settings),
];

Widget _home(BuildContext context) => const SampleHomeScreen();
Widget _empty(BuildContext context) => const SampleEmptyScreen();
Widget _settings(BuildContext context) => const SampleSettingsScreen();
Widget _loading(BuildContext context) => const SampleLoadingScreen();
Widget _error(BuildContext context) => const SampleErrorScreen();
Widget _success(BuildContext context) => const SampleSuccessScreen();
