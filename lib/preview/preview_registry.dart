import 'package:flutter/widgets.dart';

import 'sample_screens.dart';

/// One manually registered preview. No auto-detect in M0/V1:
/// the developer lists screens here with sample data.
class PreviewEntry {
  const PreviewEntry(this.name, this.builder);
  final String name;
  final WidgetBuilder builder;
}

const previewRegistry = <PreviewEntry>[
  PreviewEntry('Home (sample data)', _home),
  PreviewEntry('Empty state', _empty),
  PreviewEntry('Settings', _settings),
];

Widget _home(BuildContext context) => const SampleHomeScreen();
Widget _empty(BuildContext context) => const SampleEmptyScreen();
Widget _settings(BuildContext context) => const SampleSettingsScreen();
