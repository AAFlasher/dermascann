import 'package:flutter/material.dart';
import '../screens/auth/auth_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/camera/camera_screen.dart';
import '../screens/analysis/analysis_result_screen.dart';
import '../screens/lesion/lesion_detail_screen.dart';
import '../screens/profile/profile_page.dart';
import '../screens/profile/edit_profile_page.dart';
import '../screens/profile/education_detail_page.dart';
import '../screens/lesion/lesions_screen.dart';
import '../screens/share/share_report_screen.dart';
import '../services/ai_service.dart';
import '../models/lesion.dart';

class AppRoutes {
  static const String auth = '/auth';
  static const String home = '/';
  static const String camera = '/camera';
  static const String analysisResult = '/analysis-result';
  static const String lesionDetail = '/lesion-detail';
  static const String shareReport = '/share-report';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String educationDetail = '/education-detail';
  static const String lesions = '/lesions';
}

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.auth:
        return _fadeRoute(const AuthScreen(), settings);

      case AppRoutes.home:
        return _fadeRoute(const HomeScreen(), settings);

      case AppRoutes.camera:
        return _slideRoute(const CameraScreen(), settings);

      case AppRoutes.analysisResult:
        final args = settings.arguments as Map<String, dynamic>?;
        final result = args?['result'] as AnalysisResult?;
        final imagePath = args?['imagePath'] as String?;
        return _slideRoute(
          AnalysisResultScreen(result: result, imagePath: imagePath),
          settings,
        );

      case AppRoutes.lesionDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        final lesion = args?['lesion'] as Lesion?;
        final result = args?['result'] as AnalysisResult?;
        return _slideRoute(
          LesionDetailScreen(lesion: lesion, fromResult: result),
          settings,
        );

      case AppRoutes.shareReport:
        final args = settings.arguments as Map<String, dynamic>?;
        final result = args?['result'] as AnalysisResult?;
        final imagePath = args?['imagePath'] as String?;
        return _slideRoute(
          ShareReportScreen(result: result, imagePath: imagePath),
          settings,
        );

      case AppRoutes.profile:
        return _slideRoute(const ProfilePage(), settings);

      case AppRoutes.editProfile:
        final args = settings.arguments as Map<String, dynamic>?;
        return _slideRoute(
          EditProfilePage(
            initialName: args?['name'] ?? '',
            initialEmail: args?['email'] ?? '',
            initialImagePath: args?['imagePath'],
          ),
          settings,
        );

      case AppRoutes.educationDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        return _slideRoute(
          EducationDetailPage(
            title: args?['title'] ?? '',
            description: args?['description'] ?? '',
            fullContent: args?['fullContent'] ?? '',
            icon: args?['icon'] ?? Icons.info,
            color: args?['color'] ?? Colors.blue,
          ),
          settings,
        );

      case AppRoutes.lesions:
        return _fadeRoute(const LesionsScreen(), settings);

      default:
        return _fadeRoute(const AuthScreen(), settings);
    }
  }

  static PageRoute _fadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder:
          (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  static PageRoute _slideRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final tween = Tween<Offset>(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
      transitionDuration: const Duration(milliseconds: 350),
    );
  }
}
