import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'preview/download_png.dart';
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

/// Phone-frame designs. The frame is decoration only — the screen
/// inside always renders at the real device size.
enum FrameStyle { punchHole, dynamicIsland, notch, minimal, none }

const frameStyles = <(FrameStyle, String)>[
  (FrameStyle.punchHole, 'Punch-hole (Redmi / Pixel)'),
  (FrameStyle.dynamicIsland, 'Dynamic Island (iPhone)'),
  (FrameStyle.notch, 'Notch'),
  (FrameStyle.minimal, 'Minimal border'),
  (FrameStyle.none, 'No frame'),
];

const frameColors = <(String, Color)>[
  ('Black', Colors.black),
  ('Titanium', Color(0xFF8A8D93)),
  ('Teal', Color(0xFF0E7C66)),
  ('White', Color(0xFFF2F2F2)),
];

class PreviewApp extends StatefulWidget {
  const PreviewApp({super.key});

  @override
  State<PreviewApp> createState() => _PreviewAppState();
}

class _PreviewAppState extends State<PreviewApp> {
  // The VS Code extension deep-links a screen with ?screen=<name>.
  int _screen = () {
    final wanted = Uri.base.queryParameters['screen'];
    final i = previewRegistry.indexWhere((e) => e.name == wanted);
    return i < 0 ? 0 : i;
  }();
  int _device = 0;
  bool _dark = false;
  double _textScale = 1.0;
  bool _allDevices = false;
  FrameStyle _frame = FrameStyle.values.firstWhere(
    (f) => f.name == Uri.base.queryParameters['frame'],
    orElse: () => FrameStyle.punchHole,
  );
  int _frameColor = 0;
  double? _zoom; // null = fit panel
  bool _showControls = true;
  final _shotKey = GlobalKey();

  Future<void> _screenshot() async {
    final boundary =
        _shotKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null || !mounted) return;
    final name = previewRegistry[_screen].name
        .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-')
        .toLowerCase();
    final ok = downloadPng(data.buffer.asUint8List(), 'peek-$name.png');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
          ? 'Screenshot downloaded: peek-$name.png'
          : 'Screenshot captured (download works in the web preview).'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final device = devices[_device];
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Flutter UI Peek — preview'),
          actions: [
            IconButton(
              tooltip: _showControls ? 'Hide controls' : 'Show controls',
              icon: Icon(_showControls
                  ? Icons.view_sidebar_outlined
                  : Icons.phone_iphone_outlined),
              onPressed: () =>
                  setState(() => _showControls = !_showControls),
            ),
          ],
        ),
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_showControls) SizedBox(
              width: 240,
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
                  const Text('Frame design'),
                  DropdownButton<FrameStyle>(
                    value: _frame,
                    isExpanded: true,
                    items: [
                      for (final f in frameStyles)
                        DropdownMenuItem(value: f.$1, child: Text(f.$2)),
                    ],
                    onChanged: (v) => setState(() => _frame = v!),
                  ),
                  const Text('Frame color'),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (var i = 0; i < frameColors.length; i++)
                        ChoiceChip(
                          label: Text(frameColors[i].$1),
                          selected: _frameColor == i,
                          onSelected: (_) =>
                              setState(() => _frameColor = i),
                        ),
                    ],
                  ),
                  Row(children: [
                    const Text('Zoom'),
                    const Spacer(),
                    TextButton(
                      onPressed: () => setState(() => _zoom = null),
                      child: const Text('Fit'),
                    ),
                  ]),
                  Slider(
                    value: _zoom ?? 0.7,
                    min: 0.3,
                    max: 1.2,
                    divisions: 18,
                    label: _zoom == null
                        ? 'Fit'
                        : '${(_zoom! * 100).round()}%',
                    onChanged: (v) => setState(() => _zoom = v),
                  ),
                  SwitchListTile(
                    value: _allDevices,
                    onChanged: (v) => setState(() => _allDevices = v),
                    title: const Text('All devices'),
                  ),
                  FilledButton.icon(
                    onPressed: _screenshot,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Screenshot PNG'),
                  ),
                  const SizedBox(height: 12),
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        'Overflow = yellow/black stripes on the edge '
                        'that ran out of room (debug preview). Try '
                        'Small phone + text scale 2.0x to hunt it.\n\n'
                        'Preview only. Native plugins need mocks; '
                        'final test on a real phone.',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_showControls) const VerticalDivider(width: 1),
            Expanded(
              child: LayoutBuilder(builder: (context, box) {
                final fitW = (box.maxWidth - 32) / (device.size.width + 24);
                final fitH = (box.maxHeight - 32) / (device.size.height + 24);
                final zoom = _zoom ?? [fitW, fitH, 1.0].reduce((a, b) => a < b ? a : b);
                Widget scaled(Widget w, Size sz) => SizedBox(
                      width: (sz.width + 24) * zoom,
                      height: (sz.height + 24) * zoom,
                      child: FittedBox(fit: BoxFit.contain, child: w),
                    );
                return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: _allDevices
                    ? Wrap(
                        spacing: 24,
                        runSpacing: 24,
                        children: [
                          for (final d in devices)
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(d.name),
                                const SizedBox(height: 8),
                                scaled(_PhoneFrame(
                                  size: d.size,
                                  dark: _dark,
                                  textScale: _textScale,
                                  frame: _frame,
                                  frameColor: frameColors[_frameColor].$2,
                                  child: Builder(
                                      builder: previewRegistry[_screen].builder),
                                ), d.size),
                              ],
                            ),
                        ],
                      )
                    : Center(
                        child: scaled(RepaintBoundary(
                          key: _shotKey,
                          child: _PhoneFrame(
                            size: device.size,
                            dark: _dark,
                            textScale: _textScale,
                            frame: _frame,
                            frameColor: frameColors[_frameColor].$2,
                            child: Builder(
                                builder: previewRegistry[_screen].builder),
                          ),
                        ), device.size),
                      ),
                );
              }),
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
    this.frame = FrameStyle.punchHole,
    this.frameColor = Colors.black,
  });

  final Size size;
  final bool dark;
  final double textScale;
  final Widget child;
  final FrameStyle frame;
  final Color frameColor;

  Widget _screen() {
    return MediaQuery(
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
    );
  }

  Widget _cutout() {
    switch (frame) {
      case FrameStyle.punchHole:
        return Positioned(
          top: 10,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      case FrameStyle.dynamicIsland:
        return Positioned(
          top: 10,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 110,
              height: 28,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        );
      case FrameStyle.notch:
        return Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 150,
              height: 24,
              decoration: const BoxDecoration(
                color: Colors.black,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(16)),
              ),
            ),
          ),
        );
      case FrameStyle.minimal:
      case FrameStyle.none:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (frame == FrameStyle.none) {
      return SizedBox(width: size.width, height: size.height, child: _screen());
    }
    final minimal = frame == FrameStyle.minimal;
    final bezel = minimal ? 4.0 : 12.0;
    final radius = minimal ? 12.0 : 40.0;
    return Container(
      width: size.width + bezel * 2,
      padding: EdgeInsets.all(bezel),
      decoration: BoxDecoration(
        color: frameColor,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - 10),
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: Stack(children: [_screen(), _cutout()]),
        ),
      ),
    );
  }
}
