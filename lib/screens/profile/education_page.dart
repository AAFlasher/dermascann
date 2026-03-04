import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/app_theme.dart';
import '../../routing/app_router.dart';

class EducationPage extends StatelessWidget {
  const EducationPage({super.key});

  Future<void> _launchURL() async {
    final Uri url = Uri.parse('https://hamzamamdouh298.github.io/DermaScannAI/');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final articles = [
      _Article(
        icon: Icons.local_hospital_rounded,
        color: AppColors.danger,
        title: 'What is Melanoma?',
        description: 'Learn the key characteristics of the most serious skin cancer.',
        fullContent: 'Melanoma is a type of skin cancer that develops when melanocytes (the cells that give the skin its tan or brown color) start to grow out of control. Cancer starts when cells in the body begin to grow out of control. Cells in nearly any part of the body can become cancer, and can then spread to other parts of the body.\n\nKey ABCDE Rule:\n- Asymmetry\n- Border irregularity\n- Color variation\n- Diameter > 6mm\n- Evolving size or shape',
      ),
      _Article(
        icon: Icons.wb_sunny_rounded,
        color: AppColors.warning,
        title: 'Prevention Tips',
        description: 'Practical steps to reduce UV exposure and stay safe.',
        fullContent: '1. Use broad-spectrum sunscreen (SPF 30 or higher) daily.\n2. Seek shade, especially between 10 AM and 4 PM.\n3. Wear protective clothing, including broad-brimmed hats and UV-blocking sunglasses.\n4. Avoid tanning beds.\n5. Perform monthly skin self-exams to detect changes early.',
      ),
      _Article(
        icon: Icons.medical_services_rounded,
        color: AppColors.secondary,
        title: 'When to Visit a Doctor?',
        description: 'Identify warning signs that require expert consultation.',
        fullContent: 'You should see a dermatologist if you notice:\n- A new spot on your skin.\n- A spot that looks different from others.\n- A sore that doesn\'t heal.\n- Redness or new swelling beyond the border of a mole.\n- Itching, tenderness, or pain in a specific area.\n- Scaliness, oozing, or bleeding.',
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Learning Center', style: AppTextStyles.h2),
              const Text('Expand your knowledge on skin health.', style: TextStyle(color: AppColors.textSecondary)),
            ],
          ),
        ),
        ...articles.map((a) => _articleCard(context, a)).toList(),
        const SizedBox(height: 20),
        Card(
          elevation: 0,
          color: AppColors.primary.withOpacity(0.05),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: AppColors.primary.withOpacity(0.2))),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(Icons.language_rounded, size: 40, color: AppColors.primary),
                const SizedBox(height: 12),
                const Text(
                  'Explore More Online',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Access our full interactive educational platform with videos and expert guides.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _launchURL,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('Open Full Educational Website'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _articleCard(BuildContext context, _Article article) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.educationDetail,
        arguments: {
          'title': article.title,
          'description': article.description,
          'fullContent': article.fullContent,
          'icon': article.icon,
          'color': article.color,
        },
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: article.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(article.icon, color: article.color, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(article.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(article.description, style: AppTextStyles.small, maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _Article {
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final String fullContent;
  _Article({required this.icon, required this.color, required this.title, required this.description, required this.fullContent});
}
