import 'package:flutter/material.dart';

import '../../models/communication_card_model.dart';
import 'adaptive_image.dart';

class CommunicationCardTile extends StatelessWidget {
  const CommunicationCardTile({
    required this.card,
    required this.categoryColor,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final CommunicationCardModel card;
  final Color categoryColor;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isSelected ? categoryColor : Colors.white,
          width: 2,
        ),
        color: isSelected
            ? categoryColor.withValues(alpha: 0.24)
            : Colors.white.withValues(alpha: 0.96),
        boxShadow: [
          BoxShadow(
            blurRadius: isSelected ? 26 : 14,
            offset: const Offset(0, 10),
            color: categoryColor.withValues(alpha: isSelected ? 0.22 : 0.08),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: AdaptiveImage(
                    imagePath: card.imagePath,
                    borderRadius: BorderRadius.circular(22),
                    placeholder: Container(
                      decoration: BoxDecoration(
                        color: categoryColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Icon(
                        Icons.image_outlined,
                        size: 44,
                        color: categoryColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  card.text,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: isSelected ? categoryColor : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
