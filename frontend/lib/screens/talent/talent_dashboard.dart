import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/job.dart';
import '../../providers/auth_provider.dart';
import '../../providers/job_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/job_card.dart';
import '../../widgets/search_filter_bar.dart';
import '../../widgets/ui_kit.dart';
import 'job_detail_screen.dart';
import 'job_search_screen.dart';

class TalentDashboard extends StatefulWidget {
  const TalentDashboard({super.key});

  @override
  State<TalentDashboard> createState() => _TalentDashboardState();
}

class _TalentDashboardState extends State<TalentDashboard> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  int _currentPage = 1;
  bool _isLoadingMore = false;
  String _selectedCategory = 'all';

  static const _categories = <(String, String)>[
    ('all', 'Semua'),
    ('developer', 'Developer'),
    ('designer', 'Desainer'),
    ('writer', 'Penulis'),
    ('marketing', 'Pemasaran'),
    ('finance', 'Keuangan'),
  ];

  @override
  void initState() {
    super.initState();
    _loadJobs();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadJobs({bool refresh = false}) {
    Provider.of<JobProvider>(context, listen: false).getJobs(
      page: refresh ? 1 : _currentPage,
      refresh: refresh,
      search: _searchController.text.isNotEmpty ? _searchController.text : null,
      category: _selectedCategory != 'all' ? _selectedCategory : null,
    );
  }

  void _onFilterChanged(String category) {
    setState(() {
      _selectedCategory = category;
      _currentPage = 1;
    });
    _loadJobs(refresh: true);
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.getCardColor(context),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Filter kategori',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('Tampilkan lowongan sesuai bidang yang kamu minati.',
                style: TextStyle(
                    fontSize: 13, color: AppColors.getTextSecondaryColor(ctx))),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in _categories)
                  ChoiceChip(
                    label: Text(c.$2),
                    selected: _selectedCategory == c.$1,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _selectedCategory == c.$1 ? Colors.white : null,
                    ),
                    showCheckmark: false,
                    onSelected: (_) {
                      Navigator.pop(ctx);
                      _onFilterChanged(c.$1);
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreJobs();
    }
  }

  void _loadMoreJobs() {
    final jobProvider = Provider.of<JobProvider>(context, listen: false);
    if (!_isLoadingMore && jobProvider.pagination?.hasNext == true) {
      setState(() {
        _isLoadingMore = true;
        _currentPage++;
      });
      _loadJobs();
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) setState(() => _isLoadingMore = false);
      });
    }
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat pagi';
    if (h < 15) return 'Selamat siang';
    if (h < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  void _openJob(Job job) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => JobDetailScreen(jobId: job.id),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: Consumer2<JobProvider, AuthProvider>(
        builder: (context, jobProvider, authProvider, child) {
          final jobs = jobProvider.jobs;
          final name = authProvider.user?.firstName ?? 'Talent';

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async => _loadJobs(refresh: true),
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics()),
              slivers: [
                // Header: gradient panel, greeting, search floating over its edge
                SliverToBoxAdapter(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        padding: EdgeInsets.fromLTRB(20, top + 18, 20, 52),
                        decoration: const BoxDecoration(
                          gradient: AppColors.brandGradient,
                          borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(32)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(.16),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                        color: Colors.white.withOpacity(.25)),
                                  ),
                                  child: Text(
                                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('${_greeting()} 👋',
                                          style: TextStyle(
                                              color:
                                                  Colors.white.withOpacity(.75),
                                              fontSize: 13)),
                                      Text(name,
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 20,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: -.3)),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(.14),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      const Icon(
                                          Icons.notifications_none_rounded,
                                          color: Colors.white),
                                      Positioned(
                                        top: 11,
                                        right: 12,
                                        child: Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            color: AppColors.accent,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                                color: AppColors.primaryDark,
                                                width: 1.5),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),
                            const Text(
                              'Temukan pekerjaan\nyang pas buat kamu',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                height: 1.18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: -26,
                        child: SearchFilterBar(
                          searchController: _searchController,
                          onSearchChanged: (_) => _loadJobs(refresh: true),
                          onFilterPressed: _showFilterSheet,
                        ),
                      ),
                    ],
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 46)),

                // Category chips
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 42,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final c = _categories[i];
                        return _CategoryChip(
                          label: c.$2,
                          icon: AppColors.categoryIcon(c.$1),
                          selected: _selectedCategory == c.$1,
                          onTap: () => _onFilterChanged(c.$1),
                        );
                      },
                    ),
                  ),
                ),

                if (jobProvider.isLoading && jobs.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (jobProvider.error != null && jobs.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(
                      icon: Icons.wifi_off_rounded,
                      title: 'Gagal memuat lowongan',
                      body: jobProvider.error!,
                      action: 'Coba lagi',
                      onAction: () => _loadJobs(refresh: true),
                    ),
                  )
                else if (jobs.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(
                      icon: Icons.work_off_outlined,
                      title: 'Belum ada lowongan',
                      body: 'Coba kategori lain atau ubah kata kunci pencarian.',
                    ),
                  )
                else ...[
                  // Featured carousel (top picks)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
                      child: SectionTitle('Pilihan untuk kamu',
                          action: 'Lihat semua',
                          onAction: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const JobSearchScreen()))),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 168,
                      child: PageView.builder(
                        controller: PageController(viewportFraction: .86),
                        padEnds: false,
                        itemCount: jobs.length.clamp(0, 4),
                        itemBuilder: (_, i) => Padding(
                          padding: EdgeInsets.only(
                              left: i == 0 ? 20 : 6, right: 6),
                          child: _FeaturedJob(
                              job: jobs[i], onTap: () => _openJob(jobs[i])),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
                      child: SectionTitle(
                          'Lowongan terbaru · ${(jobProvider.pagination?.totalItems ?? 0) > 0 ? jobProvider.pagination!.totalItems : jobs.length}'),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index < jobs.length) {
                          final job = jobs[index];
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                            child: EntranceFade(
                              index: index,
                              child: JobCard(
                                  job: job, onTap: () => _openJob(job)),
                            ),
                          );
                        }
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      },
                      childCount: jobs.length + (_isLoadingMore ? 1 : 0),
                    ),
                  ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : AppColors.getTextPrimaryColor(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: selected ? AppColors.ink : AppColors.getCardColor(context),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
            color: selected
                ? AppColors.ink
                : AppColors.getBorderColor(context)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      color: fg, fontSize: 13, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedJob extends StatelessWidget {
  final Job job;
  final VoidCallback onTap;

  const _FeaturedJob({required this.job, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.categoryColor(job.category);
    final company = job.company?.companyName ?? 'Perusahaan';
    return Material(
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.ink, Color.lerp(AppColors.ink, c, .55)!],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -26,
                top: -26,
                child: Icon(AppColors.categoryIcon(job.category),
                    size: 140, color: Colors.white.withOpacity(.06)),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Text(
                            company.substring(0, 1).toUpperCase(),
                            style: TextStyle(
                                color: c,
                                fontWeight: FontWeight.w900,
                                fontSize: 16),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(company,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: Colors.white.withOpacity(.8),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(job.formattedJobType,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(job.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -.3)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.place_outlined,
                            size: 14, color: Colors.white.withOpacity(.7)),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(job.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: Colors.white.withOpacity(.7),
                                  fontSize: 12.5)),
                        ),
                        Text(job.salary.formattedSalary.split('/').first,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.surfaceTint,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(icon, size: 34, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(body,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.getTextSecondaryColor(context))),
          if (action != null) ...[
            const SizedBox(height: 18),
            ElevatedButton(onPressed: onAction, child: Text(action!)),
          ],
        ],
      ),
    );
  }
}
