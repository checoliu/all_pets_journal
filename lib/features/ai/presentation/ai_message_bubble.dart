import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../domain/ai_chat_models.dart';

class AiMessageBubble extends StatelessWidget {
  const AiMessageBubble({required this.message, super.key});

  final AiChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == AiChatRole.user;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: MediaQuery.sizeOf(context).width < 480 ? 0.86 : 0.72,
        child: Container(
          key: Key('ai-message-${message.id}'),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: isUser ? AppColors.orangeSoft : AppColors.warmSurface,
            borderRadius: AppRadius.large,
            border: Border.all(
              color: isUser ? AppColors.orangeSoft : AppColors.outline,
            ),
          ),
          child: Text(
            message.content,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
        ),
      ),
    );
  }
}
