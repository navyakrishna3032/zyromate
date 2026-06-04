import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:zyromate/core/constants/app_constants.dart';
import 'package:zyromate/presentation/providers/attendance_provider.dart';
import 'package:zyromate/presentation/providers/auth_provider.dart';
import 'package:zyromate/presentation/screens/leave/apply_leave_screen.dart';
import 'package:zyromate/presentation/screens/route/route_list_screen.dart';
import 'package:zyromate/presentation/widgets/common_widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zyromate/presentation/widgets/responsive_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AttendanceProvider>().fetchStatus();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleMarkAttendance(
    AttendanceProvider attendanceProvider,
    String statusCode,
  ) async {
    final success = await attendanceProvider.markAttendance(
      attendanceStatus: statusCode,
    );
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            statusCode == '1'
                ? 'Marked In successfully!'
                : 'Marked Out successfully!',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            attendanceProvider.errorMessage ?? 'Failed to mark attendance',
          ),
          backgroundColor: AppColors.rejected,
        ),
      );
    }
  }

  Future<void> _handleLogout(BuildContext context, AuthProvider authProvider) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Logout',
              style: TextStyle(color: AppColors.rejected),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await authProvider.logout();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/login',
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScreen(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: IconButton(
                  icon: const Icon(
                    Icons.logout,
                    color: AppColors.textPrimary,
                  ),
                  tooltip: 'Logout',
                  onPressed: () => _handleLogout(context, authProvider),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer2<AuthProvider, AttendanceProvider>(
        builder: (context, authProvider, attendanceProvider, _) {
          final user = authProvider.currentUser;
          final status = attendanceProvider.status;

          return LoadingOverlay(
            isLoading: attendanceProvider.isLoading,
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingM,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),

                  Center(
                    child: _buildProfileHeader(
                      user?.fullName ?? 'User',
                      user?.role ?? 'Field Staff',
                      user?.location ?? '',
                    ),
                  ),
                  const SizedBox(height: 24),

                  
                  _buildAttendanceBanner(attendanceProvider, status),
                  const SizedBox(height: 20),

                
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionCard(
                          iconWidget: SvgPicture.asset(
                            'assets/icons/route.svg',
                            width: 24,
                            height: 24,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.map_outlined,
                              color: Color(0xFF042222),
                              size: 24,
                            ),
                          ),
                          label: 'Route',
                          isDark: true,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RouteListScreen(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildActionCard(
                          iconWidget: SvgPicture.asset(
                            'assets/icons/calender.svg',
                            width: 24,
                            height: 24,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.calendar_month_outlined,
                              color: AppColors.white,
                              size: 24,
                            ),
                          ),
                          label: 'Apply Leave',
                          isDark: false,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ApplyLeaveScreen(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                 
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Recent Activity', style: AppTextStyles.heading3),
                      TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const RouteListScreen(),
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Row(
                          children: [
                            Text(
                              'View All',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 14,
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  _buildRecentActivity(attendanceProvider),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }


  Widget _buildProfileHeader(String name, String role, String location) {
    return Column(
      children: [
        _PersonAvatar(),
        const SizedBox(height: 12),
        Text('Hi $name', style: AppTextStyles.heading2),
        const SizedBox(height: 4),
        Text(role, style: AppTextStyles.bodySmall),
        if (location.isNotEmpty) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                'assets/icons/location.svg',
                width: 14,
                height: 14,
                color: AppColors.textSecondary,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 2),
              Text(location, style: AppTextStyles.bodySmall),
            ],
          ),
        ],
      ],
    );
  }


  Widget _buildAttendanceBanner(AttendanceProvider provider, dynamic status) {
    final isMarkedIn = status?.isMarkedIn ?? false;
    final isMarkedOut = status?.isMarkedOut ?? false;

    if (!isMarkedIn && !isMarkedOut) {
      return _AttendanceBannerWidget(
        title: 'Start Your Day!',
        subtitle: 'Your shift start at 9:30',
        buttonLabel: 'Mark In',
        iconWidget: SvgPicture.asset(
          'assets/icons/markin.svg',
          width: 18,
          height: 18,
          color: Colors.black,
          errorBuilder: (_, __, ___) =>
              Icon(Icons.login, color: AppColors.primary, size: 18),
        ),
        onTap: () => _handleMarkAttendance(provider, '1'),
      );
    } else if (isMarkedIn && !isMarkedOut) {
      return _AttendanceBannerWidget(
        title: 'Your work started',
        subtitle: status?.markInTime != null
            ? 'Checked In at ${status.markInTime}'
            : 'Already checked in',
        buttonLabel: 'Mark Out',
        iconWidget: Image.asset(
          'assets/icons/markout.png',
          width: 18,
          height: 18,
          color: AppColors.primary,
          errorBuilder: (_, __, ___) =>
              Icon(Icons.logout, color: AppColors.primary, size: 18),
        ),
        onTap: () => _handleMarkAttendance(provider, '2'),
      );
    } else {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppDimensions.paddingM),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Day Completed',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Started at ${status?.markInTime ?? '9:30'}  •  Ended at ${status?.markOutTime ?? '5:30'}',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      );
    }
  }


  Widget _buildActionCard({
    required Widget iconWidget,
    required String label,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        decoration: BoxDecoration(
          gradient: isDark
              ? const LinearGradient(
                  colors: [Color(0xFF042222), Color(0xFF03624C)],
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                )
              : null,
          color: isDark ? null : Colors.white,
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? Colors.white : const Color(0xFF042222),
                borderRadius: BorderRadius.circular(100),
              ),
              child: iconWidget,
            ),
            const SizedBox(height: 20),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity(AttendanceProvider provider) {
    final routes = provider.routeList;

    final items = routes.isNotEmpty
        ? routes
              .take(6)
              .map(
                (r) => _ActivityItem(
                  date: r.date,
                  inTime: r.markInTime ?? '--',
                  outTime: r.markOutTime ?? '--',
                ),
              )
              .toList()
        : const [
            _ActivityItem(date: '23 Aug 2026', inTime: '9:30', outTime: '6:30'),
            _ActivityItem(date: '22 Aug 2026', inTime: '9:30', outTime: '6:30'),
            _ActivityItem(date: '21 Aug 2026', inTime: '9:30', outTime: '6:30'),
            _ActivityItem(date: '20 Aug 2026', inTime: '9:30', outTime: '6:30'),
            _ActivityItem(date: '19 Aug 2026', inTime: '9:30', outTime: '6:30'),
          ];

    const double cardHeight = 72.0;
    const double peekHeight = 16.0;

    return AnimatedBuilder(
      animation: _scrollController,
      builder: (context, child) {
        return SizedBox(
          height: cardHeight * 3 + peekHeight * (items.length - 3).clamp(0, 99),
          child: Stack(
            children: List.generate(items.length, (index) {
              double scrollOffset = 0;
              if (_scrollController.hasClients) {
                scrollOffset = _scrollController.offset;
              }

              double top;
              if (index < 3) {
                double cardTop = index * (cardHeight + 10);
                double stickyTop = index * peekHeight;
                top = (cardTop - scrollOffset).clamp(
                  stickyTop.toDouble(),
                  cardTop,
                );
              } else {
                top = (3 * (cardHeight + 10)) + ((index - 3) * peekHeight);
              }

              return Positioned(
                top: top,
                left: 0,
                right: 0,
                child: items[index],
              );
            }),
          ),
        );
      },
    );
  }
}



class _PersonAvatar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SvgPicture.asset(
        'assets/icons/profile.svg',
        width: 72,
        height: 72,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            Icon(Icons.person, size: 40, color: AppColors.primary),
      ),
    );
  }
}


class _ActivityItem extends StatelessWidget {
  final String date;
  final String inTime;
  final String outTime;

  const _ActivityItem({
    required this.date,
    required this.inTime,
    required this.outTime,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingM,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withOpacity(0.08),
            ),
            child: ClipOval(
              child: SvgPicture.asset(
                'assets/icons/person.svg',
                width: 36,
                height: 36,
                fit: BoxFit.cover,
                placeholderBuilder: (context) =>
                    Icon(Icons.person, size: 20, color: AppColors.primary),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Marked in at $inTime  |  Marked out at $outTime',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}



class _AttendanceBannerWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonLabel;
  final Widget iconWidget;
  final VoidCallback onTap;

  const _AttendanceBannerWidget({
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.iconWidget,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(
        left: AppDimensions.paddingL,
        right: AppDimensions.paddingM,
        top: AppDimensions.paddingM,
        bottom: AppDimensions.paddingM,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF042222), Color(0xFF03624C)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  iconWidget,
                  const SizedBox(width: 8),
                  Text(
                    buttonLabel,
                    style: GoogleFonts.inter(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}