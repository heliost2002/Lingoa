import 'package:flutter/material.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';
import 'package:provider/provider.dart';

const List<String> _technologyTopicKeys = [
  'conv_topic_using_smartphone',
  'conv_topic_social_media',
  'conv_topic_online_safety',
  'conv_topic_passwords_security',
  'conv_topic_email_communication',
  'conv_topic_apps_downloads',
  'conv_topic_troubleshooting',
  'conv_topic_computer_basics',
  'conv_topic_ai_chatbots',
  'conv_topic_online_learning_tools',
  'conv_topic_gaming',
  'conv_topic_tech_support',
  'conv_topic_internet_problems',
  'conv_topic_cloud_storage',
  'conv_topic_digital_payments',
];

const List<String> _entertainmentTopicKeys = [
  'conv_topic_watching_movies',
  'conv_topic_tv_shows',
  'conv_topic_listening_to_music',
  'conv_topic_playing_games',
  'conv_topic_going_to_concerts',
  'conv_topic_talking_about_hobbies',
  'conv_topic_reading_books',
  'conv_topic_watching_youtube',
  'conv_topic_social_events',
  'conv_topic_festivals',
  'conv_topic_outdoor_activities',
  'conv_topic_photography',
  'conv_topic_art_and_culture',
  'conv_topic_sports_events',
  'conv_topic_nightlife',
];

const List<String> _healthTopicKeys = [
  'conv_topic_visiting_a_doctor',
  'conv_topic_describing_symptoms',
  'conv_topic_buying_medicine',
  'conv_topic_exercise_routine',
  'conv_topic_going_to_the_gym',
  'conv_topic_healthy_lifestyle',
  'conv_topic_mental_health',
  'conv_topic_sleeping_well',
  'conv_topic_diet_plans',
  'conv_topic_injuries',
  'conv_topic_emergency_situations',
  'conv_topic_yoga_relaxation',
  'conv_topic_stress_relief',
  'conv_topic_health_checkups',
  'conv_topic_talking_about_illness',
];

const List<String> _financeTopicKeys = [
  'conv_topic_credit_cards',
  'conv_topic_banking',
  'conv_topic_saving_money',
  'conv_topic_budgeting',
  'conv_topic_paying_bills',
  'conv_topic_online_payments',
  'conv_topic_investing_basics',
  'conv_topic_currency_exchange',
  'conv_topic_shopping_budget',
  'conv_topic_financial_planning',
  'conv_topic_e_wallets',
  'conv_topic_atm_use',
  'conv_topic_fraud_awareness',
];

const List<String> _relationshipTopicKeys = [
  'conv_topic_making_friends',
  'conv_topic_introducing_yourself',
  'conv_topic_family_members',
  'conv_topic_dating',
  'conv_topic_talking_about_feelings',
  'conv_topic_giving_advice',
  'conv_topic_apologizing',
  'conv_topic_invitations',
  'conv_topic_celebrations',
  'conv_topic_conflicts',
  'conv_topic_compliments',
  'conv_topic_social_etiquette',
  'conv_topic_networking',
  'conv_topic_keeping_in_touch',
  'conv_topic_saying_goodbye',
];

const List<String> _educationTopicKeys = [
  'conv_topic_classroom',
  'conv_topic_asking_questions',
  'conv_topic_doing_homework',
  'conv_topic_taking_exams',
  'conv_topic_group_projects',
  'conv_topic_talking_to_teachers',
  'conv_topic_school_subjects',
  'conv_topic_giving_presentations',
  'conv_topic_online_learning',
  'conv_topic_study_plans',
  'conv_topic_library_use',
  'conv_topic_school_rules',
  'conv_topic_note_taking',
  'conv_topic_academic_writing',
  'conv_topic_graduation',
];

const List<String> _travelTopicKeys = [
  'conv_topic_at_the_airport',
  'conv_topic_booking_a_flight',
  'conv_topic_checking_into_a_hotel',
  'conv_topic_asking_for_directions',
  'conv_topic_using_public_transport',
  'conv_topic_lost_passport',
  'conv_topic_at_immigration',
  'conv_topic_renting_a_car',
  'conv_topic_packing_luggage',
  'conv_topic_travel_problems',
  'conv_topic_visiting_tourist_spots',
  'conv_topic_buying_tickets',
  'conv_topic_taking_a_taxi',
  'conv_topic_travel_planning',
  'conv_topic_travel_insurance',
];

const List<String> _dailyLifeTopicKeys = [
  'conv_topic_morning_routine',
  'conv_topic_going_to_work_school',
  'conv_topic_doing_housework',
  'conv_topic_making_phone_calls',
  'conv_topic_sending_messages',
  'conv_topic_time_management',
  'conv_topic_shopping_for_essentials',
  'conv_topic_watching_tv',
  'conv_topic_using_social_media',
  'conv_topic_weekend_activities',
  'conv_topic_running_errands',
  'conv_topic_sleeping_habits',
  'conv_topic_personal_hygiene',
  'conv_topic_talking_about_weather',
  'conv_topic_daily_schedule',
];

