import 'package:material_ui/material_ui.dart';

import '../models/study_module.dart';

class ModuleCard extends StatelessWidget {
  final StudyModule module;

  const ModuleCard({super.key, required this.module});

  static const Color blue = Color(0xFF78A3C4);
  static const Color lightBlue = Color(0xFFAFD2ED);
  static const Color cream = Color(0xFFF4F1E7);
  static const Color brown = Color(0xFF684636);
  static const Color darkBrown = Color(0xFF3B201B);

  Color get priorityColor {
    switch (module.priority) {
      case 'Élevée':
        return brown;
      case 'Moyenne':
        return blue;
      default:
        return const Color(0xFF78917A);
    }
  }

  IconData get moduleIcon {
    final title = module.title.toLowerCase();

    if (title.contains('deep')) {
      return Icons.psychology_rounded;
    }
    if (title.contains('mobile')) {
      return Icons.phone_android_rounded;
    }
    if (title.contains('réseau') || title.contains('reseau')) {
      return Icons.lan_rounded;
    }

    return Icons.menu_book_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: lightBlue.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: darkBrown.withValues(alpha: 0.06),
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
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: cream,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(moduleIcon, color: brown, size: 25),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  module.title,
                  style: const TextStyle(
                    color: darkBrown,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  module.priority,
                  style: TextStyle(
                    color: priorityColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _info(
                  Icons.star_rounded,
                  'Coefficient',
                  module.coefficient.toString(),
                ),
              ),
              Expanded(
                child: _info(
                  Icons.calendar_month_rounded,
                  'Contrôle',
                  '${module.examDate.day}/${module.examDate.month}/${module.examDate.year}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Niveau de maîtrise',
                style: TextStyle(color: brown, fontWeight: FontWeight.w600),
              ),
              Text(
                '${module.masteryLevel}/5',
                style: const TextStyle(
                  color: darkBrown,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (module.masteryLevel / 5).clamp(0.0, 1.0),
              minHeight: 9,
              backgroundColor: cream,
              valueColor: const AlwaysStoppedAnimation<Color>(blue),
            ),
          ),
        ],
      ),
    );
  }

  Widget _info(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: blue, size: 20),
        const SizedBox(width: 7),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.grey, fontSize: 11),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: darkBrown,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
