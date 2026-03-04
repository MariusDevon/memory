import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Displays the generated image prompt in a copyable card.
class ImagePromptCard extends StatelessWidget {
  const ImagePromptCard({super.key, required this.prompt});

  final String prompt;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF060E1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1B6FA8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.image,
                size: 18,
                color: Color(0xFF4BA3FF),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'IMAGE GENERATION PROMPT',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4BA3FF),
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              IconButton(
                key: const Key('copy_prompt_button'),
                icon: const Icon(Icons.copy, size: 18),
                color: const Color(0xFFBFD8FF),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: prompt));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Prompt copied to clipboard'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          SelectableText(
            prompt,
            style: const TextStyle(
              fontSize: 12,
              height: 1.5,
              fontFamily: 'monospace',
              color: Color(0xFFBFD8FF),
            ),
          ),
        ],
      ),
    );
  }
}