const List<String> _workTopicKeys = [
  'conv_topic_job_interviews',
  'conv_topic_writing_emails',
  'conv_topic_office_conversations',
  'conv_topic_meetings',
  'conv_topic_making_presentations',
  'conv_topic_asking_for_help',
  'conv_topic_deadlines',
  'conv_topic_teamwork',
  'conv_topic_office_equipment',
  'conv_topic_remote_work',
  'conv_topic_talking_with_boss',
  'conv_topic_business_trips',
  'conv_topic_problem_solving',
  'conv_topic_work_stress',
  'conv_topic_career_planning',
];

const List<String> _foodTopicKeys = [
  'conv_topic_ordering_at_a_restaurant',
  'conv_topic_fast_food_ordering',
  'conv_topic_making_reservations',
  'conv_topic_talking_about_food_preferences',
  'conv_topic_at_a_cafe',
  'conv_topic_street_food',
  'conv_topic_cooking_at_home',
  'conv_topic_reading_a_menu',
  'conv_topic_paying_the_bill',
  'conv_topic_complaining_about_food',
  'conv_topic_healthy_eating',
  'conv_topic_ordering_delivery',
  'conv_topic_buffet_dining',
  'conv_topic_special_diets',
  'conv_topic_dining_etiquette',
];

const List<String> _shoppingTopicKeys = [
  'conv_topic_at_the_supermarket',
  'conv_topic_buying_clothes',
  'conv_topic_asking_for_discounts',
  'conv_topic_online_shopping',
  'conv_topic_returning_items',
  'conv_topic_paying_at_the_counter',
  'conv_topic_shopping_for_groceries',
  'conv_topic_at_a_convenience_store',
  'conv_topic_comparing_prices',
  'conv_topic_buying_electronics',
  'conv_topic_shopping_for_gifts',
  'conv_topic_asking_for_sizes',
  'conv_topic_at_a_bookstore',
  'conv_topic_shopping_at_a_night_market',
  'conv_topic_customer_service_help',
];

const List<_TopicGroupData> _topicGroups = [
  _TopicGroupData(
    sectionTitleKey: 'conv_section_technology',
    imageAsset: 'assets/images/technology.jpg',
    topicKeys: _technologyTopicKeys,
  ),
  _TopicGroupData(
    sectionTitleKey: 'conv_section_entertainment',
    imageAsset: 'assets/images/entertainment.jpg',
    topicKeys: _entertainmentTopicKeys,
  ),
  _TopicGroupData(
    sectionTitleKey: 'conv_section_travel',
    imageAsset: 'assets/images/travel.jpg',
    topicKeys: _travelTopicKeys,
  ),
  _TopicGroupData(
    sectionTitleKey: 'conv_section_health',
    imageAsset: 'assets/images/health_fitness.jpg',
    topicKeys: _healthTopicKeys,
  ),
  _TopicGroupData(
    sectionTitleKey: 'conv_section_finance',
    imageAsset: 'assets/images/money_finance.jpg',
    topicKeys: _financeTopicKeys,
  ),
  _TopicGroupData(
    sectionTitleKey: 'conv_section_relationships',
    imageAsset: 'assets/images/relationships.jpg',
    topicKeys: _relationshipTopicKeys,
  ),
  _TopicGroupData(
    sectionTitleKey: 'conv_section_education',
    imageAsset: 'assets/images/education.jpg',
    topicKeys: _educationTopicKeys,
  ),
  _TopicGroupData(
    sectionTitleKey: 'conv_section_daily_life',
    imageAsset: 'assets/images/daily_life.jpg',
    topicKeys: _dailyLifeTopicKeys,
  ),
  _TopicGroupData(
    sectionTitleKey: 'conv_section_work',
    imageAsset: 'assets/images/work_office.jpg',
    topicKeys: _workTopicKeys,
  ),
  _TopicGroupData(
    sectionTitleKey: 'conv_section_food',
    imageAsset: 'assets/images/food_dining.jpg',
    topicKeys: _foodTopicKeys,
  ),
  _TopicGroupData(
    sectionTitleKey: 'conv_section_shopping',
    imageAsset: 'assets/images/shopping.jpg',
    topicKeys: _shoppingTopicKeys,
  ),
];

const String _defaultTopicImage = 'assets/images/technology.jpg';

class ConversationTabPage extends StatefulWidget {
  const ConversationTabPage({
    super.key,
    required this.nativeLanguage,
    required this.targetLanguage,
    this.onLessonSelected,
    this.onOpenTopicChat,
  });

  final String nativeLanguage;
  final String targetLanguage;
  final ValueChanged<String>? onLessonSelected;
  final ValueChanged<String>? onOpenTopicChat;

  @override
  State<ConversationTabPage> createState() => _ConversationTabPageState();
}

