library lingora_frontend;

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

part 'core/constants/api_constants.dart';
part 'core/localization/app_strings.dart';
part 'data/repositories/lingora_repository.dart';
part 'app/app_shell.dart';
part 'presentation/screens/main_screens.dart';
part 'presentation/screens/tabs/conversation/conversation_tab_page.dart';
part 'presentation/screens/tabs/academic/academic_tab_page.dart';
part 'presentation/screens/tabs/learn/learn_tab_page.dart';
part 'presentation/screens/tabs/writing/writing_tab_page.dart';
part 'presentation/screens/tabs/revised/revised_tab_page.dart';
part 'presentation/screens/tabs/general/general_tab_page.dart';
part 'presentation/widgets/common/home_bottom_navigation.dart';
part 'presentation/widgets/common/lesson_widgets.dart';

void main() {
  runApp(const LingoraApp());
}

