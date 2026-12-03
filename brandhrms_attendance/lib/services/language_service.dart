import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage {
  german('de', 'German', 'Deutsch', '🇩🇪'),
  belarusian('be', 'Belarusian', 'Беларуская', '🇧🇾'),
  english('en', 'English', 'English', '🇬🇧');

  final String code;
  final String name;
  final String nativeName;
  final String flag;

  const AppLanguage(this.code, this.name, this.nativeName, this.flag);

  static AppLanguage fromCode(String? code) {
    switch (code) {
      case 'de':
        return AppLanguage.german;
      case 'be':
        return AppLanguage.belarusian;
      case 'en':
      default:
        return AppLanguage.english;
    }
  }
}

class LanguageService extends ChangeNotifier {
  static final LanguageService instance = LanguageService._internal();
  LanguageService._internal();

  static const String _prefLanguageKey = 'app_language';

  AppLanguage _currentLanguage = AppLanguage.english;
  AppLanguage get currentLanguage => _currentLanguage;
  String get currentCode => _currentLanguage.code;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_prefLanguageKey);
      if (code != null) {
        _currentLanguage = AppLanguage.fromCode(code);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (_currentLanguage == language) return;
    _currentLanguage = language;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefLanguageKey, language.code);
    } catch (_) {}
  }

  static void showLanguagePickerModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (ctx) {
        final primaryColor = Theme.of(context).colorScheme.primary;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    tr('choose_language'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                    splashRadius: 20,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                tr('choose_language_desc'),
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 18),
              ...AppLanguage.values.map((lang) {
                final isSelected = LanguageService.instance.currentLanguage == lang;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? primaryColor.withValues(alpha: 0.08)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? primaryColor : const Color(0xFFE2E8F0),
                      width: isSelected ? 1.8 : 1,
                    ),
                  ),
                  child: InkWell(
                    onTap: () async {
                      await LanguageService.instance.setLanguage(lang);
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(tr('language_updated')),
                            backgroundColor: primaryColor,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        );
                      }
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Text(
                            lang.flag,
                            style: const TextStyle(fontSize: 26),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  lang.name,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                    color: const Color(0xFF1E293B),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  lang.nativeName,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isSelected ? primaryColor : const Color(0xFF64748B),
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: primaryColor,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.check, size: 16, color: Colors.white),
                            )
                          else
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  static String tr(String key) {
    final lang = instance._currentLanguage;
    final dict = _translations[lang] ?? _translations[AppLanguage.english]!;
    final direct = dict[key] ?? _translations[AppLanguage.english]?[key];
    if (direct != null) return direct;
    final normalized = key.toLowerCase().replaceAll('-', '_').replaceAll(' ', '_');
    return dict[normalized] ?? _translations[AppLanguage.english]?[normalized] ?? key;
  }

  /// Formats time according to the current locale.
  /// German (`de`) and Belarusian (`be`) use standard 24-hour time (e.g., 09:30, 18:15).
  /// English (`en`) uses 12-hour AM/PM time (e.g., 9:30 AM, 6:15 PM).
  static String formatTime(DateTime dt) {
    final local = dt.toLocal();
    final hour = local.hour;
    final minute = local.minute.toString().padLeft(2, '0');
    final code = instance.currentCode;

    if (code == 'de' || code == 'be') {
      final hourStr = hour.toString().padLeft(2, '0');
      return '$hourStr:$minute';
    }

    final period = hour >= 12 ? 'PM' : 'AM';
    final formattedHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$formattedHour:$minute $period';
  }

  /// Formats decimal numbers according to regional conventions.
  /// German (`de`) and Belarusian (`be`) use a comma as the decimal separator (e.g., 8,5 or 12).
  /// English (`en`) uses a dot (e.g., 8.5 or 12).
  static String formatDecimal(num value, {int fractionDigits = 1}) {
    final isWhole = value.truncateToDouble() == value.toDouble();
    final str = isWhole ? value.toInt().toString() : value.toStringAsFixed(fractionDigits);
    final code = instance.currentCode;
    if (code == 'de' || code == 'be') {
      return str.replaceAll('.', ',');
    }
    return str;
  }

  /// Formats a full date according to regional conventions.
  /// German: 24. Oktober 2026
  /// Belarusian: 24 кастрычніка 2026
  /// English: October 24, 2026
  static String formatDate(DateTime dt) {
    final code = instance.currentCode;
    final monthName = tr('month_genitive_${dt.month}');
    if (code == 'de') {
      return '${dt.day}. $monthName ${dt.year}';
    } else if (code == 'be') {
      return '${dt.day} $monthName ${dt.year}';
    }
    return '${tr('month_${dt.month}')} ${dt.day}, ${dt.year}';
  }

  /// Formats date with weekday according to regional conventions.
  /// German: Mittwoch, 24. Oktober 2026
  /// Belarusian: Серада, 24 кастрычніка 2026
  /// English: Wednesday, October 24, 2026
  static String formatDateWithWeekday(DateTime dt) {
    final weekday = tr('weekday_full_${dt.weekday}');
    final code = instance.currentCode;
    final monthName = tr('month_genitive_${dt.month}');
    if (code == 'de') {
      return '$weekday, ${dt.day}. $monthName ${dt.year}';
    } else if (code == 'be') {
      return '$weekday, ${dt.day} $monthName ${dt.year}';
    }
    return '$weekday, ${tr('month_${dt.month}')} ${dt.day}, ${dt.year}';
  }

  /// Formats date and time separated by a dash as required by Ticket Item 3.
  /// Example:
  /// English: October 15, 2026 – 10:00 PM
  /// German: 15. Oktober 2026 – 22:00
  /// Belarusian: 15 кастрычніка 2026 – 22:00
  static String formatDateTimeWithDash(DateTime dt) {
    return '${formatDate(dt)} – ${formatTime(dt)}';
  }

  static String localizeLeaveType(String? nameOrCode) {
    if (nameOrCode == null || nameOrCode.isEmpty) return '';
    final trimmed = nameOrCode.trim();
    final direct = tr(trimmed);
    if (direct != trimmed) return direct;

    final lower = trimmed.toLowerCase();
    if (lower.contains('casual') || trimmed.toUpperCase() == 'CL') {
      return tr('Casual Leave');
    }
    if (lower.contains('sick') || trimmed.toUpperCase() == 'SL') {
      return tr('Sick Leave');
    }
    if (lower.contains('paid') || trimmed.toUpperCase() == 'PL') {
      return tr('Paid Leave');
    }
    return trimmed;
  }

  static String localizeAttendanceStatus(String? status) {
    if (status == null || status.isEmpty) return '';
    final trimmed = status.trim();
    final lowerKey = trimmed.toLowerCase().replaceAll(' ', '_');
    final direct = tr(lowerKey);
    if (direct != lowerKey) return direct;
    final directExact = tr(trimmed);
    if (directExact != trimmed) return directExact;
    return trimmed;
  }

  static String localizeLeaveReason(String? reason) {
    if (reason == null || reason.trim().isEmpty) return '';
    final trimmed = reason.trim();
    final direct = tr(trimmed);
    if (direct != trimmed) return direct;

    final lower = trimmed.toLowerCase();

    // Doctor / Medical / Health
    if (lower.contains('doctor') || lower.contains('dr appointment') || lower.contains('dr.') || lower.contains('arzt')) {
      return tr('reason_doctor_appointment');
    }
    if (lower.contains('medical check') || lower.contains('checkup') || lower.contains('check-up')) {
      return tr('reason_medical_checkup');
    }
    if (lower.contains('medical recovery') || lower.contains('recovery')) {
      return tr('reason_medical_recovery');
    }
    if (lower.contains('medical emergency')) {
      return tr('reason_medical_emergency');
    }
    if (lower.contains('fever') || lower.contains('fieber')) {
      return tr('reason_fever');
    }
    if (lower.contains('headache') || lower.contains('kopfschmerz')) {
      return tr('reason_headache');
    }
    if (lower.contains('sick') || lower.contains('illness') || lower.contains('not feeling well') || lower.contains('unwohl') || lower.contains('krank')) {
      return tr('reason_sick');
    }

    // Personal / Urgent
    if (lower.contains('personal work') || lower.contains('urgent work') || lower.contains('persönlich')) {
      return tr('reason_personal_work');
    }
    if (lower.contains('personal leave') || lower.contains('personal reason')) {
      return tr('reason_personal_leave');
    }

    // Family / Home / Wedding
    if (lower.contains('family function') || lower.contains('family event') || lower.contains('familienfeier')) {
      return tr('reason_family_function');
    }
    if (lower.contains('family emergency') || lower.contains('family issue')) {
      return tr('reason_family_emergency');
    }
    if (lower.contains('home emergency') || lower.contains('house work')) {
      return tr('reason_home_emergency');
    }
    if (lower.contains('wedding') || lower.contains('marriage') || lower.contains('hochzeit')) {
      return tr('reason_wedding');
    }

    // Travel / Vacation
    if (lower.contains('vacation') || lower.contains('holiday') || lower.contains('urlaub')) {
      return tr('reason_vacation');
    }
    if (lower.contains('travel') || lower.contains('out of station') || lower.contains('trip') || lower.contains('reise')) {
      return tr('reason_travel');
    }

    return trimmed;
  }

  static String localizeManagerRemarks(String? remarks) {
    if (remarks == null || remarks.trim().isEmpty) return '';
    final trimmed = remarks.trim();
    final direct = tr(trimmed);
    if (direct != trimmed) return direct;

    final lower = trimmed.toLowerCase();
    if (lower.contains('auto') && lower.contains('approve')) {
      return tr('remark_auto_approved');
    }
    if (lower == 'approved' || lower.contains('approved by manager') || lower.contains('leave approved')) {
      return tr('remark_approved');
    }
    if (lower == 'rejected' || lower.contains('rejected by manager') || lower.contains('leave rejected')) {
      return tr('remark_rejected');
    }
    if (lower.contains('cancellation approved') || lower.contains('cancelled') || lower.contains('storniert')) {
      return tr('remark_cancelled');
    }

    return trimmed;
  }

  static String localizeError(String? errorMsg) {
    if (errorMsg == null || errorMsg.trim().isEmpty) return '';
    final trimmed = errorMsg.trim();
    final direct = tr(trimmed);
    if (direct != trimmed) return direct;

    final lower = trimmed.toLowerCase();

    // GPS Accuracy Threshold
    if (lower.contains('accuracy') && (lower.contains('exceeds') || lower.contains('20') || lower.contains('threshold') || lower.contains('low'))) {
      return tr('err_accuracy_threshold');
    }
    // Outside office radius
    if (lower.contains('outside') && (lower.contains('radius') || lower.contains('office') || lower.contains('boundary'))) {
      return tr('err_outside_radius');
    }
    // Employee on approved leave
    if (lower.contains('approved leave') || lower.contains('leave for today') || lower.contains('employee_on_leave')) {
      return tr('checkin_blocked_on_leave');
    }
    // Active session exists
    if (lower.contains('active attendance session is already open') || lower.contains('active session exists') || lower.contains('already checked in')) {
      return tr('err_active_session_exists');
    }
    // No active session
    if (lower.contains('no active attendance session') || lower.contains('not checked in') || lower.contains('no active session found')) {
      return tr('err_no_active_session');
    }
    // Stale GPS capture
    if (lower.contains('30 seconds') || lower.contains('older than 30') || lower.contains('stale')) {
      return tr('err_stale_gps');
    }
    // Single device login
    if (lower.contains('already logged in on another device') || lower.contains('device_already_logged_in')) {
      return tr('err_device_already_logged_in');
    }
    // Network / Server failure
    if (lower.contains('connect to attendance server') || (lower.contains('failed to connect') && lower.contains('server'))) {
      return tr('err_connect_failed');
    }
    // Generic check-in / check-out failures
    if (lower.contains('check-in') && (lower.contains('fail') || lower.contains('verify'))) {
      return tr('err_checkin_failed');
    }
    if (lower.contains('check-out') && (lower.contains('fail') || lower.contains('verify'))) {
      return tr('err_checkout_failed');
    }

    return trimmed;
  }

  static final Map<AppLanguage, Map<String, String>> _translations = {
    AppLanguage.english: {
      // General & Bottom Nav
      'dashboard': 'Dashboard',
      'attendance': 'Attendance',
      'nav_attendance': 'Attendance',
      'leaves': 'Leaves',
      'menu': 'Menu',
      'more': 'More',
      'details': 'Details',
      'brand_crock_part1': 'BRAND',
      'brand_crock_part2': 'CROCK',
      'brand_crock': 'Brand Crock',
      'brandcrock_office': 'BrandCrock Office',
      'profile': 'Profile',
      'my_profile': 'My Profile',
      'profile_photo': 'Profile Photo',
      'change_profile_photo': 'Change Profile Photo',
      'choose_from_gallery': 'Choose from Gallery',
      'remove_photo': 'Remove Photo',
      'photo_updated': 'Profile photo updated successfully',
      'photo_removed': 'Profile photo removed',
      'logout': 'Logout',
      'change': 'Change',
      'cancel': 'Cancel',
      'back_to_dashboard': 'Back to Dashboard',

      // Profile Screen
      'employee_information': 'Employee Information',
      'employee_id': 'Employee ID',
      'email': 'Email',
      'status': 'Status',
      'active': 'Active',
      'inactive': 'Inactive',
      'role': 'Role',
      'EMPLOYEE': 'Employee',
      'Employee': 'Employee',
      'ADMIN': 'Administrator',
      'HR': 'HR',
      'work_information': 'Work Information',
      'work_address': 'Work Address',
      'assigned_office': 'Assigned Office',
      'geofence_radius': 'Geofence Radius',
      'work_timezone': 'Time Zone',
      'meters': 'meters',
      'app_preferences': 'App Preferences',
      'language_preferences': 'Language Preferences',
      'Language preferences': 'Language Preferences',
      'language': 'Language',
      'language_selection': 'Language Selection',
      'choose_language': 'Select Language',
      'choose_language_desc': 'Choose your preferred language for the application interface',
      'language_updated': 'Language updated successfully',

      // Dashboard
      'welcome_back': 'Welcome back',
      'good_morning': 'Good Morning',
      'good_afternoon': 'Good Afternoon',
      'good_evening': 'Good Evening',
      'check_in': 'Check-in',
      'check_out': 'Check-out',
      'Check-in': 'Check-in',
      'Check-out': 'Check-out',
      'Check In': 'Check-in',
      'Check Out': 'Check-out',
      'checked_in': 'Checked In',
      'checked_out': 'Checked Out',
      'carried_over_shift': 'Carried Over Shift',
      'overnight_shift': 'Overnight Shift',
      'overnight_badge': 'Overnight (+1 Day)',
      'next_day': '+1 Day',
      'todays_attendance': 'Today\'s Attendance',
      'working_hours': 'Working Hours',
      'overtime': 'Overtime',
      'overtime_badge': 'OT',
      'regular_hours': 'Regular Hours',
      'current_location': 'Current Location',
      'inside_office': 'Inside Office',
      'outside_office': 'Outside Office',
      'quick_actions': 'Quick Actions',
      'view_history': 'View History',
      'confirm_check_in': 'Confirm Check In',
      'confirm_check_out': 'Confirm Check Out',
      'refresh': 'Refresh',
      'daily_effort': 'Daily Effort',
      'monthly_effort': 'Monthly Effort',
      'total_break_hours': 'Break Time',
      'not_checked_in': 'Not Checked In',
      'verifying_location': 'Verifying Location...',
      'geofence_status': 'Location Status',
      // Dashboard UI & Statuses
      'actions': 'Actions',
      'today_login_status': 'Today Login Status',
      'tap_to_view_logs': 'Tap to view today\'s logs',
      'no_logs_today': 'No logs recorded today yet.',
      'logs_recorded_today': 'logs recorded today',
      'log_recorded_today': 'log recorded today',
      'carried_over_shift_from': 'Active overnight shift carried over from',
      'out_of_office_radius': 'Out of Office Radius!',
      'out_of_radius_banner_desc': 'Outside office radius > 2 mins. Tap bell icon for details.',
      'gps_disabled_banner': 'GPS location disabled. Please ensure Location is enabled on your device.',
      'enable_gps_prompt': 'Please enable GPS / Location services on your phone.',
      'Please enable GPS / Location services on your phone.': 'Please enable GPS / Location services on your phone.',
      'Please enable GPS/Location services on your phone': 'Please enable GPS / Location services on your phone.',
      'Location service is disabled': 'Location service is disabled',
      'Unable to acquire GPS signal. Please ensure Location is enabled.': 'Unable to acquire GPS signal. Please ensure Location is enabled.',
      'notifications': 'Notifications',
      'clear_all': 'Clear All',
      'no_new_notifications': 'No new notifications',
      'automatic_checkout': 'Automatic Check-Out',
      'automatic_checkout_notice': 'Automatic Check-Out Notice',
      'automatic_checkout_dialog_msg': 'Your current GPS location is outside the configured office radius. Therefore, the system has automatically checked you out. Please retry check-in once you are within the office radius. For further assistance, please contact HR or your reporting in-charge.',
      'understood': 'Understood',
      'unavailable': 'Unavailable',
      'Unavailable': 'Unavailable',
      'off_site': 'Off-Site',
      'Off-Site': 'Off-Site',
      'warning': 'Warning',
      'Warning': 'Warning',
      'gps_lost': 'GPS Lost',
      'GPS Lost': 'GPS Lost',
      'gps_off': 'GPS Off',
      'GPS Off': 'GPS Off',
      'ready': 'Ready',
      'Ready': 'Ready',
      'in_office': 'In Office',
      'In Office': 'In Office',
      'remote': 'Remote',
      'Remote': 'Remote',
      'completed': 'Completed',
      'Completed': 'Completed',
      'weak_gps': 'Weak GPS',
      'Weak GPS': 'Weak GPS',
      'failed': 'Failed',
      'Failed': 'Failed',
      'outside_radius': 'Outside Radius',
      'Outside Radius': 'Outside Radius',
      'loc_subtext_validate_upon_checkin': 'Location will be validated upon Check-in',
      'loc_subtext_offsite_verified': 'Check-in active • Off-site verified',
      'loc_subtext_gps_on': 'Please ensure Location / GPS is turned ON',
      'loc_subtext_check_in_again': 'Check in again to validate location',
      'loc_subtext_offsite_enabled': 'Off-site check-in enabled • Coordinates will be logged',
      'loc_subtext_checkin_verified': 'Check-in verified by server',
      'loc_subtext_coords_captured': 'Check-in recorded • Coordinates captured',
      'loc_subtext_checkout_verified': 'Check-out verified by server',
      'checked_in_successfully': 'Checked in successfully',
      'checked_out_successfully': 'Checked out successfully',
      'location_permission_required': 'Location permission is required for attendance.',


      // Leave Management
      'my_leaves': 'My Leaves',
      'leave_balance': 'Leave Balance',
      'application_history': 'Application History',
      'all_requests': 'All Requests',
      'pending': 'Pending',
      'approved': 'Approved',
      'rejected': 'Rejected',
      'withdrawn': 'Withdrawn',
      'cancel_requested': 'Cancel Requested',
      'cancelled': 'Cancelled',
      'no_leave_requests': 'No Leave Requests Found',
      'no_requests_filter': 'No requests match the selected filter(s)',
      'tap_apply_leave': 'Tap "Apply Leave" below to submit your first request',
      'from_date': 'From Date',
      'to_date': 'To Date',
      'duration': 'Duration',
      'applied_on': 'Applied On',
      'applying_to': 'Applying To',
      'cc_to': 'CC To',
      'reason': 'Reason',
      'manager_remarks': 'Manager Remarks',
      'leave_balances': 'Leave Balances',
      'apply_leave': 'Apply Leave',
      'select_leave_type': 'Select Leave Type',
      'reason_for_leave': 'Reason for Leave',
      'submit_application': 'Submit Application',
      'withdraw': 'Withdraw',
      'withdraw_application': 'Withdraw Application',
      'request_cancellation': 'Request Cancellation',
      'day': 'Day',
      'days': 'Days',
      'Days': 'Days',
      'days_left': 'days left',
      'history': 'History',
      'History': 'History',
      'allocated': 'Allocated',
      'Allocated': 'Allocated',
      'used': 'Used',
      'Used': 'Used',
      'available': 'Available',
      'Available': 'Available',
      'Casual Leave': 'Casual Leave',
      'Paid Leave': 'Paid Leave',
      'Sick Leave': 'Sick Leave',
      'casual_leave': 'Casual Leave',
      'paid_leave': 'Paid Leave',
      'sick_leave': 'Sick Leave',
      'filtered_by': 'Filtered by',
      'rule_cl': 'Max 1 day per application • Urgent personal work',
      'rule_sl': 'Medical certificate required for more than 2 consecutive days',
      'rule_pl': 'Privilege leave for planned holidays and family events',
      'rule_standard': 'Annual allowance for standard employee entitlement',
      'show_all_requests': 'Show All Requests',
      'Show All Requests': 'Show All Requests',
      'back': 'Back',
      'Back': 'Back',
      'total_duration': 'Total Duration',
      'apply_for_leave': 'Apply for Leave',
      'leave_type': 'Leave Type',
      'add': 'Add',
      'Add': 'Add',
      'cl_policy_banner': 'Casual Leave: Max 1 day • 1 application per calendar month',
      'sl_policy_banner': 'Medical certificate document is required for Sick Leave of more than 2 days',
      'half_day_leave': 'Half Day Leave',
      'half_day_desc': '0.5 day deduction for partial shift',
      'session_1_am': 'Session 1 (AM)',
      'session_2_pm': 'Session 2 (PM)',
      'reason_hint': 'e.g. Doctor appointment, family function, personal work...',
      'attach_file': 'Attach File',
      'file_selected': '1 file selected',
      'optional_file_types': 'Optional (PDF or Image)',
      'mandatory_file_types': 'Required (PDF or Image)',
      'upload_supporting_doc': 'Upload Supporting Document',
      'upload_size_limit': 'PDF or Images up to 10 MB',
      'browse': 'Browse',
      'submit_leave_request': 'Submit Leave Request',
      'add_cc': 'Add CC',
      'add_cc_desc': 'Enter colleague name or email to keep them notified:',
      'add_cc_hint': 'e.g. Alice Smith, HR',
      'leave_applied_success': 'Leave application submitted successfully!',
      'error_select_leave_type': 'Please select a leave type',
      'error_provide_reason': 'Please provide a reason for the leave',
      'error_cl_max_1_day': 'Casual Leave cannot exceed 1 day per application.',
      'error_sl_attachment_required': 'Please attach a medical certificate for Sick Leave of more than 2 days.',
      'error_file_too_large': 'Selected file exceeds the 10 MB limit.',
      'error_pick_file': 'Unable to pick file. Please try again.',
      'attachment': 'Attachment',
      'view_attachment': 'View Attachment',
      'view_full_screen': 'View Full Screen',
      'tap_to_zoom': 'Tap to zoom',
      'zoom_hint': 'Pinch with two fingers to zoom in or out',
      'download': 'Download',
      'downloading': 'Downloading...',
      'download_failed': 'Download failed',
      'file_saved_successfully': 'File saved successfully',
      'uploading_file': 'Uploading file...',
      'error_upload_failed': 'File upload failed. Please try again.',
      'change_file': 'Change File',
      'remove_file': 'Remove File',
      'replacing_file': 'Replacing file...',
      'removing_file': 'Removing file...',
      'attachment_updated': 'Attachment updated successfully',
      'attachment_removed': 'Attachment removed successfully',
      'add_more_documents': 'Add More Documents',
      'adding_document': 'Adding document...',
      'document_added': 'Document added successfully',
      'confirm_remove_attachment': 'Are you sure you want to remove the supporting document from this application?',
      'confirm_remove_this_attachment': 'Are you sure you want to remove this document?',

      // Leave Reasons & Manager Remarks
      'reason_doctor_appointment': 'Doctor appointment',
      'reason_medical_checkup': 'Medical checkup',
      'reason_medical_recovery': 'Medical recovery',
      'reason_medical_emergency': 'Medical emergency',
      'reason_fever': 'Fever',
      'reason_headache': 'Severe headache',
      'reason_sick': 'Sick / Not feeling well',
      'reason_personal_work': 'Personal work',
      'reason_personal_leave': 'Personal reasons',
      'reason_family_function': 'Family function / event',
      'reason_family_emergency': 'Family emergency',
      'reason_home_emergency': 'Home emergency',
      'reason_wedding': 'Wedding attendance',
      'reason_vacation': 'Vacation / Planned holiday',
      'reason_travel': 'Travel / Out of station',

      'remark_approved': 'Approved by manager',
      'remark_auto_approved': 'Auto-approved by system',
      'remark_rejected': 'Rejected by manager',
      'remark_cancelled': 'Cancellation approved',
      'cancellation_pending_approval': 'Cancellation is pending manager approval',
      'month_1': 'Jan',
      'month_2': 'Feb',
      'month_3': 'Mar',
      'month_4': 'Apr',
      'month_5': 'May',
      'month_6': 'Jun',
      'month_7': 'Jul',
      'month_8': 'Aug',
      'month_9': 'Sep',
      'month_10': 'Oct',
      'month_11': 'Nov',
      'month_12': 'Dec',

      // Attendance History & Calendar
      'attendance_history': 'Attendance History',
      'calendar': 'Calendar',
      'attendance_calendar': 'Calendar',
      'attendance_ledger': 'Attendance Ledger',
      'ledger_date': 'Date',
      'first_check_in': 'First In',
      'last_check_out': 'Last Out',
      'view_details': 'View Details',
      'no_records_for_day': 'No attendance records found for this day.',
      'close': 'Close',
      'tap_to_view_calendar': 'Tap to view calendar & details',
      'tap_to_view_ledger': 'Tap to view monthly ledger',
      'tap_to_collapse': 'Tap to collapse',
      'previous_month': 'Previous Month',
      'next_month': 'Next Month',
      'SUN': 'SUN',
      'MON': 'MON',
      'TUE': 'TUE',
      'WED': 'WED',
      'THU': 'THU',
      'FRI': 'FRI',
      'SAT': 'SAT',
      'present': 'Present',
      'shortfall': 'Shortfall',
      'label_shortfall': 'SF',
      'short_by': 'Short by',
      'shortfall_notice': 'Standard 8h working requirement not met',
      'shortfall_days': 'Shortfall Days',
      'absent': 'Absent',
      'holiday': 'Holiday',
      'week_off': 'Week Off',
      'label_present': 'P',
      'label_absent': 'A',
      'label_holiday': 'H',
      'label_week_off': 'WO',
      'wo_worked': 'WO Worked',
      'present_week_off_duty': 'Present (Week Off Duty)',
      'scheduled_week_off_active_work': 'Scheduled Week Off • Logged as Active Work',
      'continuous_shift_from': 'Continuous shift carried over from',
      'continuous_shift': 'Continuous Shift',
      'P': 'P',
      'A': 'A',
      'H': 'H',
      'WO': 'WO',
      'upcoming': 'Upcoming',
      'half_day': 'Half Day',
      'on_leave': 'On Leave',
      'on_approved_leave': 'On Approved Leave',
      'on_leave_today': 'On Leave Today',
      'checkin_blocked_on_leave': 'You have an approved leave for today. Check-in is not permitted.',
      'general_shift': 'General Shift (10:00 AM - 7:00 PM)',
      'scheduled_week_off': 'Scheduled Week Off',
      'govt_holiday': 'Government Holiday',
      'not_marked': 'Not marked',
      'active_now': 'Active Now',
      'total': 'Total',
      'total_work_time': 'Total Work Time',
      'time_log': 'Time Log',
      'log_session': 'Log Session',
      'log_sessions': 'Log Sessions',
      'session': 'Session',
      'active_not_checked_out': 'Active (Not yet checked out)',
      'unit_day': 'd',
      'unit_hr': 'h',
      'unit_min': 'm',
      'unit_sec': 's',
      'out_of_radius': 'Out of Radius',
      'check_in_location': 'Check-in Location',
      'check_out_location': 'Check-out Location',
      'select_month': 'Select Month',
      'view_full_records_desc': 'View full check-in/out records for that month',
      'monthly_attendance_log': 'Monthly Attendance Log',
      'present_days': 'Present Days',
      'total_sessions': 'Total Sessions',
      'total_work': 'Total Work',
      'no_attendance_records': 'No attendance records found for',
      'filter': 'Filter',
      'view': 'View',
      'monthly_attendance': 'Monthly Attendance',
      'select_month_year': 'Select Month & Year',
      'month_full_1': 'January',
      'month_full_2': 'February',
      'month_full_3': 'March',
      'month_full_4': 'April',
      'month_full_5': 'May',
      'month_full_6': 'June',
      'month_full_7': 'July',
      'month_full_8': 'August',
      'month_full_9': 'September',
      'month_full_10': 'October',
      'month_full_11': 'November',
      'month_full_12': 'December',
      'month_genitive_1': 'January',
      'month_genitive_2': 'February',
      'month_genitive_3': 'March',
      'month_genitive_4': 'April',
      'month_genitive_5': 'May',
      'month_genitive_6': 'June',
      'month_genitive_7': 'July',
      'month_genitive_8': 'August',
      'month_genitive_9': 'September',
      'month_genitive_10': 'October',
      'month_genitive_11': 'November',
      'month_genitive_12': 'December',
      'weekday_full_1': 'Monday',
      'weekday_full_2': 'Tuesday',
      'weekday_full_3': 'Wednesday',
      'weekday_full_4': 'Thursday',
      'weekday_full_5': 'Friday',
      'weekday_full_6': 'Saturday',
      'weekday_full_7': 'Sunday',

      // Login
      'welcome_to_brandhrms': 'Welcome to BrandHRMS',
      'employee_login': 'Employee Login',
      'employee_id_or_email': 'Employee ID or Email',
      'password': 'Password',
      'remember_me': 'Remember Me',
      'login': 'Login',
      'error': 'Error',
      'submit_request': 'Submit Request',
      'first_in': 'First In',
      'last_out': 'Last Out',
      'date': 'Date',
      'current_distance': 'Current distance',
      'allowed': 'Allowed',
      'breach_warning_return_prompt': 'Please return within the office boundary to avoid automatic checkout.',
      'verification_failed': 'Verification Failed',
      'withdraw_leave_title': 'Withdraw Leave Application?',
      'request_cancellation_title': 'Request Leave Cancellation?',
      'withdraw_leave_confirm': 'Are you sure you want to withdraw this application? It will be cancelled immediately and held days returned.',
      'cancel_leave_confirm': 'Your leave has already been approved. Cancelling will submit a request to your manager for approval.',
      'application_withdrawn_success': 'Application withdrawn successfully',
      'cancellation_submitted_success': 'Cancellation request submitted to manager',
      'cancellation_failed': 'Failed to process cancellation request',
      'failed_apply_leave': 'Failed to apply leave',
      'insufficient_balance': 'Insufficient balance',
      'you_have': 'You have',
      'days_remaining': 'days remaining',
      'requested': 'but requested',
      'failed_load_month_attendance': 'Failed to load attendance records for selected month',
      'enter_credentials_prompt': 'Please enter your Employee ID or Email and Password',
      'login_failed': 'Login failed. Please check credentials.',
      'device_locked_title': 'Device Registration Required',
      'device_locked_msg': 'This account is permanently bound to another device. If you have changed your phone, please contact HR / Management to reset your device registration.',
      'ok': 'OK',
      'device_already_logged_in_title': 'Active Session Detected',
      'device_already_logged_in_msg': 'You are already logged in on another device. Please log out from that device first.',
      'session_expired_title': 'Session Ended',
      'session_expired_msg': 'Your session has ended because you logged in from another device or your session expired. Please log in again.',
      'background_location_title': 'Background Location Access',
      'background_location_desc': 'To record your work shift accurately when your screen is locked or while switching apps, BrandHRMS requires background location permission. Please choose "Allow all the time" in the next prompt.',
      'background_restricted_warning': 'Background location is restricted. Shift tracking may pause when screen is locked.',
      'battery_optimization_title': 'Unrestricted Battery Recommended',
      'battery_optimization_desc': 'To prevent Android from putting shift tracking to sleep while your device is locked, please allow unrestricted background activity for BrandHRMS.',
      'grant_permission': 'Grant Permission',
      'open_settings': 'Open Settings',
      'outside_boundary': 'Outside boundary',
      'auto_checkout_in': 'Auto-checkout in',
      'accuracy': 'Accuracy',
      'validating_server': 'Validating with backend server...',
      'terminate_other_device': 'Log In & Disconnect Other Device',
      'terminate_other_device_prompt': 'Do you want to disconnect your other device and log in here?',

      // Holidays
      "New Year's Day": "New Year's Day",
      'Pongal': 'Pongal',
      'Thiruvalluvar Day': 'Thiruvalluvar Day',
      'Uzhavar Thirunal': 'Uzhavar Thirunal',
      'Republic Day': 'Republic Day',
      'Good Friday': 'Good Friday',
      'May Day': 'May Day',
      'Independence Day': 'Independence Day',
      'Gandhi Jayanti': 'Gandhi Jayanti',
      'Ayutha Pooja': 'Ayutha Pooja',
      'Vijaya Dasami': 'Vijaya Dasami',
      'Deepavali': 'Deepavali',
      'Christmas': 'Christmas',
      'Ramzan (Id-ul-Fitr)': 'Ramzan (Id-ul-Fitr)',
      'Bakrid': 'Bakrid',
      'Bakrid (Eid al-Adha)': 'Bakrid (Eid al-Adha)',
      'Muharram': 'Muharram',
      'Milad-un-Nabi': 'Milad-un-Nabi',
      'Vinayakar Chathurthi': 'Vinayakar Chathurthi',
      'Tamil New Year': 'Tamil New Year',
      'Tamil New Year / Dr. Ambedkar Jayanti': 'Tamil New Year / Dr. Ambedkar Jayanti',
      'Tamil New Year / Dr. B.R. Ambedkar Jayanti': 'Tamil New Year / Dr. B.R. Ambedkar Jayanti',

      // Location Verification & Actions
      'ok': 'OK',
      'check_out_verification': 'Check Out Verification',
      'location_verification': 'Location Verification',
      'verify_your_checkout': 'Verify Your Check-Out',
      'verify_your_location': 'Verify Your Location',
      'loc_verify_checkout_desc': 'We need your current location to verify that you are checking out within your assigned office.',
      'loc_verify_checkin_desc': 'We need your current location to verify whether you are at your assigned office.',
      'verify_and_checkout': 'Verify & Check Out',
      'verify_and_checkin': 'Verify & Check In',
      'secure_geofence_desc': 'Your location is securely verified against your office geofence radius for attendance records.',
      'server_time': 'Server Time',
      'distance_to_office': 'Distance to Office',
      'office_geofence': 'Office Geofence',
      'checkout_verified_msg': 'Your check-out has been verified and recorded.',
      'checkin_verified_msg': 'Your check-in has been verified and recorded.',
      'location_not_checked': 'Location not checked',
      'tap_button_to_verify': 'Tap the button to verify your location and submit attendance.',
      'acquiring_gps': 'Acquiring GPS location...',
      'gps_wait_precision': 'Please wait while we get high-precision coordinates from your device.',
      'turn_on_gps_retry': 'Please turn on Location/GPS and try again.',
      'location_permission_denied': 'Location permission denied',
      'allow_location_retry': 'Allow location permission and try again.',
      'location_permission_blocked': 'Location permission blocked',
      'enable_location_settings': 'Please enable location permission in phone settings.',
      'verifying_office_geofence': 'Verifying with office geofence...',
      'err_accuracy_threshold': 'GPS accuracy exceeds maximum allowed threshold of 100 meters',
      'err_outside_radius': 'Current location is outside the assigned office radius',
      'err_active_session_exists': 'An active attendance session is already open',
      'err_no_active_session': 'No active attendance session found to check out',
      'err_stale_gps': 'GPS capture timestamp is older than 30 seconds',
      'err_device_already_logged_in': 'You are already logged in on another device. Please log out from that device first',
      'err_connect_failed': 'Failed to connect to attendance server. Please retry.',
      'err_checkin_failed': 'Check-in validation failed.',
      'err_checkout_failed': 'Check-out validation failed.',
      // App Tutorial
      'app_tutorial': 'App Tutorial',
      'exit_tutorial': 'Exit Tutorial',
      'tut_voice_toggle': 'Toggle voice narration',
      'tut_pause': 'Pause tutorial',
      'tut_resume': 'Resume tutorial',
      'tut_paused': 'Paused',
      'tut_mock_mode_pill': 'DEMO DATA',
      'tut_replay': 'Replay',
      'tut_done_title': 'App Tutorial Complete!',
      'tut_done_desc': 'You have walked through the entire BrandHRMS workflow from Login to Logout. Tap Exit Tutorial to return to your live account.',
      'tut_previous': 'Previous',
      'tut_next': 'Next',
      'tut_finish': 'Finish',
      'tut_badge_auth': 'Authentication',
      'tut_badge_dashboard': 'Dashboard',
      'tut_badge_geofence': 'Geofencing',
      'tut_badge_checkin': 'Check-In',
      'tut_badge_checkout': 'Check-Out',
      'tut_badge_history': 'History',
      'tut_badge_leave': 'Leaves',
      'tut_badge_ai': 'AI & Voice',
      'tut_badge_profile': 'Profile & More',
      'tut_step1_title': '1. Employee Login Credentials',
      'tut_step1_desc': 'Employees enter their Employee ID or email and password to verify identity, bind their device, and load their assigned office.',
      'tut_step2_title': '2. Secure Sign-In & Session Control',
      'tut_step2_desc': 'Tapping Login issues a secure JWT token. Logging in on a second phone automatically checks out any open shift on the previous device.',
      'tut_step3_title': '3. Daily Shift Dashboard',
      'tut_step3_desc': 'The Dashboard displays the live shift clock, daily effort radial gauge, break hours, and quick Check-In or Check-Out controls.',
      'tut_step4_title': '4. Assigned Office & Geofence Radius',
      'tut_step4_desc': 'Each employee is assigned an office with a configured geofence boundary (default 10 meters) validated during attendance.',
      'tut_step5_title': '5. GPS Check-In Verification',
      'tut_step5_desc': 'Check-In captures live GPS coordinates, verifies accuracy within 100 meters, and checks Haversine distance within the 10-meter office radius.',
      'tut_step6_title': '6. Active Shift & In-Office Status',
      'tut_step6_desc': 'Once checked in, the timer tracks daily and monthly effort while background geofencing monitors that you stay inside the office boundary.',
      'tut_step7_title': '7. Scenario: GPS or Location Turned Off',
      'tut_step7_desc': 'If GPS is turned off while location attendance is enabled, a warning banner alerts the employee to re-enable Location to keep tracking active.',
      'tut_step8_title': '8. Scenario: Outside Radius & Force-Checkout',
      'tut_step8_desc': 'Stepping outside the 10m radius triggers a 120-second grace countdown. If you do not return in time, the system auto-checks out and notifies HR on Telegram.',
      'tut_step9_title': '9. Check-Out & Midnight Rollover',
      'tut_step9_desc': 'Tapping Check Out completes the session and saves total worked duration. Overnight shifts automatically carry over past midnight until checkout.',
      'tut_step10_title': '10. Attendance History & Shortfall',
      'tut_step10_desc': 'Employees review daily check-in/out logs, locations, and status badges like PRESENT, SHORTFALL (under 8 hours), or Overtime.',
      'tut_step11_title': '11. Annual Leave Balances',
      'tut_step11_desc': 'The Leaves tab displays live Casual Leave (12d), Sick Leave (8d), and Paid Leave (15d) balances synced directly from the database.',
      'tut_step12_title': '12. Leave Policies, Medical Proof & Cancel',
      'tut_step12_desc': 'Casual Leave allows max 1 day per month, Sick Leave over 2 days requires a medical file, and approved leaves follow two-stage cancellation.',
      'tut_step13_title': '13. Multilingual AI HR Chatbot',
      'tut_step13_desc': 'Tap the floating Robot icon anytime to ask leave balance, attendance status, or policy questions backed by live database verification.',
      'tut_step14_title': '14. Floating Voice Leave Assistant',
      'tut_step14_desc': 'Tap the floating Mic icon to speak leave requests in English, German, Tamil, or Belarusian and confirm structured drafts before submitting.',
      'tut_step15_title': '15. More Menu Drawer',
      'tut_step15_desc': 'The More menu shows your active status, role badge, Profile details shortcut, and this App Tutorial whenever you need a refresher.',
      'tut_step16_title': '16. Profile, Languages & Logout',
      'tut_step16_desc': 'Inside Profile, employees can switch between English, German, and Belarusian, update their avatar, or tap Logout to end their session securely.',
    },

    AppLanguage.german: {
      // General & Bottom Nav
      'dashboard': 'Übersicht',
      'attendance': 'Anwesenheit',
      'nav_attendance': 'Anwesenheit',
      'leaves': 'Urlaub',
      'menu': 'Menü',
      'more': 'Mehr',
      'details': 'Details',
      'brand_crock_part1': 'BRAND',
      'brand_crock_part2': 'CROCK',
      'brand_crock': 'Brand Crock',
      'brandcrock_office': 'BrandCrock Büro',
      'profile': 'Profil',
      'my_profile': 'Mein Profil',
      'profile_photo': 'Profilbild',
      'change_profile_photo': 'Profilbild ändern',
      'choose_from_gallery': 'Aus Galerie auswählen',
      'remove_photo': 'Foto entfernen',
      'photo_updated': 'Profilbild erfolgreich aktualisiert',
      'photo_removed': 'Profilbild entfernt',
      'logout': 'Abmelden',
      'change': 'Ändern',
      'cancel': 'Abbrechen',
      'back_to_dashboard': 'Zurück zur Übersicht',

      // Profile Screen
      'employee_information': 'Mitarbeiterinformationen',
      'employee_id': 'Mitarbeiter-ID',
      'email': 'E-Mail',
      'status': 'Status',
      'active': 'Aktiv',
      'inactive': 'Inaktiv',
      'role': 'Rolle',
      'EMPLOYEE': 'Mitarbeiter',
      'Employee': 'Mitarbeiter',
      'ADMIN': 'Administrator',
      'HR': 'Personalabteilung',
      'work_information': 'Arbeitsinformationen',
      'work_address': 'Arbeitsadresse',
      'assigned_office': 'Zugewiesenes Büro',
      'geofence_radius': 'Standortradius (Geofence)',
      'work_timezone': 'Zeitzone',
      'meters': 'Meter',
      'app_preferences': 'App-Einstellungen',
      'language_preferences': 'Spracheinstellungen',
      'Language preferences': 'Spracheinstellungen',
      'language': 'Sprache',
      'language_selection': 'Sprachauswahl',
      'choose_language': 'Sprache auswählen',
      'choose_language_desc': 'Wählen Sie Ihre bevorzugte Sprache für die Benutzeroberfläche',
      'language_updated': 'Sprache erfolgreich auf Deutsch aktualisiert',

      // Dashboard
      'welcome_back': 'Willkommen zurück',
      'good_morning': 'Guten Morgen',
      'good_afternoon': 'Guten Tag',
      'good_evening': 'Guten Abend',
      'check_in': 'Einstempeln',
      'check_out': 'Austempeln',
      'Check-in': 'Einstempeln',
      'Check-out': 'Austempeln',
      'Check In': 'Einstempeln',
      'Check Out': 'Austempeln',
      'checked_in': 'Eingestempelt',
      'checked_out': 'Ausgestempelt',
      'carried_over_shift': 'Übertragene Schicht',
      'overnight_shift': 'Nachtschicht',
      'overnight_badge': 'Übernacht (+1 Tag)',
      'next_day': '+1 Tag',
      'todays_attendance': 'Heutige Anwesenheit',
      'working_hours': 'Arbeitszeit',
      'overtime': 'Überstunden',
      'overtime_badge': 'ÜS',
      'regular_hours': 'Reguläre Arbeitszeit',
      'current_location': 'Aktueller Standort',
      'inside_office': 'Im Büro',
      'outside_office': 'Außerhalb des Büros',
      'quick_actions': 'Schnellaktionen',
      'view_history': 'Verlauf anzeigen',
      'confirm_check_in': 'Einstempeln bestätigen',
      'confirm_check_out': 'Austempeln bestätigen',
      'refresh': 'Aktualisieren',
      'daily_effort': 'Tägliche Arbeitszeit',
      'monthly_effort': 'Monatliche Arbeitszeit',
      'total_break_hours': 'Pausenzeit',
      'not_checked_in': 'Nicht eingestempelt',
      'verifying_location': 'Standort wird überprüft...',
      'geofence_status': 'Standortstatus',
      // Dashboard UI & Statuses
      'actions': 'Aktionen',
      'today_login_status': 'Heutiger Anmeldestatus',
      'tap_to_view_logs': 'Tippen, um heutige Protokolle anzuzeigen',
      'no_logs_today': 'Heute noch keine Protokolle erfasst.',
      'logs_recorded_today': 'Protokolle heute erfasst',
      'log_recorded_today': 'Protokoll heute erfasst',
      'carried_over_shift_from': 'Aktive Nachtschicht übertragen von',
      'out_of_office_radius': 'Außerhalb des Büroradius!',
      'out_of_radius_banner_desc': 'Außerhalb des Büroradius > 2 Min. Glockensymbol für Details tippen.',
      'gps_disabled_banner': 'GPS-Standort deaktiviert. Bitte aktivieren Sie den Standort auf Ihrem Gerät.',
      'enable_gps_prompt': 'Bitte aktivieren Sie GPS / Ortungsdienste auf Ihrem Telefon.',
      'Please enable GPS / Location services on your phone.': 'Bitte aktivieren Sie GPS / Ortungsdienste auf Ihrem Telefon.',
      'Please enable GPS/Location services on your phone': 'Bitte aktivieren Sie GPS / Ortungsdienste auf Ihrem Telefon.',
      'Location service is disabled': 'Ortungsdienst ist deaktiviert',
      'Unable to acquire GPS signal. Please ensure Location is enabled.': 'GPS-Signal kann nicht empfangen werden. Bitte stellen Sie sicher, dass GPS aktiviert ist.',
      'notifications': 'Benachrichtigungen',
      'clear_all': 'Alle löschen',
      'no_new_notifications': 'Keine neuen Benachrichtigungen',
      'automatic_checkout': 'Automatisches Austempeln',
      'automatic_checkout_notice': 'Hinweis: Automatisches Austempeln',
      'automatic_checkout_dialog_msg': 'Ihr aktueller GPS-Standort liegt außerhalb des konfigurierten Büroradius. Daher hat das System Sie automatisch ausgestempelt. Bitte stempeln Sie erneut ein, sobald Sie sich innerhalb des Büroradius befinden.',
      'understood': 'Verstanden',
      'unavailable': 'Nicht verfügbar',
      'Unavailable': 'Nicht verfügbar',
      'off_site': 'Außerhalb',
      'Off-Site': 'Außerhalb',
      'warning': 'Warnung',
      'Warning': 'Warnung',
      'gps_lost': 'GPS verloren',
      'GPS Lost': 'GPS verloren',
      'gps_off': 'GPS Aus',
      'GPS Off': 'GPS Aus',
      'ready': 'Bereit',
      'Ready': 'Bereit',
      'in_office': 'Im Büro',
      'In Office': 'Im Büro',
      'remote': 'Remote',
      'Remote': 'Remote',
      'completed': 'Abgeschlossen',
      'Completed': 'Abgeschlossen',
      'weak_gps': 'Schwaches GPS',
      'Weak GPS': 'Schwaches GPS',
      'failed': 'Fehlgeschlagen',
      'Failed': 'Fehlgeschlagen',
      'outside_radius': 'Außerhalb des Radius',
      'Outside Radius': 'Außerhalb des Radius',
      'loc_subtext_validate_upon_checkin': 'Standort wird beim Einchecken validiert',
      'loc_subtext_offsite_verified': 'Einchecken aktiv • Außerhalb verifiziert',
      'loc_subtext_gps_on': 'Bitte stellen Sie sicher, dass GPS aktiviert ist',
      'loc_subtext_check_in_again': 'Erneut einstempeln, um Standort zu validieren',
      'loc_subtext_offsite_enabled': 'Mobiles Einchecken aktiv • Koordinaten werden erfasst',
      'loc_subtext_checkin_verified': 'Einchecken vom Server bestätigt',
      'loc_subtext_coords_captured': 'Einchecken erfasst • Koordinaten protokolliert',
      'loc_subtext_checkout_verified': 'Auschecken vom Server bestätigt',
      'checked_in_successfully': 'Erfolgreich eingecheckt',
      'checked_out_successfully': 'Erfolgreich ausgecheckt',
      'location_permission_required': 'Für die Anwesenheitserfassung ist eine Standortberechtigung erforderlich.',


      // Leave Management
      'my_leaves': 'Mein Urlaub',
      'leave_balance': 'Urlaubskonto',
      'application_history': 'Antragsverlauf',
      'all_requests': 'Alle Anträge',
      'pending': 'Ausstehend',
      'approved': 'Genehmigt',
      'rejected': 'Abgelehnt',
      'withdrawn': 'Zurückgezogen',
      'cancel_requested': 'Stornierung beantragt',
      'cancelled': 'Storniert',
      'no_leave_requests': 'Keine Urlaubsanträge gefunden',
      'no_requests_filter': 'Keine Anträge entsprechen dem ausgewählten Filter',
      'tap_apply_leave': 'Tippen Sie unten auf „Urlaub beantragen“, um Ihren ersten Antrag einzureichen',
      'from_date': 'Von Datum',
      'to_date': 'Bis Datum',
      'duration': 'Dauer',
      'applied_on': 'Beantragt am',
      'applying_to': 'Antrag an',
      'cc_to': 'CC an',
      'reason': 'Grund',
      'manager_remarks': 'Bemerkungen des Vorgesetzten',
      'leave_balances': 'Urlaubssalden',
      'apply_leave': 'Urlaub beantragen',
      'select_leave_type': 'Urlaubsart auswählen',
      'reason_for_leave': 'Grund für den Urlaub',
      'submit_application': 'Antrag einreichen',
      'withdraw': 'Zurückziehen',
      'withdraw_application': 'Antrag zurückziehen',
      'request_cancellation': 'Stornierung beantragen',
      'day': 'Tag',
      'days': 'Tage',
      'Days': 'Tage',
      'days_left': 'Tage übrig',
      'history': 'Verlauf',
      'History': 'Verlauf',
      'allocated': 'Zugewiesen',
      'Allocated': 'Zugewiesen',
      'used': 'Genommen',
      'Used': 'Genommen',
      'available': 'Verfügbar',
      'Available': 'Verfügbar',
      'Casual Leave': 'Sonderurlaub',
      'Paid Leave': 'Erholungsurlaub',
      'Sick Leave': 'Krankenstand',
      'casual_leave': 'Sonderurlaub',
      'paid_leave': 'Erholungsurlaub',
      'sick_leave': 'Krankenstand',
      'filtered_by': 'Gefiltert nach',
      'rule_cl': 'Max. 1 Tag pro Antrag • Dringende persönliche Angelegenheiten',
      'rule_sl': 'Ärztliches Attest für mehr als 2 aufeinanderfolgende Tage erforderlich',
      'rule_pl': 'Erholungsurlaub für geplante Ferien und Familienfeiern',
      'rule_standard': 'Jahreskontingent für regulären Mitarbeiteranspruch',
      'show_all_requests': 'Alle Anträge anzeigen',
      'Show All Requests': 'Alle Anträge anzeigen',
      'back': 'Zurück',
      'Back': 'Zurück',
      'total_duration': 'Gesamtdauer',
      'apply_for_leave': 'Urlaub beantragen',
      'leave_type': 'Urlaubsart',
      'add': 'Hinzufügen',
      'Add': 'Hinzufügen',
      'cl_policy_banner': 'Sonderurlaub: Max. 1 Tag • 1 Antrag pro Kalendermonat',
      'sl_policy_banner': 'Ärztliches Attest für Krankenurlaub von mehr als 2 Tagen erforderlich',
      'half_day_leave': 'Halber Tag Urlaub',
      'half_day_desc': '0,5 Tage Abzug für Teilschicht',
      'session_1_am': 'Schicht 1 (Vormittag)',
      'session_2_pm': 'Schicht 2 (Nachmittag)',
      'reason_hint': 'z.B. Arzttermin, Familienfeier, persönliche Angelegenheiten...',
      'attach_file': 'Datei anhängen',
      'file_selected': '1 Datei ausgewählt',
      'optional_file_types': 'Freiwillig (PDF oder Bild)',
      'mandatory_file_types': 'Erforderlich (PDF oder Bild)',
      'upload_supporting_doc': 'Nachweisdokument hochladen',
      'upload_size_limit': 'PDF oder Bilder bis zu 10 MB',
      'browse': 'Durchsuchen',
      'submit_leave_request': 'Urlaubsantrag einreichen',
      'add_cc': 'CC hinzufügen',
      'add_cc_desc': 'Geben Sie den Namen oder die E-Mail des Kollegen ein:',
      'add_cc_hint': 'z.B. Alice Smith, HR',
      'leave_applied_success': 'Urlaubsantrag erfolgreich eingereicht!',
      'error_select_leave_type': 'Bitte wählen Sie eine Urlaubsart aus',
      'error_provide_reason': 'Bitte geben Sie einen Grund für den Urlaub an',
      'error_cl_max_1_day': 'Sonderurlaub darf 1 Tag pro Antrag nicht überschreiten.',
      'error_sl_attachment_required': 'Bitte fügen Sie ein ärztliches Attest für Krankenurlaub von mehr als 2 Tagen bei.',
      'error_file_too_large': 'Die ausgewählte Datei überschreitet das 10-MB-Limit.',
      'error_pick_file': 'Datei konnte nicht ausgewählt werden. Bitte erneut versuchen.',
      'attachment': 'Anhang',
      'view_attachment': 'Anhang ansehen',
      'view_full_screen': 'Vollbild anzeigen',
      'tap_to_zoom': 'Tippen für Zoom',
      'zoom_hint': 'Mit zwei Fingern vergrößern oder verkleinern',
      'download': 'Herunterladen',
      'downloading': 'Wird heruntergeladen...',
      'download_failed': 'Download fehlgeschlagen',
      'file_saved_successfully': 'Datei erfolgreich gespeichert',
      'uploading_file': 'Datei wird hochgeladen...',
      'error_upload_failed': 'Fehler beim Hochladen der Datei. Bitte erneut versuchen.',
      'change_file': 'Datei ändern',
      'remove_file': 'Datei entfernen',
      'replacing_file': 'Datei wird ersetzt...',
      'removing_file': 'Datei wird entfernt...',
      'attachment_updated': 'Anhang erfolgreich aktualisiert',
      'attachment_removed': 'Anhang erfolgreich entfernt',
      'add_more_documents': 'Weitere Dokumente hinzufügen',
      'adding_document': 'Dokument wird hinzugefügt...',
      'document_added': 'Dokument erfolgreich hinzugefügt',
      'confirm_remove_attachment': 'Möchten Sie das Nachweisdokument wirklich aus diesem Antrag entfernen?',
      'confirm_remove_this_attachment': 'Möchten Sie dieses Dokument wirklich entfernen?',

      // Leave Reasons & Manager Remarks
      'reason_doctor_appointment': 'Arzttermin',
      'reason_medical_checkup': 'Medizinische Untersuchung',
      'reason_medical_recovery': 'Medizinische Genesung',
      'reason_medical_emergency': 'Medizinischer Notfall',
      'reason_fever': 'Fieber',
      'reason_headache': 'Starke Kopfschmerzen',
      'reason_sick': 'Krankheit / Unwohlsein',
      'reason_personal_work': 'Dringende persönliche Angelegenheiten',
      'reason_personal_leave': 'Persönliche Gründe',
      'reason_family_function': 'Familienfeier / Familienereignis',
      'reason_family_emergency': 'Familiärer Notfall',
      'reason_home_emergency': 'Häuslicher Notfall',
      'reason_wedding': 'Teilnahme an einer Hochzeit',
      'reason_vacation': 'Geplanter Urlaub',
      'reason_travel': 'Reise / Außer Haus',

      'remark_approved': 'Vom Vorgesetzten genehmigt',
      'remark_auto_approved': 'Automatisch vom System genehmigt',
      'remark_rejected': 'Vom Vorgesetzten abgelehnt',
      'remark_cancelled': 'Stornierung genehmigt',
      'cancellation_pending_approval': 'Stornierung wartet auf Genehmigung durch Vorgesetzten',
      'month_1': 'Jan',
      'month_2': 'Feb',
      'month_3': 'Mär',
      'month_4': 'Apr',
      'month_5': 'Mai',
      'month_6': 'Jun',
      'month_7': 'Jul',
      'month_8': 'Aug',
      'month_9': 'Sep',
      'month_10': 'Okt',
      'month_11': 'Nov',
      'month_12': 'Dez',

      // Attendance History & Calendar
      'attendance_history': 'Anwesenheitsverlauf',
      'calendar': 'Kalender',
      'attendance_calendar': 'Kalender',
      'attendance_ledger': 'Anwesenheitsjournal',
      'ledger_date': 'Datum',
      'first_check_in': 'Erstes Einstempeln',
      'last_check_out': 'Letztes Austempeln',
      'view_details': 'Details anzeigen',
      'no_records_for_day': 'Für diesen Tag wurden keine Anwesenheitseinträge gefunden.',
      'close': 'Schließen',
      'tap_to_view_calendar': 'Tippen, um Kalender und Details anzuzeigen',
      'tap_to_view_ledger': 'Tippen, um das Monatsjournal anzuzeigen',
      'tap_to_collapse': 'Tippen zum Einklappen',
      'previous_month': 'Vorheriger Monat',
      'next_month': 'Nächster Monat',
      'SUN': 'SO',
      'MON': 'MO',
      'TUE': 'DI',
      'WED': 'MI',
      'THU': 'DO',
      'FRI': 'FR',
      'SAT': 'SA',
      'present': 'Anwesend',
      'shortfall': 'Arbeitszeitdefizit',
      'label_shortfall': 'DF',
      'short_by': 'Fehlzeit',
      'shortfall_notice': 'Reguläre 8-Stunden-Arbeitszeit nicht erreicht',
      'shortfall_days': 'Defizittage',
      'absent': 'Abwesend',
      'holiday': 'Feiertag',
      'week_off': 'Frei',
      'label_present': 'A',
      'label_absent': 'AB',
      'label_holiday': 'FT',
      'label_week_off': 'WE',
      'wo_worked': 'WE Gearbeitet',
      'present_week_off_duty': 'Anwesend (Wochenenddienst)',
      'scheduled_week_off_active_work': 'Geplantes Wochenende • Als aktive Arbeit erfasst',
      'continuous_shift_from': 'Fortlaufende Schicht übernommen von',
      'continuous_shift': 'Fortlaufende Schicht',
      'P': 'A',
      'A': 'AB',
      'H': 'FT',
      'WO': 'WE',
      'upcoming': 'Bevorstehend',
      'half_day': 'Halber Tag',
      'on_leave': 'Im Urlaub',
      'on_approved_leave': 'Im genehmigten Urlaub',
      'on_leave_today': 'Heute im Urlaub',
      'checkin_blocked_on_leave': 'Sie haben heute genehmigten Urlaub. Einchecken ist nicht gestattet.',
      'general_shift': 'Reguläre Schicht (10:00 - 19:00)',
      'scheduled_week_off': 'Geplanter freier Tag',
      'govt_holiday': 'Gesetzlicher Feiertag',
      'not_marked': 'Nicht erfasst',
      'active_now': 'Jetzt aktiv',
      'total': 'Gesamt',
      'total_work_time': 'Gesamtarbeitszeit',
      'time_log': 'Zeitprotokoll',
      'log_session': 'Protokollsitzung',
      'log_sessions': 'Protokollsitzungen',
      'session': 'Sitzung',
      'active_not_checked_out': 'Aktiv (Noch nicht ausgecheckt)',
      'unit_day': 'T',
      'unit_hr': 'Std.',
      'unit_min': 'Min.',
      'unit_sec': 's',
      'out_of_radius': 'Außerhalb des Radius',
      'check_in_location': 'Standort beim Einstempeln',
      'check_out_location': 'Standort beim Austempeln',
      'select_month': 'Monat auswählen',
      'view_full_records_desc': 'Vollständige Eincheck-/Auscheck-Einträge für diesen Monat anzeigen',
      'monthly_attendance_log': 'Monatliches Anwesenheitsprotokoll',
      'present_days': 'Anwesende Tage',
      'total_sessions': 'Sitzungen gesamt',
      'total_work': 'Gesamtarbeit',
      'no_attendance_records': 'Keine Anwesenheitseinträge gefunden für',
      'filter': 'Filter',
      'view': 'Ansicht',
      'monthly_attendance': 'Monatliche Anwesenheit',
      'select_month_year': 'Monat & Jahr auswählen',
      'month_full_1': 'Januar',
      'month_full_2': 'Februar',
      'month_full_3': 'März',
      'month_full_4': 'April',
      'month_full_5': 'Mai',
      'month_full_6': 'Juni',
      'month_full_7': 'Juli',
      'month_full_8': 'August',
      'month_full_9': 'September',
      'month_full_10': 'Oktober',
      'month_full_11': 'November',
      'month_full_12': 'Dezember',
      'month_genitive_1': 'Januar',
      'month_genitive_2': 'Februar',
      'month_genitive_3': 'März',
      'month_genitive_4': 'April',
      'month_genitive_5': 'Mai',
      'month_genitive_6': 'Juni',
      'month_genitive_7': 'Juli',
      'month_genitive_8': 'August',
      'month_genitive_9': 'September',
      'month_genitive_10': 'Oktober',
      'month_genitive_11': 'November',
      'month_genitive_12': 'Dezember',
      'weekday_full_1': 'Montag',
      'weekday_full_2': 'Dienstag',
      'weekday_full_3': 'Mittwoch',
      'weekday_full_4': 'Donnerstag',
      'weekday_full_5': 'Freitag',
      'weekday_full_6': 'Samstag',
      'weekday_full_7': 'Sonntag',

      // Login
      'welcome_to_brandhrms': 'Willkommen bei BrandHRMS',
      'employee_login': 'Mitarbeiter-Login',
      'employee_id_or_email': 'Mitarbeiter-ID oder E-Mail',
      'password': 'Passwort',
      'remember_me': 'Angemeldet bleiben',
      'login': 'Anmelden',
      'error': 'Fehler',
      'submit_request': 'Antrag einreichen',
      'first_in': 'Erster Eingang',
      'last_out': 'Letzter Ausgang',
      'date': 'Datum',
      'current_distance': 'Aktuelle Entfernung',
      'allowed': 'Erlaubt',
      'breach_warning_return_prompt': 'Bitte kehren Sie in den Bürobereich zurück, um ein automatisches Austempeln zu vermeiden.',
      'verification_failed': 'Überprüfung fehlgeschlagen',
      'withdraw_leave_title': 'Urlaubsantrag zurückziehen?',
      'request_cancellation_title': 'Stornierung beantragen?',
      'withdraw_leave_confirm': 'Möchten Sie diesen Antrag wirklich zurückziehen? Er wird sofort storniert und die Tage werden gutgeschrieben.',
      'cancel_leave_confirm': 'Ihr Urlaub wurde bereits genehmigt. Eine Stornierung reicht einen Antrag zur Genehmigung bei Ihrer Führungskraft ein.',
      'application_withdrawn_success': 'Antrag erfolgreich zurückgezogen',
      'cancellation_submitted_success': 'Stornierungsantrag an Manager übermittelt',
      'cancellation_failed': 'Stornierungsantrag konnte nicht verarbeitet werden',
      'failed_apply_leave': 'Urlaubsantrag konnte nicht gesendet werden',
      'insufficient_balance': 'Unzureichendes Guthaben',
      'you_have': 'Sie haben',
      'days_remaining': 'Tage verbleibend',
      'requested': 'aber beantragt',
      'failed_load_month_attendance': 'Anwesenheitsdaten für den ausgewählten Monat konnten nicht geladen werden',
      'enter_credentials_prompt': 'Bitte geben Sie Ihre Mitarbeiter-ID oder E-Mail und Ihr Passwort ein',
      'login_failed': 'Anmeldung fehlgeschlagen. Bitte überprüfen Sie Ihre Zugangsdaten.',
      'device_locked_title': 'Geräteregistrierung erforderlich',
      'device_locked_msg': 'Dieses Konto ist dauerhaft an ein anderes Gerät gebunden. Wenn Sie Ihr Smartphone gewechselt haben, wenden Sie sich bitte an die Personalabteilung (HR), um Ihre Registrierung zurückzusetzen.',
      'ok': 'OK',
      'device_already_logged_in_title': 'Aktive Sitzung erkannt',
      'device_already_logged_in_msg': 'Sie sind bereits auf einem anderen Gerät angemeldet. Bitte melden Sie sich zuerst von diesem Gerät ab.',
      'session_expired_title': 'Sitzung beendet',
      'session_expired_msg': 'Ihre Sitzung wurde beendet, da Sie sich von einem anderen Gerät angemeldet haben oder Ihre Sitzung abgelaufen ist. Bitte melden Sie sich erneut an.',
      'background_location_title': 'Hintergrund-Standortzugriff',
      'background_location_desc': 'Um Ihre Arbeitszeit zuverlässig zu erfassen, wenn der Bildschirm gesperrt ist oder andere Apps verwendet werden, benötigt BrandHRMS die Berechtigung für den Hintergrundstandort. Bitte wählen Sie in der nächsten Abfrage "Immer zulassen".',
      'background_restricted_warning': 'Hintergrund-Standort ist eingeschränkt. Die Zeiterfassung kann pausieren, wenn der Bildschirm gesperrt ist.',
      'battery_optimization_title': 'Uneingeschränkte Akkunutzung empfohlen',
      'battery_optimization_desc': 'Um zu verhindern, dass Android die Zeiterfassung bei gesperrtem Bildschirm in den Ruhezustand versetzt, erlauben Sie bitte unbeschränkte Hintergrundaktivität für BrandHRMS.',
      'grant_permission': 'Berechtigung erteilen',
      'open_settings': 'Einstellungen öffnen',
      'outside_boundary': 'Außerhalb des Bereichs',
      'auto_checkout_in': 'Automatische Abmeldung in',
      'accuracy': 'Genauigkeit',
      'validating_server': 'Wird mit dem Backend-Server abgeglichen...',
      'terminate_other_device': 'Anmelden & anderes Gerät trennen',
      'terminate_other_device_prompt': 'Möchten Sie Ihr anderes Gerät trennen und sich hier anmelden?',

      // Holidays
      "New Year's Day": 'Neujahr',
      'Pongal': 'Pongal',
      'Thiruvalluvar Day': 'Thiruvalluvar-Tag',
      'Uzhavar Thirunal': 'Uzhavar Thirunal',
      'Republic Day': 'Tag der Republik',
      'Good Friday': 'Karfreitag',
      'May Day': 'Tag der Arbeit',
      'Independence Day': 'Unabhängigkeitstag',
      'Gandhi Jayanti': 'Gandhi Jayanti',
      'Ayutha Pooja': 'Ayutha Pooja',
      'Vijaya Dasami': 'Vijaya Dasami',
      'Deepavali': 'Deepavali (Diwali)',
      'Christmas': 'Weihnachten',
      'Ramzan (Id-ul-Fitr)': 'Ramadan (Eid al-Fitr)',
      'Bakrid': 'Opferfest (Bakrid)',
      'Bakrid (Eid al-Adha)': 'Opferfest (Eid al-Adha)',
      'Muharram': 'Muharram',
      'Milad-un-Nabi': 'Milad-un-Nabi',
      'Vinayakar Chathurthi': 'Ganesh Chaturthi',
      'Tamil New Year': 'Tamilisches Neujahr',
      'Tamil New Year / Dr. Ambedkar Jayanti': 'Tamilisches Neujahr / Dr. Ambedkar Jayanti',
      'Tamil New Year / Dr. B.R. Ambedkar Jayanti': 'Tamilisches Neujahr / Dr. B.R. Ambedkar Jayanti',

      // Location Verification & Actions
      'ok': 'OK',
      'check_out_verification': 'Ausstempel-Überprüfung',
      'location_verification': 'Standortüberprüfung',
      'verify_your_checkout': 'Überprüfen Sie Ihr Austempeln',
      'verify_your_location': 'Überprüfen Sie Ihren Standort',
      'loc_verify_checkout_desc': 'Wir benötigen Ihren aktuellen Standort, um zu überprüfen, ob Sie sich im zugewiesenen Büro ausstempeln.',
      'loc_verify_checkin_desc': 'Wir benötigen Ihren aktuellen Standort, um zu überprüfen, ob Sie sich in Ihrem zugewiesenen Büro befinden.',
      'verify_and_checkout': 'Überprüfen & Austempeln',
      'verify_and_checkin': 'Überprüfen & Einstempeln',
      'secure_geofence_desc': 'Ihr Standort wird zur Anwesenheitserfassung sicher anhand des Geofence-Radius Ihres Büros überprüft.',
      'server_time': 'Serverzeit',
      'distance_to_office': 'Entfernung zum Büro',
      'office_geofence': 'Büro-Geofence',
      'checkout_verified_msg': 'Ihr Austempeln wurde überprüft und erfasst.',
      'checkin_verified_msg': 'Ihr Einstempeln wurde überprüft und erfasst.',
      'location_not_checked': 'Standort nicht überprüft',
      'tap_button_to_verify': 'Tippen Sie auf die Schaltfläche, um Ihren Standort zu überprüfen und die Anwesenheit zu übermitteln.',
      'acquiring_gps': 'GPS-Standort wird ermittelt...',
      'gps_wait_precision': 'Bitte warten Sie, während wir hochpräzise Koordinaten von Ihrem Gerät abrufen.',
      'turn_on_gps_retry': 'Bitte schalten Sie Standort/GPS ein und versuchen Sie es erneut.',
      'location_permission_denied': 'Standortberechtigung verweigert',
      'allow_location_retry': 'Erlauben Sie die Standortberechtigung und versuchen Sie es erneut.',
      'location_permission_blocked': 'Standortberechtigung blockiert',
      'enable_location_settings': 'Bitte aktivieren Sie die Standortberechtigung in den Telefoneinstellungen.',
      'verifying_office_geofence': 'Überprüfung mit dem Büro-Geofence...',
      'err_accuracy_threshold': 'GPS-Genauigkeit überschreitet den maximal zulässigen Schwellenwert von 100 Metern',
      'err_outside_radius': 'Aktueller Standort liegt außerhalb des Bürobereichs',
      'err_active_session_exists': 'Eine aktive Anwesenheitssitzung ist bereits geöffnet',
      'err_no_active_session': 'Keine aktive Anwesenheitssitzung zum Ausstempeln gefunden',
      'err_stale_gps': 'GPS-Zeitstempel ist älter als 30 Sekunden',
      'err_device_already_logged_in': 'Sie sind bereits auf einem anderen Gerät angemeldet. Bitte melden Sie sich zuerst von diesem Gerät ab.',
      'err_connect_failed': 'Verbindung zum Anwesenheitsserver fehlgeschlagen. Bitte erneut versuchen.',
      'err_checkin_failed': 'Überprüfung der Einstempelung fehlgeschlagen.',
      'err_checkout_failed': 'Überprüfung der Ausstempelung fehlgeschlagen.',
      // App Tutorial
      'app_tutorial': 'App-Tutorial',
      'exit_tutorial': 'Tutorial beenden',
      'tut_voice_toggle': 'Sprachausgabe umschalten',
      'tut_pause': 'Tutorial pausieren',
      'tut_resume': 'Tutorial fortsetzen',
      'tut_paused': 'Pausiert',
      'tut_mock_mode_pill': 'DEMO-DATEN',
      'tut_replay': 'Wiederholen',
      'tut_done_title': 'App-Tutorial abgeschlossen!',
      'tut_done_desc': 'Sie haben den gesamten BrandHRMS-Ablauf von der Anmeldung bis zur Abmeldung gesehen. Tippen Sie auf Tutorial beenden, um zurückzukehren.',
      'tut_previous': 'Zurück',
      'tut_next': 'Weiter',
      'tut_finish': 'Fertig',
      'tut_badge_auth': 'Anmeldung',
      'tut_badge_dashboard': 'Übersicht',
      'tut_badge_geofence': 'Geofencing',
      'tut_badge_checkin': 'Einstempeln',
      'tut_badge_checkout': 'Ausstempeln',
      'tut_badge_history': 'Verlauf',
      'tut_badge_leave': 'Urlaub',
      'tut_badge_ai': 'KI & Sprache',
      'tut_badge_profile': 'Profil & Mehr',
      'tut_step1_title': '1. Anmeldedaten eingeben',
      'tut_step1_desc': 'Mitarbeitende melden sich mit Mitarbeiter-ID oder E-Mail und Passwort an, um ihr Konto zu verifizieren und ihr Büro zu laden.',
      'tut_step2_title': '2. Sichere Anmeldung & Sitzungsschutz',
      'tut_step2_desc': 'Beim Anmelden auf einem zweiten Gerät wird eine offene Schicht auf dem vorherigen Gerät automatisch sicher ausgestempelt.',
      'tut_step3_title': '3. Tägliches Schicht-Dashboard',
      'tut_step3_desc': 'Das Dashboard zeigt die Live-Uhr, tägliche Arbeitszeit, Pausen sowie die Schaltflächen zum Ein- und Ausstempeln.',
      'tut_step4_title': '4. Zugewiesenes Büro & Geofence-Radius',
      'tut_step4_desc': 'Jedem Mitarbeitenden ist ein Büro mit einem konfigurierten Geofence-Radius (Standard 10 Meter) zugewiesen.',
      'tut_step5_title': '5. GPS-Prüfung beim Einstempeln',
      'tut_step5_desc': 'Beim Einstempeln werden GPS-Koordinaten, Genauigkeit (<= 100 m) und Entfernung innerhalb des 10-m-Büroradius geprüft.',
      'tut_step6_title': '6. Aktive Schicht & Bürostatus',
      'tut_step6_desc': 'Nach dem Einstempeln läuft der Arbeitszeitzähler, während der Geofence-Monitor den Aufenthalt im Büro überwacht.',
      'tut_step7_title': '7. Szenario: GPS ist ausgeschaltet',
      'tut_step7_desc': 'Wird GPS deaktiviert, erscheint ein Warnhinweis, damit der Mitarbeitende den Standortdienst wieder einschaltet.',
      'tut_step8_title': '8. Szenario: Außerhalb Radius & Auto-Checkout',
      'tut_step8_desc': 'Beim Verlassen des 10-m-Radius startet ein 120-Sekunden-Timer. Ohne Rückkehr erfolgt ein automatischer Check-out mit Telegram-HR-Hinweis.',
      'tut_step9_title': '9. Ausstempeln & Mitternachts-Übertrag',
      'tut_step9_desc': 'Ausstempeln speichert die Gesamtarbeitszeit. Nachtschichten über Mitternacht werden automatisch als fortlaufend markiert.',
      'tut_step10_title': '10. Anwesenheitsverlauf & Fehlzeit',
      'tut_step10_desc': 'Im Verlauf sehen Mitarbeitende tägliche Zeiten, Standorte sowie den Status PRESENT, SHORTFALL (unter 8 Std.) oder Überstunden.',
      'tut_step11_title': '11. Jährliches Urlaubsguthaben',
      'tut_step11_desc': 'Der Tab Urlaub zeigt die aktuellen Resttage für Casual Leave (12 T.), Sick Leave (8 T.) und Paid Leave (15 T.).',
      'tut_step12_title': '12. Urlaubsregeln, Attest & Stornierung',
      'tut_step12_desc': 'CL erlaubt maximal 1 Tag pro Monat, SL über 2 Tage erfordert ein ärztliches Attest und genehmigter Urlaub nutzt zweistufige Stornierung.',
      'tut_step13_title': '13. Mehrsprachiger KI-HR-Chatbot',
      'tut_step13_desc': 'Das schwebende Roboter-Symbol beantwortet Fragen zu Urlaubsresttagen und Status anhand echter Datenbankwerte.',
      'tut_step14_title': '14. Schwebender Sprach-Assistent',
      'tut_step14_desc': 'Über das Mikrofon-Symbol lassen sich Urlaubsanträge per Sprache in vier Sprachen einreichen und bestätigen.',
      'tut_step15_title': '15. Mehr-Seitenmenü',
      'tut_step15_desc': 'Das Mehr-Menü zeigt Aktiv-Status, Rolle, Profil-Link und dieses App-Tutorial jederzeit auf Abruf.',
      'tut_step16_title': '16. Profil, Sprachen & Abmelden',
      'tut_step16_desc': 'Im Profil können Mitarbeitende zwischen Deutsch, Englisch und Belarussisch wechseln, ihr Foto ändern oder sich sicher abmelden.',
    },

    AppLanguage.belarusian: {
      // General & Bottom Nav
      'dashboard': 'Галоўная',
      'attendance': 'Наведвальнасць',
      'nav_attendance': 'Наведванне',
      'leaves': 'Адпачынак',
      'menu': 'Меню',
      'more': 'Больш',
      'details': 'Дэталі',
      'brand_crock_part1': 'БРЭНД',
      'brand_crock_part2': 'КРОК',
      'brand_crock': 'Брэнд Крок',
      'brandcrock_office': 'Офіс BrandCrock',
      'profile': 'Профіль',
      'my_profile': 'Мой профіль',
      'profile_photo': 'Фота профілю',
      'change_profile_photo': 'Змяніць фота профілю',
      'choose_from_gallery': 'Выбраць з галерэі',
      'remove_photo': 'Выдаліць фота',
      'photo_updated': 'Фота профілю паспяхова абноўлена',
      'photo_removed': 'Фота профілю выдалена',
      'logout': 'Выйсці',
      'change': 'Змяніць',
      'cancel': 'Адмена',
      'back_to_dashboard': 'Назад на галоўную',

      // Profile Screen
      'employee_information': 'Інфармацыя пра супрацоўніка',
      'employee_id': 'ID супрацоўніка',
      'email': 'Электронная пошта',
      'status': 'Статус',
      'active': 'Актыўны',
      'inactive': 'Неактыўны',
      'role': 'Роля',
      'EMPLOYEE': 'Супрацоўнік',
      'Employee': 'Супрацоўнік',
      'ADMIN': 'Адміністратар',
      'HR': 'HR',
      'work_information': 'Працоўная інфармацыя',
      'work_address': 'Працоўны адрас',
      'assigned_office': 'Прызначаны офіс',
      'geofence_radius': 'Радыус геазоны',
      'work_timezone': 'Часавы пояс',
      'meters': 'метраў',
      'app_preferences': 'Налады праграмы',
      'language_preferences': 'Налады мовы',
      'Language preferences': 'Налады мовы',
      'language': 'Мова',
      'language_selection': 'Выбар мовы',
      'choose_language': 'Выберыце мову',
      'choose_language_desc': 'Абярыце зручную для вас мову інтэрфейсу праграмы',
      'language_updated': 'Мова паспяхова зменена на беларускую',

      // Dashboard
      'welcome_back': 'З вяртаннем',
      'good_morning': 'Добрай раніцы',
      'good_afternoon': 'Добры дзень',
      'good_evening': 'Добры вечар',
      'check_in': 'Прыход',
      'check_out': 'Сыход',
      'Check-in': 'Прыход',
      'Check-out': 'Сыход',
      'Check In': 'Прыход',
      'Check Out': 'Сыход',
      'checked_in': 'Адзначаны прыход',
      'checked_out': 'Адзначаны сыход',
      'carried_over_shift': 'Перанесенная змена',
      'overnight_shift': 'Начная змена',
      'overnight_badge': 'Начная змена (+1 дзень)',
      'next_day': '+1 дзень',
      'todays_attendance': 'Сённяшняя наведвальнасць',
      'working_hours': 'Працоўны час',
      'overtime': 'Панаурочныя',
      'overtime_badge': 'ПУ',
      'regular_hours': 'Звычайныя гадзіны',
      'current_location': 'Бягучае месцазнаходжанне',
      'inside_office': 'У офісе',
      'outside_office': 'Па-за офісам',
      'quick_actions': 'Хуткія дзеянні',
      'view_history': 'Паглядзець гісторыю',
      'confirm_check_in': 'Пацвердзіць прыход',
      'confirm_check_out': 'Пацвердзіць сыход',
      'refresh': 'Абнавіць',
      'daily_effort': 'Дзённая праца',
      'monthly_effort': 'Месячная праца',
      'total_break_hours': 'Час перапынку',
      'not_checked_in': 'Не на працы',
      'verifying_location': 'Праверка месцазнаходжання...',
      'geofence_status': 'Статус геазоны',
      // Dashboard UI & Statuses
      'actions': 'Дзеянні',
      'today_login_status': 'Сённяшні статус уваходу',
      'tap_to_view_logs': 'Націсніце, каб убачыць сённяшнія запісы',
      'no_logs_today': 'Сёння яшчэ няма запісаў.',
      'logs_recorded_today': 'запісаў зафіксавана сёння',
      'log_recorded_today': 'запіс зафіксаваны сёння',
      'carried_over_shift_from': 'Актыўная начная змена перанесена з',
      'out_of_office_radius': 'Па-за радыусам офіса!',
      'out_of_radius_banner_desc': 'Па-за радыусам офіса > 2 хв. Націсніце на званочак для падрабязнасцей.',
      'gps_disabled_banner': 'GPS-месцазнаходжанне адключана. Калі ласка, уключыце геалакацыю на прыладзе.',
      'enable_gps_prompt': 'Калі ласка, уключыце GPS / службы геалакацыі на тэлефоне.',
      'Please enable GPS / Location services on your phone.': 'Калі ласка, уключыце GPS / службы геалакацыі на тэлефоне.',
      'Please enable GPS/Location services on your phone': 'Калі ласка, уключыце GPS / службы геалакацыі на тэлефоне.',
      'Location service is disabled': 'Служба геалакацыі адключана',
      'Unable to acquire GPS signal. Please ensure Location is enabled.': 'Немагчыма атрымаць сігнал GPS. Калі ласка, пераканайцеся, што геалакацыя ўключана.',
      'notifications': 'Апавяшчэнні',
      'clear_all': 'Ачысціць усё',
      'no_new_notifications': 'Няма новых апавяшчэнняў',
      'automatic_checkout': 'Аўтаматычны сыход',
      'automatic_checkout_notice': 'Паведамленне пра аўтаматычны сыход',
      'automatic_checkout_dialog_msg': 'Ваша бягучае месцазнаходжанне знаходзіцца па-за наладжаным радыусам офіса. Таму сістэма аўтаматычна адзначыла сыход. Калі ласка, адзначце прыход зноў, калі будзеце ў межах офіса.',
      'understood': 'Зразумела',
      'unavailable': 'Недаступна',
      'Unavailable': 'Недаступна',
      'off_site': 'Па-за офісам',
      'Off-Site': 'Па-за офісам',
      'warning': 'Папярэджанне',
      'Warning': 'Папярэджанне',
      'gps_lost': 'GPS страчаны',
      'GPS Lost': 'GPS страчаны',
      'gps_off': 'GPS адключаны',
      'GPS Off': 'GPS адключаны',
      'ready': 'Гатова',
      'Ready': 'Гатова',
      'in_office': 'У офісе',
      'In Office': 'У офісе',
      'remote': 'Дыстанцыйна',
      'Remote': 'Дыстанцыйна',
      'completed': 'Завершана',
      'Completed': 'Завершана',
      'weak_gps': 'Слабы GPS',
      'Weak GPS': 'Слабы GPS',
      'failed': 'Памылка',
      'Failed': 'Памылка',
      'outside_radius': 'Па-за радыусам',
      'Outside Radius': 'Па-за радыусам',
      'loc_subtext_validate_upon_checkin': 'Месцазнаходжанне будзе праверана пры прыходзе',
      'loc_subtext_offsite_verified': 'Прыход актыўны • Праверана па-за офісам',
      'loc_subtext_gps_on': 'Калі ласка, пераканайцеся, што GPS уключаны',
      'loc_subtext_check_in_again': 'Адзначце прыход зноў для праверкі месца',
      'loc_subtext_offsite_enabled': 'Прыход па-за офісам уключаны • Каардынаты будуць запісаны',
      'loc_subtext_checkin_verified': 'Прыход пацверджаны серверам',
      'loc_subtext_coords_captured': 'Прыход запісаны • Каардынаты зафіксаваны',
      'loc_subtext_checkout_verified': 'Сыход пацверджаны серверам',
      'checked_in_successfully': 'Прыход паспяхова адзначаны',
      'checked_out_successfully': 'Сыход паспяхова адзначаны',
      'location_permission_required': 'Для адзнакі наведвальнасці неабходны доступ да геалакацыі.',


      // Leave Management
      'my_leaves': 'Мае водпускі',
      'leave_balance': 'Баланс адпачынку',
      'application_history': 'Гісторыя заявак',
      'all_requests': 'Усе заяўкі',
      'pending': 'На разглядзе',
      'approved': 'Ухвалена',
      'rejected': 'Адхілена',
      'withdrawn': 'Адазвана',
      'cancel_requested': 'Запытана адмена',
      'cancelled': 'Адменена',
      'no_leave_requests': 'Заявак на адпачынак не знойдзена',
      'no_requests_filter': 'Няма заявак для абранага фільтра',
      'tap_apply_leave': 'Націсніце «Падаць заяўку» ніжэй, каб стварыць запыт',
      'from_date': 'З даты',
      'to_date': 'Па дату',
      'duration': 'Працягласць',
      'applied_on': 'Пададзена',
      'applying_to': 'Каму',
      'cc_to': 'Копія',
      'reason': 'Прычына',
      'manager_remarks': 'Заўвагі кіраўніка',
      'leave_balances': 'Баланс адпачынкаў',
      'apply_leave': 'Падаць заяўку',
      'select_leave_type': 'Абярыце тып адпачынку',
      'reason_for_leave': 'Прычына адпачынку',
      'submit_application': 'Адправіць заяўку',
      'withdraw': 'Адазваць',
      'withdraw_application': 'Адазваць заяўку',
      'request_cancellation': 'Запытаць адмену',
      'day': 'дзень',
      'days': 'дзён',
      'Days': 'дзён',
      'days_left': 'дзён засталося',
      'history': 'Гісторыя',
      'History': 'Гісторыя',
      'allocated': 'Выдзелена',
      'Allocated': 'Выдзелена',
      'used': 'Выкарыстана',
      'Used': 'Выкарыстана',
      'available': 'Даступна',
      'Available': 'Даступна',
      'Casual Leave': 'Казуальны адпачынак',
      'Paid Leave': 'Аплачваны адпачынак',
      'Sick Leave': 'Бальнічны',
      'casual_leave': 'Казуальны адпачынак',
      'paid_leave': 'Аплачваны адпачынак',
      'sick_leave': 'Бальнічны',
      'filtered_by': 'Фільтр па',
      'rule_cl': 'Максімум 1 дзень на заяўку • Неадкладныя асабістыя справы',
      'rule_sl': 'Медыцынская даведка патрабуецца больш чым на 2 дні запар',
      'rule_pl': 'Прывілеяваны водпуск для планаванага адпачынку і сямейных падзей',
      'rule_standard': 'Штогадовая норма для стандартнага права супрацоўніка',
      'show_all_requests': 'Паказаць усе заяўкі',
      'Show All Requests': 'Паказаць усе заяўкі',
      'back': 'Назад',
      'Back': 'Назад',
      'total_duration': 'Агульная працягласць',
      'apply_for_leave': 'Падаць заяўку на адпачынак',
      'leave_type': 'Тып адпачынку',
      'add': 'Дадаць',
      'Add': 'Дадаць',
      'cl_policy_banner': 'Казуальны адпачынак: макс. 1 дзень • 1 заяўка на каляндарны месяц',
      'sl_policy_banner': 'Медыцынская даведка патрабуецца пры бальнічным больш за 2 дні',
      'half_day_leave': 'Палова дня адпачынку',
      'half_day_desc': 'Спісанне 0,5 дня за няпоўную змену',
      'session_1_am': 'Змена 1 (Раніца)',
      'session_2_pm': 'Змена 2 (Дзень)',
      'reason_hint': 'напр., візіт да лекара, сямейная падзея, асабістыя справы...',
      'attach_file': 'Далучыць файл',
      'file_selected': '1 файл абраны',
      'optional_file_types': 'Неабавязкова (PDF або выява)',
      'mandatory_file_types': 'Абавязкова (PDF або выява)',
      'upload_supporting_doc': 'Загрузіць пацвярджальны дакумент',
      'upload_size_limit': 'PDF або выявы да 10 МБ',
      'browse': 'Агляд',
      'submit_leave_request': 'Адправіць заяўку на адпачынак',
      'add_cc': 'Дадаць копію',
      'add_cc_desc': 'Увядзіце імя або пошту калегі для апавяшчэння:',
      'add_cc_hint': 'напр. Аліса Сміт, HR',
      'leave_applied_success': 'Заяўка на адпачынак паспяхова адпраўлена!',
      'error_select_leave_type': 'Калі ласка, абярыце тып адпачынку',
      'error_provide_reason': 'Калі ласка, укажыце прычыну адпачынку',
      'error_cl_max_1_day': 'Казуальны адпачынак не можа перавышаць 1 дзень на заяўку.',
      'error_sl_attachment_required': 'Калі ласка, прымацуйце медыцынскую даведку для бальнічнага больш за 2 дні.',
      'error_file_too_large': 'Абраны файл перавышае ліміт 10 МБ.',
      'error_pick_file': 'Не ўдалося выбраць файл. Паспрабуйце зноў.',
      'attachment': 'Далучэнне',
      'view_attachment': 'Праглядзець файл',
      'view_full_screen': 'Прагляд на ўвесь экран',
      'tap_to_zoom': 'Націсніце для павелічэння',
      'zoom_hint': 'Звядзіце або развядзіце пальцы для маштабавання',
      'download': 'Спампаваць',
      'downloading': 'Спампоўваецца...',
      'download_failed': 'Памылка спампоўкі',
      'file_saved_successfully': 'Файл паспяхова захаваны',
      'uploading_file': 'Загрузка файла...',
      'error_upload_failed': 'Не ўдалося загрузіць файл. Паспрабуйце зноў.',
      'change_file': 'Змяніць файл',
      'remove_file': 'Выдаліць файл',
      'replacing_file': 'Замена файла...',
      'removing_file': 'Выдаленне файла...',
      'attachment_updated': 'Далучэнне паспяхова абноўлена',
      'attachment_removed': 'Далучэнне паспяхова выдалена',
      'add_more_documents': 'Дадаць больш дакументаў',
      'adding_document': 'Даданне дакумента...',
      'document_added': 'Дакумент паспяхова дададзены',
      'confirm_remove_attachment': 'Вы сапраўды хочаце выдаліць пацвярджальны дакумент з гэтай заяўкі?',
      'confirm_remove_this_attachment': 'Вы сапраўды хочаце выдаліць гэты дакумент?',

      // Leave Reasons & Manager Remarks
      'reason_doctor_appointment': 'Візіт да лекара',
      'reason_medical_checkup': 'Медыцынскі агляд',
      'reason_medical_recovery': 'Медыцынскае аднаўленне',
      'reason_medical_emergency': 'Неадкладная медыцынская дапамога',
      'reason_fever': 'Гарачка / Тэмпература',
      'reason_headache': 'Моцны галаўны боль',
      'reason_sick': 'Хвароба / Дрэннае самаадчуванне',
      'reason_personal_work': 'Асабістыя справы',
      'reason_personal_leave': 'Асабістыя прычыны',
      'reason_family_function': 'Сямейная падзея / свята',
      'reason_family_emergency': 'Сямейная неадкладнасць',
      'reason_home_emergency': 'Хатняя неадкладнасць',
      'reason_wedding': 'Наведванне вяселля',
      'reason_vacation': 'Планаваны водпуск',
      'reason_travel': 'Паездка / Па-за горадам',

      'remark_approved': 'Ухвалена кіраўніком',
      'remark_auto_approved': 'Аўтаматычна ўхвалена сістэмай',
      'remark_rejected': 'Адхілена кіраўніком',
      'remark_cancelled': 'Адмена ўхвалена',
      'cancellation_pending_approval': 'Адмена чакае ўхвалення кіраўніком',
      'month_1': 'студз',
      'month_2': 'лют',
      'month_3': 'сак',
      'month_4': 'крас',
      'month_5': 'мая',
      'month_6': 'чэрв',
      'month_7': 'ліп',
      'month_8': 'жнів',
      'month_9': 'вер',
      'month_10': 'кастр',
      'month_11': 'ліст',
      'month_12': 'снеж',

      // Attendance History & Calendar
      'attendance_history': 'Гісторыя наведвальнасці',
      'calendar': 'Каляндар',
      'attendance_calendar': 'Каляндар',
      'attendance_ledger': 'Журнал наведвальнасці',
      'ledger_date': 'Дата',
      'first_check_in': 'Першы ўваход',
      'last_check_out': 'Апошні выхад',
      'view_details': 'Паглядзець дэталі',
      'no_records_for_day': 'Для гэтага дня не знойдзена запісаў аб наведвальнасці.',
      'close': 'Закрыць',
      'tap_to_view_calendar': 'Націсніце, каб убачыць каляндар і дэталі',
      'tap_to_view_ledger': 'Націсніце, каб убачыць месячны журнал',
      'tap_to_collapse': 'Націсніце, каб згарнуць',
      'previous_month': 'Папярэдні месяц',
      'next_month': 'Наступны месяц',
      'SUN': 'НД',
      'MON': 'ПН',
      'TUE': 'АЎ',
      'WED': 'СР',
      'THU': 'ЧЦ',
      'FRI': 'ПТ',
      'SAT': 'СБ',
      'present': 'Прысутнічаў',
      'shortfall': 'Дэфіцыт працоўнага часу',
      'label_shortfall': 'ДФ',
      'short_by': 'Нястача',
      'shortfall_notice': 'Стандартная 8-гадзінная норма не выканана',
      'shortfall_days': 'Дні з дэфіцытам',
      'absent': 'Адсутнічаў',
      'holiday': 'Свята',
      'week_off': 'Выхадны',
      'label_present': 'П',
      'label_absent': 'А',
      'label_holiday': 'С',
      'label_week_off': 'В',
      'wo_worked': 'В Працаваў',
      'present_week_off_duty': 'Прысутнічаў (Дзяжурства ў выхадны)',
      'scheduled_week_off_active_work': 'Планавы выхадны • Зафіксавана як актыўная праца',
      'continuous_shift_from': 'Непарыўная змена перанесена з',
      'continuous_shift': 'Непарыўная змена',
      'P': 'П',
      'A': 'А',
      'H': 'С',
      'WO': 'В',
      'upcoming': 'Будучы',
      'half_day': 'Палова дня',
      'on_leave': 'У адпачынку',
      'on_approved_leave': 'У зацверджаным водпуску',
      'on_leave_today': 'Сёння ў водпуску',
      'checkin_blocked_on_leave': 'У вас сёння зацверджаны водпуск. Адзнака прыходу забароненая.',
      'general_shift': 'Асноўная змена (10:00 - 19:00)',
      'scheduled_week_off': 'Планавы выхадны',
      'govt_holiday': 'Дзяржаўнае свята',
      'not_marked': 'Не адзначана',
      'active_now': 'Зараз актыўны',
      'total': 'Усяго',
      'total_work_time': 'Агульны час працы',
      'time_log': 'Журнал часу',
      'log_session': 'Сесія журнала',
      'log_sessions': 'Сесіі журнала',
      'session': 'Сесія',
      'active_not_checked_out': 'Актыўны (Яшчэ не адзначаны сыход)',
      'unit_day': 'д',
      'unit_hr': 'г',
      'unit_min': 'хв',
      'unit_sec': 'с',
      'out_of_radius': 'Па-за радыусам',
      'check_in_location': 'Месца прыходу',
      'check_out_location': 'Месца сыходу',
      'select_month': 'Выберыце месяц',
      'view_full_records_desc': 'Прагляд поўных запісаў прыходу/сыходу за гэты месяц',
      'monthly_attendance_log': 'Штомесячны журнал наведвальнасці',
      'present_days': 'Дні прысутнасці',
      'total_sessions': 'Усяго сесій',
      'total_work': 'Агульная праца',
      'no_attendance_records': 'Запісаў наведвальнасці не знойдзена за',
      'filter': 'Фільтр',
      'view': 'Прагляд',
      'monthly_attendance': 'Штомесячная наведвальнасць',
      'select_month_year': 'Выберыце месяц і год',
      'month_full_1': 'Студзень',
      'month_full_2': 'Люты',
      'month_full_3': 'Сакавік',
      'month_full_4': 'Красавік',
      'month_full_5': 'Май',
      'month_full_6': 'Чэрвень',
      'month_full_7': 'Ліпень',
      'month_full_8': 'Жнівень',
      'month_full_9': 'Верасень',
      'month_full_10': 'Кастрычнік',
      'month_full_11': 'Лістапад',
      'month_full_12': 'Снежань',
      'month_genitive_1': 'студзеня',
      'month_genitive_2': 'лютага',
      'month_genitive_3': 'сакавіка',
      'month_genitive_4': 'красавіка',
      'month_genitive_5': 'мая',
      'month_genitive_6': 'чэрвеня',
      'month_genitive_7': 'ліпеня',
      'month_genitive_8': 'жніўня',
      'month_genitive_9': 'верасня',
      'month_genitive_10': 'кастрычніка',
      'month_genitive_11': 'лістапада',
      'month_genitive_12': 'снежня',
      'weekday_full_1': 'Панядзелак',
      'weekday_full_2': 'Аўторак',
      'weekday_full_3': 'Серада',
      'weekday_full_4': 'Чацвер',
      'weekday_full_5': 'Пятніца',
      'weekday_full_6': 'Субота',
      'weekday_full_7': 'Нядзеля',

      // Login
      'welcome_to_brandhrms': 'Сардэчна запрашаем у BrandHRMS',
      'employee_login': 'Уваход для супрацоўнікаў',
      'employee_id_or_email': 'ID супрацоўніка або пошта',
      'password': 'Пароль',
      'remember_me': 'Запомніць мяне',
      'login': 'Увайсці',
      'error': 'Памылка',
      'submit_request': 'Адправіць запыт',
      'first_in': 'Першы прыход',
      'last_out': 'Апошні сыход',
      'date': 'Дата',
      'current_distance': 'Бягучая адлегласць',
      'allowed': 'Дазволена',
      'breach_warning_return_prompt': 'Калі ласка, вярніцеся ў межы офіса, каб пазбегнуць аўтаматычнага сыходу.',
      'verification_failed': 'Праверка не атрымалася',
      'withdraw_leave_title': 'Адазваць заяву на адпачынак?',
      'request_cancellation_title': 'Запытаць адмену адпачынку?',
      'withdraw_leave_confirm': 'Вы сапраўды хочаце адазваць гэтую заяву? Яна будзе неадкладна адменена, а дні вернуты.',
      'cancel_leave_confirm': 'Ваш адпачынак ужо ўзгоднены. Пры адмене будзе накіраваны запыт кіраўніку на зацвярджэнне.',
      'application_withdrawn_success': 'Заява паспяхова адклікана',
      'cancellation_submitted_success': 'Запыт на адмену накіраваны кіраўніку',
      'cancellation_failed': 'Не ўдалося апрацаваць запыт на адмену',
      'failed_apply_leave': 'Не ўдалося падаць заяву на адпачынак',
      'insufficient_balance': 'Недастаткова дзён',
      'you_have': 'У вас ёсць',
      'days_remaining': 'дзён засталося',
      'requested': 'але запытана',
      'failed_load_month_attendance': 'Не ўдалося загрузіць дадзеныя наведвальнасці за абраны месяц',
      'enter_credentials_prompt': 'Калі ласка, увядзіце ID супрацоўніка або Email і пароль',
      'login_failed': 'Памылка ўваходу. Калі ласка, праверце ўведзеныя дадзеныя.',
      'device_locked_title': 'Патрабуецца рэгістрацыя прылады',
      'device_locked_msg': 'Гэты ўліковы запіс прывязаны да іншай прылады. Калі вы змянілі тэлефон або страцілі доступ, калі ласка, звярніцеся ў аддзел кадраў (HR) для скіду прывязкі прылады.',
      'ok': 'Добра',
      'device_already_logged_in_title': 'Выяўлены актыўны сеанс',
      'device_already_logged_in_msg': 'Вы ўжо ўвайшлі ў сістэму на іншай прыладзе. Калі ласка, спачатку выйдзіце з гэтай прылады.',
      'session_expired_title': 'Сеанс завершаны',
      'session_expired_msg': 'Ваш сеанс быў завершаны, бо вы ўвайшлі з іншай прылады альбо скончыўся тэрмін дзеяння сеанса. Калі ласка, увайдзіце зноў.',
      'background_location_title': 'Доступ да месцазнаходжання ў фонавым рэжыме',
      'background_location_desc': 'Для дакладнага ўліку працоўнага часу, калі экран заблакаваны альбо пры пераключэнні праграм, BrandHRMS патрабуе дазволу на вызначэнне месцазнаходжання ў фонавым рэжыме. Калі ласка, абярыце "Дазваляць заўсёды".',
      'background_restricted_warning': 'Фонавае месцазнаходжанне абмежавана. Маніторынг змены можа спыніцца пры заблакаваным экране.',
      'battery_optimization_title': 'Рэкамендуецца неабмежаваная праца ад батарэі',
      'battery_optimization_desc': 'Каб Android не спыняў маніторынг змены пры заблакаваным экране, дазвольце неабмежаваную фонавую актыўнасць для BrandHRMS.',
      'grant_permission': 'Даць дазвол',
      'open_settings': 'Адкрыць налады',
      'outside_boundary': 'Па-за межамі офіса',
      'auto_checkout_in': 'Аўтаматычны выхад праз',
      'accuracy': 'Дакладнасць',
      'validating_server': 'Праверка на серверы...',
      'terminate_other_device': 'Увайсці і адключыць іншую прыладу',
      'terminate_other_device_prompt': 'Ці хочаце вы адключыць іншую прыладу і ўвайсці тут?',

      // Holidays
      "New Year's Day": 'Новы год',
      'Pongal': 'Понгал',
      'Thiruvalluvar Day': 'Дзень Цірувалувара',
      'Uzhavar Thirunal': 'Ужавар Цірунал',
      'Republic Day': 'Дзень Рэспублікі',
      'Good Friday': 'Вялікая пятніца',
      'May Day': 'Дзень працы',
      'Independence Day': 'Дзень незалежнасці',
      'Gandhi Jayanti': 'Гандзі Джаянці',
      'Ayutha Pooja': 'Аюта Пуджа',
      'Vijaya Dasami': 'Віджая Дасамі',
      'Deepavali': 'Дзівалі (Дзіпавалі)',
      'Christmas': 'Раство',
      'Ramzan (Id-ul-Fitr)': 'Рамазан (Ураза-байрам)',
      'Bakrid': 'Курбан-байрам',
      'Bakrid (Eid al-Adha)': 'Курбан-байрам',
      'Muharram': 'Мухарам',
      'Milad-un-Nabi': 'Мілад ан-Набі',
      'Vinayakar Chathurthi': 'Вінаяка Чатурці',
      'Tamil New Year': 'Тамільскі Новы год',
      'Tamil New Year / Dr. Ambedkar Jayanti': 'Тамільскі Новы год / Дзень д-ра Амбедкара',
      'Tamil New Year / Dr. B.R. Ambedkar Jayanti': 'Тамільскі Новы год / Дзень д-ра Амбедкара',

      // Location Verification & Actions
      'ok': 'ОК',
      'check_out_verification': 'Праверка сыходу',
      'location_verification': 'Праверка месцазнаходжання',
      'verify_your_checkout': 'Пацвердзіце ваш сыход',
      'verify_your_location': 'Пацвердзіце ваша месцазнаходжанне',
      'loc_verify_checkout_desc': 'Нам патрэбна ваша бягучае месцазнаходжанне, каб пацвердзіць, што вы адзначаеце сыход у прызначаным офісе.',
      'loc_verify_checkin_desc': 'Нам патрэбна ваша бягучае месцазнаходжанне, каб праверыць, ці знаходзіцеся вы ў прызначаным офісе.',
      'verify_and_checkout': 'Праверыць і адзначыць сыход',
      'verify_and_checkin': 'Праверыць і адзначыць прыход',
      'secure_geofence_desc': 'Ваша месцазнаходжанне бяспечна правяраецца па радыусе геазоны офіса для ўліку наведвальнасці.',
      'server_time': 'Час сервера',
      'distance_to_office': 'Адлегласць да офіса',
      'office_geofence': 'Геазона офіса',
      'checkout_verified_msg': 'Ваш сыход быў правераны і зафіксаваны.',
      'checkin_verified_msg': 'Ваш прыход быў правераны і зафіксаваны.',
      'location_not_checked': 'Месцазнаходжанне не праверана',
      'tap_button_to_verify': 'Націсніце кнопку, каб праверыць месцазнаходжанне і адправіць наведвальнасць.',
      'acquiring_gps': 'Вызначэнне месцазнаходжання па GPS...',
      'gps_wait_precision': 'Калі ласка, пачакайце, пакуль мы атрымліваем высокадакладныя каардынаты з вашай прылады.',
      'turn_on_gps_retry': 'Калі ласка, уключыце геалакацыю/GPS і паспрабуйце зноў.',
      'location_permission_denied': 'Дазвол на геалакацыю адхілены',
      'allow_location_retry': 'Дайце дазвол на вызначэнне месцазнаходжання і паспрабуйце зноў.',
      'location_permission_blocked': 'Дазвол на геалакацыю заблакіраваны',
      'enable_location_settings': 'Калі ласка, уключыце дазвол на вызначэнне месцазнаходжання ў наладах тэлефона.',
      'verifying_office_geofence': 'Праверка па геазоне офіса...',
      'err_accuracy_threshold': 'Дакладнасць GPS перавышае максімальна дапушчальны парог у 100 метраў',
      'err_outside_radius': 'Бягучае месцазнаходжанне знаходзіцца па-за межамі офіса',
      'err_active_session_exists': 'Актыўная сесія наведвальнасці ўжо адкрыта',
      'err_no_active_session': 'Не знойдзена актыўнай сесіі для адзнакі выхаду',
      'err_stale_gps': 'Часавая пазнака GPS састарэла (больш за 30 секунд)',
      'err_device_already_logged_in': 'Вы ўжо ўвайшлі на іншай прыладзе. Калі ласка, спачатку выйдзіце з той прылады.',
      'err_connect_failed': 'Не ўдалося падключыцца да сервера наведвальнасці. Паспрабуйце зноў.',
      'err_checkin_failed': 'Праверка рэгістрацыі ўваходу не ўдалася.',
      'err_checkout_failed': 'Праверка рэгістрацыі выхаду не ўдалася.',
      // App Tutorial
      'app_tutorial': 'Навучанне працы',
      'exit_tutorial': 'Выйсці з навучання',
      'tut_voice_toggle': 'Уключыць або выключыць голас',
      'tut_pause': 'Паўза навучання',
      'tut_resume': 'Працягнуць навучанне',
      'tut_paused': 'Паўза',
      'tut_mock_mode_pill': 'ДЭМА-ДАНЫЯ',
      'tut_replay': 'Паўтарыць',
      'tut_done_title': 'Навучанне завершана!',
      'tut_done_desc': 'Вы праглядзелі поўны працэс BrandHRMS ад уваходу да выхаду. Націсніце Выйсці з навучання, каб вярнуцца ў свой акаўнт.',
      'tut_previous': 'Назад',
      'tut_next': 'Далей',
      'tut_finish': 'Завяршыць',
      'tut_badge_auth': 'Аўтарызацыя',
      'tut_badge_dashboard': 'Галоўная',
      'tut_badge_geofence': 'Геазона',
      'tut_badge_checkin': 'Уваход',
      'tut_badge_checkout': 'Выхад',
      'tut_badge_history': 'Гісторыя',
      'tut_badge_leave': 'Адпачынак',
      'tut_badge_ai': 'ШІ і Голас',
      'tut_badge_profile': 'Профіль і меню',
      'tut_step1_title': '1. Даныя для ўваходу супрацоўніка',
      'tut_step1_desc': 'Супрацоўнік уводзіць ID або email і пароль для праверкі асобы, прывязкі прылады і загрузкі офіса.',
      'tut_step2_title': '2. Бяспечны ўваход і кантроль сесій',
      'tut_step2_desc': 'Націсканне Увайсці выдае JWT-токен. Пры ўваходзе з іншага тэлефона адкрытая змена на старой прыладзе аўтаматычна завяршаецца.',
      'tut_step3_title': '3. Панэль працоўнай змены',
      'tut_step3_desc': 'Галоўны экран паказвае час змены, індыкатар працоўных гадзін, перапынкі і кнопку адзнакі ўваходу або выхаду.',
      'tut_step4_title': '4. Прызначаны офіс і радыус геазоны',
      'tut_step4_desc': 'Кожнаму супрацоўніку прызначаны офіс з наладжаным радыусам геазоны (па змаўчанні 10 метраў).',
      'tut_step5_title': '5. Праверка GPS пры адзнацы ўваходу',
      'tut_step5_desc': 'Сістэма правярае каардынаты GPS, дакладнасць (<= 100 м) і адлегласць у межах 10-метровага радыусу офіса.',
      'tut_step6_title': '6. Актыўная змена і статус у офісе',
      'tut_step6_desc': 'Пасля адзнакі ўваходу лічыльнік адлічвае працоўны час, а фонавы манітор сочыць за знаходжаннем у офісе.',
      'tut_step7_title': '7. Сітуацыя: GPS або геалакацыя выключаны',
      'tut_step7_desc': 'Калі GPS выключаны, на экране з’яўляецца папярэджанне з просьбай уключыць геалакацыю для працягу сачэння.',
      'tut_step8_title': '8. Сітуацыя: Па-за радыусам і аўта-выхад',
      'tut_step8_desc': 'Пры выхадзе за межы 10 м запускаецца 120-секундны таймер. Калі не вярнуцца, змена завяршаецца аўтаматычна з паведамленнем HR у Telegram.',
      'tut_step9_title': '9. Адзнака выхаду і перанос змены',
      'tut_step9_desc': 'Адзнака выхаду захоўвае агульную працягласць працы. Начныя змены праз поўнач аўтаматычна пераносяцца да выхаду.',
      'tut_step10_title': '10. Гісторыя наведвальнасці і статусы',
      'tut_step10_desc': 'У гісторыі супрацоўнікі бачаць штодзённыя запісы, адрасы і статусы PRESENT, SHORTFALL (менш за 8 гадзін) або звышурочныя.',
      'tut_step11_title': '11. Гадавы баланс адпачынкаў',
      'tut_step11_desc': 'Укладка Адпачынак паказвае рэшткі Casual Leave (12 дз.), Sick Leave (8 дз.) і Paid Leave (15 дз.) з базы даных.',
      'tut_step12_title': '12. Правілы адпачынкаў, даведкі і адмена',
      'tut_step12_desc': 'CL дазваляе максімум 1 дзень у месяц, SL больш за 2 дні патрабуе медыцынскай даведкі, а адмена праходзіць два этапы.',
      'tut_step13_title': '13. Шматмоўны ШІ HR-чатбот',
      'tut_step13_desc': 'Плаваючы значок робата адказвае на пытанні аб балансе адпачынкаў і статусе на аснове рэальных даных БД.',
      'tut_step14_title': '14. Галасавы памочнік для адпачынкаў',
      'tut_step14_desc': 'Націсніце мікрафон, каб падаць заяўку голасам на англійскай, нямецкай, тамільскай або беларускай мове і пацвердзіць чарнавік.',
      'tut_step15_title': '15. Бакавое меню «Больш»',
      'tut_step15_desc': 'Меню паказвае статус актыўнасці, ролю, пераход у Профіль і гэта навучанне ў любы зручны час.',
      'tut_step16_title': '16. Профіль, мова і выхад',
      'tut_step16_desc': 'У Профілі можна змяніць мову інтэрфейсу, фота профілю або бяспечна выйсці з акаўнта.',
    },
  };
}

/// Shorthand translation function
String tr(String key) => LanguageService.tr(key);
