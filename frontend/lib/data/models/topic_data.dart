import 'package:flutter/material.dart';

class Topic {
  final String id;
    final String titleKey;
  final IconData icon;

    Topic({required this.id, required this.titleKey, required this.icon});
}

class TopicCategory {
  final String id;
    final String titleKey;
  final IconData icon;
  final List<Topic> topics;

  TopicCategory({
    required this.id,
        required this.titleKey,
    required this.icon,
    required this.topics,
  });
}

// Individual topics for each category.
// NOTE: Category titles use `conv_section_*` keys; topic titles use `conv_topic_*` keys.
final List<TopicCategory> topicCategories = [
  TopicCategory(
        id: 'daily_life',
        titleKey: 'conv_section_daily_life',
    icon: Icons.person,
    topics: [
      Topic(
                id: 'conv_topic_introducing_yourself',
                titleKey: 'conv_topic_introducing_yourself',
                icon: Icons.badge,
            ),
            Topic(
                id: 'conv_topic_daily_schedule',
                titleKey: 'conv_topic_daily_schedule',
                icon: Icons.today,
            ),
            Topic(
                id: 'conv_topic_morning_routine',
                titleKey: 'conv_topic_morning_routine',
                icon: Icons.light_mode,
            ),
            Topic(
                id: 'conv_topic_doing_housework',
                titleKey: 'conv_topic_doing_housework',
                icon: Icons.home,
            ),
            Topic(
                id: 'conv_topic_personal_hygiene',
                titleKey: 'conv_topic_personal_hygiene',
                icon: Icons.spa,
            ),
            Topic(
                id: 'conv_topic_weekend_activities',
                titleKey: 'conv_topic_weekend_activities',
                icon: Icons.event,
            ),
    ],
  ),
  TopicCategory(
    id: 'travel',
        titleKey: 'conv_section_travel',
    icon: Icons.airplanemode_active,
    topics: [
            Topic(
                id: 'conv_topic_travel_planning',
                titleKey: 'conv_topic_travel_planning',
                icon: Icons.map,
            ),
            Topic(
                id: 'conv_topic_at_the_airport',
                titleKey: 'conv_topic_at_the_airport',
                icon: Icons.flight,
            ),
            Topic(
                id: 'conv_topic_at_immigration',
                titleKey: 'conv_topic_at_immigration',
                icon: Icons.badge_outlined,
            ),
            Topic(
                id: 'conv_topic_checking_into_a_hotel',
                titleKey: 'conv_topic_checking_into_a_hotel',
                icon: Icons.hotel,
            ),
            Topic(
                id: 'conv_topic_asking_for_directions',
                titleKey: 'conv_topic_asking_for_directions',
                icon: Icons.directions,
            ),
            Topic(
                id: 'conv_topic_using_public_transport',
                titleKey: 'conv_topic_using_public_transport',
                icon: Icons.directions_transit,
            ),
    ],
  ),
  TopicCategory(
    id: 'work',
        titleKey: 'conv_section_work',
    icon: Icons.work,
    topics: [
            Topic(
                id: 'conv_topic_office_conversations',
                titleKey: 'conv_topic_office_conversations',
                icon: Icons.domain,
            ),
            Topic(
                id: 'conv_topic_meetings',
                titleKey: 'conv_topic_meetings',
                icon: Icons.groups,
            ),
            Topic(
                id: 'conv_topic_email_communication',
                titleKey: 'conv_topic_email_communication',
                icon: Icons.mail,
            ),
            Topic(
                id: 'conv_topic_giving_presentations',
                titleKey: 'conv_topic_giving_presentations',
                icon: Icons.slideshow,
            ),
            Topic(
                id: 'conv_topic_teamwork',
                titleKey: 'conv_topic_teamwork',
                icon: Icons.group_work,
            ),
            Topic(
                id: 'conv_topic_job_interviews',
                titleKey: 'conv_topic_job_interviews',
                icon: Icons.videocam,
            ),
    ],
  ),
  TopicCategory(
    id: 'education',
        titleKey: 'conv_section_education',
    icon: Icons.school,
    topics: [
            Topic(
                id: 'conv_topic_classroom',
                titleKey: 'conv_topic_classroom',
                icon: Icons.class_,
            ),
            Topic(
                id: 'conv_topic_school_subjects',
                titleKey: 'conv_topic_school_subjects',
                icon: Icons.menu_book,
            ),
            Topic(
                id: 'conv_topic_doing_homework',
                titleKey: 'conv_topic_doing_homework',
                icon: Icons.assignment_turned_in,
            ),
            Topic(
                id: 'conv_topic_taking_exams',
                titleKey: 'conv_topic_taking_exams',
                icon: Icons.quiz,
            ),
            Topic(
                id: 'conv_topic_group_projects',
                titleKey: 'conv_topic_group_projects',
                icon: Icons.groups_2,
            ),
            Topic(
                id: 'conv_topic_online_learning',
                titleKey: 'conv_topic_online_learning',
                icon: Icons.computer,
            ),
    ],
  ),
  TopicCategory(
    id: 'health',
        titleKey: 'conv_section_health',
    icon: Icons.favorite,
    topics: [
            Topic(
                id: 'conv_topic_visiting_a_doctor',
                titleKey: 'conv_topic_visiting_a_doctor',
                icon: Icons.medical_services,
            ),
            Topic(
                id: 'conv_topic_describing_symptoms',
                titleKey: 'conv_topic_describing_symptoms',
                icon: Icons.sick,
            ),
            Topic(
                id: 'conv_topic_mental_health',
                titleKey: 'conv_topic_mental_health',
                icon: Icons.psychology,
            ),
            Topic(
                id: 'conv_topic_exercise_routine',
                titleKey: 'conv_topic_exercise_routine',
                icon: Icons.fitness_center,
            ),
            Topic(
                id: 'conv_topic_healthy_eating',
                titleKey: 'conv_topic_healthy_eating',
                icon: Icons.apple,
            ),
            Topic(
                id: 'conv_topic_injuries',
                titleKey: 'conv_topic_injuries',
                icon: Icons.healing,
            ),
    ],
  ),
    TopicCategory(
        id: 'emergency',
        titleKey: 'conv_section_emergency',
        icon: Icons.emergency,
        topics: [
            Topic(
                id: 'conv_topic_calling_emergency_services',
                titleKey: 'conv_topic_calling_emergency_services',
                icon: Icons.call,
            ),
            Topic(
                id: 'conv_topic_reporting_an_accident',
                titleKey: 'conv_topic_reporting_an_accident',
                icon: Icons.report,
            ),
            Topic(
                id: 'conv_topic_fire_emergency',
                titleKey: 'conv_topic_fire_emergency',
                icon: Icons.local_fire_department,
            ),
            Topic(
                id: 'conv_topic_asking_for_help',
                titleKey: 'conv_topic_asking_for_help',
                icon: Icons.help,
            ),
            Topic(
                id: 'conv_topic_first_aid',
                titleKey: 'conv_topic_first_aid',
                icon: Icons.health_and_safety,
            ),
            Topic(
                id: 'conv_topic_police_assistance',
                titleKey: 'conv_topic_police_assistance',
                icon: Icons.local_police,
            ),
        ],
    ),
  TopicCategory(
    id: 'food',
        titleKey: 'conv_section_food',
    icon: Icons.restaurant,
    topics: [
            Topic(
                id: 'conv_topic_ordering_at_a_restaurant',
                titleKey: 'conv_topic_ordering_at_a_restaurant',
                icon: Icons.dining,
            ),
            Topic(
                id: 'conv_topic_fast_food_ordering',
                titleKey: 'conv_topic_fast_food_ordering',
                icon: Icons.fastfood,
            ),
            Topic(
                id: 'conv_topic_buffet_dining',
                titleKey: 'conv_topic_buffet_dining',
                icon: Icons.restaurant,
            ),
            Topic(
                id: 'conv_topic_street_food',
                titleKey: 'conv_topic_street_food',
                icon: Icons.storefront,
            ),
            Topic(
                id: 'conv_topic_talking_about_food_preferences',
                titleKey: 'conv_topic_talking_about_food_preferences',
                icon: Icons.favorite,
            ),
            Topic(
                id: 'conv_topic_complaining_about_food',
                titleKey: 'conv_topic_complaining_about_food',
                icon: Icons.report_problem,
            ),
    ],
  ),
    TopicCategory(
        id: 'relationships',
        titleKey: 'conv_section_relationships',
        icon: Icons.favorite_outline,
        topics: [
            Topic(
                id: 'conv_topic_making_friends',
                titleKey: 'conv_topic_making_friends',
                icon: Icons.people,
            ),
            Topic(
                id: 'conv_topic_keeping_in_touch',
                titleKey: 'conv_topic_keeping_in_touch',
                icon: Icons.chat,
            ),
            Topic(
                id: 'conv_topic_invitations',
                titleKey: 'conv_topic_invitations',
                icon: Icons.mail_outline,
            ),
            Topic(
                id: 'conv_topic_compliments',
                titleKey: 'conv_topic_compliments',
                icon: Icons.thumb_up,
            ),
            Topic(
                id: 'conv_topic_apologizing',
                titleKey: 'conv_topic_apologizing',
                icon: Icons.volunteer_activism,
            ),
            Topic(
                id: 'conv_topic_conflicts',
                titleKey: 'conv_topic_conflicts',
                icon: Icons.warning_amber,
            ),
        ],
    ),
    TopicCategory(
        id: 'shopping',
        titleKey: 'conv_section_shopping',
        icon: Icons.shopping_bag,
        topics: [
            Topic(
                id: 'conv_topic_online_shopping',
                titleKey: 'conv_topic_online_shopping',
                icon: Icons.shopping_cart,
            ),
            Topic(
                id: 'conv_topic_buying_clothes',
                titleKey: 'conv_topic_buying_clothes',
                icon: Icons.checkroom,
            ),
            Topic(
                id: 'conv_topic_asking_for_sizes',
                titleKey: 'conv_topic_asking_for_sizes',
                icon: Icons.straighten,
            ),
            Topic(
                id: 'conv_topic_asking_for_discounts',
                titleKey: 'conv_topic_asking_for_discounts',
                icon: Icons.percent,
            ),
            Topic(
                id: 'conv_topic_comparing_prices',
                titleKey: 'conv_topic_comparing_prices',
                icon: Icons.compare_arrows,
            ),
            Topic(
                id: 'conv_topic_returning_items',
                titleKey: 'conv_topic_returning_items',
                icon: Icons.assignment_return,
            ),
        ],
    ),
    TopicCategory(
        id: 'technology',
        titleKey: 'conv_section_technology',
        icon: Icons.computer,
        topics: [
            Topic(
                id: 'conv_topic_computer_basics',
                titleKey: 'conv_topic_computer_basics',
                icon: Icons.computer,
            ),
            Topic(
                id: 'conv_topic_using_smartphone',
                titleKey: 'conv_topic_using_smartphone',
                icon: Icons.smartphone,
            ),
            Topic(
                id: 'conv_topic_internet_problems',
                titleKey: 'conv_topic_internet_problems',
                icon: Icons.wifi_off,
            ),
            Topic(
                id: 'conv_topic_passwords_security',
                titleKey: 'conv_topic_passwords_security',
                icon: Icons.security,
            ),
            Topic(
                id: 'conv_topic_cloud_storage',
                titleKey: 'conv_topic_cloud_storage',
                icon: Icons.cloud,
            ),
            Topic(
                id: 'conv_topic_tech_support',
                titleKey: 'conv_topic_tech_support',
                icon: Icons.support_agent,
            ),
        ],
    ),
    TopicCategory(
        id: 'entertainment',
        titleKey: 'conv_section_entertainment',
        icon: Icons.movie,
        topics: [
            Topic(
                id: 'conv_topic_watching_movies',
                titleKey: 'conv_topic_watching_movies',
                icon: Icons.movie,
            ),
            Topic(
                id: 'conv_topic_tv_shows',
                titleKey: 'conv_topic_tv_shows',
                icon: Icons.tv,
            ),
            Topic(
                id: 'conv_topic_gaming',
                titleKey: 'conv_topic_gaming',
                icon: Icons.sports_esports,
            ),
            Topic(
                id: 'conv_topic_listening_to_music',
                titleKey: 'conv_topic_listening_to_music',
                icon: Icons.music_note,
            ),
            Topic(
                id: 'conv_topic_going_to_concerts',
                titleKey: 'conv_topic_going_to_concerts',
                icon: Icons.music_video,
            ),
            Topic(
                id: 'conv_topic_photography',
                titleKey: 'conv_topic_photography',
                icon: Icons.photo_camera,
            ),
        ],
    ),
    TopicCategory(
        id: 'finance',
        titleKey: 'conv_section_finance',
        icon: Icons.account_balance_wallet,
        topics: [
            Topic(
                id: 'conv_topic_budgeting',
                titleKey: 'conv_topic_budgeting',
                icon: Icons.account_balance_wallet,
            ),
            Topic(
                id: 'conv_topic_banking',
                titleKey: 'conv_topic_banking',
                icon: Icons.account_balance,
            ),
            Topic(
                id: 'conv_topic_credit_cards',
                titleKey: 'conv_topic_credit_cards',
                icon: Icons.credit_card,
            ),
            Topic(
                id: 'conv_topic_currency_exchange',
                titleKey: 'conv_topic_currency_exchange',
                icon: Icons.currency_exchange,
            ),
            Topic(
                id: 'conv_topic_digital_payments',
                titleKey: 'conv_topic_digital_payments',
                icon: Icons.payments,
            ),
            Topic(
                id: 'conv_topic_financial_planning',
                titleKey: 'conv_topic_financial_planning',
                icon: Icons.trending_up,
            ),
        ],
    )
];

// Flatten list of all topics for backward compatibility
final List<Topic> topics = [
    for (final cat in topicCategories) ...cat.topics,
];
