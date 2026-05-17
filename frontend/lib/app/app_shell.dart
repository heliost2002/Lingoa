import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lingora_frontend/presentation/screens/main_screens.dart';
import 'package:lingora_frontend/core/providers/theme_provider.dart';
import 'package:lingora_frontend/core/providers/voice_prefs.dart';
import 'package:lingora_frontend/core/providers/language_prefs.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/presentation/widgets/common/language_selection_page.dart';
import 'package:lingora_frontend/presentation/screens/login/login_page.dart';

class LingoraApp extends StatelessWidget {
  const LingoraApp({super.key});

  ThemeData _buildTheme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF2F66EE),
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
      ),
      cardColor: scheme.surfaceContainerHighest,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()..load()),
        ChangeNotifierProvider(create: (_) => VoicePrefs()..load()),
        ChangeNotifierProvider(create: (_) => LanguagePrefs()..load()),
      ],
      child: Consumer<ThemeController>(
        builder: (context, themeController, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Lingora',
            themeMode: themeController.themeMode,
            theme: _buildTheme(Brightness.light),
            darkTheme: _buildTheme(Brightness.dark),
            home: AuthGate(
              themeMode: themeController.themeMode,
              onThemeModeChanged: (mode) {
                themeController.setThemeMode(mode);
              },
            ),
          );
        },
      ),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _isAuthenticated = false;
  String? _token;
  bool _forceOnboarding = false;

  void _onAuthenticated(String token, {required bool isLogin}) {
    setState(() {
      _isAuthenticated = true;
      _token = token;
      _forceOnboarding = !isLogin;
    });
  }

  void _onLogout() {
    setState(() {
      _isAuthenticated = false;
      _token = null;
      _forceOnboarding = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final languagePrefs = context.watch<LanguagePrefs>();
    final nativeLanguage = languagePrefs.nativeLanguage;

    if (!_isAuthenticated) {
      return LoginScreen(
        onAuthenticated: _onAuthenticated,
        uiLanguage: nativeLanguage,
      );
    }
    return OnboardingGate(
      token: _token,
      onLogout: _onLogout,
      onLanguageReady: (lang) {
        languagePrefs.setNativeLanguage(lang);
      },
      nativeLanguage: nativeLanguage,
      forceSetup: _forceOnboarding,
      themeMode: widget.themeMode,
      onThemeModeChanged: widget.onThemeModeChanged,
    );
  }
}

class OnboardingGate extends StatefulWidget {
  const OnboardingGate({
    super.key,
    required this.token,
    required this.onLogout,
    required this.onLanguageReady,
    required this.nativeLanguage,
    required this.forceSetup,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final String? token;
  final VoidCallback onLogout;
  final ValueChanged<String> onLanguageReady;
  final String nativeLanguage;
  final bool forceSetup;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  bool _loading = true;
  bool _needsSetup = false;
  late bool _forceSetup;

  @override
  void initState() {
    super.initState();
    _forceSetup = widget.forceSetup;
    _checkProfile();
  }

  Future<void> _checkProfile() async {
    final token = widget.token;
    if (token == null || token.isEmpty) {
      setState(() => _loading = false);
      return;
    }
    try {
      final prefs = context.read<LanguagePrefs>();
      await prefs.ensureLoaded();
      final native = prefs.nativeLanguage;
      await AppStrings.ensureLanguageLoaded(native);
      if (!mounted) {
        return;
      }
      widget.onLanguageReady(native);
      final target = prefs.targetLanguage;
      setState(() {
        _needsSetup = _forceSetup || target == null || target.isEmpty;
      });
    } catch (_) {
      // Fall back to existing language and continue, so the app never blocks on loading.
      if (mounted) {
        widget.onLanguageReady(widget.nativeLanguage);
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_needsSetup) {
      return LanguageSetupScreen(
        token: widget.token,
        onCompleted: (selection) async {
          await AppStrings.ensureLanguageLoaded(selection.nativeLanguage);
          await AppStrings.ensureLanguageLoaded(selection.targetLanguage);
          final prefs = context.read<LanguagePrefs>();
          await prefs.setNativeLanguage(selection.nativeLanguage);
          await prefs.setTargetLanguage(selection.targetLanguage);
          widget.onLanguageReady(selection.nativeLanguage);
          setState(() {
            _needsSetup = false;
            _forceSetup = false;
          });
        },
      );
    }
    return HomeScreen(
      token: widget.token,
      onLogout: widget.onLogout,
      nativeLanguage: widget.nativeLanguage,
      onNativeLanguageChanged: widget.onLanguageReady,
      themeMode: widget.themeMode,
      onThemeModeChanged: widget.onThemeModeChanged,
    );
  }
}

class LanguageSetupScreen extends StatefulWidget {
  const LanguageSetupScreen({
    super.key,
    required this.token,
    required this.onCompleted,
  });

  final String? token;
  final ValueChanged<LanguageSelectionResult> onCompleted;

  @override
  State<LanguageSetupScreen> createState() => _LanguageSetupScreenState();
}

class _LanguageSetupScreenState extends State<LanguageSetupScreen> {
  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<LanguagePrefs>();
    return LanguageSelectionPage(
      token: widget.token,
      initialNative: prefs.nativeLanguage,
      initialTarget: prefs.targetLanguage,
      showAppBar: false,
      lockBack: true,
      onCompleted: (selection) {
        widget.onCompleted(selection);
      },
    );
  }
}
