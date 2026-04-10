import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const String _kApiBaseUrlFromEnv = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: '',
);

String _defaultApiBaseUrl() {
  if (kIsWeb) {
    return 'http://127.0.0.1:8001';
  }
  if (defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8001';
  }
  return 'http://127.0.0.1:8001';
}

final String kApiBaseUrl =
    _kApiBaseUrlFromEnv.isNotEmpty ? _kApiBaseUrlFromEnv : _defaultApiBaseUrl();

void main() {
  runApp(const LingoraApp());
}

class AppStrings {
  static String of(String lang, String key) {
    final table = _strings[lang] ?? _strings['en']!;
    return table[key] ?? _strings['en']![key] ?? key;
  }

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'hello': 'Hello',
      'upgrade_pro': 'Upgrade to PRO',
      'coach_tip':
          'Every conversation is a chance to learn new words. Start talking, start learning, start growing.',
      'vocadaily': 'Vocadaily',
      'vocadaily_desc': 'Build a habit of learning new words\nevery day.',
      'get_free': 'Get free',
      'introduction': 'Introduction',
      'progress_1_15': '1/15',
      'meeting_new_people': 'Meeting New People',
      'meeting_new_people_desc':
          'Discuss how to introduce yourself and ask for someone\'s name in a conversational setting.',
      'lesson_list': 'Lesson list',
      'lesson_card_desc':
          'The lessons are designed to help you master the language, communication skills, and also gain a deeper understanding of the culture and grammar of Deutsch.',
      'flexible_mode': 'Flexible mode',
      'level_novice': 'Novice',
      'level_elementary': 'Elementary',
      'level_intermediate': 'Intermediate',
      'level_upper_intermediate': 'Upper-Intermediate',
      'level_advanced': 'Advanced',
      'lesson_greetings': 'Greetings and Introductions',
      'lesson_greetings_desc':
          'Welcome to our German lesson on Greetings and Introductions! Mastering these basic expressions will help you start conversations naturally.',
      'lesson_pronouns': 'Personal Pronouns',
      'lesson_pronouns_desc':
          'In this German lesson, English speakers will learn about personal pronouns such as ich, du, er and how they are used in everyday speech.',
      'lesson_verbs': 'Present Tense Verbs',
      'lesson_verbs_desc':
          'Master the art of expressing actions and states in the present moment with our German present tense verbs lesson.',
      'quick_answer': 'Quick Answer',
      'multiple_choice': 'Multiple choice',
      'flashcards': 'Flashcards',
      'spelling_practice': 'Spelling practice',
      'vocabulary_list': 'Vocabulary list',
      'one_word': '1 word',
      'continue_course': 'Continue your course:',
      'current_lesson': 'Current lesson:',
      'talking_hometowns': 'Talking About Hometowns',
      'chat_placeholder':
          'Enter your question or start a conversation right now, and keep learning as you talk. Every exchange helps you build fluency and confidence.',
      'settings': 'Settings',
      'general': 'General',
      'account': 'Account',
      'personal_info': 'Personal Info',
      'username': 'Username',
      'email_cannot_change': 'Email (cannot change)',
      'security': 'Security',
      'logout': 'Log out',
      'logout_desc': 'Sign out of this account',
      'reset_password': 'Reset password',
      'reset_password_desc': 'Update your account password',
      'delete_account': 'Delete account',
      'delete_account_desc': 'Permanently remove your account',
      'delete_account_title': 'Delete account?',
      'delete_account_message':
          'This will permanently delete your account and all related data.',
      'cancel': 'Cancel',
      'confirm_delete': 'Delete',
      'back': 'Back',
      'change_password': 'Change Password',
      'current_password': 'Current password',
      'new_password': 'New password',
      'confirm_new_password': 'Confirm new password',
      'confirm': 'Confirm',
      'saving': 'Saving...',
      'loading': 'Loading...',
      'not_authenticated': 'Not authenticated',
      'password_mismatch': 'Password confirmation does not match',
      'password_updated': 'Password updated',
      'failed': 'Failed',
      'you_are_studying': 'You are studying',
      'main_language': 'Main language',
      'language_level': 'Language Level',
      'voice_speed': 'Voice speed',
      'voice_normal': 'Normal',
      'review_before_sending': 'Review message before sending',
      'hide_feedback': 'Hide feedback',
      'tutorial': 'Tutorial',
      'support': 'Support',
      'lang_english': 'English',
      'lang_zh_hant': 'Traditional Chinese',
      'lang_japanese': 'Japanese',
      'lang_korean': 'Korean',
      'lang_french': 'French',
      'lang_german': 'German',
      'lang_spanish': 'Spanish',
      'level_a1': 'A1',
      'tab_conversation': 'Conversation',
      'tab_academic': 'Academic',
      'tab_learn': 'Learn',
      'tab_writing': 'Writing',
      'tab_revised': 'Revised',
      'tab_general': 'General',
    },
    'zh-Hant': {
      'hello': '你好',
      'upgrade_pro': '升級為 PRO',
      'coach_tip':
          '每一次對話都是學習新單字的機會。開始說話、開始學習、開始成長。',
      'vocadaily': 'Vocadaily',
      'vocadaily_desc': '培養每天學新單字的習慣。',
      'get_free': '免費取得',
      'introduction': '介紹',
      'progress_1_15': '1/15',
      'meeting_new_people': '認識新朋友',
      'meeting_new_people_desc': '學習如何自我介紹並在對話中詢問對方名字。',
      'lesson_list': '課程清單',
      'lesson_card_desc': '課程旨在幫助你掌握語言、溝通技巧，以及更深入了解德語文化與文法。',
      'flexible_mode': '彈性模式',
      'level_novice': '新手',
      'level_elementary': '初級',
      'level_intermediate': '中級',
      'level_upper_intermediate': '中高級',
      'level_advanced': '高級',
      'lesson_greetings': '問候與介紹',
      'lesson_greetings_desc': '歡迎來到德語問候與介紹課程！掌握這些基本表達可讓你自然開啟對話。',
      'lesson_pronouns': '人稱代名詞',
      'lesson_pronouns_desc': '本課將介紹 ich、du、er 等人稱代名詞及其日常用法。',
      'lesson_verbs': '現在式動詞',
      'lesson_verbs_desc': '學習現在式動詞，用來表達當下的動作與狀態。',
      'quick_answer': '快速問答',
      'multiple_choice': '選擇題',
      'flashcards': '單字卡',
      'spelling_practice': '拼寫練習',
      'vocabulary_list': '單字列表',
      'one_word': '1 個單字',
      'continue_course': '繼續課程：',
      'current_lesson': '目前課程：',
      'talking_hometowns': '談談家鄉',
      'chat_placeholder': '輸入你的問題或立即開始對話，邊聊邊學，讓每次交流都更流利更自信。',
      'settings': '設定',
      'general': '一般',
      'account': '帳戶',
      'personal_info': '個人資訊',
      'username': '使用者名稱',
      'email_cannot_change': '電子郵件（不可更改）',
      'security': '安全',
      'logout': '登出',
      'logout_desc': '登出此帳戶',
      'reset_password': '重設密碼',
      'reset_password_desc': '更新你的帳戶密碼',
      'delete_account': '刪除帳戶',
      'delete_account_desc': '永久刪除此帳戶',
      'back': '返回',
      'change_password': '變更密碼',
      'current_password': '目前密碼',
      'new_password': '新密碼',
      'confirm_new_password': '確認新密碼',
      'confirm': '確認',
      'saving': '儲存中...',
      'loading': '載入中...',
      'not_authenticated': '尚未登入',
      'password_mismatch': '密碼確認不一致',
      'password_updated': '密碼已更新',
      'failed': '失敗',
      'you_are_studying': '你正在學習',
      'main_language': '主要語言',
      'language_level': '語言等級',
      'voice_speed': '語速',
      'voice_normal': '一般',
      'review_before_sending': '發送前先檢視訊息',
      'hide_feedback': '隱藏回饋',
      'tutorial': '教學',
      'support': '支援',
      'lang_english': '英語',
      'lang_zh_hant': '繁體中文',
      'lang_japanese': '日語',
      'lang_korean': '韓語',
      'lang_french': '法語',
      'lang_german': '德語',
      'lang_spanish': '西班牙語',
      'level_a1': 'A1',
      'tab_conversation': '對話',
      'tab_academic': '學術',
      'tab_learn': '學習',
      'tab_writing': '寫作',
      'tab_revised': '複習',
      'tab_general': '一般',
    },
    'ja': {
      'hello': 'こんにちは',
      'upgrade_pro': 'PRO にアップグレード',
      'coach_tip':
          '会話は新しい単語を学ぶチャンスです。話し始めて、学び始めて、成長し始めましょう。',
      'vocadaily': 'Vocadaily',
      'vocadaily_desc': '毎日新しい単語を学ぶ習慣を作りましょう。',
      'get_free': '無料で取得',
      'introduction': '導入',
      'progress_1_15': '1/15',
      'meeting_new_people': '新しい人に会う',
      'meeting_new_people_desc': '自己紹介や相手の名前を尋ねる方法を学びます。',
      'lesson_list': 'レッスン一覧',
      'lesson_card_desc': '言語やコミュニケーション能力、文化と文法の理解を深めるためのレッスンです。',
      'flexible_mode': 'フレキシブルモード',
      'level_novice': '初級',
      'level_elementary': '初級',
      'level_intermediate': '中級',
      'level_upper_intermediate': '中上級',
      'level_advanced': '上級',
      'lesson_greetings': '挨拶と自己紹介',
      'lesson_greetings_desc': '挨拶と自己紹介の基本表現を学び、自然に会話を始めましょう。',
      'lesson_pronouns': '人称代名詞',
      'lesson_pronouns_desc': 'ich、du、er などの人称代名詞と日常での使い方を学びます。',
      'lesson_verbs': '現在形の動詞',
      'lesson_verbs_desc': '現在形で動作や状態を表現する方法を学びます。',
      'quick_answer': 'クイック回答',
      'multiple_choice': '選択式',
      'flashcards': 'フラッシュカード',
      'spelling_practice': 'スペル練習',
      'vocabulary_list': '語彙リスト',
      'one_word': '1 語',
      'continue_course': 'コースを続ける：',
      'current_lesson': '現在のレッスン：',
      'talking_hometowns': '故郷について話す',
      'chat_placeholder':
          '質問を入力するか、今すぐ会話を始めて学び続けましょう。やり取りのたびに流暢さと自信が高まります。',
      'settings': '設定',
      'general': '一般',
      'account': 'アカウント',
      'personal_info': '個人情報',
      'username': 'ユーザー名',
      'email_cannot_change': 'メール（変更不可）',
      'security': 'セキュリティ',
      'logout': 'ログアウト',
      'logout_desc': 'このアカウントからサインアウト',
      'reset_password': 'パスワードをリセット',
      'reset_password_desc': 'アカウントのパスワードを更新',
      'delete_account': 'アカウント削除',
      'delete_account_desc': 'アカウントを完全に削除',
      'back': '戻る',
      'change_password': 'パスワード変更',
      'current_password': '現在のパスワード',
      'new_password': '新しいパスワード',
      'confirm_new_password': '新しいパスワードを確認',
      'confirm': '確認',
      'saving': '保存中...',
      'loading': '読み込み中...',
      'not_authenticated': '未認証',
      'password_mismatch': '確認用パスワードが一致しません',
      'password_updated': 'パスワードを更新しました',
      'failed': '失敗しました',
      'you_are_studying': '学習中の言語',
      'main_language': '主な言語',
      'language_level': '言語レベル',
      'voice_speed': '音声速度',
      'voice_normal': '標準',
      'review_before_sending': '送信前に内容を確認',
      'hide_feedback': 'フィードバックを非表示',
      'tutorial': 'チュートリアル',
      'support': 'サポート',
      'lang_english': '英語',
      'lang_zh_hant': '繁体字中国語',
      'lang_japanese': '日本語',
      'lang_korean': '韓国語',
      'lang_french': 'フランス語',
      'lang_german': 'ドイツ語',
      'lang_spanish': 'スペイン語',
      'level_a1': 'A1',
      'tab_conversation': '会話',
      'tab_academic': '学術',
      'tab_learn': '学習',
      'tab_writing': '作文',
      'tab_revised': '復習',
      'tab_general': '一般',
    },
    'ko': {
      'hello': '안녕하세요',
      'upgrade_pro': 'PRO로 업그레이드',
      'coach_tip':
          '모든 대화는 새로운 단어를 배울 기회입니다. 말하기를 시작하고, 배우기를 시작하고, 성장하기를 시작하세요.',
      'vocadaily': 'Vocadaily',
      'vocadaily_desc': '매일 새로운 단어를 배우는 습관을 만들어 보세요.',
      'get_free': '무료 받기',
      'introduction': '소개',
      'progress_1_15': '1/15',
      'meeting_new_people': '새로운 사람 만나기',
      'meeting_new_people_desc': '자기소개와 상대의 이름을 묻는 방법을 배웁니다.',
      'lesson_list': '레슨 목록',
      'lesson_card_desc': '언어, 의사소통 능력, 문화와 문법 이해를 돕는 레슨입니다.',
      'flexible_mode': '유연 모드',
      'level_novice': '초급',
      'level_elementary': '초급',
      'level_intermediate': '중급',
      'level_upper_intermediate': '중상급',
      'level_advanced': '고급',
      'lesson_greetings': '인사와 소개',
      'lesson_greetings_desc': '기본 인사와 소개 표현을 익혀 자연스럽게 대화를 시작하세요.',
      'lesson_pronouns': '인칭 대명사',
      'lesson_pronouns_desc': 'ich, du, er 등의 인칭 대명사와 사용법을 배웁니다.',
      'lesson_verbs': '현재형 동사',
      'lesson_verbs_desc': '현재형으로 동작과 상태를 표현하는 법을 배웁니다.',
      'quick_answer': '빠른 답변',
      'multiple_choice': '객관식',
      'flashcards': '플래시카드',
      'spelling_practice': '철자 연습',
      'vocabulary_list': '단어 목록',
      'one_word': '1개 단어',
      'continue_course': '코스 계속:',
      'current_lesson': '현재 수업:',
      'talking_hometowns': '고향 이야기',
      'chat_placeholder':
          '질문을 입력하거나 지금 대화를 시작하고 계속 배워보세요. 대화할수록 유창함과 자신감이 쌓입니다.',
      'settings': '설정',
      'general': '일반',
      'account': '계정',
      'personal_info': '개인 정보',
      'username': '사용자 이름',
      'email_cannot_change': '이메일(변경 불가)',
      'security': '보안',
      'logout': '로그아웃',
      'logout_desc': '이 계정에서 로그아웃',
      'reset_password': '비밀번호 재설정',
      'reset_password_desc': '계정 비밀번호 업데이트',
      'delete_account': '계정 삭제',
      'delete_account_desc': '계정을 영구 삭제',
      'back': '뒤로',
      'change_password': '비밀번호 변경',
      'current_password': '현재 비밀번호',
      'new_password': '새 비밀번호',
      'confirm_new_password': '새 비밀번호 확인',
      'confirm': '확인',
      'saving': '저장 중...',
      'loading': '불러오는 중...',
      'not_authenticated': '인증되지 않음',
      'password_mismatch': '비밀번호 확인이 일치하지 않습니다',
      'password_updated': '비밀번호가 변경되었습니다',
      'failed': '실패했습니다',
      'you_are_studying': '학습 중',
      'main_language': '기본 언어',
      'language_level': '언어 레벨',
      'voice_speed': '음성 속도',
      'voice_normal': '보통',
      'review_before_sending': '보내기 전 확인',
      'hide_feedback': '피드백 숨기기',
      'tutorial': '튜토리얼',
      'support': '지원',
      'lang_english': '영어',
      'lang_zh_hant': '중국어(번체)',
      'lang_japanese': '일본어',
      'lang_korean': '한국어',
      'lang_french': '프랑스어',
      'lang_german': '독일어',
      'lang_spanish': '스페인어',
      'level_a1': 'A1',
      'tab_conversation': '대화',
      'tab_academic': '학술',
      'tab_learn': '학습',
      'tab_writing': '쓰기',
      'tab_revised': '복습',
      'tab_general': '일반',
    },
    'fr': {
      'hello': 'Bonjour',
      'upgrade_pro': 'Passer en PRO',
      'coach_tip':
          'Chaque conversation est une chance d’apprendre de nouveaux mots. Commencez à parler, à apprendre, à grandir.',
      'vocadaily': 'Vocadaily',
      'vocadaily_desc': 'Prenez l’habitude d’apprendre de nouveaux mots chaque jour.',
      'get_free': 'Gratuit',
      'introduction': 'Introduction',
      'progress_1_15': '1/15',
      'meeting_new_people': 'Rencontrer de nouvelles personnes',
      'meeting_new_people_desc': 'Apprenez à vous présenter et à demander le nom de quelqu’un.',
      'lesson_list': 'Liste des leçons',
      'lesson_card_desc': 'Des leçons pour maîtriser la langue, la communication et mieux comprendre la culture et la grammaire allemandes.',
      'flexible_mode': 'Mode flexible',
      'level_novice': 'Débutant',
      'level_elementary': 'Élémentaire',
      'level_intermediate': 'Intermédiaire',
      'level_upper_intermediate': 'Intermédiaire avancé',
      'level_advanced': 'Avancé',
      'lesson_greetings': 'Salutations et présentations',
      'lesson_greetings_desc': 'Apprenez les formules de base pour démarrer une conversation naturellement.',
      'lesson_pronouns': 'Pronoms personnels',
      'lesson_pronouns_desc': 'Découvrez ich, du, er et leur usage au quotidien.',
      'lesson_verbs': 'Verbes au présent',
      'lesson_verbs_desc': 'Exprimez des actions et des états au présent.',
      'quick_answer': 'Réponse rapide',
      'multiple_choice': 'QCM',
      'flashcards': 'Cartes mémoire',
      'spelling_practice': 'Exercice d’orthographe',
      'vocabulary_list': 'Liste de vocabulaire',
      'one_word': '1 mot',
      'continue_course': 'Continuer le cours :',
      'current_lesson': 'Leçon en cours :',
      'talking_hometowns': 'Parler de sa ville natale',
      'chat_placeholder':
          'Entrez votre question ou commencez une conversation maintenant, et continuez à apprendre. Chaque échange renforce votre aisance et votre confiance.',
      'settings': 'Paramètres',
      'general': 'Général',
      'account': 'Compte',
      'personal_info': 'Informations personnelles',
      'username': "Nom d'utilisateur",
      'email_cannot_change': 'E-mail (non modifiable)',
      'security': 'Sécurité',
      'logout': 'Se déconnecter',
      'logout_desc': 'Se déconnecter de ce compte',
      'reset_password': 'Réinitialiser le mot de passe',
      'reset_password_desc': 'Mettre à jour le mot de passe',
      'delete_account': 'Supprimer le compte',
      'delete_account_desc': 'Supprimer définitivement le compte',
      'back': 'Retour',
      'change_password': 'Changer le mot de passe',
      'current_password': 'Mot de passe actuel',
      'new_password': 'Nouveau mot de passe',
      'confirm_new_password': 'Confirmer le nouveau mot de passe',
      'confirm': 'Confirmer',
      'saving': 'Enregistrement...',
      'loading': 'Chargement...',
      'not_authenticated': 'Non authentifié',
      'password_mismatch': 'La confirmation du mot de passe ne correspond pas',
      'password_updated': 'Mot de passe mis à jour',
      'failed': 'Échec',
      'you_are_studying': 'Vous étudiez',
      'main_language': 'Langue principale',
      'language_level': 'Niveau de langue',
      'voice_speed': 'Vitesse de la voix',
      'voice_normal': 'Normal',
      'review_before_sending': 'Vérifier avant envoi',
      'hide_feedback': 'Masquer les retours',
      'tutorial': 'Tutoriel',
      'support': 'Support',
      'lang_english': 'Anglais',
      'lang_zh_hant': 'Chinois traditionnel',
      'lang_japanese': 'Japonais',
      'lang_korean': 'Coréen',
      'lang_french': 'Français',
      'lang_german': 'Allemand',
      'lang_spanish': 'Espagnol',
      'level_a1': 'A1',
      'tab_conversation': 'Conversation',
      'tab_academic': 'Académique',
      'tab_learn': 'Apprendre',
      'tab_writing': 'Écrire',
      'tab_revised': 'Réviser',
      'tab_general': 'Général',
    },
    'de': {
      'hello': 'Hallo',
      'upgrade_pro': 'Auf PRO upgraden',
      'coach_tip':
          'Jedes Gespräch ist eine Chance, neue Wörter zu lernen. Fang an zu sprechen, zu lernen und zu wachsen.',
      'vocadaily': 'Vocadaily',
      'vocadaily_desc': 'Gewöhne dir an, täglich neue Wörter zu lernen.',
      'get_free': 'Kostenlos',
      'introduction': 'Einführung',
      'progress_1_15': '1/15',
      'meeting_new_people': 'Neue Leute kennenlernen',
      'meeting_new_people_desc': 'Lerne, dich vorzustellen und nach dem Namen zu fragen.',
      'lesson_list': 'Lektionsliste',
      'lesson_card_desc': 'Lektionen, um Sprache, Kommunikation und Kultur/Grammatik zu vertiefen.',
      'flexible_mode': 'Flexibler Modus',
      'level_novice': 'Anfänger',
      'level_elementary': 'Grundstufe',
      'level_intermediate': 'Mittelstufe',
      'level_upper_intermediate': 'Obere Mittelstufe',
      'level_advanced': 'Fortgeschritten',
      'lesson_greetings': 'Begrüßung und Vorstellung',
      'lesson_greetings_desc': 'Lerne grundlegende Begrüßungen und Vorstellungen für natürliche Gespräche.',
      'lesson_pronouns': 'Personalpronomen',
      'lesson_pronouns_desc': 'Lerne ich, du, er und deren Gebrauch im Alltag.',
      'lesson_verbs': 'Verben im Präsens',
      'lesson_verbs_desc': 'Lerne, Handlungen und Zustände im Präsens auszudrücken.',
      'quick_answer': 'Schnelle Antwort',
      'multiple_choice': 'Multiple-Choice',
      'flashcards': 'Karteikarten',
      'spelling_practice': 'Rechtschreibübung',
      'vocabulary_list': 'Vokabelliste',
      'one_word': '1 Wort',
      'continue_course': 'Kurs fortsetzen:',
      'current_lesson': 'Aktuelle Lektion:',
      'talking_hometowns': 'Über Heimatstädte sprechen',
      'chat_placeholder':
          'Gib deine Frage ein oder starte jetzt eine Unterhaltung und lerne weiter. Jeder Austausch stärkt deine Flüssigkeit und dein Selbstvertrauen.',
      'settings': 'Einstellungen',
      'general': 'Allgemein',
      'account': 'Konto',
      'personal_info': 'Persönliche Infos',
      'username': 'Benutzername',
      'email_cannot_change': 'E-Mail (nicht änderbar)',
      'security': 'Sicherheit',
      'logout': 'Abmelden',
      'logout_desc': 'Von diesem Konto abmelden',
      'reset_password': 'Passwort zurücksetzen',
      'reset_password_desc': 'Passwort aktualisieren',
      'delete_account': 'Konto löschen',
      'delete_account_desc': 'Konto dauerhaft löschen',
      'back': 'Zurück',
      'change_password': 'Passwort ändern',
      'current_password': 'Aktuelles Passwort',
      'new_password': 'Neues Passwort',
      'confirm_new_password': 'Neues Passwort bestätigen',
      'confirm': 'Bestätigen',
      'saving': 'Speichern...',
      'loading': 'Laden...',
      'not_authenticated': 'Nicht authentifiziert',
      'password_mismatch': 'Passwortbestätigung stimmt nicht überein',
      'password_updated': 'Passwort aktualisiert',
      'failed': 'Fehlgeschlagen',
      'you_are_studying': 'Du lernst',
      'main_language': 'Hauptsprache',
      'language_level': 'Sprachniveau',
      'voice_speed': 'Sprechtempo',
      'voice_normal': 'Normal',
      'review_before_sending': 'Vor dem Senden prüfen',
      'hide_feedback': 'Feedback ausblenden',
      'tutorial': 'Tutorial',
      'support': 'Support',
      'lang_english': 'Englisch',
      'lang_zh_hant': 'Traditionelles Chinesisch',
      'lang_japanese': 'Japanisch',
      'lang_korean': 'Koreanisch',
      'lang_french': 'Französisch',
      'lang_german': 'Deutsch',
      'lang_spanish': 'Spanisch',
      'level_a1': 'A1',
      'tab_conversation': 'Konversation',
      'tab_academic': 'Akademisch',
      'tab_learn': 'Lernen',
      'tab_writing': 'Schreiben',
      'tab_revised': 'Wiederholen',
      'tab_general': 'Allgemein',
    },
    'es': {
      'hello': 'Hola',
      'upgrade_pro': 'Mejorar a PRO',
      'coach_tip':
          'Cada conversación es una oportunidad para aprender palabras nuevas. Empieza a hablar, a aprender y a crecer.',
      'vocadaily': 'Vocadaily',
      'vocadaily_desc': 'Crea el hábito de aprender palabras nuevas cada día.',
      'get_free': 'Gratis',
      'introduction': 'Introducción',
      'progress_1_15': '1/15',
      'meeting_new_people': 'Conocer gente nueva',
      'meeting_new_people_desc': 'Aprende a presentarte y a preguntar el nombre en una conversación.',
      'lesson_list': 'Lista de lecciones',
      'lesson_card_desc': 'Lecciones para dominar el idioma, la comunicación y la cultura/gramática alemana.',
      'flexible_mode': 'Modo flexible',
      'level_novice': 'Principiante',
      'level_elementary': 'Básico',
      'level_intermediate': 'Intermedio',
      'level_upper_intermediate': 'Intermedio alto',
      'level_advanced': 'Avanzado',
      'lesson_greetings': 'Saludos e introducciones',
      'lesson_greetings_desc': 'Aprende expresiones básicas para iniciar conversaciones de forma natural.',
      'lesson_pronouns': 'Pronombres personales',
      'lesson_pronouns_desc': 'Aprende ich, du, er y su uso en el día a día.',
      'lesson_verbs': 'Verbos en presente',
      'lesson_verbs_desc': 'Expresa acciones y estados en el presente.',
      'quick_answer': 'Respuesta rápida',
      'multiple_choice': 'Opción múltiple',
      'flashcards': 'Tarjetas',
      'spelling_practice': 'Práctica de ortografía',
      'vocabulary_list': 'Lista de vocabulario',
      'one_word': '1 palabra',
      'continue_course': 'Continuar el curso:',
      'current_lesson': 'Lección actual:',
      'talking_hometowns': 'Hablar de tu ciudad natal',
      'chat_placeholder':
          'Escribe tu pregunta o inicia una conversación ahora y sigue aprendiendo. Cada intercambio refuerza tu fluidez y confianza.',
      'settings': 'Configuración',
      'general': 'General',
      'account': 'Cuenta',
      'personal_info': 'Información personal',
      'username': 'Nombre de usuario',
      'email_cannot_change': 'Correo (no se puede cambiar)',
      'security': 'Seguridad',
      'logout': 'Cerrar sesión',
      'logout_desc': 'Cerrar sesión de esta cuenta',
      'reset_password': 'Restablecer contraseña',
      'reset_password_desc': 'Actualizar la contraseña',
      'delete_account': 'Eliminar cuenta',
      'delete_account_desc': 'Eliminar la cuenta permanentemente',
      'back': 'Volver',
      'change_password': 'Cambiar contraseña',
      'current_password': 'Contraseña actual',
      'new_password': 'Nueva contraseña',
      'confirm_new_password': 'Confirmar nueva contraseña',
      'confirm': 'Confirmar',
      'saving': 'Guardando...',
      'loading': 'Cargando...',
      'not_authenticated': 'No autenticado',
      'password_mismatch': 'La confirmación no coincide',
      'password_updated': 'Contraseña actualizada',
      'failed': 'Falló',
      'you_are_studying': 'Estás estudiando',
      'main_language': 'Idioma principal',
      'language_level': 'Nivel de idioma',
      'voice_speed': 'Velocidad de voz',
      'voice_normal': 'Normal',
      'review_before_sending': 'Revisar antes de enviar',
      'hide_feedback': 'Ocultar feedback',
      'tutorial': 'Tutorial',
      'support': 'Soporte',
      'lang_english': 'Inglés',
      'lang_zh_hant': 'Chino tradicional',
      'lang_japanese': 'Japonés',
      'lang_korean': 'Coreano',
      'lang_french': 'Francés',
      'lang_german': 'Alemán',
      'lang_spanish': 'Español',
      'level_a1': 'A1',
      'tab_conversation': 'Conversación',
      'tab_academic': 'Académico',
      'tab_learn': 'Aprender',
      'tab_writing': 'Escritura',
      'tab_revised': 'Revisión',
      'tab_general': 'General',
    },
  };
}

