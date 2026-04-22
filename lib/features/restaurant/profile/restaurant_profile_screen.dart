import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants.dart';
import '../../../providers/user_provider.dart';
import '../../../shared/widgets/olive_header.dart';

class RestaurantProfileScreen extends StatelessWidget {
  const RestaurantProfileScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final ctx = context;
    final userProvider = ctx.read<UserProvider>();
    final confirmed = await showDialog<bool>(
      context: ctx,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.parchment,
          title: Text(
            AppStrings.signOut,
            style: GoogleFonts.dmSerifDisplay(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.espresso,
            ),
          ),
          content: Text(
            AppStrings.signInToContinue,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.cocoa,
              height: 1.35,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => dialogContext.pop(false),
              child: Text(
                AppStrings.cancel,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  color: AppColors.cocoa,
                ),
              ),
            ),
            TextButton(
              onPressed: () => dialogContext.pop(true),
              child: Text(
                AppStrings.confirm,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  color: AppColors.cherry,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (!ctx.mounted || confirmed != true) return;

    await userProvider.logout();
    if (!ctx.mounted) return;

    ctx.go(AppRoutes.roleSelector);
  }

  void _about(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.parchment,
          title: Text(
            AppStrings.aboutProject,
            style: GoogleFonts.dmSerifDisplay(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.espresso,
            ),
          ),
          content: Text(
            AppStrings.taglineLong,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.cocoa,
              height: 1.35,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => context.pop(),
              child: Text(
                AppStrings.ok,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  color: AppColors.olive,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;
    final name = user?.restaurantName ?? AppStrings.appName;
    final email = user?.email ?? '';

    return Scaffold(
      backgroundColor: AppColors.oat,
      body: SafeArea(
        child: Column(
          children: [
            OliveHeader(
              title: AppStrings.profile,
              subtitle: name,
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
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.parchment,
                        borderRadius: BorderRadius.circular(AppRadii.screenCard),
                        border: Border.all(color: AppColors.sand, width: 0.5),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.oliveMist,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.storefront, color: AppColors.olive),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.espresso,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  email,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.cocoa,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _Tile(
                      icon: Icons.info_outline,
                      title: AppStrings.aboutProject,
                      onTap: () => _about(context),
                    ),
                    const SizedBox(height: 10),
                    _Tile(
                      icon: Icons.logout,
                      title: AppStrings.signOut,
                      titleColor: AppColors.cherry,
                      onTap: () => _signOut(context),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color? titleColor;
  final VoidCallback onTap;

  const _Tile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.innerCard),
      splashColor: AppColors.olive.withValues(alpha: 0.12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.parchment,
          borderRadius: BorderRadius.circular(AppRadii.innerCard),
          border: Border.all(color: AppColors.sand, width: 0.5),
        ),
        child: Row(
          children: [
            Icon(icon, color: titleColor ?? AppColors.olive),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: titleColor ?? AppColors.espresso,
                  height: 1.2,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.cocoa),
          ],
        ),
      ),
    );
  }
}
