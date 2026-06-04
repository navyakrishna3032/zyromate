import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Primary brand colors from design
  static const Color primary = Color(0xFF0D4A3A);
  static const Color primaryDark = Color(0xFF0A3A2D);
  static const Color primaryLight = Color(0xFF1A6B54);
  static const Color background = Color(0xFFF1F7F7);
  static const Color white = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFF9CA3AF);
  static const Color border = Color(0xFFE5E7EB);
  static const Color success = Color(0xFF22C55E);
  static const Color pending = Color(0xFFF59E0B);
  static const Color rejected = Color(0xFFEF4444);
  static const Color inputBackground = Color(0xFFF9FAFB);
  static const Color divider = Color(0xFFE5E7EB);

  AppColors._();
}

class AppTextStyles {
  static  TextStyle heading1 = GoogleFonts.inter(
    fontSize: 25,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static  TextStyle heading2 = GoogleFonts.inter(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle heading3 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    color: AppColors.textSecondary,
  );

  static const TextStyle label = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle hint = TextStyle(
    fontSize: 14,
    color: AppColors.textHint,
  );

  AppTextStyles._();
}

class AppConstants {
  static const String baseUrl = 'https://test.zyromate.com/api';

  // API Endpoints
  static const String loginEndpoint = '/user-login';
  static const String attendanceStatusEndpoint = '/attendance/status';
  static const String markAttendanceEndpoint = '/attendance/mark';
  static const String applyLeaveEndpoint = '/apply-leave';
  static const String leavesEndpoint = '/leaves';
  static const String routeListEndpoint = '/attendance/route-list';

  // SharedPreferences keys
  static const String keyToken = 'auth_token';
  static const String keyUserId = 'user_id';
  static const String keyUserName = 'user_name';
  static const String keyUserRole = 'user_role';
  static const String keyUserLocation = 'user_location';
  static const String keyIsLoggedIn = 'is_logged_in';

  AppConstants._();
}

class AppDimensions {
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusFull = 100.0;

  AppDimensions._();
}