class LingoraApp extends StatelessWidget {
  const LingoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lingora',
      theme: ThemeData(scaffoldBackgroundColor: const Color(0xFFF6F6F7)),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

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
  });

  final String? token;
  final VoidCallback onLogout;
  final ValueChanged<String> onLanguageReady;
  final String nativeLanguage;
  final bool forceSetup;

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
    final uri = Uri.parse('$kApiBaseUrl/api/v1/auth/me');
      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final native = data['native_language']?.toString() ?? 'en';
        widget.onLanguageReady(native);
        setState(() => _needsSetup = _forceSetup);
      }
    } catch (_) {
      // ignore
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
        onCompleted: (lang) {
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
  static final _baseUrl = '$kApiBaseUrl/api/v1/auth';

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
      final uri = Uri.parse(_isLogin ? '$_baseUrl/login' : '$_baseUrl/register');
      final payload = _isLogin
          ? {
              'username': _usernameController.text.trim(),
              'password': _passwordController.text,
            }
          : {
              'username': _usernameController.text.trim(),
              'email': _emailController.text.trim(),
              'password': _passwordController.text,
            };

      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final token = data['access_token'] as String?;
        if (token == null) {
          throw Exception('Missing token');
        }
        widget.onAuthenticated(token, isLogin: _isLogin);
      } else {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        setState(() => _error = data['detail']?.toString() ?? 'Auth failed');
      }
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
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Lingora',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E2A3A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _isLogin ? 'Sign in to continue' : 'Create your account',
                style: const TextStyle(color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 26),
              Row(
                children: [
                  _authTab('Login', _isLogin, () => setState(() => _isLogin = true)),
                  const SizedBox(width: 12),
                  _authTab('Register', !_isLogin,
                      () => setState(() => _isLogin = false)),
                ],
              ),
              const SizedBox(height: 24),
              _authField('Username', _usernameController),
              if (!_isLogin) ...[
                const SizedBox(height: 14),
                _authField('Email', _emailController, keyboard: TextInputType.emailAddress),
              ],
              const SizedBox(height: 14),
              _authField('Password', _passwordController, obscure: true),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: const TextStyle(color: Color(0xFFE04A4A)),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2F66EE),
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
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF2F66EE) : const Color(0xFFEFF2F8),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : const Color(0xFF2B323A),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboard,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF7F8FB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E4EC)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E4EC)),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
  static final _baseUrl = '$kApiBaseUrl/api/v1/auth/language';

  String? _native;
  String? _target;
  bool _saving = false;
  String? _error;

  final List<Map<String, String>> _languages = const [
    {'code': 'en', 'label': 'English', 'flag': '🇺🇸'},
    {'code': 'zh-Hant', 'label': 'Traditional Chinese', 'flag': '🇹🇼'},
    {'code': 'ja', 'label': 'Japanese', 'flag': '🇯🇵'},
    {'code': 'ko', 'label': 'Korean', 'flag': '🇰🇷'},
    {'code': 'fr', 'label': 'French', 'flag': '🇫🇷'},
    {'code': 'de', 'label': 'German', 'flag': '🇩🇪'},
    {'code': 'es', 'label': 'Spanish', 'flag': '🇪🇸'},
  ];

  Future<void> _submit() async {
    final token = widget.token;
    if (token == null || token.isEmpty) {
      setState(() => _error = 'Missing token');
      return;
    }
    if (_native == null || _target == null) {
      setState(() => _error = 'Please select both languages');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'native_language': _native,
          'target_language': _target,
        }),
      );
      if (response.statusCode == 200) {
        widget.onCompleted(_native ?? 'en');
      } else {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        setState(() => _error = data['detail']?.toString() ?? 'Failed to save languages');
      }
    } catch (exc) {
      setState(() => _error = exc.toString());
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'I want to learn...',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E2A3A),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _buildLanguageGrid(
                selected: _target,
                onSelected: (v) => setState(() => _target = v),
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'My native language...',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E2A3A),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildLanguageGrid(
                selected: _native,
                onSelected: (v) => setState(() => _native = v),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: const TextStyle(color: Color(0xFFE04A4A)),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2F66EE),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    _saving ? 'Saving...' : 'Confirm',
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
        ),
      ),
    );
  }

  Widget _buildLanguageGrid({
    required String? selected,
    required ValueChanged<String> onSelected,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontalPadding = width < 360 ? 10.0 : 14.0;
        final tileHeight = width < 360 ? 64.0 : width < 440 ? 72.0 : 80.0;
        final flagSize = width < 360 ? 44.0 : 54.0;
        final fontSize = width < 360 ? 14.0 : 16.0;

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _languages.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final lang = _languages[index];
            final code = lang['code']!;
            final label = lang['label']!;
            final flag = lang['flag']!;
            final isSelected = selected == code;
            return InkWell(
              onTap: () => onSelected(code),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                height: tileHeight,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF2F66EE) : const Color(0xFFE3E7EF),
                    width: 2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0D000000),
                      blurRadius: 10,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Row(
                  children: [
                    Container(
                      width: flagSize,
                      height: flagSize,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F5F9),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        flag,
                        style: TextStyle(fontSize: flagSize * 0.52),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        label,
                        style: TextStyle(
                          color: const Color(0xFF2B323A),
                          fontWeight: FontWeight.w600,
                          fontSize: fontSize,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.token,
    required this.onLogout,
    required this.nativeLanguage,
  });

  final String? token;
  final VoidCallback onLogout;
  final String nativeLanguage;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class TopicAllScreen extends StatelessWidget {
  const TopicAllScreen({
    super.key,
    required this.title,
    required this.items,
    this.onSelect,
    required this.placeholder,
    required this.userName,
    required this.nativeLanguage,
    required this.targetLanguage,
    required this.token,
  });

  final String title;
  final List<String> items;
  final ValueChanged<String>? onSelect;
  final String placeholder;
  final String userName;
  final String nativeLanguage;
  final String targetLanguage;
  final String? token;
  static const List<String> _speakerPool = [
    'Leo',
    'Anna',
    'Felix',
    'Sophie',
    'Max',
    'Lena',
    'Jonas',
    'Mia',
    'Noah',
    'Emma',
    'Lea',
    'Ryan',
    'Clara',
    'Ben',
    'Olivia',
  ];

  String _speakerForTitle(String item) {
    final hash = item.runes.fold<int>(0, (sum, c) => sum + c);
    return _speakerPool[hash % _speakerPool.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF1E2A3A)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E2A3A),
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        itemCount: items.length,
        separatorBuilder: (_, __) =>
            const Divider(height: 28, color: Color(0xFFE4E7ED)),
        itemBuilder: (context, index) {
          final item = items[index];
          return InkWell(
            onTap: () {
              final speaker = _speakerForTitle(item);
              onSelect?.call(item);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ConversationDetailScreen(
                    title: item,
                    speaker: speaker,
                    placeholder: placeholder,
                    userName: userName,
                    nativeLanguage: nativeLanguage,
                    targetLanguage: targetLanguage,
                    token: token,
                  ),
                ),
              );
            },
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF323A46),
                    ),
                  ),
                ),
                const Icon(Icons.star_border_rounded, color: Color(0xFF9AA3B2)),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right_rounded,
                    color: Color(0xFF8A93A3)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ConversationDetailScreen extends StatefulWidget {
  const ConversationDetailScreen({
    super.key,
    required this.title,
    required this.speaker,
    required this.placeholder,
    required this.userName,
    required this.nativeLanguage,
    required this.targetLanguage,
    required this.token,
  });

  final String title;
  final String speaker;
  final String placeholder;
  final String userName;
  final String nativeLanguage;
  final String targetLanguage;
  final String? token;

  @override
  State<ConversationDetailScreen> createState() =>
      _ConversationDetailScreenState();
}

