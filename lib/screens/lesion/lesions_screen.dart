import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../models/lesion.dart';
import '../../widgets/risk_badge.dart';
import '../../routing/app_router.dart';

class LesionsScreen extends StatefulWidget {
  const LesionsScreen({super.key});

  @override
  State<LesionsScreen> createState() => _LesionsScreenState();
}

class _LesionsScreenState extends State<LesionsScreen> {
  @override
  Widget build(BuildContext context) {
    final lesions = LesionStore.lesions;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Lesions', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: lesions.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
              itemCount: lesions.length,
              itemBuilder: (context, index) => _buildLesionCard(lesions[index]),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.camera).then((_) => setState(() {})),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        child: const Icon(Icons.add_rounded, size: 30),
      ),
    );
  }

  Widget _buildLesionCard(Lesion lesion) {
    final df = DateFormat('MMM d, yyyy');
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.lesionDetail,
        arguments: {'lesion': lesion},
      ).then((_) => setState(() {})),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Thumbnail
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                image: lesion.imagePath != null && File(lesion.imagePath!).existsSync()
                    ? DecorationImage(
                        image: FileImage(File(lesion.imagePath!)),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: (lesion.imagePath == null || !File(lesion.imagePath!).existsSync())
                  ? const Icon(Icons.image_search_rounded, color: AppColors.textMuted, size: 32)
                  : null,
            ),
            const SizedBox(width: 16),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesion.name,
                    style: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold, fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.textMuted),
                      const SizedBox(width: 6),
                      Text(df.format(lesion.lastScan), style: AppTextStyles.small),
                    ],
                  ),
                  const SizedBox(height: 8),
                  RiskBadge(risk: lesion.latestRisk),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_rounded, size: 80, color: AppColors.textMuted.withOpacity(0.3)),
            const SizedBox(height: 24),
            Text('No lesions found', style: AppTextStyles.h2.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            Text(
              'Your tracked skin lesions will appear here after your first scan.',
              textAlign: TextAlign.center,
              style: AppTextStyles.caption,
            ),
          ],
        ),
      ),
    );
  }
}
