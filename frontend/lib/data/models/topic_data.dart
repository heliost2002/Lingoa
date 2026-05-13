import 'package:flutter/material.dart';

class Topic {
  final String id;
  final String title;
  final IconData icon;

  Topic({required this.id, required this.title, required this.icon});
}

class TopicCategory {
  final String id;
  final String title;
  final IconData icon;
  final List<Topic> topics;

  TopicCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.topics,
  });
}

// Individual topics for each category
final List<TopicCategory> topicCategories = [
  TopicCategory(
    id: 'daily_life',
    title: 'Daily Life',
    icon: Icons.person,
    topics: [
      Topic(
          id: 'morning_routine',
          title: 'Morning Routine',
          icon: Icons.light_mode),
      Topic(
          id: 'evening_routine',
          title: 'Evening Routine',
          icon: Icons.nights_stay),
      Topic(
          id: 'family_activities',
          title: 'Family Activities',
          icon: Icons.family_restroom),
      Topic(
          id: 'hobbies_leisure', title: 'Hobbies & Leisure', icon: Icons.games),
      Topic(
          id: 'shopping_errands',
          title: 'Shopping & Errands',
          icon: Icons.shopping_bag),
      Topic(
          id: 'cooking_meals',
          title: 'Cooking & Meals',
          icon: Icons.restaurant),
      Topic(id: 'cleaning_home', title: 'Cleaning & Home', icon: Icons.home),
      Topic(
          id: 'weather_seasons', title: 'Weather & Seasons', icon: Icons.cloud),
      Topic(
          id: 'time_management',
          title: 'Time Management',
          icon: Icons.schedule),
      Topic(id: 'personal_care', title: 'Personal Care', icon: Icons.spa),
      Topic(id: 'furniture_home', title: 'Furniture & Home', icon: Icons.chair),
      Topic(id: 'pets_animals', title: 'Pets & Animals', icon: Icons.pets),
      Topic(id: 'sleep_rest', title: 'Sleep & Rest', icon: Icons.bed),
      Topic(
          id: 'relaxation', title: 'Relaxation', icon: Icons.self_improvement),
      Topic(
          id: 'daily_challenges',
          title: 'Daily Challenges',
          icon: Icons.emoji_events),
    ],
  ),
  TopicCategory(
    id: 'travel',
    title: 'Travel',
    icon: Icons.airplanemode_active,
    topics: [
      Topic(id: 'travel_planning', title: 'Travel Planning', icon: Icons.map),
      Topic(
          id: 'airport_customs',
          title: 'Airport & Customs',
          icon: Icons.flight),
      Topic(
          id: 'hotels_accommodation',
          title: 'Hotels & Accommodation',
          icon: Icons.hotel),
      Topic(
          id: 'transportation',
          title: 'Transportation',
          icon: Icons.directions_car),
      Topic(
          id: 'tourist_attractions',
          title: 'Tourist Attractions',
          icon: Icons.landscape),
      Topic(
          id: 'restaurants_dining',
          title: 'Restaurants & Dining',
          icon: Icons.dining),
      Topic(id: 'local_culture', title: 'Local Culture', icon: Icons.museum),
      Topic(
          id: 'emergency_situations',
          title: 'Emergency Situations',
          icon: Icons.emergency),
      Topic(
          id: 'travel_documents',
          title: 'Travel Documents',
          icon: Icons.document_scanner),
      Topic(
          id: 'travel_budget',
          title: 'Travel Budget',
          icon: Icons.attach_money),
      Topic(
          id: 'packing_luggage',
          title: 'Packing & Luggage',
          icon: Icons.luggage),
      Topic(id: 'guided_tours', title: 'Guided Tours', icon: Icons.tour),
      Topic(id: 'travel_photos', title: 'Travel & Photos', icon: Icons.photo),
      Topic(
          id: 'adventure_sports',
          title: 'Adventure Sports',
          icon: Icons.paragliding),
      Topic(id: 'travel_tips', title: 'Travel Tips', icon: Icons.lightbulb),
    ],
  ),
  TopicCategory(
    id: 'work',
    title: 'Work',
    icon: Icons.work,
    topics: [
      Topic(
          id: 'office_environment',
          title: 'Office Environment',
          icon: Icons.domain),
      Topic(
          id: 'job_responsibilities',
          title: 'Job Responsibilities',
          icon: Icons.assignment),
      Topic(
          id: 'meetings_presentations',
          title: 'Meetings & Presentations',
          icon: Icons.slideshow),
      Topic(
          id: 'email_communication',
          title: 'Email & Communication',
          icon: Icons.mail),
      Topic(
          id: 'teamwork_collaboration',
          title: 'Teamwork & Collaboration',
          icon: Icons.group_work),
      Topic(
          id: 'project_management',
          title: 'Project Management',
          icon: Icons.task_alt),
      Topic(
          id: 'career_development',
          title: 'Career Development',
          icon: Icons.trending_up),
      Topic(
          id: 'work_stress',
          title: 'Work Stress Management',
          icon: Icons.psychology),
      Topic(
          id: 'professional_etiquette',
          title: 'Professional Etiquette',
          icon: Icons.handshake),
      Topic(
          id: 'salary_benefits',
          title: 'Salary & Benefits',
          icon: Icons.attach_money),
      Topic(id: 'remote_work', title: 'Remote Work', icon: Icons.home_work),
      Topic(id: 'job_interview', title: 'Job Interview', icon: Icons.videocam),
      Topic(
          id: 'work_tools',
          title: 'Work Tools & Software',
          icon: Icons.computer),
      Topic(id: 'leadership', title: 'Leadership', icon: Icons.stars),
      Topic(
          id: 'workplace_culture',
          title: 'Workplace Culture',
          icon: Icons.diversity_3),
    ],
  ),
  TopicCategory(
    id: 'education',
    title: 'Education',
    icon: Icons.school,
    topics: [
      Topic(
          id: 'classroom_basics',
          title: 'Classroom Basics',
          icon: Icons.class_),
      Topic(
          id: 'subject_matter',
          title: 'Subject Matter',
          icon: Icons.library_books),
      Topic(
          id: 'study_techniques',
          title: 'Study Techniques',
          icon: Icons.note_alt),
      Topic(
          id: 'homework_assignment',
          title: 'Homework & Assignment',
          icon: Icons.assignment_turned_in),
      Topic(id: 'exams_tests', title: 'Exams & Tests', icon: Icons.quiz),
      Topic(id: 'school_supplies', title: 'School Supplies', icon: Icons.edit),
      Topic(
          id: 'extracurricular',
          title: 'Extracurricular Activities',
          icon: Icons.sports_soccer),
      Topic(id: 'student_life', title: 'Student Life', icon: Icons.people),
      Topic(
          id: 'university_life',
          title: 'University Life',
          icon: Icons.apartment),
      Topic(
          id: 'language_learning',
          title: 'Language Learning',
          icon: Icons.translate),
      Topic(
          id: 'scholarship_financial',
          title: 'Scholarship & Financial Aid',
          icon: Icons.attach_money),
      Topic(
          id: 'career_advice', title: 'Career Advice', icon: Icons.trending_up),
      Topic(
          id: 'online_learning',
          title: 'Online Learning',
          icon: Icons.computer),
      Topic(
          id: 'academic_writing',
          title: 'Academic Writing',
          icon: Icons.article),
      Topic(
          id: 'student_stress',
          title: 'Student Stress Management',
          icon: Icons.psychology),
    ],
  ),
  TopicCategory(
    id: 'health',
    title: 'Health',
    icon: Icons.favorite,
    topics: [
      Topic(
          id: 'fitness_exercise',
          title: 'Fitness & Exercise',
          icon: Icons.fitness_center),
      Topic(
          id: 'nutrition_diet',
          title: 'Nutrition & Diet',
          icon: Icons.restaurant),
      Topic(
          id: 'mental_health', title: 'Mental Health', icon: Icons.psychology),
      Topic(id: 'sleep_hygiene', title: 'Sleep Hygiene', icon: Icons.bed),
      Topic(
          id: 'doctor_visits',
          title: 'Doctor Visits',
          icon: Icons.medical_services),
      Topic(
          id: 'illness_symptoms',
          title: 'Illness & Symptoms',
          icon: Icons.sick),
      Topic(
          id: 'medications', title: 'Medications', icon: Icons.local_pharmacy),
      Topic(
          id: 'healthy_lifestyle',
          title: 'Healthy Lifestyle',
          icon: Icons.volunteer_activism),
      Topic(
          id: 'stress_management', title: 'Stress Management', icon: Icons.spa),
      Topic(id: 'sports_injuries', title: 'Sports Injuries', icon: Icons.sos),
      Topic(
          id: 'preventive_care', title: 'Preventive Care', icon: Icons.shield),
      Topic(
          id: 'beauty_skincare', title: 'Beauty & Skincare', icon: Icons.face),
      Topic(id: 'dental_care', title: 'Dental Care', icon: Icons.cleaning_services),
      Topic(
          id: 'vaccines_immunity',
          title: 'Vaccines & Immunity',
          icon: Icons.vaccines),
      Topic(id: 'womens_health', title: "Women's Health", icon: Icons.wc),
    ],
  ),
  TopicCategory(
    id: 'food',
    title: 'Food',
    icon: Icons.restaurant,
    topics: [
      Topic(
          id: 'cooking_recipes',
          title: 'Cooking & Recipes',
          icon: Icons.restaurant),
      Topic(
          id: 'grocery_shopping',
          title: 'Grocery Shopping',
          icon: Icons.shopping_cart),
      Topic(id: 'dining_out', title: 'Dining Out', icon: Icons.dining),
      Topic(
          id: 'food_preferences',
          title: 'Food Preferences',
          icon: Icons.favorite),
      Topic(id: 'cuisine_types', title: 'Cuisine Types', icon: Icons.public),
      Topic(
          id: 'kitchen_equipment',
          title: 'Kitchen Equipment',
          icon: Icons.kitchen),
      Topic(
          id: 'food_safety',
          title: 'Food Safety',
          icon: Icons.health_and_safety),
      Topic(
          id: 'special_diets',
          title: 'Special Diets',
          icon: Icons.lunch_dining),
      Topic(
          id: 'restaurant_service',
          title: 'Restaurant Service',
          icon: Icons.room_service),
      Topic(id: 'food_allergies', title: 'Food Allergies', icon: Icons.warning),
      Topic(
          id: 'baking_desserts', title: 'Baking & Desserts', icon: Icons.cake),
      Topic(id: 'food_culture', title: 'Food Culture', icon: Icons.museum),
      Topic(
          id: 'food_ordering',
          title: 'Food Ordering',
          icon: Icons.delivery_dining),
      Topic(
          id: 'healthy_eating', title: 'Healthy Eating', icon: Icons.apple),
      Topic(id: 'food_reviews', title: 'Food Reviews', icon: Icons.rate_review),
    ],
  ),
];

// Flatten list of all topics for backward compatibility
final List<Topic> topics = [
  ...topicCategories[0].topics,
  ...topicCategories[1].topics,
  ...topicCategories[2].topics,
  ...topicCategories[3].topics,
  ...topicCategories[4].topics,
];
