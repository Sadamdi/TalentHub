import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

/// Rounded company mark: the logo when there is one, otherwise the company
/// initials on a tile tinted with the job category colour.
class CompanyMark extends StatelessWidget {
  final String? logo;
  final String name;
  final String category;
  final double size;

  const CompanyMark({
    super.key,
    this.logo,
    required this.name,
    this.category = 'other',
    this.size = 52,
  });

  String get _initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.categoryColor(category);
    final r = BorderRadius.circular(size * .3);
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.withOpacity(.16), c.withOpacity(.28)],
        ),
      ),
      child: Text(
        _initials,
        style: TextStyle(
          color: c,
          fontWeight: FontWeight.w800,
          fontSize: size * .34,
          letterSpacing: -.5,
        ),
      ),
    );
    if (logo == null || logo!.isEmpty) return fallback;
    return ClipRRect(
      borderRadius: r,
      child: CachedNetworkImage(
        imageUrl: logo!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, __) => fallback,
        errorWidget: (_, __, ___) => fallback,
      ),
    );
  }
}

/// Small pill used for job facts (type, level, location).
class InfoPill extends StatelessWidget {
  final IconData? icon;
  final String label;
  final Color? color;

  const InfoPill({super.key, this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark(context);
    final c = color ?? (dark ? AppColors.darkTextSecondary : AppColors.textSecondary);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color != null
            ? color!.withOpacity(.10)
            : (dark ? AppColors.darkSurface : const Color(0xFFF1F3F9)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: c),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
                fontSize: 11.5, fontWeight: FontWeight.w600, color: c),
          ),
        ],
      ),
    );
  }
}

/// White rounded surface with a hairline border and a soft brand shadow.
class SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;

  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.radius = 20,
  });

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.getCardColor(context),
        borderRadius: r,
        border: Border.all(color: AppColors.getBorderColor(context)),
        boxShadow: AppColors.isDark(context)
            ? null
            : const [
                BoxShadow(
                    color: AppColors.shadowLight,
                    blurRadius: 24,
                    offset: Offset(0, 8)),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionTitle(this.title, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -.3,
              color: AppColors.getTextPrimaryColor(context),
            ),
          ),
        ),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              action!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
      ],
    );
  }
}

/// Fades and slides a child in, staggered by [index]. Used for list entries.
class EntranceFade extends StatelessWidget {
  final int index;
  final Widget child;

  const EntranceFade({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + (index.clamp(0, 6) * 70)),
      curve: Curves.easeOutCubic,
      builder: (_, t, c) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * 18), child: c),
      ),
      child: child,
    );
  }
}
