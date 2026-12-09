import 'package:flutter/material.dart';

import '../audio/tts_service.dart';
import '../language/app_language.dart';
import '../theme/app_theme.dart';

class SpeakButton extends StatelessWidget {
  const SpeakButton({super.key, required this.text});

  final String text;

  Future<void> _play(BuildContext context) async {
    final ok = await TtsService.instance.speak(text);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(LanguageStore.instance.current.noVoiceMessage),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => _play(context),
      tooltip: 'Escuchar',
      icon: const Icon(Icons.volume_up_outlined, color: AppColors.violet),
    );
  }
}
