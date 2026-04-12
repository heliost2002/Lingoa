import 'package:flutter/material.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';
import 'package:provider/provider.dart';

const List<String> _technologyTopics = [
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

const List<String> _entertainmentTopics = [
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

const List<String> _healthTopics = [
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

const List<String> _financeTopics = [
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

const List<String> _relationshipTopics = [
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

const List<String> _educationTopics = [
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

const List<String> _travelTopics = [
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

const List<String> _dailyLifeTopics = [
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

const List<String> _workTopics = [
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

const List<String> _foodTopics = [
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

const List<String> _shoppingTopics = [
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

const String _defaultTopicImage = 'assets/images/technology.png';

class ConversationTabPage extends StatefulWidget {
  const ConversationTabPage({
    super.key,
    required this.nativeLanguage,
    this.onLessonSelected,
  });

  final String nativeLanguage;
  final ValueChanged<String>? onLessonSelected;

  @override
  State<ConversationTabPage> createState() => _ConversationTabPageState();
}

class _ConversationTabPageState extends State<ConversationTabPage> {
  String? _selectedLesson;
  String _selectedTopicImage = _defaultTopicImage;

  String t(String key) => AppStrings.of(widget.nativeLanguage, key);

  @override
  void initState() {
    super.initState();
    _selectedLesson = _technologyTopics.first;
    _selectedTopicImage = _imageForTopic(_selectedLesson);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _selectedLesson == null) {
        return;
      }
      widget.onLessonSelected?.call(_selectedLesson!);
    });
  }

  void _selectLesson(String title, {String? imagePath}) {
    setState(() {
      _selectedLesson = title;
      _selectedTopicImage = imagePath ?? _imageForTopic(title);
    });
    widget.onLessonSelected?.call(title);
  }

  void _openAllTopics(String sectionTitle, List<String> topics) {
    final String sectionImage =
        _imageForTopic(topics.isEmpty ? null : topics.first);

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _AllTopicsPage(
          sectionTitle: sectionTitle,
          topics: topics,
          onTopicSelected: (topic) =>
              _selectLesson(topic, imagePath: sectionImage),
        ),
      ),
    );
  }

  String _imageForTopic(String? topic) {
    if (topic == null) {
      return _defaultTopicImage;
    }

    if (_technologyTopics.contains(topic)) {
      return 'assets/images/technology.png';
    }
    if (_entertainmentTopics.contains(topic)) {
      return 'assets/images/entertainment.jpg';
    }
    if (_travelTopics.contains(topic)) {
      return 'assets/images/travel.jpg';
    }
    if (_healthTopics.contains(topic)) {
      return 'assets/images/health_fitness.png';
    }
    if (_financeTopics.contains(topic)) {
      return 'assets/images/money_finance.png';
    }
    if (_relationshipTopics.contains(topic)) {
      return 'assets/images/relationships.png';
    }
    if (_educationTopics.contains(topic)) {
      return 'assets/images/education.jpg';
    }
    if (_dailyLifeTopics.contains(topic)) {
      return 'assets/images/daily_life.jpg';
    }
    if (_workTopics.contains(topic)) {
      return 'assets/images/work_office.png';
    }
    if (_foodTopics.contains(topic)) {
      return 'assets/images/food_dining.png';
    }
    if (_shoppingTopics.contains(topic)) {
      return 'assets/images/shopping.png';
    }

    return _defaultTopicImage;
  }

  @override
  Widget build(BuildContext context) {
    final me = context.watch<MeController>();
    final cs = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t('hello') + (me.username ?? t('loading')),
              style: TextStyle(
                fontSize: 22,
                color: cs.onSurface,
              )),
          const SizedBox(height: 12),
          Text(
            _selectedLesson ?? '-',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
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
          _topicSection('Technology', _technologyTopics),
          const SizedBox(height: 20),
          _topicSection('Entertainment', _entertainmentTopics),
          const SizedBox(height: 20),
          _topicSection('Travel', _travelTopics),
          const SizedBox(height: 20),
          _topicSection('Health', _healthTopics),
          const SizedBox(height: 20),
          _topicSection('Finance', _financeTopics),
          const SizedBox(height: 20),
          _topicSection('Relationships', _relationshipTopics),
          const SizedBox(height: 20),
          _topicSection('Education', _educationTopics),
          const SizedBox(height: 20),
          _topicSection('Daily Life', _dailyLifeTopics),
          const SizedBox(height: 20),
          _topicSection('Work', _workTopics),
          const SizedBox(height: 20),
          _topicSection('Food', _foodTopics),
          const SizedBox(height: 20),
          _topicSection('Shopping', _shoppingTopics),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _topicSection(String title, List<String> topics) {
    final cs = Theme.of(context).colorScheme;
    final List<String> previewTopics = topics.take(3).toList();
    final String sectionImage =
        _imageForTopic(topics.isEmpty ? null : topics.first);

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
                  title,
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
                  sectionImage,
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
          ...previewTopics.map(
            (topic) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                topic,
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: cs.onSurfaceVariant,
              ),
              onTap: () => _selectLesson(topic, imagePath: sectionImage),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _openAllTopics(title, topics),
              child: Text(
                t('view_all'),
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
    required this.topics,
    required this.onTopicSelected,
  });

  final String sectionTitle;
  final List<String> topics;
  final ValueChanged<String> onTopicSelected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(sectionTitle)),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
        itemCount: topics.length,
        itemBuilder: (context, index) {
          final String topic = topics[index];
          return Card(
            color: cs.surfaceContainer,
            surfaceTintColor: Colors.transparent,
            child: ListTile(
              title: Text(
                topic,
                style: TextStyle(color: cs.onSurface),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: cs.onSurfaceVariant,
              ),
              onTap: () {
                onTopicSelected(topic);
                Navigator.of(context).pop();
              },
            ),
          );
        },
      ),
    );
  }
}
