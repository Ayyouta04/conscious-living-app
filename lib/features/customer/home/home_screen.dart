import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:provider/provider.dart';

import '../../../core/constants.dart';
import '../../../providers/scan_history_provider.dart';
import '../../../providers/user_provider.dart';
import '../../../shared/widgets/cherry_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enterController;

  @override
  void initState() {
    super.initState();
    _enterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _enterController.dispose();
    super.dispose();
  }

  double _overallDailyPct(Map<String, double> values) {
    if (values.isEmpty) return 0;
    final sum = values.values.fold<double>(0, (a, b) => a + b);
    return (sum / values.length).clamp(0, 100);
  }

  String _subtitle(String? name) {
    final greeting = AppStrings.greetingForHour(DateTime.now().hour);
    final trimmed = (name ?? '').trim();
    if (trimmed.isEmpty) return greeting;
    return '$greeting $trimmed';
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final scanProvider = context.watch<ScanHistoryProvider>();

    final name = userProvider.currentUser?.name;
    final daily = userProvider.mockDailyIntakePct;
    final overall = _overallDailyPct(daily);

    final percent = (overall / 100).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.oat,
      body: SafeArea(
        child: Column(
          children: [
            CherryHeader(
              title: AppStrings.appName,
              subtitle: _subtitle(name),
              showBack: false,
              actions: [
                IconButton(
                  onPressed: () => context.go(AppRoutes.customerProfile),
                  icon: const Icon(Icons.person_outline),
                  color: AppColors.butter,
                  splashColor: AppColors.butter.withValues(alpha: 0.2),
                ),
              ],
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.parchment,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StaggerIn(
                        controller: _enterController,
                        index: 0,
                        child: _DailySummaryCard(
                          percent: percent,
                          title: AppStrings.dailyIntakeSummary,
                          subtitle: AppStrings.dailyIntakeGoals,
                          rightLabel: AppStrings.percent(overall.round()),
                          onTap: () => context.go(AppRoutes.healthGoals),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _StaggerIn(
                        controller: _enterController,
                        index: 1,
                        child: _ActionCard(
                          title: AppStrings.scanYourDish,
                          subtitle: AppStrings.takePhotoOrUpload,
                          icon: Icons.camera_alt_outlined,
                          color: AppColors.cherry,
                          onTap: () => context.go(AppRoutes.customerScan),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _StaggerIn(
                              controller: _enterController,
                              index: 2,
                              child: _SmallActionCard(
                                title: AppStrings.scanHistory,
                                badge: scanProvider.items.isEmpty
                                    ? null
                                    : AppStrings.percent(
                                        min(99, scanProvider.items.length),
                                      ),
                                icon: Icons.history,
                                onTap: () => context.go(AppRoutes.customerHistory),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StaggerIn(
                              controller: _enterController,
                              index: 3,
                              child: _SmallActionCard(
                                title: AppStrings.myAllergenProfile,
                                badge: null,
                                icon: Icons.shield_outlined,
                                onTap: () => context.go(AppRoutes.customerAllergens),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _StaggerIn(
                        controller: _enterController,
                        index: 4,
                        child: _SmallActionCard(
                          title: AppStrings.healthGoals,
                          badge: null,
                          icon: Icons.tune,
                          onTap: () => context.go(AppRoutes.healthGoals),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StaggerIn extends StatelessWidget {
  final AnimationController controller;
  final int index;
  final Widget child;

  const _StaggerIn({
    required this.controller,
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final start = (0.06 * index).clamp(0.0, 0.8);
    final curve = CurvedAnimation(
      parent: controller,
      curve: Interval(start, 1, curve: Curves.easeOutCubic),
    );

    final offset = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(curve);

    return FadeTransition(
      opacity: curve,
      child: SlideTransition(position: offset, child: child),
    );
  }
}

class _DailySummaryCard extends StatelessWidget {
  final double percent;
  final String title;
  final String subtitle;
  final String rightLabel;
  final VoidCallback onTap;

  const _DailySummaryCard({
    required this.percent,
    required this.title,
    required this.subtitle,
    required this.rightLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: AppColors.cherry.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppRadii.screenCard),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.parchment,
          borderRadius: BorderRadius.circular(AppRadii.screenCard),
          border: Border.all(color: AppColors.sand, width: 0.5),
        ),
        child: Row(
          children: [
            CircularPercentIndicator(
              radius: 34,
              lineWidth: 8,
              percent: percent,
              backgroundColor: AppColors.sand,
              progressColor: AppColors.cherry,
              circularStrokeCap: CircularStrokeCap.round,
              center: Text(
                rightLabel,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.espresso,
                  height: 1.0,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.dmSerifDisplay(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.espresso,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.cocoa,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.cocoa),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: AppColors.butter.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(AppRadii.screenCard),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppRadii.screenCard),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.butter.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.butter),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.dmSerifDisplay(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.butter,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.oliveMist,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.butter),
          ],
        ),
      ),
    );
  }
}

class _SmallActionCard extends StatelessWidget {
  final String title;
  final String? badge;
  final IconData icon;
  final VoidCallback onTap;

  const _SmallActionCard({
    required this.title,
    required this.badge,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: AppColors.cherry.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppRadii.innerCard),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.parchment,
          borderRadius: BorderRadius.circular(AppRadii.innerCard),
          border: Border.all(color: AppColors.sand, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.oatDeep,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.cherry),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.espresso,
                  height: 1.2,
                ),
              ),
            ),
            if (badge != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.oliveMist,
                  borderRadius: BorderRadius.circular(AppRadii.badge),
                ),
                child: Text(
                  badge!,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.olive,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            const Icon(Icons.chevron_right, color: AppColors.cocoa),
          ],
        ),
      ),
    );
  }
}
