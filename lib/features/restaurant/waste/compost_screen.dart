import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants.dart';
import '../../../core/models/compost_session_model.dart';
import '../../../providers/compost_provider.dart';
import '../../../providers/user_provider.dart';
import 'compost_inference_service.dart';

// ── Compost-specific palette (attractive, modern) ─────────────────────────────
const _emerald = Color(0xFF10B981);
const _emeraldDark = Color(0xFF059669);
const _emeraldLight = Color(0xFFD1FAE5);
const _slate = Color(0xFF6B7280);
const _slateLight = Color(0xFFF3F4F6);
const _forestA = Color(0xFF1B4332);
const _forestB = Color(0xFF2D6A4F);
const _forestC = Color(0xFF40916C);

// ── Educational cards data ────────────────────────────────────────────────────
const _compostableItems = [
  ('🥦', 'Légumes', 'Tous les légumes frais et cuits'),
  ('🍎', 'Fruits', 'Épluchures, trognons, noyaux'),
  ('🍚', 'Céréales', 'Riz, pâtes, pain cuits ou rassis'),
  ('🥚', 'Œufs', 'Coquilles d\'œufs uniquement'),
  ('☕', 'Café', 'Marc de café et filtres en papier'),
  ('🫙', 'Herbes', 'Fines herbes fraîches ou séchées'),
];

const _nonCompostableItems = [
  ('🥩', 'Viande', 'Viande et volaille crue ou cuite'),
  ('🐟', 'Poisson', 'Poisson et fruits de mer'),
  ('🍫', 'Chocolat', 'Confiseries et sucreries'),
  ('🧀', 'Produits laitiers', 'Fromage, yaourt, beurre'),
  ('🍟', 'Frits', 'Aliments frits et gras'),
  ('🫙', 'Sauces', 'Sauces, condiments, marinades'),
];

class CompostScreen extends StatefulWidget {
  const CompostScreen({super.key});

  @override
  State<CompostScreen> createState() => _CompostScreenState();
}

class _CompostScreenState extends State<CompostScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = context.read<CompostProvider>();
      final uid = _venueId(context);
      if (uid.isNotEmpty) prov.init(uid);
    });
  }

  String _venueId(BuildContext context) {
    return context.read<UserProvider>().currentUser?.id ?? '';
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.oat,
      body: Column(
        children: [
          _CompostHeader(tabController: _tabCtrl),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _ClassifyTab(tabController: _tabCtrl),
                const _HistoryTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _CompostHeader extends StatelessWidget {
  final TabController tabController;
  const _CompostHeader({required this.tabController});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_forestA, _forestB, _forestC],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          SizedBox(height: top + 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.eco_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Compost AI',
                        style: GoogleFonts.dmSerifDisplay(
                          fontSize: 20,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Classification intelligente des déchets',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                _OfflineBadge(),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TabBar(
            controller: tabController,
            indicatorColor: _emerald,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            labelStyle: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: GoogleFonts.inter(fontSize: 13),
            tabs: const [
              Tab(text: '🔬  Classifier'),
              Tab(text: '📊  Historique'),
            ],
          ),
        ],
      ),
    );
  }
}

