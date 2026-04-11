part of lingora_frontend;

class AcademicTabPage extends StatelessWidget {
  const AcademicTabPage({super.key, required this.state});

  final _HomeScreenState state;

  @override
  Widget build(BuildContext context) => state._buildAcademicPage();
}

extension _AcademicTabMethods on _HomeScreenState {
Widget _buildAcademicPage() {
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
}
