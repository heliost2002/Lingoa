import 'package:flutter/material.dart';
import 'app/app_shell.dart';
import 'core/localization/app_strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStrings.init();
  runApp(const LingoraApp());
}
