import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/speak_button.dart';
import '../../data/models/lesson_content.dart';
import 'lesson_helpers.dart';

class KanjiCard extends StatelessWidget {
  const KanjiCard({super.key, required this.item});

  final KanjiItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 76,
            height: 76,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.violet.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              item.char,
              style: const TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.meaning,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'On: ${item.onyomi}',
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                ),
                Text(
                  'Kun: ${item.kunyomi}',
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item.word}  ·  ${item.wordReading}  (${item.wordMeaning})',
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.violet,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SpeakButton(text: speakable(item.wordReading)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}