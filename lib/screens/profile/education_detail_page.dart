import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class EducationDetailPage extends StatelessWidget {
  final String title;
  final String description;
  final String fullContent;
  final IconData icon;
  final Color color;
  final String? imageUrl;

  const EducationDetailPage({
    super.key,
    required this.title,
    required this.description,
    required this.fullContent,
    required this.icon,
    required this.color,
    this.imageUrl,
  });

  Future<void> _launchURL() async {
    final Uri url = Uri.parse('https://hamzamamdouh298.github.io/DermaScannAI/');
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: color,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [color, color.withOpacity(0.7)],
                  ),
                ),
                child: Center(
                  child: Icon(icon, size: 80, color: Colors.white.withOpacity(0.5)),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: color.withOpacity(0.3)),
                    ),
                    child: Text(
                      description,
                      style: AppTextStyles.body.copyWith(
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'In-Depth Analysis',
                    style: AppTextStyles.h2.copyWith(color: color),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    fullContent,
                    style: AppTextStyles.body.copyWith(height: 1.6),
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton.icon(
                    onPressed: _launchURL,
                    icon: const Icon(Icons.language_rounded),
                    label: const Text('Learn More on Website'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
