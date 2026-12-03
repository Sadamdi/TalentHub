import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/application_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/application_card.dart';
import '../../widgets/ui_kit.dart';
import 'application_detail_screen.dart';

class ApplicationTrackerScreen extends StatefulWidget {
  const ApplicationTrackerScreen({super.key});

  @override
  State<ApplicationTrackerScreen> createState() =>
      _ApplicationTrackerScreenState();
}

class _ApplicationTrackerScreenState extends State<ApplicationTrackerScreen> {
  String _filter = 'all';

  static const _filters = <(String, String)>[
    ('all', 'Semua'),
    ('pending', 'Menunggu'),
    ('interview', 'Interview'),
    ('done', 'Selesai'),
  ];

  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  void _loadApplications() {
    Provider.of<ApplicationProvider>(context, listen: false).getApplications();
  }

  bool _match(String status) {
    switch (_filter) {
      case 'pending':
        return status == 'pending';
      case 'interview':
        return status == 'interview';
      case 'done':
        return ['accepted', 'hired', 'rejected', 'cancelled'].contains(status);
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: Consumer<ApplicationProvider>(
        builder: (context, p, child) {
          final all = p.applications;
          final list = all.where((a) => _match(a.status.toLowerCase())).toList();
          int count(bool Function(String) f) =>
              all.where((a) => f(a.status.toLowerCase())).length;

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async => _loadApplications(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics()),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, top + 20, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Lamaran saya',
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.6,
                                color: AppColors.getTextPrimaryColor(context))),
                        const SizedBox(height: 4),
                        Text('Pantau setiap lamaran dari dikirim sampai hasil.',
                            style: TextStyle(
                                fontSize: 13.5,
                                color: AppColors.getTextSecondaryColor(context))),
                        const SizedBox(height: 18),
                        // Summary strip
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            gradient: AppColors.brandGradient,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Row(
                            children: [
                              _Stat('${all.length}', 'Total'),
                              _divider(),
                              _Stat('${count((s) => s == 'pending')}', 'Menunggu'),
                              _divider(),
                              _Stat('${count((s) => s == 'interview')}',
                                  'Interview'),
                              _divider(),
                              _Stat(
                                  '${count((s) => s == 'accepted' || s == 'hired')}',
                                  'Diterima'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 38,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _filters.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (_, i) {
                              final f = _filters[i];
                              final on = _filter == f.$1;
                              return ChoiceChip(
                                label: Text(f.$2),
                                selected: on,
                                showCheckmark: false,
                                selectedColor: AppColors.ink,
                                backgroundColor:
                                    AppColors.getCardColor(context),
                                labelStyle: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: on
                                      ? Colors.white
                                      : AppColors.getTextPrimaryColor(context),
                                ),
                                onSelected: (_) =>
                                    setState(() => _filter = f.$1),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                    ),
                  ),
                ),
                if (p.isLoading && all.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (p.error != null && all.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _Empty(
                      icon: Icons.wifi_off_rounded,
                      title: 'Gagal memuat lamaran',
                      body: p.error!,
                      onRetry: _loadApplications,
                    ),
                  )
                else if (list.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: _Empty(
                      icon: Icons.inbox_outlined,
                      title: 'Belum ada lamaran di sini',
                      body:
                          'Lamaran yang kamu kirim akan muncul di halaman ini.',
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: EntranceFade(
                            index: i,
                            child: ApplicationCard(
                              application: list[i],
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ApplicationDetailScreen(
                                      applicationId: list[i].id),
                                ),
                              ),
                            ),
                          ),
                        ),
                        childCount: list.length,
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

  Widget _divider() => Container(
      width: 1, height: 30, color: Colors.white.withOpacity(.18));
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;

  const _Stat(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withOpacity(.72), fontSize: 11.5)),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final VoidCallback? onRetry;

  const _Empty({
    required this.icon,
    required this.title,
    required this.body,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 20, 40, 120),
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
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(body,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.getTextSecondaryColor(context))),
          if (onRetry != null) ...[
            const SizedBox(height: 18),
            ElevatedButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ],
      ),
    );
  }
}
