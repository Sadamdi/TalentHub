import 'package:flutter/material.dart';

import '../models/application.dart';
import '../utils/app_colors.dart';
import 'ui_kit.dart';

/// Status metadata shared by the tracker list and its summary.
class AppStatus {
  final String label;
  final Color color;
  final IconData icon;
  final int step; // 0 sent, 1 reviewed, 2 interview, 3 decision

  const AppStatus(this.label, this.color, this.icon, this.step);

  static AppStatus of(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const AppStatus(
            'Menunggu', AppColors.warning, Icons.hourglass_top_rounded, 1);
      case 'interview':
        return const AppStatus(
            'Interview', AppColors.info, Icons.event_available_rounded, 2);
      case 'accepted':
      case 'hired':
        return const AppStatus(
            'Diterima', AppColors.success, Icons.verified_rounded, 3);
      case 'rejected':
        return const AppStatus(
            'Ditolak', AppColors.error, Icons.cancel_outlined, 3);
      case 'cancelled':
        return const AppStatus(
            'Dibatalkan', AppColors.textMuted, Icons.block_rounded, 0);
      default:
        return AppStatus(status, AppColors.textLight, Icons.circle_outlined, 0);
    }
  }
}

class ApplicationCard extends StatelessWidget {
  final Application application;
  final VoidCallback? onTap;

  const ApplicationCard({
    super.key,
    required this.application,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppStatus.of(application.status);
    final company = application.companyName ??
        application.job?.company?.companyName ??
        'Perusahaan';
    final text = AppColors.getTextPrimaryColor(context);
    final sub = AppColors.getTextSecondaryColor(context);

    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CompanyMark(
                name: company,
                logo: application.job?.company?.logo,
                category: application.job?.category ?? 'other',
                size: 46,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application.job?.title ?? application.jobTitle ?? 'Lowongan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      company,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5, color: sub),
                    ),
                  ],
                ),
              ),
              InfoPill(icon: s.icon, label: s.label, color: s.color),
            ],
          ),
          const SizedBox(height: 16),
          _Progress(step: s.step, color: s.color),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.send_rounded,
                  size: 13, color: AppColors.textMuted),
              const SizedBox(width: 5),
              Text(
                'Dikirim ${_formatDate(application.createdAt)}',
                style:
                    const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const Spacer(),
              Text('Lihat detail',
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary.withOpacity(.9))),
              const Icon(Icons.chevron_right_rounded,
                  size: 18, color: AppColors.primary),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final d = DateTime.now().difference(date);
    if (d.inDays > 0) return '${d.inDays} hari lalu';
    if (d.inHours > 0) return '${d.inHours} jam lalu';
    if (d.inMinutes > 0) return '${d.inMinutes} menit lalu';
    return 'baru saja';
  }
}

class _Progress extends StatelessWidget {
  final int step;
  final Color color;

  const _Progress({required this.step, required this.color});

  static const _labels = ['Dikirim', 'Ditinjau', 'Interview', 'Hasil'];

  @override
  Widget build(BuildContext context) {
    final off = AppColors.getBorderColor(context);
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 4; i++) ...[
              Expanded(
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300 + i * 120),
                  height: 6,
                  decoration: BoxDecoration(
                    color: i <= step ? color : off,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              if (i < 3) const SizedBox(width: 4),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 0; i < 4; i++)
              Expanded(
                child: Text(
                  _labels[i],
                  textAlign: i == 0
                      ? TextAlign.left
                      : i == 3
                          ? TextAlign.right
                          : TextAlign.center,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: i == step ? FontWeight.w800 : FontWeight.w500,
                    color: i <= step ? color : AppColors.textMuted,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
