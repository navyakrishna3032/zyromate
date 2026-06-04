import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:zyromate/core/constants/app_constants.dart';
import 'package:zyromate/core/utils/validators.dart';
import 'package:zyromate/presentation/providers/auth_provider.dart';
import 'package:zyromate/presentation/providers/leave_provider.dart';
import 'package:zyromate/presentation/screens/leave/leave_list_screen.dart';
import 'package:zyromate/presentation/widgets/common_widgets.dart';
import 'package:zyromate/presentation/widgets/responsive_screen.dart';


class ApplyLeaveScreen extends StatefulWidget {
  const ApplyLeaveScreen({super.key});

  @override
  State<ApplyLeaveScreen> createState() => _ApplyLeaveScreenState();
}

class _ApplyLeaveScreenState extends State<ApplyLeaveScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fromController = TextEditingController();
  final _toController = TextEditingController();
  final _reasonController = TextEditingController();

  String _leaveMode = 'full_day';
  String? _leaveType;

  final List<String> _leaveTypes = [
    'Casual',
    'Sick',
    'Earned',
    'Unpaid',
    'Maternity',
    'Other',
  ];

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(
    TextEditingController controller, {
    DateTime? firstDate,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: firstDate ?? DateTime.now(),
      firstDate: firstDate ?? DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      controller.text = DateFormat('dd/MM/yyyy').format(picked);
    }
  }

  Future<void> _handleApply() async {
    if (!_formKey.currentState!.validate()) return;
    if (_leaveType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a leave type'),
          backgroundColor: AppColors.rejected,
        ),
      );
      return;
    }

    final userId =
        context.read<AuthProvider>().currentUser?.id.toString() ?? '';
    debugPrint('Applying leave for userId: $userId');

    final leaveProvider = context.read<LeaveProvider>();

   
   String _convertDate(String ddmmyyyy) {
  try {
    final parts = ddmmyyyy.split('/');
    return '${parts[2]}-${parts[1]}-${parts[0]}';
  } catch (_) {
    return ddmmyyyy;
  }
}

    final success = await leaveProvider.applyLeave(
      leaveMode: _leaveMode,
      leaveType: _leaveType!,
      startDate: _convertDate(_fromController.text),
      endDate: _convertDate(_toController.text),
      reason: _reasonController.text.trim(),
      userId: userId,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Leave applied successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
      _formKey.currentState!.reset();
      _fromController.clear();
      _toController.clear();
      _reasonController.clear();
      setState(() => _leaveType = null);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(leaveProvider.errorMessage ?? 'Failed to apply leave'),
          backgroundColor: AppColors.rejected,
        ),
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
      body: Consumer<LeaveProvider>(
        builder: (context, leaveProvider, _) {
          return LoadingOverlay(
            isLoading: leaveProvider.isLoading,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Apply Leave', style: AppTextStyles.heading1),
                  const SizedBox(height: 20),
                  _buildToggle(),
                  const SizedBox(height: 20),
                  // Form
                  AppCard(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // From date
                          Text('From', style: AppTextStyles.label),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _fromController,
                            readOnly: true,
                            validator: Validators.date,
                            onTap: () => _pickDate(_fromController),
                            decoration: _dateDecoration('DD/MM/YYYY'),
                          ),
                          const SizedBox(height: 16),
                          // To date
                          Text('To', style: AppTextStyles.label),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _toController,
                            readOnly: true,
                            validator: Validators.date,
                            onTap: () => _pickDate(_toController),
                            decoration: _dateDecoration('DD/MM/YYYY'),
                          ),
                          const SizedBox(height: 16),
                          // Reason
                          Text('Reason', style: AppTextStyles.label),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _reasonController,
                            maxLines: 4,
                            validator: (v) => Validators.required(v, 'Reason'),
                            decoration: InputDecoration(
                              hintText: 'Enter Leave reason',
                              hintStyle: AppTextStyles.hint,
                              filled: true,
                              fillColor: AppColors.white,
                              contentPadding: const EdgeInsets.all(
                                AppDimensions.paddingM,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusM,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusM,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusM,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                   
                          Text('Leave Type', style: AppTextStyles.label),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            value: _leaveType,
                            hint: const Text(
                              'Select your Leave type',
                              style: AppTextStyles.hint,
                            ),
                            onChanged: (val) =>
                                setState(() => _leaveType = val),
                            items: _leaveTypes
                                .map(
                                  (t) => DropdownMenuItem(
                                    value: t,
                                    child: Text(t),
                                  ),
                                )
                                .toList(),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppColors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: AppDimensions.paddingM,
                                vertical: AppDimensions.paddingM,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusM,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusM,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingM),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(label: 'Apply', onPressed: _handleApply),
              const SizedBox(height: 12),
              AppButton(
                label: 'Leave List',
                isOutlined: true,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LeaveListScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
      child: Row(
        children: [
          _toggleItem('Full Day', 'full_day'),
          _toggleItem('Half Day', 'half_day'),
        ],
      ),
    );
  }

  Widget _toggleItem(String label, String value) {
    final isSelected = _leaveMode == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _leaveMode = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
                    colors: [Color(0xFF042222), Color(0xFF03624C)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            color: isSelected ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _dateDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.hint,
      filled: true,
      fillColor: AppColors.white,
      suffixIcon: const Icon(
        Icons.calendar_month_outlined,
        color: AppColors.textSecondary,
        size: 20,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingM,
        vertical: AppDimensions.paddingM,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}
