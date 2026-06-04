import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:zyromate/core/constants/app_constants.dart';
import 'package:zyromate/data/models/leave_model.dart';
import 'package:zyromate/presentation/providers/auth_provider.dart';
import 'package:zyromate/presentation/providers/leave_provider.dart';
import 'package:zyromate/presentation/widgets/common_widgets.dart';
import 'package:zyromate/presentation/widgets/responsive_screen.dart';


class LeaveListScreen extends StatefulWidget {
  const LeaveListScreen({super.key});

  @override
  State<LeaveListScreen> createState() => _LeaveListScreenState();
}

class _LeaveListScreenState extends State<LeaveListScreen> {
  final List<String> _filters = ['All', 'Pending', 'Approved', 'Reject'];
  String _activeFilter = 'All';
  late String _selectedMonth;

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateFormat('M').format(DateTime.now());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchLeaves();
    });
  }

  void _fetchLeaves({String? month}) {
  final userId =
      context.read<AuthProvider>().currentUser?.id.toString() ?? '';
  final effectiveMonth = month ?? _selectedMonth;
  debugPrint('=== FETCH LEAVES MONTH: $effectiveMonth ===');
  context.read<LeaveProvider>().fetchLeaves(
    employeeId: userId,
    filter: _activeFilter.toLowerCase() == 'reject'
        ? 'rejected'
        : _activeFilter.toLowerCase(),
    month: effectiveMonth,
  );
}

  Future<void> _showMonthPicker() async {
  final now = DateTime.now();

  await showDialog(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        title: const Text('Select Month'),
        content: SizedBox(
          height: 280,
          width: 300,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 2,
            ),
            itemCount: 12,
            itemBuilder: (c, i) {
              final month = DateTime(now.year, i + 1);
              final isSelected = int.parse(_selectedMonth) == i + 1;
              return GestureDetector(
                onTap: () {
  final selectedM = (i + 1).toString();
  Navigator.of(ctx).pop();
  setState(() {
    _selectedMonth = selectedM;
  });
  _fetchLeaves(month: selectedM);
},
                child: Container(
                  margin: const EdgeInsets.all(4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    DateFormat('MMM').format(month),
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    return ResponsiveScreen(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppDimensions.paddingM),
            child: const ProfileAvatar(size: 38),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingM,
            ),
            child: Text('Leave List', style: AppTextStyles.heading1),
          ),
          const SizedBox(height: 16),
          // Filter tabs
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingM,
            ),
            child: _buildFilterRow(),
          ),
          const SizedBox(height: 12),
          // Month + count row
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingM,
            ),
            child: Consumer<LeaveProvider>(
              builder: (ctx, leaveProvider, _) {
                return Row(
                  children: [
                    _buildChip(
                      DateFormat('MMMM').format(
                        DateTime(
                          DateTime.now().year,
                          int.parse(_selectedMonth),
                        ),
                      ),
                      onTap: _showMonthPicker,
                      trailing: const Icon(
                        Icons.keyboard_arrow_down,
                        size: 18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _buildChip(
                      'Your Leave  ${leaveProvider.leaves.length.toString().padLeft(2, '0')}',
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          // Leave items
          Expanded(
            child: Consumer<LeaveProvider>(
              builder: (ctx, leaveProvider, _) {
                if (leaveProvider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (leaveProvider.leaves.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.event_busy,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No leaves found',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingM,
                  ),
                  itemCount: leaveProvider.leaves.length,
                  itemBuilder: (ctx, i) {
                    return _buildLeaveCard(leaveProvider.leaves[i]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
      child: Row(
        children: _filters.map((f) {
          final isActive = _activeFilter == f;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _activeFilter = f);
                _fetchLeaves();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  gradient: isActive
                      ? const LinearGradient(
                          colors: [Color(0xFF042222), Color(0xFF03624C)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        )
                      : null,
                  color: isActive ? null : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                ),
                alignment: Alignment.center,
                child: Text(
                  f,
                  style: TextStyle(
                    color: isActive ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildChip(String label, {VoidCallback? onTap, Widget? trailing}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 4), trailing],
          ],
        ),
      ),
    );
  }

  Widget _buildLeaveCard(LeaveModel leave) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(leave.displayMode, style: AppTextStyles.bodySmall),
              if (leave.status.toLowerCase() == 'pending')
                GestureDetector(
                  onTap: () {
                    // delete action - just show snackbar for now
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Delete not available')),
                    );
                  },
                  child: const Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _formatDisplayDate(leave.startDate),
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            leave.leaveType,
            style: const TextStyle(
              color: Color(0xFFF59E0B),
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          // Status stepper
          _buildStatusStepper(leave.status),
        ],
      ),
    );
  }

  String _formatDisplayDate(String dateStr) {
    try {
      final dt = DateTime.parse(dateStr);
      return DateFormat('EEE, MMM dd, yyyy').format(dt);
    } catch (_) {
      return dateStr;
    }
  }

  Widget _buildStatusStepper(String status) {
    final statusLower = status.toLowerCase();
    return Row(
      children: [
        _stepIcon(true),
        const SizedBox(width: 4),
        const Text('Create', style: AppTextStyles.bodySmall),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: SizedBox(
            width: 20,
            child: Divider(color: AppColors.border, thickness: 1),
          ),
        ),
        _stepIcon(true),
        const SizedBox(width: 4),
        const Text('Review', style: AppTextStyles.bodySmall),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: SizedBox(
            width: 20,
            child: Divider(color: AppColors.border, thickness: 1),
          ),
        ),
        _finalStepIcon(statusLower),
        const SizedBox(width: 4),
        Text(
          statusLower == 'approved'
              ? 'Approved'
              : statusLower == 'rejected'
              ? 'Rejected'
              : 'Pending',
          style: TextStyle(
            fontSize: 12,
            color: statusLower == 'approved'
                ? AppColors.success
                : statusLower == 'rejected'
                ? AppColors.rejected
                : AppColors.pending,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _stepIcon(bool done) {
    return Icon(
      done ? Icons.check_circle : Icons.circle_outlined,
      size: 18,
      color: done ? AppColors.success : AppColors.border,
    );
  }

  Widget _finalStepIcon(String status) {
    if (status == 'approved') {
      return const Icon(Icons.check_circle, size: 18, color: AppColors.success);
    } else if (status == 'rejected') {
      return const Icon(Icons.cancel, size: 18, color: AppColors.rejected);
    } else {
      return const Icon(Icons.pending, size: 18, color: AppColors.pending);
    }
  }
}
