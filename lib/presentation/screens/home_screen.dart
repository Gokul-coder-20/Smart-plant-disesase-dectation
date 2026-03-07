import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../providers/disease_provider.dart';
import '../widgets/disease_card.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/offline_badge.dart';
import 'detection_result_screen.dart';

/// Home screen with hero header, capture/upload actions, and recent scans.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final diseaseState = ref.watch(diseaseProvider);
    final history = ref.watch(scanHistoryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Navigate to result when detection completes.
    ref.listen<DiseaseDetectionState>(diseaseProvider, (prev, next) {
      if (next.result != null && prev?.result != next.result) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DetectionResultScreen(result: next.result!),
          ),
        );
        // Reload history.
        ref.read(scanHistoryProvider.notifier).loadHistory();
      }
    });

    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            // ── Hero Header ──
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 16,
                  left: 24,
                  right: 24,
                  bottom: 24,
                ),
                decoration: BoxDecoration(
                  gradient: isDark
                      ? AppColors.darkGradient
                      : AppColors.headerGradient,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '🌿 Smart Plant',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Disease Detection',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: Colors.white70,
                                  ),
                            ),
                          ],
                        ),
                        const OfflineBadge(),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Take a photo of your plant leaf to detect diseases instantly using AI.',
                      style: TextStyle(
                        color: Colors.white.withAlpha(200),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Action Buttons ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Expanded(
                      child: _ActionButton(
                        icon: Icons.camera_alt_rounded,
                        label: 'Capture',
                        subtitle: 'Use Camera',
                        gradient: AppColors.primaryGradient,
                        onTap: () =>
                            ref.read(diseaseProvider.notifier).captureImage(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _ActionButton(
                        icon: Icons.photo_library_rounded,
                        label: 'Upload',
                        subtitle: 'From Gallery',
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00897B), Color(0xFF4DB6AC)],
                        ),
                        onTap: () =>
                            ref.read(diseaseProvider.notifier).uploadImage(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Recent Scans ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Scans',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (history.isNotEmpty)
                      TextButton(
                        onPressed: () {},
                        child: Text(
                          'View All',
                          style: TextStyle(color: AppColors.primaryGreen),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            if (history.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(
                        Icons.eco_outlined,
                        size: 64,
                        color: AppColors.primaryGreen.withAlpha(80),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No scans yet',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Capture or upload a plant leaf image\nto start detecting diseases',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index >= 5) return null; // Show max 5 recent.
                      final result = history[index];
                      return DiseaseCard(
                        result: result,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  DetectionResultScreen(result: result),
                            ),
                          );
                        },
                      );
                    },
                    childCount: history.length.clamp(0, 5),
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),

        // ── Loading Overlay ──
        if (diseaseState.isLoading)
          const Positioned.fill(child: LoadingOverlay()),

        // ── Error Snackbar ──
        if (diseaseState.error != null)
          Positioned(
            bottom: 100,
            left: 24,
            right: 24,
            child: Material(
              borderRadius: BorderRadius.circular(12),
              elevation: 4,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        diseaseState.error!,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () =>
                          ref.read(diseaseProvider.notifier).clearResult(),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Gradient gradient;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryGreen.withAlpha(60),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 36),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withAlpha(200),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