class _OfflineBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<CompostProvider>(
      builder: (_, prov, __) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: prov.isModelLoaded
              ? _emerald.withOpacity(0.25)
              : Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: prov.isModelLoaded
                ? _emerald.withOpacity(0.6)
                : Colors.white30,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              prov.isModelLoaded
                  ? Icons.offline_bolt_rounded
                  : Icons.cloud_outlined,
              color: Colors.white,
              size: 12,
            ),
            const SizedBox(width: 4),
            Text(
              prov.isModelLoaded ? 'Hors ligne' : 'Demo',
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Classify Tab ──────────────────────────────────────────────────────────────

class _ClassifyTab extends StatelessWidget {
  final TabController tabController;
  const _ClassifyTab({required this.tabController});

  @override
  Widget build(BuildContext context) {
    return Consumer<CompostProvider>(
      builder: (context, prov, _) {
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  _OverviewPanel(prov: prov),
                  if (!prov.hasImage) ...[
                    _PhotoActionCard(prov: prov)
                        .animate()
                        .fadeIn(duration: 300.ms)
                        .slideY(begin: 0.08, end: 0),
                  ],
                  if (prov.hasImage && !prov.hasResult) ...[
                    _PhotoPreviewCard(prov: prov)
                        .animate()
                        .fadeIn(duration: 250.ms)
                        .scale(begin: const Offset(0.95, 0.95)),
                    _ClassifyButton(prov: prov)
                        .animate()
                        .fadeIn(delay: 100.ms, duration: 300.ms)
                        .slideY(begin: 0.1, end: 0),
                  ],
                  if (prov.state == CompostState.error) ...[
                    _ErrorBanner(message: prov.errorMessage ?? 'Erreur inconnue'),
                    _PhotoActionCard(prov: prov),
                  ],
                  if (prov.hasResult && prov.result != null) ...[
                    _ResultSection(prov: prov),
                    _SaveButton(prov: prov, tabController: tabController),
                    _ScanAgainButton(prov: prov),
                  ],
                  _EducationalRow(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Overview Panel (today's stats) ───────────────────────────────────────────

class _OverviewPanel extends StatelessWidget {
  final CompostProvider prov;
  const _OverviewPanel({required this.prov});

  @override
  Widget build(BuildContext context) {
    final compost = prov.todayCompostablePct;
    final nonCompost = prov.todayNonCompostablePct;
    final count = prov.todaySessionCount;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B4332), Color(0xFF2D6A4F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _forestB.withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            height: 90,
            child: count == 0
                ? _EmptyDonut()
                : PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 28,
                      sections: [
                        PieChartSectionData(
                          value: compost,
                          color: _emerald,
                          radius: 16,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          value: nonCompost,
                          color: const Color(0xFFEF4444),
                          radius: 16,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          value: math.max(0, 100 - compost - nonCompost),
                          color: Colors.white24,
                          radius: 14,
                          showTitle: false,
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Résumé d'aujourd'hui",
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Colors.white60,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                _StatChip(
                  color: _emerald,
                  label: '${compost.toStringAsFixed(1)}% compostable',
                ),
                const SizedBox(height: 5),
                _StatChip(
                  color: const Color(0xFFEF4444),
                  label: '${nonCompost.toStringAsFixed(1)}% non-compostable',
                ),
                const SizedBox(height: 8),
                Text(
                  count == 0
                      ? 'Aucune session aujourd\'hui'
                      : '$count analyse${count > 1 ? 's' : ''} effectuée${count > 1 ? 's' : ''}',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.05, end: 0);
  }
}

class _EmptyDonut extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 80,
          height: 80,
          child: CircularProgressIndicator(
            value: 1,
            color: Colors.white12,
            strokeWidth: 10,
            strokeCap: StrokeCap.round,
          ),
        ),
        Text(
          '—',
          style: GoogleFonts.inter(color: Colors.white38, fontSize: 18),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final Color color;
  final String label;
  const _StatChip({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// ── Photo Action Card ─────────────────────────────────────────────────────────

class _PhotoActionCard extends StatelessWidget {
  final CompostProvider prov;
  const _PhotoActionCard({required this.prov});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        color: AppColors.parchment,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.sand, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 32),
          // Animated icon
          _PulsingIcon(),
          const SizedBox(height: 16),
          Text(
            'Analysez vos déchets alimentaires',
            style: GoogleFonts.dmSerifDisplay(
              fontSize: 18,
              color: AppColors.espresso,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Prenez ou importez une photo pour classer automatiquement vos déchets avec notre IA.',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.cocoa,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    icon: Icons.camera_alt_rounded,
                    label: 'Prendre\nune photo',
                    color: _forestB,
                    onTap: prov.pickFromCamera,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionButton(
                    icon: Icons.photo_library_rounded,
                    label: 'Importer\nde la galerie',
                    color: _emeraldDark,
                    onTap: prov.pickFromGallery,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _PulsingIcon extends StatefulWidget {
  @override
  State<_PulsingIcon> createState() => _PulsingIconState();
}

class _PulsingIconState extends State<_PulsingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _scale = Tween(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          gradient: const RadialGradient(
            colors: [_emeraldLight, Color(0xFFA7F3D0)],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: _emerald.withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 4,
            ),
          ],
        ),
        child: const Icon(Icons.eco_rounded, color: _emeraldDark, size: 42),
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Future<void> Function() onTap;
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scale = Tween(begin: 1.0, end: 0.93).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    await _ctrl.forward();
    await _ctrl.reverse();
    if (_loading) return;
    setState(() => _loading = true);
    try {
      await widget.onTap();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTap: _handleTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.35),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: _loading
              ? const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                )
              : Column(
                  children: [
                    Icon(widget.icon, color: Colors.white, size: 26),
                    const SizedBox(height: 8),
                    Text(
                      widget.label,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.3,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

// ── Photo Preview Card ────────────────────────────────────────────────────────

class _PhotoPreviewCard extends StatelessWidget {
  final CompostProvider prov;
  const _PhotoPreviewCard({required this.prov});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        color: AppColors.parchment,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.sand),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _emeraldLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.image_rounded,
                        size: 12,
                        color: _emeraldDark,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Photo sélectionnée',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _emeraldDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: prov.reset,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.oat,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: AppColors.cocoa,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
            child: _imageWidget(prov, height: 220),
          ),
        ],
      ),
    );
  }

  Widget _imageWidget(CompostProvider prov, {required double height}) {
    if (prov.selectedImageBytes != null) {
      return Image.memory(
        prov.selectedImageBytes!,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    }
    if (prov.selectedImageFile != null) {
      return Image.file(
        prov.selectedImageFile!,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    }
    return Container(height: height, color: AppColors.oat);
  }
}

// ── Classify Button ───────────────────────────────────────────────────────────

class _ClassifyButton extends StatelessWidget {
  final CompostProvider prov;
  const _ClassifyButton({required this.prov});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: _GradientButton(
        label: prov.isAnalyzing ? 'Analyse en cours...' : '🔬  Classifier avec l\'IA',
        isLoading: prov.isAnalyzing,
        onTap: prov.isAnalyzing ? null : prov.classify,
        gradient: const LinearGradient(
          colors: [_forestA, _forestB, _emeraldDark],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        shadowColor: _forestB.withOpacity(0.5),
      ),
    );
  }
}

class _GradientButton extends StatefulWidget {
  final String label;
  final bool isLoading;
  final Future<void> Function()? onTap;
  final LinearGradient gradient;
  final Color shadowColor;

  const _GradientButton({
    required this.label,
    required this.isLoading,
    required this.onTap,
    required this.gradient,
    required this.shadowColor,
  });

  @override
  State<_GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<_GradientButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scale = Tween(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    if (widget.onTap == null) return;
    await _ctrl.forward();
    await _ctrl.reverse();
    await widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTap: _handleTap,
        child: Container(
          height: 56,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: widget.shadowColor,
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: widget.isLoading
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        widget.label,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  )
                : Text(
                    widget.label,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

// ── Result Section ────────────────────────────────────────────────────────────

class _ResultSection extends StatelessWidget {
  final CompostProvider prov;
  const _ResultSection({required this.prov});

  @override
  Widget build(BuildContext context) {
    final result = prov.result!;
    return Column(
      children: [
        // Image comparison slider
        _ImageComparisonSlider(prov: prov, result: result)
            .animate()
            .fadeIn(duration: 600.ms)
            .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1)),

        const SizedBox(height: 16),

        // Stats cards row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _AnimatedStatCard(
                icon: '♻️',
                label: 'Compostable',
                value: result.compostablePct,
                color: _emerald,
                bgColor: _emeraldLight,
                delay: 0,
              ),
              const SizedBox(width: 10),
              _AnimatedStatCard(
                icon: '🚫',
                label: 'Non-compost.',
                value: result.nonCompostablePct,
                color: const Color(0xFFEF4444),
                bgColor: const Color(0xFFFEE2E2),
                delay: 100,
              ),
              const SizedBox(width: 10),
              _AnimatedStatCard(
                icon: '⬛',
                label: 'Arrière-plan',
                value: result.backgroundPct,
                color: _slate,
                bgColor: _slateLight,
                delay: 200,
              ),
            ],
          ),
        ),

        // Inference time (debug info)
        if (result.inferenceTimeMs > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Analysé en ${result.inferenceTimeMs}ms',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  color: AppColors.fog,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ── Image Comparison Slider ───────────────────────────────────────────────────

class _ImageComparisonSlider extends StatefulWidget {
  final CompostProvider prov;
  final CompostInferenceResult result;
  const _ImageComparisonSlider({
    required this.prov,
    required this.result,
  });

  @override
  State<_ImageComparisonSlider> createState() => _ImageComparisonSliderState();
}

class _ImageComparisonSliderState extends State<_ImageComparisonSlider>
    with SingleTickerProviderStateMixin {
  double _splitX = 0.5; // 0.0 = all mask, 1.0 = all original
  late final AnimationController _maskReveal;
  late final Animation<double> _maskOpacity;

  @override
  void initState() {
    super.initState();
    _maskReveal = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _maskOpacity = CurvedAnimation(
      parent: _maskReveal,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _maskReveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 260,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              return GestureDetector(
                onHorizontalDragUpdate: (d) {
                  setState(() {
                    _splitX = (_splitX + d.delta.dx / w).clamp(0.0, 1.0);
                  });
                },
                child: Stack(
                  children: [
                    // Original image (full width)
                    _buildImageWidget(widget.prov),

                    // Mask overlay (revealed from left based on splitX)
                    AnimatedBuilder(
                      animation: _maskOpacity,
                      builder: (_, _) => ClipRect(
                        clipper: _LeftClipper(fraction: _splitX),
                        child: Opacity(
                          opacity: _maskOpacity.value,
                          child: Stack(
                            children: [
                              _buildImageWidget(widget.prov),
                              Image.memory(
                                widget.result.maskPng,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Divider line
                    Positioned(
                      left: w * _splitX - 1,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: 2,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),

                    // Drag handle
                    Positioned(
                      left: w * _splitX - 18,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.compare_arrows_rounded,
                            size: 18,
                            color: Color(0xFF1B4332),
                          ),
                        ),
                      ),
                    ),

                    // Labels
                    Positioned(
                      bottom: 12,
                      left: 12,
                      child: _SliderLabel(text: 'Segmentation', left: true),
                    ),
                    Positioned(
                      bottom: 12,
                      right: 12,
                      child: _SliderLabel(text: 'Original', left: false),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildImageWidget(CompostProvider prov) {
    if (prov.selectedImageBytes != null) {
      return Image.memory(
        prov.selectedImageBytes!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }
    if (prov.selectedImageFile != null) {
      return Image.file(
        prov.selectedImageFile!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }
    return Container(color: AppColors.oat);
  }
}

class _LeftClipper extends CustomClipper<Rect> {
  final double fraction;
  const _LeftClipper({required this.fraction});

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(_LeftClipper old) => old.fraction != fraction;
}

class _SliderLabel extends StatelessWidget {
  final String text;
  final bool left;
  const _SliderLabel({required this.text, required this.left});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

// ── Animated Stat Card ────────────────────────────────────────────────────────

class _AnimatedStatCard extends StatefulWidget {
  final String icon;
  final String label;
  final double value;
  final Color color;
  final Color bgColor;
  final int delay;

  const _AnimatedStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.bgColor,
    required this.delay,
  });

  @override
  State<_AnimatedStatCard> createState() => _AnimatedStatCardState();
}

class _AnimatedStatCardState extends State<_AnimatedStatCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _countAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _countAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AnimatedBuilder(
        animation: _countAnim,
        builder: (_, _) {
          final displayed = widget.value * _countAnim.value;
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: widget.bgColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: widget.color.withOpacity(0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withOpacity(0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.icon, style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 8),
                Text(
                  '${displayed.toStringAsFixed(1)}%',
                  style: GoogleFonts.dmSerifDisplay(
                    fontSize: 22,
                    color: widget.color,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.label,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: widget.color.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ).animate(delay: Duration(milliseconds: widget.delay)).fadeIn(duration: 400.ms).slideY(begin: 0.12, end: 0);
  }
}

// ── Save & Scan Again Buttons ─────────────────────────────────────────────────

class _SaveButton extends StatelessWidget {
  final CompostProvider prov;
  final TabController tabController;
  const _SaveButton({required this.prov, required this.tabController});

  @override
  Widget build(BuildContext context) {
    if (prov.isSaved) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: _emeraldLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _emerald.withOpacity(0.4)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_rounded, color: _emeraldDark, size: 20),
              const SizedBox(width: 8),
              Text(
                'Session sauvegardée avec succès !',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _emeraldDark,
                ),
              ),
            ],
          ),
        ),
      ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.9, 0.9));
    }

    if (prov.state == CompostState.saving) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: _emeraldLight,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(color: _emeraldDark, strokeWidth: 2.5),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: _GradientButton(
        label: '💾  Sauvegarder la session',
        isLoading: false,
        gradient: const LinearGradient(
          colors: [_emeraldDark, _emerald, Color(0xFF34D399)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        shadowColor: _emerald.withOpacity(0.4),
        onTap: () async {
          final success = await prov.saveSession();
          if (success && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.eco_rounded, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Session de compost sauvegardée !',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                backgroundColor: _emeraldDark,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                duration: const Duration(seconds: 3),
                action: SnackBarAction(
                  label: 'Historique',
                  textColor: Colors.white70,
                  onPressed: () => tabController.animateTo(1),
                ),
              ),
            );
          }
        },
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 400.ms).slideY(begin: 0.1, end: 0);
  }
}

class _ScanAgainButton extends StatelessWidget {
  final CompostProvider prov;
  const _ScanAgainButton({required this.prov});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: OutlinedButton.icon(
        onPressed: prov.reset,
        icon: const Icon(Icons.refresh_rounded, size: 18),
        label: Text(
          'Nouvelle analyse',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: _forestB,
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(color: _forestB.withOpacity(0.5), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

// ── Error Banner ──────────────────────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Color(0xFFEF4444), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: const Color(0xFF991B1B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Educational Cards Row ─────────────────────────────────────────────────────

class _EducationalRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
          child: Text(
            '📚 Guide de tri',
            style: GoogleFonts.dmSerifDisplay(
              fontSize: 18,
              color: AppColors.espresso,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _emeraldLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '♻️ Compostables',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _emeraldDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _compostableItems.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final item = _compostableItems[i];
              return _EduCard(
                emoji: item.$1,
                name: item.$2,
                tip: item.$3,
                color: _emerald,
                bgColor: _emeraldLight,
                index: i,
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '🚫 Non-compostables',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFDC2626),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _nonCompostableItems.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final item = _nonCompostableItems[i];
              return _EduCard(
                emoji: item.$1,
                name: item.$2,
                tip: item.$3,
                color: const Color(0xFFEF4444),
                bgColor: const Color(0xFFFEE2E2),
                index: i,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _EduCard extends StatelessWidget {
  final String emoji;
  final String name;
  final String tip;
  final Color color;
  final Color bgColor;
  final int index;

  const _EduCard({
    required this.emoji,
    required this.name,
    required this.tip,
    required this.color,
    required this.bgColor,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 6),
          Text(
            name,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Expanded(
            child: Text(
              tip,
              style: GoogleFonts.inter(
                fontSize: 10,
                color: color.withOpacity(0.75),
                height: 1.35,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    )
        .animate(delay: Duration(milliseconds: 60 * index))
        .fadeIn(duration: 300.ms)
        .slideX(begin: 0.1, end: 0);
  }
}

// ── History Tab ───────────────────────────────────────────────────────────────

class _HistoryTab extends StatelessWidget {
  const _HistoryTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<CompostProvider>(
      builder: (context, prov, _) {
        final sessions = prov.sessions;

        if (sessions.isEmpty) {
          return _EmptyHistoryState();
        }

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  _WeeklyChart(weeklyPct: prov.weeklyCompostPct),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                    child: Row(
                      children: [
                        Text(
                          'Sessions récentes',
                          style: GoogleFonts.dmSerifDisplay(
                            fontSize: 18,
                            color: AppColors.espresso,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _emeraldLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${sessions.length} total',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _emeraldDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => _SessionCard(session: sessions[i], index: i),
                childCount: sessions.length,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        );
      },
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _emeraldLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.eco_rounded, color: _emeraldDark, size: 38),
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune session',
            style: GoogleFonts.dmSerifDisplay(
              fontSize: 20,
              color: AppColors.espresso,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Vos analyses apparaîtront ici\naprès la première classification.',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.cocoa,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).scale(begin: const Offset(0.9, 0.9));
  }
}

class _WeeklyChart extends StatelessWidget {
  final List<double> weeklyPct;
  const _WeeklyChart({required this.weeklyPct});

  @override
  Widget build(BuildContext context) {
    final days = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.parchment,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.sand),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tendance hebdomadaire',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.espresso,
            ),
          ),
          Text(
            '% compostable moyen par jour',
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.fog,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: 100,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: AppColors.sand.withOpacity(0.5),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) {
                        final i = value.toInt();
                        if (i < 0 || i >= days.length) return const SizedBox();
                        return Text(
                          days[i],
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            color: AppColors.cocoa,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(
                      weeklyPct.length,
                      (i) => FlSpot(i.toDouble(), weeklyPct[i]),
                    ),
                    isCurved: true,
                    color: _emerald,
                    barWidth: 2.5,
                    dotData: FlDotData(
                      getDotPainter: (spot, _, _, _) =>
                          FlDotCirclePainter(
                        radius: 4,
                        color: _emerald,
                        strokeColor: Colors.white,
                        strokeWidth: 1.5,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          _emerald.withOpacity(0.25),
                          _emerald.withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0);
  }
}

class _SessionCard extends StatelessWidget {
  final CompostSession session;
  final int index;
  const _SessionCard({required this.session, required this.index});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMM yyyy · HH:mm', 'fr_FR');
    final compost = session.compostablePct;
    final nonCompost = session.nonCompostablePct;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      decoration: BoxDecoration(
        color: AppColors.parchment,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.sand),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Thumbnail or placeholder
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(17),
              bottomLeft: Radius.circular(17),
            ),
            child: session.imageUrl != null
                ? Image.network(
                    session.imageUrl!,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _ThumbnailPlaceholder(),
                  )
                : _ThumbnailPlaceholder(),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fmt.format(session.timestamp),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppColors.fog,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _MiniStat(
                        color: _emerald,
                        label: '${compost.toStringAsFixed(0)}%',
                        icon: Icons.eco_rounded,
                      ),
                      const SizedBox(width: 10),
                      _MiniStat(
                        color: const Color(0xFFEF4444),
                        label: '${nonCompost.toStringAsFixed(0)}%',
                        icon: Icons.do_not_disturb_on_outlined,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Mini progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Stack(
                      children: [
                        Container(height: 5, color: const Color(0xFFFEE2E2)),
                        FractionallySizedBox(
                          widthFactor: compost / 100,
                          child: Container(
                            height: 5,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [_emeraldDark, _emerald],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    )
        .animate(delay: Duration(milliseconds: 60 * index))
        .fadeIn(duration: 300.ms)
        .slideX(begin: -0.05, end: 0);
  }
}

class _ThumbnailPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      color: _emeraldLight,
      child: const Icon(Icons.eco_rounded, color: _emeraldDark, size: 28),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final Color color;
  final String label;
  final IconData icon;
  const _MiniStat({
    required this.color,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 13),
        const SizedBox(width: 3),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
