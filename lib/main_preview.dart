import 'package:flutter/material.dart';

import 'preview/preview_registry.dart';

/// preview entrypoint. Run with:
///   flutter run -d web-server -t lib/main_preview.dart --web-port 8080
/// Production main.dart is untouched.
void main() => runApp(const PreviewApp());

class DeviceSize {
  const DeviceSize(this.name, this.size);
  final String name;
  final Size size;
}

const devices = <DeviceSize>[
  DeviceSize('Redmi Note 13 Pro · 393×873', Size(393, 873)),
  DeviceSize('Small phone · 360×640', Size(360, 640)),
  DeviceSize('Pixel · 412×915', Size(412, 915)),
  DeviceSize('Tablet · 800×1280', Size(800, 1280)),
];

class PreviewApp extends StatefulWidget {
  const PreviewApp({super.key});

  @override
  State<PreviewApp> createState() => _PreviewAppState();
}

class _PreviewAppState extends State<PreviewApp> {
  int _screen = 0;
  int _device = 0;
  bool _dark = false;
  double _textScale = 1.0;

  @override
  Widget build(BuildContext context) {
    final device = devices[_device];
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: Scaffold(
        appBar: AppBar(title: const Text('Flutter UI Peek — preview')),
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 280,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text('Screen (manual register)'),
                  RadioGroup<int>(
                    groupValue: _screen,
                    onChanged: (v) => setState(() => _screen = v!),
                    child: Column(
                      children: [
                        for (var i = 0; i < previewRegistry.length; i++)
                          RadioListTile<int>(
                            value: i,
                            title: Text(previewRegistry[i].name),
                          ),
                      ],
                    ),
                  ),
                  const Divider(),
                  const Text('Device'),
                  DropdownButton<int>(
                    value: _device,
                    isExpanded: true,
                    items: [
                      for (var i = 0; i < devices.length; i++)
                        DropdownMenuItem(value: i, child: Text(devices[i].name)),
                    ],
                    onChanged: (v) => setState(() => _device = v!),
                  ),
                  SwitchListTile(
                    value: _dark,
                    onChanged: (v) => setState(() => _dark = v),
                    title: const Text('Dark theme'),
                  ),
                  Text('Text scale ${_textScale.toStringAsFixed(1)}x'),
                  Slider(
                    value: _textScale,
                    min: 0.8,
                    max: 2.0,
                    divisions: 12,
                    onChanged: (v) => setState(() => _textScale = v),
                  ),
                  const Text(
                    'Preview only. Native plugins need mocks; '
                    'final test on a real phone.',
                  ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: _PhoneFrame(
                    size: device.size,
                    dark: _dark,
                    textScale: _textScale,
                    child: Builder(builder: previewRegistry[_screen].builder),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({
    required this.size,
    required this.dark,
    required this.textScale,
    required this.child,
  });

  final Size size;
  final bool dark;
  final double textScale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.width + 24,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(40),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(textScale),
              platformBrightness: dark ? Brightness.dark : Brightness.light,
              padding: const EdgeInsets.only(top: 24),
            ),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                useMaterial3: true,
                colorSchemeSeed: const Color(0xFF0E7C66),
              ),
              darkTheme: ThemeData(
                useMaterial3: true,
                brightness: Brightness.dark,
                colorSchemeSeed: const Color(0xFF0E7C66),
              ),
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
              home: child,
            ),
          ),
        ),
      ),
    );
  }
}
