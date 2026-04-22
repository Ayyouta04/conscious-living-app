import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants.dart';
import '../../../providers/alerts_provider.dart';
import '../../../providers/inventory_provider.dart';
import '../../../shared/widgets/olive_header.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final alerts = context.watch<AlertsProvider>();
    final inventory = context.watch<InventoryProvider>();

    return Scaffold(
      backgroundColor: AppColors.oat,
      body: SafeArea(
        child: Column(
          children: [
            OliveHeader(
              title: AppStrings.kitchenDashboard,
              subtitle: AppStrings.tagline,
              showBack: false,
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
                      _DashboardMetricCard(
                        title: AppStrings.alerts,
                        value: AppStrings.unresolvedCount(alerts.pendingCount),
                        icon: Icons.warning_amber_rounded,
                        color: AppColors.cherry,
                        onTap: () => context.go(AppRoutes.restaurantAlerts),
                      ),
                      const SizedBox(height: 12),
                      _DashboardMetricCard(
                        title: AppStrings.inventoryAndExpiry,
                        value:
                            AppStrings.itemsNeedAttentionCount(inventory.needsAttentionCount),
                        icon: Icons.inventory_2_outlined,
                        color: AppColors.olive,
                        onTap: () => context.go(AppRoutes.restaurantInventory),
                      ),
                      const SizedBox(height: 12),
                      _DashboardMetricCard(
                        title: AppStrings.wasteReport,
                        value: AppStrings.tapToSeeFullReport,
                        icon: Icons.delete_outline,
                        color: AppColors.riskModerateText,
                        onTap: () => context.go(AppRoutes.restaurantWaste),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        AppStrings.alerts,
                        style: GoogleFonts.dmSerifDisplay(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.espresso,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...alerts
                          .filterByStatus('pending')
                          .take(3)
                          .map((a) {
                        return InkWell(
                            onTap: () =>
                              context.go(AppRoutes.restaurantAlertDetail(a.id)),
                          borderRadius: BorderRadius.circular(AppRadii.innerCard),
                          splashColor: AppColors.olive.withValues(alpha: 0.12),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.parchment,
                              borderRadius:
                                  BorderRadius.circular(AppRadii.innerCard),
                              border:
                                  Border.all(color: AppColors.sand, width: 0.5),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.cherryBlush,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.warning_amber_rounded,
                                      color: AppColors.cherry),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        a.dishName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.espresso,
                                          height: 1.2,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        AppStrings.allergenDetected(a.allergen),
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.cherry,
                                          height: 1.2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right,
                                    color: AppColors.cocoa),
                              ],
                            ),
                          ),
                        );
                      }),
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

class _DashboardMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _DashboardMetricCard({
    required this.title,
    required this.value,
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
                    value,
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
