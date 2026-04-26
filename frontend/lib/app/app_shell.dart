import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lingora_frontend/presentation/screens/main_screens.dart';
import 'package:lingora_frontend/data/repositories/lingora_repository.dart';
import 'package:lingora_frontend/core/providers/theme_provider.dart';
import 'package:lingora_frontend/core/providers/voice_prefs.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/presentation/widgets/common/language_selection_page.dart';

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
  String _nativeLanguage = 'en';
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
    if (!_isAuthenticated) {
      return LoginScreen(onAuthenticated: _onAuthenticated);
    }
    return OnboardingGate(
      token: _token,
      onLogout: _onLogout,
      onLanguageReady: (lang) => setState(() => _nativeLanguage = lang),
      nativeLanguage: _nativeLanguage,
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
  final LingoraRepository _repository = LingoraRepository();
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
      final data = await _repository
          .getMyProfile(token)
          .timeout(const Duration(seconds: 12));
      if (mounted) {
        final native = data['native_language']?.toString() ?? 'en';
        await AppStrings.ensureLanguageLoaded(native);
        widget.onLanguageReady(native);
        setState(() => _needsSetup = _forceSetup);
      }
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
        onCompleted: (lang) async {
          await AppStrings.ensureLanguageLoaded(lang);
          widget.onLanguageReady(lang);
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

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.onAuthenticated});

  final void Function(String token, {required bool isLogin}) onAuthenticated;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final LingoraRepository _repository = LingoraRepository();

  bool _isLogin = true;
  bool _isLoading = false;
  String? _error;

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final token = _isLogin
          ? await _repository.login(
              username: _usernameController.text.trim(),
              password: _passwordController.text,
            )
          : await _repository.register(
              username: _usernameController.text.trim(),
              email: _emailController.text.trim(),
              password: _passwordController.text,
            );
      widget.onAuthenticated(token, isLogin: _isLogin);
    } on ApiException catch (exc) {
      setState(() => _error = exc.message);
    } catch (exc) {
      setState(() => _error = exc.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Lingora',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _isLogin ? 'Sign in to continue' : 'Create your account',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 26),
              Row(
                children: [
                  _authTab(
                      'Login', _isLogin, () => setState(() => _isLogin = true)),
                  const SizedBox(width: 12),
                  _authTab('Register', !_isLogin,
                      () => setState(() => _isLogin = false)),
                ],
              ),
              const SizedBox(height: 24),
              _authField('Username', _usernameController),
              if (!_isLogin) ...[
                const SizedBox(height: 14),
                _authField('Email', _emailController,
                    keyboard: TextInputType.emailAddress),
              ],
              const SizedBox(height: 14),
              _authField('Password', _passwordController, obscure: true),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: cs.error),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    _isLoading
                        ? 'Please wait...'
                        : _isLogin
                            ? 'Login'
                            : 'Register',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _authTab(String label, bool selected, VoidCallback onTap) {
    final cs = Theme.of(context).colorScheme;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? cs.primary : cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? cs.onPrimary : cs.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _authField(
    String label,
    TextEditingController controller, {
    bool obscure = false,
    TextInputType keyboard = TextInputType.text,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboard,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ],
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
  final ValueChanged<String> onCompleted;

  @override
  State<LanguageSetupScreen> createState() => _LanguageSetupScreenState();
}

class _LanguageSetupScreenState extends State<LanguageSetupScreen> {
  @override
  Widget build(BuildContext context) {
    return LanguageSelectionPage(
      token: widget.token,
      displayLanguage: 'en',
      initialNative: null,
      initialTarget: null,
      showAppBar: false,
      lockBack: true,
      onCompleted: (selection) {
        widget.onCompleted(selection.nativeLanguage);
      },
    );
  }
}
