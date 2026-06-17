import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme.dart';
import '../../providers/data_providers.dart';
import 'main_layout.dart';

class LanguageSelectionScreen extends ConsumerWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.language, size: 80, color: AppTheme.primaryColor),
              const SizedBox(height: 32),
              Text(
                'Choose Your Language\nअपनी भाषा चुनें\nআপনার ভাষা নির্বাচন করুন',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              _buildLangBtn(context, ref, 'English', 'en'),
              const SizedBox(height: 16),
              _buildLangBtn(context, ref, 'हिंदी (Hindi)', 'hi'),
              const SizedBox(height: 16),
              _buildLangBtn(context, ref, 'বাংলা (Bengali)', 'bn'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLangBtn(BuildContext context, WidgetRef ref, String title, String code) {
    return ElevatedButton(
      onPressed: () async {
        await ref.read(languageProvider.notifier).setLanguage(code);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('setup_complete', true);
        
        if (!context.mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainLayout()),
        );
      },
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: Text(title, style: const TextStyle(fontSize: 18)),
    );
  }
}
