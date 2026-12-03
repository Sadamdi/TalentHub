import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/application_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/job_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/ui_kit.dart';
import '../applications/chat_screen.dart';
import 'apply_job_screen.dart';

class JobDetailScreen extends StatefulWidget {
  final String jobId;

  const JobDetailScreen({
    super.key,
    required this.jobId,
  });

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  bool _isApplying = false;
  bool _hasApplied = false;
  String? _applicationStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      Provider.of<JobProvider>(context, listen: false).getJob(widget.jobId);

      // Check if user has already applied for this job
      final applicationProvider =
          Provider.of<ApplicationProvider>(context, listen: false);
      await applicationProvider.getApplications();

      final existingApplicationIndex = applicationProvider.applications
          .indexWhere((app) => app.jobId == widget.jobId);
      final existingApplication = existingApplicationIndex != -1
          ? applicationProvider.applications[existingApplicationIndex]
          : null;

      if (existingApplication != null) {
        setState(() {
          _hasApplied = true;
          _applicationStatus = existingApplication.status;
        });
      }
    });
  }

  Future<void> _applyForJob() async {
    // Navigate to ApplyJobScreen instead of directly applying
    final jobProvider = Provider.of<JobProvider>(context, listen: false);
    final job = jobProvider.getJobById(widget.jobId);

    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (context) => ApplyJobScreen(
          jobId: widget.jobId,
          job: job,
        ),
      ),
    )
        .then((_) {
      // Refresh applications when returning from ApplyJobScreen
      _refreshApplications();
    });
  }

  Future<void> _openChat() async {
    // Find the application for this job
    final applicationProvider =
        Provider.of<ApplicationProvider>(context, listen: false);
    final application = applicationProvider.applications
        .firstWhere((app) => app.jobId == widget.jobId);

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          applicationId: application.id,
        ),
      ),
    );
  }

  bool _canReapply() {
    if (!_hasApplied) return false;

    // Allow reapply if previous application was rejected or cancelled
    return _applicationStatus != null &&
        ['rejected', 'cancelled'].contains(_applicationStatus);
  }

  String _getApplyButtonText() {
    if (!_hasApplied) return 'Lamar Sekarang';

    switch (_applicationStatus) {
      case 'pending':
        return 'Sudah Dilamar';
      case 'interview':
        return 'Sedang Ditinjau';
      case 'hired':
        return 'Diterima';
      case 'rejected':
        return 'Lamar Lagi';
      case 'cancelled':
        return 'Lamar Lagi';
      default:
        return 'Sudah Dilamar';
    }
  }

  Color _getApplyButtonColor() {
    if (!_hasApplied) return AppColors.primary;

    switch (_applicationStatus) {
      case 'pending':
        return AppColors.warning;
      case 'interview':
        return AppColors.info;
      case 'hired':
        return AppColors.success;
      case 'rejected':
        return AppColors.primary; // Can reapply
      case 'cancelled':
        return AppColors.primary; // Can reapply
      default:
        return AppColors.success;
    }
  }

  Future<void> _refreshApplications() async {
    setState(() {
      _isApplying = true;
    });

    final applicationProvider =
        Provider.of<ApplicationProvider>(context, listen: false);
    await applicationProvider.getApplications();

    // Check if user has applied for this job
    final existingApplicationIndex = applicationProvider.applications
        .indexWhere((app) => app.jobId == widget.jobId);
    final existingApplication = existingApplicationIndex != -1
        ? applicationProvider.applications[existingApplicationIndex]
        : null;

    if (existingApplication != null) {
      setState(() {
        _hasApplied = true;
        _applicationStatus = existingApplication.status;
      });
    } else {
      setState(() {
        _hasApplied = false;
        _applicationStatus = null;
      });
    }

    setState(() {
      _isApplying = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: Consumer<JobProvider>(
        builder: (context, jobProvider, child) {
          if (jobProvider.isLoading && jobProvider.selectedJob == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (jobProvider.error != null && jobProvider.selectedJob == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        size: 56, color: AppColors.textMuted),
                    const SizedBox(height: 12),
                    Text(jobProvider.error!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => jobProvider.getJob(widget.jobId),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final job = jobProvider.selectedJob;
          if (job == null) {
            return const Center(child: Text('Lowongan tidak ditemukan'));
          }
          final company = job.company?.companyName ?? 'Perusahaan';
          final c = AppColors.categoryColor(job.category);
          final text = AppColors.getTextPrimaryColor(context);
          final sub = AppColors.getTextSecondaryColor(context);

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Hero header
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(16, top + 8, 16, 28),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.ink, Color.lerp(AppColors.ink, c, .5)!],
                    ),
                    borderRadius:
                        const BorderRadius.vertical(bottom: Radius.circular(32)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _RoundIcon(
                            icon: Icons.arrow_back_rounded,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          const Expanded(
                            child: Text('Detail lowongan',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700)),
                          ),
                          _RoundIcon(icon: Icons.ios_share_rounded, onTap: () {}),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: CompanyMark(
                          logo: job.company?.logo,
                          name: company,
                          category: job.category,
                          size: 64,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(job.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.4)),
                      const SizedBox(height: 6),
                      Text('$company · ${job.location}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.white.withOpacity(.72),
                              fontSize: 13.5)),
                      const SizedBox(height: 18),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _GlassPill(
                              AppColors.categoryIcon(job.category), job.formattedJobType),
                          _GlassPill(Icons.trending_up_rounded,
                              job.formattedExperienceLevel),
                          _GlassPill(Icons.visibility_outlined,
                              '${job.views} dilihat'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Quick facts
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _Fact(
                          icon: Icons.payments_outlined,
                          label: 'Gaji / bulan',
                          value: job.salary.formattedSalary.split('/').first,
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Fact(
                          icon: Icons.groups_2_outlined,
                          label: 'Pelamar',
                          value: '${job.applicationCount} orang',
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: SoftCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionTitle('Tentang pekerjaan'),
                        const SizedBox(height: 10),
                        Text(job.description,
                            style: TextStyle(
                                fontSize: 14.5, height: 1.6, color: sub)),
                      ],
                    ),
                  ),
                ),
              ),

              if (job.requirements.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: SoftCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionTitle('Kualifikasi'),
                          const SizedBox(height: 10),
                          for (final r in job.requirements)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(top: 2),
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withOpacity(.12),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.check_rounded,
                                        size: 14, color: AppColors.success),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(r,
                                        style: TextStyle(
                                            fontSize: 14.5,
                                            height: 1.45,
                                            color: text)),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

              if (job.skills.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: SoftCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionTitle('Skill yang dicari'),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final s in job.skills)
                                InfoPill(label: s, color: c),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          );
        },
      ),
      bottomNavigationBar: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          if (authProvider.user?.role != 'talent') {
            return const SizedBox.shrink();
          }
          return Container(
            padding: EdgeInsets.fromLTRB(
                20, 14, 20, 14 + MediaQuery.of(context).padding.bottom),
            decoration: BoxDecoration(
              color: AppColors.getCardColor(context),
              border: Border(
                  top: BorderSide(color: AppColors.getBorderColor(context))),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: OutlinedButton(
                    onPressed: _hasApplied ? _openChat : () {},
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(56, 56),
                    ),
                    child: Icon(
                      _hasApplied
                          ? Icons.chat_bubble_outline_rounded
                          : Icons.bookmark_border_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isApplying || (_hasApplied && !_canReapply())
                          ? null
                          : _applyForJob,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _getApplyButtonColor(),
                        disabledBackgroundColor:
                            _getApplyButtonColor().withOpacity(.85),
                        disabledForegroundColor: Colors.white,
                      ),
                      child: _isApplying
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(_getApplyButtonText(),
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800)),
                                if (!_hasApplied || _canReapply()) ...[
                                  const SizedBox(width: 8),
                                  const Icon(Icons.arrow_forward_rounded,
                                      size: 20),
                                ],
                              ],
                            ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundIcon({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(.12),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _GlassPill(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _Fact({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(14),
      radius: 18,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withOpacity(.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11.5, color: AppColors.textLight)),
                const SizedBox(height: 2),
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.getTextPrimaryColor(context))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
