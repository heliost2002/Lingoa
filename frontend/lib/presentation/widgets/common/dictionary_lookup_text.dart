import 'package:flutter/material.dart';
import 'package:lingora_frontend/data/repositories/lingora_repository.dart';
import 'package:lingora_frontend/presentation/widgets/common/dictionary_sheet.dart';

class DictionaryLookupText extends StatelessWidget {
  const DictionaryLookupText({
    super.key,
    required this.text,
    required this.textColor,
    required this.repository,
    required this.nativeLanguage,
    required this.targetLanguage,
    required this.token,
    required this.tNative,
    this.fontSize = 15,
    this.height = 1.45,
  });

  final String text;
  final Color textColor;
  final LingoraRepository repository;
  final String nativeLanguage;
  final String targetLanguage;
  final String? token;
  final String Function(String) tNative;
  final double fontSize;
  final double height;

  @override
  Widget build(BuildContext context) {
    return buildTappableText(
      text: text,
      textColor: textColor,
      fontSize: fontSize,
      height: height,
      onTapWord: (word) => showDictionarySheet(
        context: context,
        word: word,
        repository: repository,
        nativeLanguage: nativeLanguage,
        targetLanguage: targetLanguage,
        token: token,
        tNative: tNative,
      ),
    );
  }
}
