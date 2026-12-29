import 'package:flutter/material.dart';
import 'package:flutter_portfolio/core/theme/editorial_theme.dart';

class EditorialSectionHeader extends StatelessWidget {
  final String index;
  final String eyebrow;
  final String title;
  final String? description;
  final Widget? trailing;

  const EditorialSectionHeader({
    super.key,
    required this.index,
    required this.eyebrow,
    required this.title,
    this.description,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = EditorialLayout.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '$index / $eyebrow',
              style: EditorialTheme.mono(
                size: 11,
                weight: FontWeight.w500,
                color: EditorialColors.accent,
                letterSpacing: 0.14,
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Divider(
                color: EditorialColors.border,
                height: 1,
                thickness: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (isMobile) ...[
          Text(
            title,
            style: EditorialTheme.display(size: 30, height: 1.1),
          ),
          if (description != null) ...[
            const SizedBox(height: 10),
            Text(description!, style: EditorialTheme.body(size: 14.5)),
          ],
          if (trailing != null) ...[
            const SizedBox(height: 18),
            trailing!,
          ],
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: EditorialTheme.display(size: 38, height: 1.08),
                    ),
                    if (description != null) ...[
                      const SizedBox(height: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Text(
                          description!,
                          style: EditorialTheme.body(size: 15),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 24),
                trailing!,
              ],
            ],
          ),
      ],
    );
  }
}
