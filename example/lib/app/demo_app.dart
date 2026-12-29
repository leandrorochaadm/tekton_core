import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:tekton_core/tekton_core.dart';

import '../screens/charts_gallery_screen.dart';
import 'demo_settings.dart';

/// The demo app: the theme of the chosen brand, the 480 px column on wide screens and simulated reduce motion.
class DemoApp extends StatefulWidget {
  const DemoApp({super.key, this.settings, this.frameEnabled = kIsWeb});

  /// Injected by tests; the app creates its own otherwise.
  final DemoSettings? settings;

  /// Turns the 480 px column on; web only by default. Tests run off the web and turn it on.
  final bool frameEnabled;

  @override
  State<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<DemoApp> {
  late final bool _ownsSettings = widget.settings == null;
  late final DemoSettings _settings = _ownsSettings ? DemoSettings() : widget.settings!;

  @override
  void dispose() {
    if (_ownsSettings) _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _settings,
        builder: (context, _) => MaterialApp(
          title: 'Galeria de gráficos',
          debugShowCheckedModeBanner: false,
          theme: _settings.brand.light,
          darkTheme: _settings.brand.dark,
          themeMode: _settings.themeMode,
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          // The frame goes inside: it overrides the MediaQuery size with the column width, and must not be undone.
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: MediaQuery.disableAnimationsOf(context) || _settings.reduceMotion,
            ),
            child: AppWidthFrame(enabled: widget.frameEnabled, child: child!),
          ),
          home: ChartsGalleryScreen(settings: _settings),
        ),
      );
}
