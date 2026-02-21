import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../state/session_provider.dart';

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Select Language",
            style: TextStyle(fontSize: 36),
          ),
          const SizedBox(height: 40),
          Wrap(
            spacing: 40,
            children: [
              _langButton(context, ref, "English"),
              _langButton(context, ref, "Hindi"),
              _langButton(context, ref, "Kannada"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _langButton(BuildContext context, WidgetRef ref, String lang) {
    return ElevatedButton(
      onPressed: () {
        ref.read(sessionProvider.notifier).update((state) {
          state.language = lang;
          return state;
        });
        context.go('/face');
      },
      child: Text(lang, style: const TextStyle(fontSize: 22)),
    );
  }
}