class _ConversationDetailScreenState extends State<ConversationDetailScreen> {
  static final _chatUrl = '$kApiBaseUrl/api/v1/chat';

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatEntry> _messages = [];
  bool _sending = false;

  String _stripHtml(String value) {
    var cleaned = value.replaceAll(RegExp(r'<[^>]*>'), '');
    cleaned = cleaned
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");
    return cleaned.trim();
  }

  String _introTitle() {
    switch (widget.targetLanguage) {
      case 'ja':
        return '近所でのあいさつ';
      case 'ko':
        return '이웃에서 인사하기';
      case 'zh-Hant':
        return '在鄰里打招呼';
      case 'fr':
        return 'Se saluer dans le quartier';
      case 'de':
        return 'Willkommen in der Nachbarschaft';
      case 'es':
        return 'Bienvenido al vecindario';
      case 'en':
      default:
        return 'Welcome to the neighborhood';
    }
  }

  String _introBody() {
    switch (widget.targetLanguage) {
      case 'ja':
        return '日本語で自分の名前をどう伝えるか、そして相手の名前をどう聞くかを練習しましょう。';
      case 'ko':
        return '한국어로 자기 이름을 어떻게 말하고, 상대 이름을 어떻게 물어보는지 연습해 보세요.';
      case 'zh-Hant':
        return '練習如何用目標語言介紹自己的名字，以及如何詢問對方的名字。';
      case 'fr':
        return 'Entrainez-vous a dire votre nom et a demander le nom de quelqu’un dans votre langue cible.';
      case 'de':
        return 'Wie sage ich meinen Namen auf Deutsch? Und wie frage ich nach dem Namen von jemandem?';
      case 'es':
        return 'Practica como decir tu nombre y como preguntar el nombre de otra persona en tu idioma objetivo.';
      case 'en':
      default:
        return 'Practice saying your name and asking someone else’s name in your target language.';
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _sending) {
      return;
    }
    setState(() {
      _sending = true;
      _messages.add(_ChatEntry(role: 'user', content: text));
    });
    _inputController.clear();
    _scrollToBottom();

    try {
      final history = _messages
          .where((m) => m.role != 'user' || m.content != text)
          .map((m) => {'role': m.role, 'content': m.content})
          .toList();

      final headers = <String, String>{'Content-Type': 'application/json'};
      final token = widget.token;
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.post(
        Uri.parse(_chatUrl),
        headers: headers,
        body: jsonEncode({
          'prompt': text,
          'history': history,
          'native_language': widget.nativeLanguage,
          'target_language': widget.targetLanguage,
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final translatedPrompt = _stripHtml(
          data['translated_prompt']?.toString().trim() ?? '',
        );
        final translatedPromptPhonetic =
            _stripHtml(data['translated_prompt_phonetic']?.toString().trim() ?? '');
        final reply = _stripHtml(data['reply']?.toString() ?? '');
        final replyPhonetic =
            _stripHtml(data['reply_phonetic']?.toString().trim() ?? '');
        setState(() {
          if (_messages.isNotEmpty && translatedPrompt.isNotEmpty) {
            final last = _messages.last;
            if (last.role == 'user') {
              _messages[_messages.length - 1] = _ChatEntry(
                role: 'user',
                content: translatedPrompt,
                phonetic: translatedPromptPhonetic,
              );
            }
          }
          _messages.add(
            _ChatEntry(
              role: 'assistant',
              content: reply,
              phonetic: replyPhonetic,
            ),
          );
        });
      } else {
        setState(() {
          _messages.add(
            _ChatEntry(
              role: 'assistant',
              content: 'Error: ${response.statusCode}',
            ),
          );
        });
      }
    } catch (exc) {
      setState(() {
        _messages.add(
          _ChatEntry(role: 'assistant', content: 'Error: $exc'),
        );
      });
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    Future.delayed(const Duration(milliseconds: 80), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Color(0xFF1E2A3A)),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E2A3A),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.autorenew_rounded,
                      color: Color(0xFF8A93A3)),
                  const SizedBox(width: 14),
                  const Icon(Icons.check_rounded, color: Color(0xFF8A93A3)),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.speaker,
                      style: const TextStyle(
                        color: Color(0xFF1E2A3A),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F3F6),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _introTitle(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E2A3A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _introBody(),
                            style: const TextStyle(color: Color(0xFF6C7480)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const SizedBox(height: 4),
                    const SizedBox(height: 16),
                    ..._messages.map(_buildMessage),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 10, 26, 24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final buttonSize = width < 360 ? 46.0 : 52.0;
                  final iconSize = width < 360 ? 22.0 : 26.0;
                  final gap = width < 360 ? 12.0 : 16.0;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _chatInputPill(widget.placeholder, buttonSize, width),
                      SizedBox(width: gap),
                      _actionCircle(
                        icon: Icons.mic_rounded,
                        filled: false,
                        size: buttonSize,
                        iconSize: iconSize,
                        background: const Color(0xFFE4E7EE),
                        iconColor: const Color(0xFF5E6A7C),
                      ),
                      SizedBox(width: gap),
                      _actionCircle(
                        icon: Icons.lightbulb_outline_rounded,
                        filled: false,
                        size: buttonSize,
                        iconSize: iconSize,
                        background: const Color(0xFFE4E7EE),
                        iconColor: const Color(0xFF5E6A7C),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessage(_ChatEntry entry) {
    final isUser = entry.role == 'user';
    final bubbleColor = const Color(0xFFF1F3F6);
    final textColor = const Color(0xFF1E2A3A);
    final isMobilePlatform =
        defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS;
    final isMobileUi = !kIsWeb && isMobilePlatform;
    final alignment =
        isMobileUi ? Alignment.center : (isUser ? Alignment.centerRight : Alignment.centerLeft);
    final name = isUser ? widget.userName : widget.speaker;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: alignment,
          child: Padding(
            padding: EdgeInsets.only(
              top: 8,
              left: isMobileUi ? 0 : (isUser ? 40 : 0),
              right: isMobileUi ? 0 : (isUser ? 0 : 40),
            ),
            child: Text(
              name,
              style: const TextStyle(
                color: Color(0xFF1E2A3A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Align(
          alignment: alignment,
          child: Container(
            margin: EdgeInsets.only(
              top: 8,
              left: isMobileUi ? 0 : (isUser ? 40 : 0),
              right: isMobileUi ? 0 : (isUser ? 0 : 40),
              bottom: 4,
            ),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.content,
                  style: TextStyle(color: textColor),
                ),
                if (entry.phonetic != null && entry.phonetic!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    entry.phonetic!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _chatInputPill(
      String placeholder, double buttonSize, double maxWidth) {
    final pillWidth = (maxWidth * 0.6).clamp(220.0, 320.0);
    return Container(
      width: pillWidth,
      height: buttonSize,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFE4E7EE),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 10,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _inputController,
              decoration: InputDecoration(
                hintText: placeholder,
                hintStyle: const TextStyle(
                  color: Color(0xFF5E6A7C),
                  fontSize: 13,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
              style: const TextStyle(color: Color(0xFF1E2A3A)),
              minLines: 1,
              maxLines: 1,
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          InkWell(
            onTap: _sendMessage,
            child: Container(
              width: buttonSize - 12,
              height: buttonSize - 18,
              decoration: BoxDecoration(
                color: const Color(0xFF2C323B),
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionCircle({
    required IconData icon,
    required bool filled,
    double size = 56,
    double iconSize = 28,
    Color? background,
    Color? iconColor,
  }) {
    final color =
        background ?? (filled ? const Color(0xFF2F66EE) : const Color(0xFFE6EAF0));
    final resolvedIconColor =
        iconColor ?? (filled ? Colors.white : const Color(0xFF2F66EE));
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: filled
            ? const [
                BoxShadow(
                  color: Color(0x332F66EE),
                  blurRadius: 12,
                  offset: Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Icon(icon, color: resolvedIconColor, size: iconSize),
    );
  }
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedNav = 0;
  bool _flexibleModeLearn = true;
  bool _flexibleModeWriting = true;
  int _profileTabIndex = 1;
  String? _currentLessonTitle;
  final List<String> _technologyTopics = const [
    'Using a Smartphone',
    'Social Media',
    'Online Safety',
    'Passwords & Security',
    'Email Communication',
    'Apps and Downloads',
    'Troubleshooting',
    'Computer Basics',
    'AI and Chatbots',
    'Online Learning Tools',
    'Gaming',
    'Tech Support',
    'Internet Problems',
    'Cloud Storage',
    'Digital Payments',
  ];
  final List<String> _entertainmentTopics = const [
    'Watching Movies',
    'TV Shows',
    'Listening to Music',
    'Playing Games',
    'Going to Concerts',
    'Talking About Hobbies',
    'Reading Books',
    'Watching YouTube',
    'Social Events',
    'Festivals',
    'Outdoor Activities',
    'Photography',
    'Art and Culture',
    'Sports Events',
    'Nightlife',
  ];
  final List<String> _healthTopics = const [
    'Visiting a Doctor',
    'Describing Symptoms',
    'Buying Medicine',
    'Exercise Routine',
    'Going to the Gym',
    'Healthy Lifestyle',
    'Mental Health',
    'Sleeping Well',
    'Diet Plans',
    'Injuries',
    'Emergency Situations',
    'Yoga & Relaxation',
    'Stress Relief',
    'Health Checkups',
    'Talking About Illness',
  ];
  final List<String> _financeTopics = const [
    'Credit Cards',
    'Banking',
    'Saving Money',
    'Budgeting',
    'Paying Bills',
    'Online Payments',
    'Investing Basics',
    'Currency Exchange',
    'Shopping Budget',
    'Financial Planning',
    'E-wallets',
    'ATM Use',
    'Fraud Awareness',
  ];
  final List<String> _relationshipTopics = const [
    'Making Friends',
    'Introducing Yourself',
    'Family Members',
    'Dating',
    'Talking About Feelings',
    'Giving Advice',
    'Apologizing',
    'Invitations',
    'Celebrations',
    'Conflicts',
    'Compliments',
    'Social Etiquette',
    'Networking',
    'Keeping in Touch',
    'Saying Goodbye',
  ];
  final List<String> _educationTopics = const [
    'Classroom',
    'Asking Questions',
    'Doing Homework',
    'Taking Exams',
    'Group Projects',
    'Talking to Teachers',
    'School Subjects',
    'Giving Presentations',
    'Online Learning',
    'Study Plans',
    'Library Use',
    'School Rules',
    'Note Taking',
    'Academic Writing',
    'Graduation',
  ];
  final List<String> _travelTopics = const [
    'At the Airport',
    'Booking a Flight',
    'Checking into a Hotel',
    'Asking for Directions',
    'Using Public Transport',
    'Lost Passport',
    'At Immigration',
    'Renting a Car',
    'Packing Luggage',
    'Travel Problems',
    'Visiting Tourist Spots',
    'Buying Tickets',
    'Taking a Taxi',
    'Travel Planning',
    'Travel Insurance',
  ];
  final List<String> _dailyLifeTopics = const [
    'Morning Routine',
    'Going to Work/School',
    'Doing Housework',
    'Making Phone Calls',
    'Sending Messages',
    'Time Management',
    'Shopping for Essentials',
    'Watching TV',
    'Using Social Media',
    'Weekend Activities',
    'Running Errands',
    'Sleeping Habits',
    'Personal Hygiene',
    'Talking About Weather',
    'Daily Schedule',
  ];
  final List<String> _workTopics = const [
    'Job Interviews',
    'Writing Emails',
    'Office Conversations',
    'Meetings',
    'Making Presentations',
    'Asking for Help',
    'Deadlines',
    'Teamwork',
    'Office Equipment',
    'Remote Work',
    'Talking with Boss',
    'Business Trips',
    'Problem Solving',
    'Work Stress',
    'Career Planning',
  ];
  final List<String> _foodTopics = const [
    'Ordering at a Restaurant',
    'Fast Food Ordering',
    'Making Reservations',
    'Talking About Food Preferences',
    'At a Café',
    'Street Food',
    'Cooking at Home',
    'Reading a Menu',
    'Paying the Bill',
    'Complaining About Food',
    'Healthy Eating',
    'Ordering Delivery',
    'Buffet Dining',
    'Special Diets',
    'Dining Etiquette',
  ];
  final List<String> _shoppingTopics = const [
    'At the Supermarket',
    'Buying Clothes',
    'Asking for Discounts',
    'Online Shopping',
    'Returning Items',
    'Paying at the Counter',
    'Shopping for Groceries',
    'At a Convenience Store',
    'Comparing Prices',
    'Buying Electronics',
    'Shopping for Gifts',
    'Asking for Sizes',
    'At a Bookstore',
    'Shopping at a Night Market',
    'Customer Service Help',
  ];
  final List<String> _speakerPool = const [
    'Leo',
    'Anna',
    'Felix',
    'Sophie',
    'Max',
    'Lena',
    'Jonas',
    'Mia',
    'Noah',
    'Emma',
    'Lea',
    'Ryan',
    'Clara',
    'Ben',
    'Olivia',
  ];
  bool _reviewBeforeSend = false;
  bool _hideFeedback = false;
  bool _tutorial = false;
  bool _showResetPassword = false;
  bool _changingPassword = false;
  bool _deletingAccount = false;
  String? _changePasswordError;
  String? _changePasswordSuccess;
  bool _meLoading = false;
  String? _meUsername;
  String? _meEmail;
  String? _meNativeLanguage;
  String? _meTargetLanguage;
  String? _meError;

  String t(String key) => AppStrings.of(widget.nativeLanguage, key);

  String? _languageLabel(String? code) {
    if (code == null || code.isEmpty) {
      return null;
    }
    switch (code) {
      case 'en':
        return t('lang_english');
      case 'zh-Hant':
        return t('lang_zh_hant');
      case 'ja':
        return t('lang_japanese');
      case 'ko':
        return t('lang_korean');
      case 'fr':
        return t('lang_french');
      case 'de':
        return t('lang_german');
      case 'es':
        return t('lang_spanish');
      default:
        return code;
    }
  }

  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMe();
  }

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _loadMe() async {
    final token = widget.token;
    if (token == null || token.isEmpty) {
      return;
    }
    setState(() {
      _meLoading = true;
      _meError = null;
    });

    try {
    final uri = Uri.parse('$kApiBaseUrl/api/v1/auth/me');
      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        setState(() {
          _meUsername = data['username']?.toString();
          _meEmail = data['email']?.toString();
          _meNativeLanguage = data['native_language']?.toString();
          _meTargetLanguage = data['target_language']?.toString();
        });
      } else {
        setState(() => _meError = 'Unable to load profile');
      }
    } catch (exc) {
      setState(() => _meError = exc.toString());
    } finally {
      if (mounted) {
        setState(() => _meLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _selectedNav == 1
            ? _buildAcademicPage()
            : _selectedNav == 2
            ? _buildLearnPage()
            : _selectedNav == 3
                ? _buildWritingPage()
                : _selectedNav == 4
                    ? _buildRevisedPage()
                    : _selectedNav == 5
                        ? _buildProfilePage()
                        : _buildPracticePage(),
      ),
      bottomNavigationBar: _buildBottomZone(),
    );
  }

  Widget _buildAcademicPage() {
    final greeting = _buildGreeting();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Academic',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildConversationList(
            items: const [
              'Academic Writing',
              'Research Methods',
              'Presentation Skills',
            ],
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildPracticePage() {
    final greeting = _buildGreeting();
    _currentLessonTitle ??= t('talking_hometowns');
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(greeting, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFA335), Color(0xFFFF6231)],
                  ),
                ),
                child: Text(
                  t('upgrade_pro'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFD4EEF9),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    t('coach_tip'),
                    style: const TextStyle(
                      color: Color(0xFF27333C),
                      fontSize: 18,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF55C8F5), Color(0xFF1B85D7)],
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 64,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: Text(
                  'Technology',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
              const Spacer(),
              Text(
                t('progress_1_15'),
                style: TextStyle(
                  color: Color(0xFF5E6470),
                  fontSize: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/technology.png',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_technologyTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Technology',
                    items: _technologyTopics,
                    onSelect: (title) =>
                        setState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Entertainment',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/entertainment.jpg',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_entertainmentTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Entertainment',
                    items: _entertainmentTopics,
                    onSelect: (title) =>
                        setState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Health & Fitness',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/health_fitness.png',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_healthTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Health & Fitness',
                    items: _healthTopics,
                    onSelect: (title) =>
                        setState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Money & Finance',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/money_finance.png',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_financeTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Money & Finance',
                    items: _financeTopics,
                    onSelect: (title) =>
                        setState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Relationships',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/relationships.png',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_relationshipTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Relationships',
                    items: _relationshipTopics,
                    onSelect: (title) =>
                        setState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'School & Education',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/education.jpg',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_educationTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'School & Education',
                    items: _educationTopics,
                    onSelect: (title) =>
                        setState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Travel',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/travel.jpg',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_travelTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Travel',
                    items: _travelTopics,
                    onSelect: (title) =>
                        setState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Daily life',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/daily_life.jpg',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_dailyLifeTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Daily life',
                    items: _dailyLifeTopics,
                    onSelect: (title) =>
                        setState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Work & Office',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/work_office.png',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_workTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Work & Office',
                    items: _workTopics,
                    onSelect: (title) =>
                        setState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Food & Dining',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/food_dining.png',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_foodTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Food & Dining',
                    items: _foodTopics,
                    onSelect: (title) =>
                        setState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Shopping',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/shopping.png',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_shoppingTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Shopping',
                    items: _shoppingTopics,
                    onSelect: (title) =>
                        setState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  String _buildGreeting() {
    final displayName = (_meUsername ?? '').trim();
    return displayName.isEmpty ? t('hello') : '${t('hello')} $displayName';
  }

  String _userDisplayName() {
    final displayName = (_meUsername ?? '').trim();
    return displayName.isEmpty ? 'You' : displayName;
  }

  List<String> _firstItems(List<String> items, int count) {
    if (items.length <= count) {
      return items;
    }
    return items.sublist(0, count);
  }

  Widget _buildConversationList({required List<String> items}) {
    return Column(
      children: items.map((item) {
        return Column(
          children: [
            InkWell(
              onTap: () => _openConversationDetail(item),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF323A46),
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: Color(0xFF8A93A3)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Divider(height: 1, color: Color(0xFFE4E7ED)),
            const SizedBox(height: 18),
          ],
        );
      }).toList(),
    );
  }

  void _openConversationDetail(String title) {
    final speaker = _speakerForTitle(title);
    setState(() => _currentLessonTitle = title);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ConversationDetailScreen(
          title: title,
          speaker: speaker,
          placeholder: t('chat_placeholder'),
          userName: _userDisplayName(),
          nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
          targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
        ),
      ),
    );
  }

  String _speakerForTitle(String title) {
    final hash = title.runes.fold<int>(0, (sum, c) => sum + c);
    return _speakerPool[hash % _speakerPool.length];
  }

  Widget _buildLearnPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 180),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Center(
            child: Text(
              t('lesson_list'),
              style: TextStyle(
                color: Color(0xFF133F8A),
                fontSize: 50 / 2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1F2),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE5E5E8)),
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 18),
                      child: Icon(
                        Icons.menu_book_rounded,
                        color: Color(0xFFE32E34),
                        size: 92,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        t('lesson_card_desc'),
                        style: const TextStyle(
                          color: Color(0xFF454951),
                          fontSize: 24,
                          height: 1.34,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      t('flexible_mode'),
                      style: TextStyle(
                        color: Color(0xFF0E3F8D),
                        fontSize: 24 / 1.3,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Switch(
                      value: _flexibleModeLearn,
                      activeTrackColor: const Color(0xFF17479B),
                      activeThumbColor: Colors.white,
                      onChanged: (value) =>
                          setState(() => _flexibleModeLearn = value),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F3),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0xFFE3E4E7)),
            ),
            child: Row(
              children: [
                _levelTab('A1', t('level_novice'), true),
                _levelTab('A2', t('level_elementary'), false),
                _levelTab('B1', t('level_intermediate'), false),
                _levelTab('B2', t('level_upper_intermediate'), false),
                _levelTab('C1', t('level_advanced'), false),
              ],
            ),
          ),
          const SizedBox(height: 20),
            _lessonItem(
              number: '1',
              title: t('lesson_greetings'),
              desc:
                  t('lesson_greetings_desc'),
              active: true,
            ),
          const Divider(height: 28, color: Color(0xFFE3E5E8)),
            _lessonItem(
              number: '2',
              title: t('lesson_pronouns'),
              desc:
                  t('lesson_pronouns_desc'),
              active: true,
            ),
          const Divider(height: 28, color: Color(0xFFE3E5E8)),
            _lessonItem(
              number: '3',
              title: t('lesson_verbs'),
              desc:
                  t('lesson_verbs_desc'),
              active: false,
            ),
        ],
      ),
    );
  }

  Widget _buildWritingPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 180),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Center(
            child: Text(
              t('lesson_list'),
              style: TextStyle(
                color: Color(0xFF133F8A),
                fontSize: 50 / 2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1F2),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE5E5E8)),
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 18),
                      child: Icon(
                        Icons.menu_book_rounded,
                        color: Color(0xFFE32E34),
                        size: 92,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        t('lesson_card_desc'),
                        style: const TextStyle(
                          color: Color(0xFF454951),
                          fontSize: 24,
                          height: 1.34,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      t('flexible_mode'),
                      style: TextStyle(
                        color: Color(0xFF0E3F8D),
                        fontSize: 24 / 1.3,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Switch(
                      value: _flexibleModeWriting,
                      activeTrackColor: const Color(0xFF17479B),
                      activeThumbColor: Colors.white,
                      onChanged: (value) =>
                          setState(() => _flexibleModeWriting = value),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F3),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0xFFE3E4E7)),
            ),
            child: Row(
              children: [
                _levelTab('A1', t('level_novice'), true),
                _levelTab('A2', t('level_elementary'), false),
                _levelTab('B1', t('level_intermediate'), false),
                _levelTab('B2', t('level_upper_intermediate'), false),
                _levelTab('C1', t('level_advanced'), false),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _lessonItem(
            number: '1',
            title: t('lesson_greetings'),
            desc: t('lesson_greetings_desc'),
            active: true,
          ),
          const Divider(height: 28, color: Color(0xFFE3E5E8)),
          _lessonItem(
            number: '2',
            title: t('lesson_pronouns'),
            desc: t('lesson_pronouns_desc'),
            active: true,
          ),
          const Divider(height: 28, color: Color(0xFFE3E5E8)),
          _lessonItem(
            number: '3',
            title: t('lesson_verbs'),
            desc: t('lesson_verbs_desc'),
            active: false,
          ),
        ],
      ),
    );
  }

  Widget _buildRevisedPage() {
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 140),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                _revisedCard(
                  title: t('quick_answer'),
                  subtitle: t('multiple_choice'),
                  icon: Icons.help_outline_rounded,
                  color: const Color(0xFF2F66EE),
                ),
                const SizedBox(width: 14),
                _revisedCard(
                  title: t('flashcards'),
                  subtitle: t('spelling_practice'),
                  icon: Icons.keyboard_rounded,
                  color: const Color(0xFFED8B2A),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              t('vocabulary_list'),
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            _revisedListRow(
              title: 'router',
              subtitle: 'router',
            ),
            const Divider(height: 26, color: Color(0xFFE6E8EF)),
            _revisedListRow(
              title: t('one_word'),
              subtitle: '',
              trailing: const Icon(Icons.chevron_right_rounded,
                  color: Color(0xFF9AA3B2)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _revisedCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        height: 120,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF1E2A3A),
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _revisedListRow({
    required String title,
    required String subtitle,
    Widget? trailing,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF2F66EE),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitle.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    subtitle,
                    style: const TextStyle(color: Color(0xFF8C95A5)),
                  ),
                ),
            ],
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _buildProfilePage() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontal =
            width < 360 ? 14.0 : width < 480 ? 18.0 : 24.0;
        final maxWidth = width < 600 ? width : 560.0;

        return Container(
          color: Colors.white,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 140),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _profileTab(t('general'), 0),
                        _profileTab(t('account'), 1),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _showResetPassword
                        ? _buildResetPasswordPage()
                        : _profileTabIndex == 1
                            ? _buildAccountTab()
                            : _buildGeneralTab(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _profileTab(String label, int index) {
    final selected = _profileTabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _profileTabIndex = index),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: selected ? const Color(0xFF2B66D9) : const Color(0xFF8C95A5),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 3,
              width: 44,
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF2B66D9) : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountTab() {
    final username = _meUsername ?? t('loading');
    final email = _meEmail ?? t('loading');
    return Column(
      children: [
        _profileSectionCard(
          context: context,
          title: t('personal_info'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_meError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _meError!,
                    style: const TextStyle(color: Color(0xFFE04A4A)),
                  ),
                ),
              Text(
                t('username'),
                style: TextStyle(color: Color(0xFF5A6575)),
              ),
              const SizedBox(height: 8),
              _profileTextField(context, _meLoading ? t('loading') : username),
              const SizedBox(height: 14),
              Text(
                t('email_cannot_change'),
                style: TextStyle(color: Color(0xFF5A6575)),
              ),
              const SizedBox(height: 8),
              _profileTextField(context, _meLoading ? t('loading') : email),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _profileSectionCard(
          context: context,
          title: t('security'),
          child: Column(
            children: [
              _profileRowItem(
                icon: Icons.logout_rounded,
                color: const Color(0xFF2C7CFF),
                title: t('logout'),
                subtitle: t('logout_desc'),
                onTap: widget.onLogout,
              ),
              const Divider(height: 24, color: Color(0xFFE6E8EF)),
              _profileRowItem(
                icon: Icons.lock_reset_rounded,
                color: const Color(0xFF2C7CFF),
                title: t('reset_password'),
                subtitle: t('reset_password_desc'),
                onTap: () => setState(() => _showResetPassword = true),
              ),
              const Divider(height: 24, color: Color(0xFFE6E8EF)),
              _profileRowItem(
                icon: Icons.delete_forever_rounded,
                color: const Color(0xFFE04A4A),
                title: t('delete_account'),
                subtitle: t('delete_account_desc'),
                onTap: _confirmDeleteAccount,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResetPasswordPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: () => setState(() => _showResetPassword = false),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
          label: Text(t('back')),
        ),
        const SizedBox(height: 8),
        Text(
          t('change_password'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E2A3A),
          ),
        ),
        const SizedBox(height: 16),
        _profileInputField(
          label: t('current_password'),
          controller: _oldPasswordController,
          obscure: true,
        ),
        const SizedBox(height: 12),
        _profileInputField(
          label: t('new_password'),
          controller: _newPasswordController,
          obscure: true,
        ),
        const SizedBox(height: 12),
        _profileInputField(
          label: t('confirm_new_password'),
          controller: _confirmPasswordController,
          obscure: true,
        ),
        if (_changePasswordError != null) ...[
          const SizedBox(height: 12),
          Text(
            _changePasswordError!,
            style: const TextStyle(color: Color(0xFFE04A4A)),
          ),
        ],
        if (_changePasswordSuccess != null) ...[
          const SizedBox(height: 12),
          Text(
            _changePasswordSuccess!,
            style: const TextStyle(color: Color(0xFF1F9D55)),
          ),
        ],
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _changingPassword ? null : _submitChangePassword,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2F66EE),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              _changingPassword ? t('saving') : t('confirm'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submitChangePassword() async {
    final token = widget.token;
    if (token == null || token.isEmpty) {
      setState(() => _changePasswordError = t('not_authenticated'));
      return;
    }
    if (_newPasswordController.text != _confirmPasswordController.text) {
      setState(() => _changePasswordError = t('password_mismatch'));
      return;
    }
    setState(() {
      _changingPassword = true;
      _changePasswordError = null;
      _changePasswordSuccess = null;
    });

    try {
      final uri = Uri.parse('$kApiBaseUrl/api/v1/auth/change-password');
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'current_password': _oldPasswordController.text,
          'new_password': _newPasswordController.text,
        }),
      );

      if (response.statusCode == 200) {
        setState(() {
          _changePasswordSuccess = t('password_updated');
          _oldPasswordController.clear();
          _newPasswordController.clear();
          _confirmPasswordController.clear();
          _showResetPassword = false;
        });
      } else {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        setState(
          () => _changePasswordError = data['detail']?.toString() ?? t('failed'),
        );
      }
    } catch (exc) {
      setState(() => _changePasswordError = exc.toString());
    } finally {
      if (mounted) {
        setState(() => _changingPassword = false);
      }
    }
  }

  Future<void> _confirmDeleteAccount() async {
    if (_deletingAccount) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(t('delete_account_title')),
          content: Text(t('delete_account_message')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(t('cancel')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE04A4A),
              ),
              child: Text(t('confirm_delete')),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _deleteAccount();
    }
  }

  Future<void> _deleteAccount() async {
    final token = widget.token;
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('not_authenticated'))),
      );
      return;
    }

    setState(() => _deletingAccount = true);
    try {
      final uri = Uri.parse('$kApiBaseUrl/api/v1/auth/delete');
      final response = await http.delete(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        widget.onLogout();
      } else {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final message = data['detail']?.toString() ?? t('failed');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (exc) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(exc.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _deletingAccount = false);
      }
    }
  }

  Widget _buildGeneralTab() {
    final targetLabel = _languageLabel(_meTargetLanguage) ?? t('loading');
    final nativeLabel = _languageLabel(_meNativeLanguage) ?? t('loading');
    return Column(
      children: [
        _settingsRow(
          label: t('you_are_studying'),
          value: targetLabel,
          trailing: const Icon(Icons.chevron_right_rounded,
              color: Color(0xFF9AA3B2)),
        ),
        _settingsRow(
          label: t('main_language'),
          value: nativeLabel,
          trailing: const Icon(Icons.chevron_right_rounded,
              color: Color(0xFF9AA3B2)),
        ),
        _settingsRow(
          label: t('language_level'),
          value: t('level_a1'),
          trailing: const Icon(Icons.chevron_right_rounded,
              color: Color(0xFF9AA3B2)),
        ),
        _settingsRow(
          label: t('voice_speed'),
          customTrailing: _voiceSpeedControl(),
        ),
        _settingsToggleRow(
          label: t('review_before_sending'),
          value: _reviewBeforeSend,
          onChanged: (v) => setState(() => _reviewBeforeSend = v),
        ),
        _settingsToggleRow(
          label: t('hide_feedback'),
          value: _hideFeedback,
          onChanged: (v) => setState(() => _hideFeedback = v),
        ),
        _settingsToggleRow(
          label: t('tutorial'),
          value: _tutorial,
          onChanged: (v) => setState(() => _tutorial = v),
        ),
        const SizedBox(height: 14),
        _settingsRow(
          label: t('support'),
          trailing: const Icon(Icons.open_in_new_rounded,
              color: Color(0xFF9AA3B2)),
        ),
      ],
    );
  }

  Widget _settingsRow({
    required String label,
    String? value,
    Widget? trailing,
    Widget? customTrailing,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE9ECF2)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF2B323A),
                fontSize: 15,
              ),
            ),
          ),
          if (value != null) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF8C95A5)),
              ),
            ),
          ],
          if (customTrailing != null) customTrailing,
          if (customTrailing == null && trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _settingsToggleRow({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE9ECF2)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF2B323A),
                fontSize: 15,
              ),
            ),
          ),
          Switch(
            value: value,
            activeTrackColor: const Color(0xFF1F4EA8),
            activeThumbColor: Colors.white,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _voiceSpeedControl() {
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: const Color(0xFF1F4EA8),
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.chevron_left_rounded,
            color: Colors.white,
            size: 18,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          t('voice_normal'),
          style: const TextStyle(color: Color(0xFF2B323A)),
        ),
        const SizedBox(width: 10),
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: const Color(0xFF1F4EA8),
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.chevron_right_rounded,
            color: Colors.white,
            size: 18,
          ),
        ),
      ],
    );
  }

  Widget _profileSectionCard({
    required BuildContext context,
    required String title,
    required Widget child,
  }) {
    final width = MediaQuery.of(context).size.width;
    final padding = width < 360 ? 12.0 : 16.0;
    final titleSize = width < 360 ? 16.0 : 18.0;
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FB),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 10,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: titleSize,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E2A3A),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _profileTextField(BuildContext context, String value) {
    final width = MediaQuery.of(context).size.width;
    final horizontal = width < 360 ? 10.0 : 14.0;
    final fontSize = width < 360 ? 13.0 : 14.0;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E4EC)),
      ),
      child: Text(
        value,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: const Color(0xFF1E2A3A), fontSize: fontSize),
      ),
    );
  }

  Widget _profileInputField({
    required String label,
    required TextEditingController controller,
    bool obscure = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF5A6575)),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E4EC)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E4EC)),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _profileRowItem({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E2A3A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(color: Color(0xFF7C8594)),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF8A93A3)),
        ],
      ),
    );
  }

  Widget _levelTab(String level, String label, bool selected) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1232B6) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            Text(
              level,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black,
                fontSize: 24 / 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? const Color(0xFFDDE5FF) : const Color(0xFF1A1D23),
                fontSize: 19,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lessonItem({
    required String number,
    required String title,
    required String desc,
    required bool active,
  }) {
    final titleColor = active ? const Color(0xFF1550B0) : const Color(0xFF8D9097);
    final bodyColor = active ? const Color(0xFF21262D) : const Color(0xFFB6B9BF);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF1352BB) : const Color(0xFFA9ADB4),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: titleColor,
                  fontSize: 45 / 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                desc,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: bodyColor,
                  fontSize: 26 / 1.5,
                  height: 1.34,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomZone() {
    final learnMode = _selectedNav == 2 || _selectedNav == 3;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E8EE))),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: learnMode
                        ? const [Color(0xFFE04378), Color(0xFFBF004A)]
                        : const [Color(0xFF3169EA), Color(0xFF1E50C5)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      learnMode
                          ? t('continue_course')
                          : t('current_lesson'),
                      style: TextStyle(
                        color: learnMode
                            ? const Color(0xFFFFD2E4)
                            : const Color(0xFFBBCCFF),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      learnMode
                          ? t('lesson_greetings')
                          : (_currentLessonTitle ?? t('talking_hometowns')),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            BottomNavigationBar(
              currentIndex: _selectedNav,
              onTap: (i) => setState(() => _selectedNav = i),
              type: BottomNavigationBarType.fixed,
              showUnselectedLabels: true,
              selectedItemColor: const Color(0xFF2F66EE),
              unselectedItemColor: const Color(0xFF8D9098),
              elevation: 0,
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.chat_bubble_outline),
                  activeIcon: const Icon(Icons.chat_bubble),
                  label: t('tab_conversation'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.school_outlined),
                  activeIcon: const Icon(Icons.school),
                  label: t('tab_academic'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.person_outline),
                  activeIcon: const Icon(Icons.person),
                  label: t('tab_learn'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.menu_book_outlined),
                  activeIcon: const Icon(Icons.menu_book),
                  label: t('tab_writing'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.auto_fix_high_outlined),
                  activeIcon: const Icon(Icons.auto_fix_high),
                  label: t('tab_revised'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.account_circle_outlined),
                  activeIcon: const Icon(Icons.account_circle),
                  label: t('tab_general'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatEntry {
  _ChatEntry({required this.role, required this.content, this.phonetic});

  final String role;
  final String content;
  final String? phonetic;
}


