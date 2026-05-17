import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/data/repositories/lingora_repository.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';
import 'package:lingora_frontend/core/providers/language_prefs.dart';
import 'package:lingora_frontend/presentation/screens/tabs/tabs.dart';
import 'package:lingora_frontend/presentation/widgets/common/common.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.token,
    required this.onLogout,
    required this.nativeLanguage,
    required this.onNativeLanguageChanged,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final String? token;
  final VoidCallback onLogout;
  final String nativeLanguage;
  final ValueChanged<String> onNativeLanguageChanged;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LingoraRepository _repository = LingoraRepository();
  late final MeController _meController;
  int _selectedNav = 0;

  String t(String key) => AppStrings.of(widget.nativeLanguage, key);

  @override
  void initState() {
    super.initState();
    _meController = MeController(repository: _repository);

    final langPrefs = context.read<LanguagePrefs>();
    _meController.setNativeLanguage(langPrefs.nativeLanguage);
    _meController.setTargetLanguage(langPrefs.targetLanguage);
    _meController.loadLocalPreferences();
    _meController.ensureLoaded(widget.token);
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.token != widget.token) {
      _meController.ensureLoaded(widget.token, force: true);
    }
  }

  @override
  void dispose() {
    _meController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MeController>.value(
      value: _meController,
      child: Consumer<MeController>(
        builder: (context, me, _) => Scaffold(
          body: SafeArea(
            child: IndexedStack(
              index: _selectedNav,
              children: [
                ChatTabPage(nativeLanguage: widget.nativeLanguage),
                StoryTabPage(nativeLanguage: widget.nativeLanguage),
                LearnTabPage(nativeLanguage: widget.nativeLanguage),
                RevisedTabPage(
                  nativeLanguage: widget.nativeLanguage,
                  isActive: _selectedNav == 3,
                ),
                GeneralTabPage(
                  token: widget.token,
                  nativeLanguage: widget.nativeLanguage,
                  onLogout: widget.onLogout,
                  onNativeLanguageChanged: widget.onNativeLanguageChanged,
                  themeMode: widget.themeMode,
                  onThemeModeChanged: widget.onThemeModeChanged,
                ),
              ],
            ),
          ),
          bottomNavigationBar: HomeBottomNavigation(
            currentIndex: _selectedNav,
            onTap: (i) => setState(() => _selectedNav = i),
            translate: t,
            hideFeedback: me.hideFeedback,
          ),
        ),
      ),
    );
  }
}