class _ConversationTabPageState extends State<ConversationTabPage> {
  String? _selectedLessonKey;
  String _selectedTopicImage = _defaultTopicImage;

  String uiT(String key) => AppStrings.of(widget.nativeLanguage, key);
  String topicT(String key) => AppStrings.of(widget.targetLanguage, key);

  @override
  void initState() {
    super.initState();
    _selectedLessonKey = _technologyTopicKeys.first;
    _selectedTopicImage = _imageForTopicKey(_selectedLessonKey);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _selectedLessonKey == null) {
        return;
      }
      widget.onLessonSelected?.call(topicT(_selectedLessonKey!));
    });
  }

  @override
  void didUpdateWidget(covariant ConversationTabPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetLanguage != widget.targetLanguage &&
        _selectedLessonKey != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _selectedLessonKey == null) {
          return;
        }
        widget.onLessonSelected?.call(topicT(_selectedLessonKey!));
      });
    }
  }

  void _selectLesson(String topicKey, {String? imagePath}) {
    setState(() {
      _selectedLessonKey = topicKey;
      _selectedTopicImage = imagePath ?? _imageForTopicKey(topicKey);
    });
    widget.onLessonSelected?.call(topicT(topicKey));
  }

  void _openTopicChat(String topicKey, {String? imagePath}) {
    _selectLesson(topicKey, imagePath: imagePath);
    widget.onOpenTopicChat?.call(topicT(topicKey));
  }

  void _openAllTopics(_TopicGroupData group) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _AllTopicsPage(
          sectionTitle: topicT(group.sectionTitleKey),
          topicKeys: group.topicKeys,
          translateTopic: topicT,
          onTopicTapped: (topicKey) =>
              _openTopicChat(topicKey, imagePath: group.imageAsset),
        ),
      ),
    );
  }

  String _imageForTopicKey(String? topicKey) {
    if (topicKey == null) {
      return _defaultTopicImage;
    }

    for (final group in _topicGroups) {
      if (group.topicKeys.contains(topicKey)) {
        return group.imageAsset;
      }
    }

    return _defaultTopicImage;
  }

  @override
  Widget build(BuildContext context) {
    final me = context.watch<MeController>();
    final cs = Theme.of(context).colorScheme;
    return Container(
      color: cs.surface,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 140),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _selectedLessonKey == null ? '-' : topicT(_selectedLessonKey!),
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${uiT('hello')} ${me.username ?? uiT('loading')}',
              style: TextStyle(
                fontSize: 14,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                _selectedTopicImage,
                width: double.infinity,
                height: 170,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: double.infinity,
                    height: 170,
                    color: cs.surfaceContainerHighest,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      size: 28,
                      color: cs.onSurfaceVariant,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            for (int i = 0; i < _topicGroups.length; i++) ...[
              _topicSection(_topicGroups[i]),
              if (i != _topicGroups.length - 1) const SizedBox(height: 20),
            ],
          ],
        ),
      ),
    );
  }

  Widget _topicSection(_TopicGroupData group) {
    final cs = Theme.of(context).colorScheme;
    final List<String> previewTopicKeys = group.topicKeys.take(3).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  topicT(group.sectionTitleKey),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  group.imageAsset,
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 52,
                      height: 52,
                      color: cs.surfaceContainerHighest,
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: 18,
                        color: cs.onSurfaceVariant,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(height: 1, color: cs.outlineVariant),
          const SizedBox(height: 10),
          ...previewTopicKeys.map(
            (topicKey) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                topicT(topicKey),
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: cs.onSurfaceVariant,
              ),
              onTap: () =>
                  _openTopicChat(topicKey, imagePath: group.imageAsset),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _openAllTopics(group),
              child: Text(
                uiT('view_all'),
                style: TextStyle(color: cs.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AllTopicsPage extends StatelessWidget {
  const _AllTopicsPage({
    required this.sectionTitle,
    required this.topicKeys,
    required this.translateTopic,
    required this.onTopicTapped,
  });

  final String sectionTitle;
  final List<String> topicKeys;
  final String Function(String key) translateTopic;
  final ValueChanged<String> onTopicTapped;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(sectionTitle)),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
        itemCount: topicKeys.length,
        itemBuilder: (context, index) {
          final String topicKey = topicKeys[index];
          return Card(
            color: cs.surfaceContainer,
            surfaceTintColor: Colors.transparent,
            child: ListTile(
              title: Text(
                translateTopic(topicKey),
                style: TextStyle(color: cs.onSurface),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: cs.onSurfaceVariant,
              ),
              onTap: () {
                onTopicTapped(topicKey);
                Navigator.of(context).pop();
              },
            ),
          );
        },
      ),
    );
  }
}

class _TopicGroupData {
  const _TopicGroupData({
    required this.sectionTitleKey,
    required this.imageAsset,
    required this.topicKeys,
  });

  final String sectionTitleKey;
  final String imageAsset;
  final List<String> topicKeys;
}
