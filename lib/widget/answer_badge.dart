import 'package:flutter/material.dart';

/// Small pill that says whether a paper has an answer scheme.
/// Green "Answer" when it has one, grey "No answer" when it does not.
/// Used on the list tiles and in the detail screen header.
class AnswerBadge extends StatelessWidget {
  const AnswerBadge({super.key, required this.hasAnswer});

  final bool hasAnswer;

  static const _greenBackground = Color(0xFFDCFCE7);
  static const _greenText = Color(0xFF15803D);
  static const _greyBackground = Color(0xFFF1F5F9);
  static const _greyText = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    final background = hasAnswer ? _greenBackground : _greyBackground;
    final foreground = hasAnswer ? _greenText : _greyText;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: foreground,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            hasAnswer ? 'Answer' : 'No answer',
            style: TextStyle(
              color: foreground,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
