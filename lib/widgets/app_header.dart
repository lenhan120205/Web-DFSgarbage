import 'package:flutter/material.dart';

class AppHeader extends StatelessWidget {
  final VoidCallback? onMenuTap;

  const AppHeader({super.key, this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 20,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(bottom: BorderSide(color: cs.outline.withValues(alpha: 0.5))),
      ),
      child: Row(
        children: [
          // Menu hamburger button (chỉ mobile)
          if (onMenuTap != null) ...[
            _HeaderIconButton(
              icon: Icons.menu,
              onTap: onMenuTap!,
            ),
            const SizedBox(width: 8),
          ],

          // Logo nhỏ (chỉ mobile, vì sidebar đã ẩn)
          if (isMobile) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.bolt, size: 18, color: cs.onPrimary),
            ),
            const SizedBox(width: 12),
          ],

          // Search bar
          Expanded(
            child: Container(
              constraints: BoxConstraints(maxWidth: isMobile ? double.infinity : 360),
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 12 : 16,
                vertical: isMobile ? 8 : 10,
              ),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, size: 18, color: cs.onSurface.withValues(alpha: 0.5)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      style: TextStyle(fontSize: isMobile ? 13 : 14, color: cs.onSurface),
                      decoration: InputDecoration(
                        hintText: isMobile ? 'Tìm kiếm...' : 'Tìm kiếm thùng, địa điểm...',
                        hintStyle: TextStyle(
                          fontSize: isMobile ? 13 : 14,
                          color: cs.onSurface.withValues(alpha: 0.5),
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        filled: false,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(width: isMobile ? 8 : 16),

          // Action buttons
          _HeaderIconButton(
            icon: Icons.notifications_outlined,
            onTap: () {},
          ),
          if (!isMobile) ...[
            const SizedBox(width: 8),
            _HeaderIconButton(
              icon: Icons.settings_outlined,
              onTap: () {},
            ),
          ],
          SizedBox(width: isMobile ? 8 : 12),

          // Avatar
          Container(
            width: isMobile ? 34 : 40,
            height: isMobile ? 34 : 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(isMobile ? 8 : 10),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [cs.primary, cs.primary.withValues(alpha: 0.8)],
              ),
            ),
            child: Center(
              child: Text(
                'AD',
                style: TextStyle(
                  fontSize: isMobile ? 12 : 14,
                  fontWeight: FontWeight.w600,
                  color: cs.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 22, color: cs.onSurface),
      ),
    );
  }
}
