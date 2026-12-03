import 'package:flutter/material.dart';

import '../models/job.dart';
import '../utils/app_colors.dart';
import 'ui_kit.dart';

class JobCard extends StatelessWidget {
  final Job job;
  final VoidCallback? onTap;

  const JobCard({
    super.key,
    required this.job,
    this.onTap,
  });

  String _posted() {
    final d = DateTime.now().difference(job.createdAt);
    if (d.inDays >= 30) return '${d.inDays ~/ 30} bln lalu';
    if (d.inDays >= 1) return '${d.inDays} hari lalu';
    if (d.inHours >= 1) return '${d.inHours} jam lalu';
    return 'Baru saja';
  }

  @override
  Widget build(BuildContext context) {
    final company = job.company?.companyName ?? 'Perusahaan';
    final cat = AppColors.categoryColor(job.category);
    final text = AppColors.getTextPrimaryColor(context);
    final sub = AppColors.getTextSecondaryColor(context);

    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CompanyMark(
                logo: job.company?.logo,
                name: company,
                category: job.category,
                size: 48,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                        letterSpacing: -.2,
                        color: text,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$company · ${job.location}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5, color: sub),
                    ),
                  ],
                ),
              ),
              Icon(Icons.bookmark_border_rounded,
                  size: 22, color: AppColors.textMuted),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              InfoPill(
                icon: AppColors.categoryIcon(job.category),
                label: job.formattedJobType,
                color: cat,
              ),
              InfoPill(
                icon: Icons.trending_up_rounded,
                label: job.formattedExperienceLevel,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: AppColors.getBorderColor(context)),
          const SizedBox(height: 12),
          Row(
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: job.salary.formattedSalary.split('/').first,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: text,
                      ),
                    ),
                    TextSpan(
                      text: ' / bulan',
                      style: TextStyle(fontSize: 12, color: sub),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Icon(Icons.schedule_rounded, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                _posted(),
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
