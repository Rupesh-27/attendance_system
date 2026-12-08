import 'package:flutter/material.dart';

import '../config/backend_config.dart';
import '../services/api_service.dart';
import '../services/geocoding_service.dart';
import '../services/hrms_backend.dart';
import '../services/language_service.dart';
import '../services/tutorial_controller.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() =>
      AttendanceHistoryScreenState();
}

class AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  static const Color primaryColor = Color(0xFF0F9D8A);

  bool _isLoading = true;
  List<AttendanceRecord> _records = [];

  late DateTime _currentMonth;

  late DateTime _selectedDay;

  // View mode: 0 = Calendar (default), 1 = Attendance Ledger
  int _selectedViewIndex = 0;

  // Independent Ledger Section State
  late DateTime _ledgerMonth;
  List<AttendanceRecord> _ledgerRecords = [];
  bool _isLedgerLoading = false;

  // BrandHRMS Sandbox monthly calendar, live holidays, and day shortfall data
  Map<String, HrmsMonthlyDayStatus> _hrmsMonthlyMap = {};
  Map<String, String> _hrmsHolidayNames = {};
  HrmsDailyAttendance? _hrmsSelectedDayAtt;
  HrmsShortfallInfo? _hrmsSelectedDayShortfall;

  void fetchHistory() {
    _fetchHistory();
    if (_selectedViewIndex == 1) {
      _fetchLedgerHistory();
    }
  }

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentMonth = DateTime(now.year, now.month, 1);
    _selectedDay = DateTime(now.year, now.month, now.day);
    _ledgerMonth = DateTime(now.year, now.month, 1);
    _selectedViewIndex = 0; // Calendar displayed by default
    if (!BackendConfig.instance.isBrandHrms ||
        TutorialController.instance.isActive) {
      _fetchHistory();
    } else {
      _isLoading = false;
    }
  }

  Future<void> _fetchLedgerHistory() async {
    setState(() => _isLedgerLoading = true);

    try {
      final startOfMonth = DateTime(_ledgerMonth.year, _ledgerMonth.month, 1);
      final daysInMonth =
          DateTime(_ledgerMonth.year, _ledgerMonth.month + 1, 0).day;
      final endOfMonth =
          DateTime(_ledgerMonth.year, _ledgerMonth.month, daysInMonth);

      final from =
          '${startOfMonth.year}-${startOfMonth.month.toString().padLeft(2, '0')}-01';
      final to =
          '${endOfMonth.year}-${endOfMonth.month.toString().padLeft(2, '0')}-${endOfMonth.day.toString().padLeft(2, '0')}';

      final records = await ApiService.getHistory(from: from, to: to);

      if (mounted) {
        setState(() {
          _ledgerRecords = records;
          _isLedgerLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLedgerLoading = false);
      }
    }
  }

  void _previousLedgerMonth() {
    setState(() {
      _ledgerMonth = DateTime(_ledgerMonth.year, _ledgerMonth.month - 1, 1);
    });
    _fetchLedgerHistory();
  }

  void _nextLedgerMonth() {
    setState(() {
      _ledgerMonth = DateTime(_ledgerMonth.year, _ledgerMonth.month + 1, 1);
    });
    _fetchLedgerHistory();
  }

  void _selectLedgerMonth(DateTime month) {
    setState(() {
      _ledgerMonth = DateTime(month.year, month.month, 1);
    });
    _fetchLedgerHistory();
  }

  bool _recordCoversDay(AttendanceRecord r, DateTime day) {
    final targetDay = DateTime(day.year, day.month, day.day);

    DateTime startDay;
    if (r.attendanceDay != null && r.attendanceDay!.isNotEmpty) {
      try {
        final parts = r.attendanceDay!.split('-');
        if (parts.length == 3) {
          startDay = DateTime(
            int.parse(parts[0]),
            int.parse(parts[1]),
            int.parse(parts[2]),
          );
        } else {
          final cin = r.checkInTime.toLocal();
          startDay = DateTime(cin.year, cin.month, cin.day);
        }
      } catch (_) {
        final cin = r.checkInTime.toLocal();
        startDay = DateTime(cin.year, cin.month, cin.day);
      }
    } else {
      final cin = r.checkInTime.toLocal();
      startDay = DateTime(cin.year, cin.month, cin.day);
    }

    DateTime endDay;
    if (r.checkOutTime != null) {
      final cout = r.checkOutTime!.toLocal();
      endDay = DateTime(cout.year, cout.month, cout.day);
    } else if (r.status == 'CHECKED_IN' || r.status == 'CARRIED_OVER') {
      final now = DateTime.now();
      endDay = DateTime(now.year, now.month, now.day);
    } else {
      endDay = startDay;
    }

    if (endDay.isBefore(startDay)) {
      endDay = startDay;
    }

    return !targetDay.isBefore(startDay) && !targetDay.isAfter(endDay);
  }

  List<AttendanceRecord> _getLedgerRecordsForDay(DateTime day) {
    return _ledgerRecords.where((r) => _recordCoversDay(r, day)).toList();
  }

  Future<void> _fetchHistory() async {
    if (TutorialController.instance.isActive) {
      if (mounted) {
        setState(() {
          _records = TutorialController.instance.mockAttendanceHistory;
          _isLoading = false;
        });
      }
      return;
    }

    if (BackendConfig.instance.isBrandHrms) {
      await _fetchHrmsHistory();
      return;
    }

    setState(() => _isLoading = true);

    try {
      final startOfMonth = DateTime(_currentMonth.year, _currentMonth.month, 1);
      final daysInMonth =
          DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
      final endOfMonth =
          DateTime(_currentMonth.year, _currentMonth.month, daysInMonth);

      final from =
          '${startOfMonth.year}-${startOfMonth.month.toString().padLeft(2, '0')}-01';
      final to =
          '${endOfMonth.year}-${endOfMonth.month.toString().padLeft(2, '0')}-${endOfMonth.day.toString().padLeft(2, '0')}';

      final records = await ApiService.getHistory(from: from, to: to);

      if (mounted) {
        setState(() {
          _records = records;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _fetchHrmsHistory() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        HrmsBackend.instance.getMonthlyAttendance(
          _currentMonth.month,
          _currentMonth.year,
        ),
        HrmsBackend.instance.getAllHolidays(),
      ]);

      final monthlyMap = results[0] as Map<String, HrmsMonthlyDayStatus>;
      final holidays = results[1] as List<HrmsHoliday>;
      final holidayMap = <String, String>{};
      for (final h in holidays) {
        if (h.date.isNotEmpty) {
          holidayMap[h.date] = h.name;
        }
      }

      if (!mounted) return;
      setState(() {
        _hrmsMonthlyMap = monthlyMap;
        _hrmsHolidayNames = holidayMap;
        _records = const [];
        _isLoading = false;
      });
      await _fetchHrmsSelectedDayDetails(_selectedDay);
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _fetchHrmsSelectedDayDetails(DateTime day) async {
    final dateKey =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    final now = DateTime.now();
    final isToday = day.year == now.year &&
        day.month == now.month &&
        day.day == now.day;
    try {
      final results = await Future.wait([
        HrmsBackend.instance.getDayAttendance(dateKey),
        HrmsBackend.instance.getAttendanceShortfall(dateKey),
        if (isToday) HrmsBackend.instance.fetchDashboardSummary(),
      ]);
      if (!mounted) return;
      setState(() {
        _hrmsSelectedDayAtt = results[0] as HrmsDailyAttendance?;
        _hrmsSelectedDayShortfall = results[1] as HrmsShortfallInfo?;
      });
    } catch (_) {}
  }

  String _formatHrmsPunchTime(String raw, DateTime day) {
    final s = raw.trim();
    if (s.isEmpty) return '';
    final parsedIso = DateTime.tryParse(s);
    if (parsedIso != null) {
      return _formatTime(parsedIso);
    }
    final match = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2}))?$').firstMatch(s);
    if (match != null) {
      final h = int.tryParse(match.group(1) ?? '');
      final m = int.tryParse(match.group(2) ?? '');
      if (h != null && m != null && h >= 0 && h < 24 && m >= 0 && m < 60) {
        return _formatTime(DateTime(day.year, day.month, day.day, h, m));
      }
    }
    return s;
  }

  void _previousMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
      final daysInNewMonth =
          DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
      final targetDay = _selectedDay.day.clamp(1, daysInNewMonth);
      _selectedDay =
          DateTime(_currentMonth.year, _currentMonth.month, targetDay);
    });
    _fetchHistory();
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
      final daysInNewMonth =
          DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
      final targetDay = _selectedDay.day.clamp(1, daysInNewMonth);
      _selectedDay =
          DateTime(_currentMonth.year, _currentMonth.month, targetDay);
    });
    _fetchHistory();
  }

  List<AttendanceRecord> _getRecordsForDay(DateTime day) {
    return _records.where((r) => _recordCoversDay(r, day)).toList();
  }

  static const Map<String, String> _govtHolidays = {

    '2026-01-01': "New Year's Day",
    '2026-01-14': 'Pongal',
    '2026-01-15': 'Thiruvalluvar Day',
    '2026-01-16': 'Uzhavar Thirunal',
    '2026-01-26': 'Republic Day',
    '2026-03-20': 'Ramzan (Id-ul-Fitr)',
    '2026-04-03': 'Good Friday',
    '2026-04-14': 'Tamil New Year / Dr. B.R. Ambedkar Jayanti',
    '2026-05-01': 'May Day',
    '2026-05-27': 'Bakrid (Eid al-Adha)',
    '2026-06-26': 'Muharram',
    '2026-08-15': 'Independence Day',
    '2026-09-04': 'Milad-un-Nabi',
    '2026-09-14': 'Vinayakar Chathurthi',
    '2026-10-02': 'Gandhi Jayanti',
    '2026-10-19': 'Ayutha Pooja',
    '2026-10-20': 'Vijaya Dasami',
    '2026-11-08': 'Deepavali',
    '2026-12-25': 'Christmas',

    '2025-01-01': "New Year's Day",
    '2025-01-14': 'Pongal',
    '2025-01-15': 'Thiruvalluvar Day',
    '2025-01-16': 'Uzhavar Thirunal',
    '2025-01-26': 'Republic Day',
    '2025-03-31': 'Ramzan (Id-ul-Fitr)',
    '2025-04-14': 'Tamil New Year / Dr. Ambedkar Jayanti',
    '2025-04-18': 'Good Friday',
    '2025-05-01': 'May Day',
    '2025-06-07': 'Bakrid',
    '2025-08-15': 'Independence Day',
    '2025-08-27': 'Vinayakar Chathurthi',
    '2025-10-02': 'Gandhi Jayanti',
    '2025-10-20': 'Ayutha Pooja',
    '2025-10-21': 'Vijaya Dasami',
    '2025-11-01': 'Deepavali',
    '2025-12-25': 'Christmas',

    '2027-01-01': "New Year's Day",
    '2027-01-14': 'Pongal',
    '2027-01-15': 'Thiruvalluvar Day',
    '2027-01-26': 'Republic Day',
    '2027-04-14': 'Tamil New Year',
    '2027-05-01': 'May Day',
    '2027-08-15': 'Independence Day',
    '2027-10-02': 'Gandhi Jayanti',
    '2027-12-25': 'Christmas',
  };

  Map<String, dynamic> _getDayStatus(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(date.year, date.month, date.day);

    final dateKey =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    if (!TutorialController.instance.isActive &&
        BackendConfig.instance.isBrandHrms) {
      return _getHrmsDayStatus(date, targetDate, today, dateKey);
    }

    final holidayName = _govtHolidays[dateKey];
    final isWeekend = date.weekday == DateTime.saturday ||
        date.weekday == DateTime.sunday;

    final sessions = _getRecordsForDay(date);
    if (sessions.isNotEmpty) {
      if (isWeekend) {
        return {
          'status': 'PRESENT_WEEK_OFF',
          'label': tr('label_present'),
          'subLabel': tr('wo_worked'),
          'color': const Color(0xFF16A34A),
          'bgColor': const Color(0xFFF0FDF4),
          'borderColor': const Color(0xFF86EFAC),
          'icon': Icons.business,
          'sessions': sessions,
          'holidayName': holidayName,
          'isWeekend': true,
        };
      }
      int totalWorkSec = 0;
      bool hasActiveSession = false;
      for (final s in sessions) {
        if (s.durationSeconds != null && s.durationSeconds! > 0) {
          totalWorkSec += s.durationSeconds!;
        } else if (s.checkOutTime != null) {
          totalWorkSec += s.checkOutTime!.difference(s.checkInTime).inSeconds;
        } else {
          hasActiveSession = true;
          totalWorkSec += DateTime.now().difference(s.checkInTime.toLocal()).inSeconds;
        }
      }

      final isPastDate = targetDate.isBefore(today);
      final isDayCompleted = isPastDate || !hasActiveSession;

      if (isDayCompleted && totalWorkSec < 28800) {
        final shortfallSec = 28800 - totalWorkSec;
        return {
          'status': 'SHORTFALL',
          'label': tr('label_shortfall'),
          'subLabel': '${tr('short_by')} ${(shortfallSec ~/ 3600)}${tr('unit_hr')} ${((shortfallSec % 3600) ~/ 60)}${tr('unit_min')}',
          'color': const Color(0xFFD97706),
          'bgColor': const Color(0xFFFEF3C7),
          'borderColor': const Color(0xFFFCD34D),
          'icon': Icons.trending_down_rounded,
          'sessions': sessions,
          'holidayName': holidayName,
          'isWeekend': false,
          'shortfallSec': shortfallSec,
          'totalWorkSec': totalWorkSec,
        };
      }

      return {
        'status': 'PRESENT',
        'label': tr('label_present'),
        'color': const Color(0xFF16A34A),
        'bgColor': const Color(0xFFF0FDF4),
        'borderColor': const Color(0xFF86EFAC),
        'icon': Icons.business,
        'sessions': sessions,
        'holidayName': holidayName,
        'isWeekend': false,
        'totalWorkSec': totalWorkSec,
      };
    }

    if (holidayName != null) {
      return {
        'status': 'HOLIDAY',
        'label': tr('label_holiday'),
        'holidayName': holidayName,
        'color': const Color(0xFF4338CA),
        'bgColor': const Color(0xFFEEF2FF),
        'borderColor': const Color(0xFFC7D2FE),
        'icon': Icons.ac_unit,
        'sessions': <AttendanceRecord>[],
        'isWeekend': isWeekend,
      };
    }

    if (isWeekend) {
      return {
        'status': 'WEEK_OFF',
        'label': tr('label_week_off'),
        'color': const Color(0xFF475569),
        'bgColor': const Color(0xFFF1F5F9),
        'borderColor': const Color(0xFFCFD8DC),
        'icon': Icons.local_cafe_outlined,
        'sessions': <AttendanceRecord>[],
        'isWeekend': true,
      };
    }

    if (targetDate.isBefore(today)) {
      return {
        'status': 'ABSENT',
        'label': tr('label_absent'),
        'color': const Color(0xFFDC2626),
        'bgColor': const Color(0xFFFEF2F2),
        'borderColor': const Color(0xFFFECACA),
        'icon': Icons.cancel_outlined,
        'sessions': <AttendanceRecord>[],
      };
    }

    return {
      'status': 'UPCOMING',
      'label': '',
      'color': Colors.grey,
      'bgColor': Colors.white,
      'borderColor': const Color(0xFFE2E8F0),
      'icon': null,
      'sessions': <AttendanceRecord>[],
    };
  }

  Map<String, dynamic> _getHrmsDayStatus(
    DateTime date,
    DateTime targetDate,
    DateTime today,
    String dateKey,
  ) {
    final holidayName = _hrmsHolidayNames[dateKey];
    final isWeekend =
        date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
    final entry = _hrmsMonthlyMap[dateKey];

    if (entry != null) {
      final code = entry.statusCode.trim().toUpperCase();
      final raw = entry.rawStatus.trim();
      final rawLower = raw.toLowerCase();

      if (code == 'P') {
        return {
          'status': isWeekend ? 'PRESENT_WEEK_OFF' : 'PRESENT',
          'label': tr('label_present'),
          'subLabel': isWeekend ? tr('wo_worked') : null,
          'color': const Color(0xFF16A34A),
          'bgColor': const Color(0xFFF0FDF4),
          'borderColor': const Color(0xFF86EFAC),
          'icon': Icons.business,
          'sessions': <AttendanceRecord>[],
          'holidayName': holidayName,
          'isWeekend': isWeekend,
        };
      }
      if (code == 'A') {
        return {
          'status': 'ABSENT',
          'label': tr('label_absent'),
          'color': const Color(0xFFDC2626),
          'bgColor': const Color(0xFFFEF2F2),
          'borderColor': const Color(0xFFFECACA),
          'icon': Icons.cancel_outlined,
          'sessions': <AttendanceRecord>[],
          'holidayName': holidayName,
        };
      }
      if (code == 'O') {
        final isHol = holidayName != null || rawLower.contains('holiday');
        return {
          'status': isHol ? 'HOLIDAY' : 'WEEK_OFF',
          'label': isHol ? tr('label_holiday') : tr('label_week_off'),
          'holidayName': holidayName ?? (isHol ? raw : null),
          'color': isHol ? const Color(0xFF4338CA) : const Color(0xFF475569),
          'bgColor': isHol ? const Color(0xFFEEF2FF) : const Color(0xFFF1F5F9),
          'borderColor':
              isHol ? const Color(0xFFC7D2FE) : const Color(0xFFCFD8DC),
          'icon': isHol ? Icons.ac_unit : Icons.local_cafe_outlined,
          'sessions': <AttendanceRecord>[],
          'isWeekend': isWeekend,
        };
      }
      // Neutral fallback for any additional status code (e.g. Leave / Half Day)
      return {
        'status': code.isNotEmpty ? code : 'OTHER',
        'label': raw.isNotEmpty ? raw : code,
        'color': const Color(0xFF0284C7),
        'bgColor': const Color(0xFFE0F2FE),
        'borderColor': const Color(0xFF7DD3FC),
        'icon': Icons.event_note,
        'sessions': <AttendanceRecord>[],
        'holidayName': holidayName,
      };
    }

    if (holidayName != null) {
      return {
        'status': 'HOLIDAY',
        'label': tr('label_holiday'),
        'holidayName': holidayName,
        'color': const Color(0xFF4338CA),
        'bgColor': const Color(0xFFEEF2FF),
        'borderColor': const Color(0xFFC7D2FE),
        'icon': Icons.ac_unit,
        'sessions': <AttendanceRecord>[],
        'isWeekend': isWeekend,
      };
    }

    if (isWeekend) {
      return {
        'status': 'WEEK_OFF',
        'label': tr('label_week_off'),
        'color': const Color(0xFF475569),
        'bgColor': const Color(0xFFF1F5F9),
        'borderColor': const Color(0xFFCFD8DC),
        'icon': Icons.local_cafe_outlined,
        'sessions': <AttendanceRecord>[],
        'isWeekend': true,
      };
    }

    if (targetDate.isBefore(today)) {
      return {
        'status': 'ABSENT',
        'label': tr('label_absent'),
        'color': const Color(0xFFDC2626),
        'bgColor': const Color(0xFFFEF2F2),
        'borderColor': const Color(0xFFFECACA),
        'icon': Icons.cancel_outlined,
        'sessions': <AttendanceRecord>[],
      };
    }

    return {
      'status': 'UPCOMING',
      'label': '',
      'color': Colors.grey,
      'bgColor': Colors.white,
      'borderColor': const Color(0xFFE2E8F0),
      'icon': null,
      'sessions': <AttendanceRecord>[],
    };
  }

  String _formatMonthYear(DateTime dt) {
    final monthName = tr('month_full_${dt.month}');
    return '$monthName ${dt.year}';
  }

  String _formatDateFull(DateTime dt) {
    return LanguageService.formatDateWithWeekday(dt);
  }

  String _formatTime(DateTime dt) {
    return LanguageService.formatTime(dt);
  }

  String _formatDuration(int seconds) {
    if (seconds < 0) seconds = 0;
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return '$h ${tr('unit_hr')} $m ${tr('unit_min')} $s ${tr('unit_sec')}';
  }

  String _formatSessionLocation(String? address, String officeSnapshotName) {
    if (ApiService.isLocationAttendanceRequired) {
      if (officeSnapshotName.isNotEmpty) {
        return officeSnapshotName;
      }
      return ApiService.assignedOffice?.name ?? tr('office');
    } else {
      if (address != null && address.trim().isNotEmpty) {
        return GeocodingService.formatCityDistrictStateCountry(address);
      }
      return tr('off_site');
    }
  }

  String _formatWorkHours(int hours, int mins) {
    if (hours > 0) {
      return '$hours ${tr('unit_hr')} $mins ${tr('unit_min')}';
    }
    return '$mins ${tr('unit_min')}';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LanguageService.instance,
      builder: (context, _) {
        return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: Text(
          tr('attendance'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _fetchHistory,
            icon: const Icon(Icons.refresh),
            tooltip: tr('refresh'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _fetchHistory();
          if (_selectedViewIndex == 1) {
            await _fetchLedgerHistory();
          }
        },
        color: primaryColor,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHorizontalSectionSelectors(),
              const SizedBox(height: 16),
              if (_selectedViewIndex == 0) ...[
                _buildCalendarCard(),
                const SizedBox(height: 16),
                _buildDateDetailsCard(),
              ] else ...[
                _buildLedgerDetailsCard(),
              ],
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  },
);
}

  void _selectView(int index) {
    if (_selectedViewIndex == index) return;
    setState(() {
      _selectedViewIndex = index;
    });
    if (_selectedViewIndex == 1 && _ledgerRecords.isEmpty && !_isLedgerLoading) {
      _fetchLedgerHistory();
    }
  }

  Widget _buildHorizontalSectionSelectors() {
    final isCalendar = _selectedViewIndex == 0;
    final isLedger = _selectedViewIndex == 1;

    return Row(
      children: [
        Expanded(
          child: _buildSelectorCard(
            title: tr('calendar'),
            icon: Icons.calendar_month_rounded,
            isSelected: isCalendar,
            onTap: () => _selectView(0),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildSelectorCard(
            title: tr('attendance_ledger'),
            icon: Icons.format_list_bulleted_rounded,
            isSelected: isLedger,
            onTap: () => _selectView(1),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectorCard({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? primaryColor : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? primaryColor : const Color(0xFFE2E8F0),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? primaryColor.withValues(alpha: 0.28)
                    : Colors.black.withValues(alpha: 0.03),
                blurRadius: isSelected ? 10 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : const Color(0xFF64748B),
                size: 18,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : const Color(0xFF334155),
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getWeekdayShort(int weekday) {
    const map = {
      1: 'MON',
      2: 'TUE',
      3: 'WED',
      4: 'THU',
      5: 'FRI',
      6: 'SAT',
      7: 'SUN',
    };
    return tr(map[weekday] ?? 'SUN');
  }

  void _showLedgerMonthPicker() {
    int selectedYear = _ledgerMonth.year;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final months = [
              tr('month_1'), tr('month_2'), tr('month_3'), tr('month_4'),
              tr('month_5'), tr('month_6'), tr('month_7'), tr('month_8'),
              tr('month_9'), tr('month_10'), tr('month_11'), tr('month_12')
            ];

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
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('select_month'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left),
                          onPressed: () {
                            setModalState(() {
                              selectedYear--;
                            });
                          },
                        ),
                        Text(
                          '$selectedYear',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right),
                          onPressed: () {
                            setModalState(() {
                              selectedYear++;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 2.2,
                    ),
                    itemCount: 12,
                    itemBuilder: (context, index) {
                      final monthIndex = index + 1;
                      final isSelected = selectedYear == _ledgerMonth.year &&
                          monthIndex == _ledgerMonth.month;

                      return InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          _selectLedgerMonth(
                              DateTime(selectedYear, monthIndex, 1));
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primaryColor
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? primaryColor
                                  : const Color(0xFFCBD5E1),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            months[index],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF334155),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLedgerDetailsCard() {
    final daysInMonth =
        DateTime(_ledgerMonth.year, _ledgerMonth.month + 1, 0).day;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _showLedgerMonthPicker,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              _formatMonthYear(_ledgerMonth),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.calendar_today_outlined,
                              size: 14,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_left, size: 20),
                  padding: const EdgeInsets.all(6),
                  constraints:
                      const BoxConstraints(minWidth: 34, minHeight: 34),
                  onPressed: _previousLedgerMonth,
                  tooltip: tr('previous_month'),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right, size: 20),
                  padding: const EdgeInsets.all(6),
                  constraints:
                      const BoxConstraints(minWidth: 34, minHeight: 34),
                  onPressed: _nextLedgerMonth,
                  tooltip: tr('next_month'),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          Container(
            color: const Color(0xFFF8FAFC),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      tr('ledger_date'),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      tr('first_check_in'),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      tr('last_check_out'),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 44,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        tr('view'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          if (_isLedgerLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: CircularProgressIndicator(color: primaryColor),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: daysInMonth,
              separatorBuilder: (context, index) =>
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
              itemBuilder: (context, index) {
                final dayNum = index + 1;
                final dayDate = DateTime(
                    _ledgerMonth.year, _ledgerMonth.month, dayNum);
                return _buildLedgerDayRow(dayDate);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildLedgerDayRow(DateTime dayDate) {
    final now = DateTime.now();
    final isToday = dayDate.year == now.year &&
        dayDate.month == now.month &&
        dayDate.day == now.day;
    final isWeekend = dayDate.weekday == DateTime.saturday ||
        dayDate.weekday == DateTime.sunday;

    final sessions = _getLedgerRecordsForDay(dayDate);
    String firstIn = '—';
    String lastOut = '—';
    final bool hasPunches = sessions.isNotEmpty;

    if (hasPunches) {
      final earliest = sessions.last;
      final cinLocal = earliest.checkInTime.toLocal();
      if (cinLocal.year == dayDate.year &&
          cinLocal.month == dayDate.month &&
          cinLocal.day == dayDate.day) {
        firstIn = _formatTime(earliest.checkInTime);
      } else {
        firstIn =
            '${cinLocal.day}/${cinLocal.month} ${_formatTime(earliest.checkInTime)}';
      }

      final latestCheckoutSession = sessions.firstWhere(
        (s) => s.checkOutTime != null,
        orElse: () => earliest,
      );

      if (latestCheckoutSession.checkOutTime != null) {
        final coutLocal = latestCheckoutSession.checkOutTime!.toLocal();
        if (coutLocal.year == dayDate.year &&
            coutLocal.month == dayDate.month &&
            coutLocal.day == dayDate.day) {
          lastOut = _formatTime(latestCheckoutSession.checkOutTime!);
        } else {
          lastOut =
              '${coutLocal.day}/${coutLocal.month} ${_formatTime(latestCheckoutSession.checkOutTime!)}';
        }
      } else if (latestCheckoutSession.status == 'CHECKED_IN' ||
          latestCheckoutSession.status == 'CARRIED_OVER') {
        lastOut = tr('active_now');
      }
    }

    final weekdayName = _getWeekdayShort(dayDate.weekday);
    final monthShort = tr('month_${dayDate.month}');

    return Container(
      color: isToday
          ? const Color(0xFFF0FDF4)
          : (isWeekend ? const Color(0xFFFAFAFA) : Colors.white),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${dayDate.day.toString().padLeft(2, '0')} $monthShort',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isToday ? FontWeight.bold : FontWeight.w600,
                    color: isToday
                        ? primaryColor
                        : (isWeekend
                            ? const Color(0xFF64748B)
                            : const Color(0xFF1E293B)),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  weekdayName,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: isWeekend
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              firstIn,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: hasPunches ? FontWeight.w600 : FontWeight.normal,
                color: hasPunches
                    ? const Color(0xFF16A34A)
                    : const Color(0xFF94A3B8),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              lastOut,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: hasPunches ? FontWeight.w600 : FontWeight.normal,
                color: lastOut == tr('active_now')
                    ? const Color(0xFFD97706)
                    : (hasPunches
                        ? const Color(0xFF2563EB)
                        : const Color(0xFF94A3B8)),
              ),
            ),
          ),
          SizedBox(
            width: 44,
            child: Center(
              child: IconButton(
                icon: Icon(
                  Icons.visibility_outlined,
                  size: 20,
                  color: hasPunches
                      ? primaryColor
                      : const Color(0xFFCBD5E1),
                ),
                padding: EdgeInsets.zero,
                constraints:
                    const BoxConstraints(minWidth: 36, minHeight: 36),
                splashRadius: 18,
                tooltip: tr('view_details'),
                onPressed: () => _showDayAttendanceHistory(dayDate),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDayAttendanceHistory(DateTime date) {
    final sessions = _getLedgerRecordsForDay(date);

    if (sessions.isEmpty) {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) {
          return Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                const SizedBox(height: 20),
                Icon(
                  Icons.event_busy_rounded,
                  size: 48,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 12),
                Text(
                  _formatDateFull(date),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tr('no_records_for_day'),
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(tr('close')),
                  ),
                ),
              ],
            ),
          );
        },
      );
      return;
    }

    final officeName = sessions.first.officeSnapshotName;
    int totalSec = 0;
    for (final s in sessions) {
      if (s.durationSeconds != null && s.durationSeconds! > 0) {
        totalSec += s.durationSeconds!;
      } else if (s.checkOutTime != null) {
        totalSec += s.checkOutTime!.difference(s.checkInTime).inSeconds;
      } else {
        totalSec +=
            DateTime.now().difference(s.checkInTime.toLocal()).inSeconds;
      }
    }
    final totalHours = totalSec ~/ 3600;
    final totalMins = (totalSec % 3600) ~/ 60;
    final totalWorkFormatted = _formatWorkHours(totalHours, totalMins);

    _showSwipesBreakdownModal(
      date: date,
      officeName: officeName,
      sessions: sessions,
      totalWorkFormatted: totalWorkFormatted,
    );
  }

  Widget _buildCalendarCard() {
    final daysInMonth =
        DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    final firstDayOfMonth =
        DateTime(_currentMonth.year, _currentMonth.month, 1);

    final startingOffset = firstDayOfMonth.weekday % 7;
    final totalGridCells = startingOffset + daysInMonth;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [
              Expanded(
                child: Text(
                  tr('calendar'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, size: 20),
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
                    onPressed: _previousMonth,
                    tooltip: tr('previous_month'),
                  ),
                  const SizedBox(width: 2),
                  InkWell(
                    onTap: _showMonthFilterPicker,
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: Text(
                        _formatMonthYear(_currentMonth),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, size: 20),
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
                    onPressed: _nextMonth,
                    tooltip: tr('next_month'),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFECEFF1)),
          const SizedBox(height: 12),

          Row(
            children: [
              _WeekdayHeader(tr('SUN'), isWeekend: true),
              _WeekdayHeader(tr('MON'), isWeekend: false),
              _WeekdayHeader(tr('TUE'), isWeekend: false),
              _WeekdayHeader(tr('WED'), isWeekend: false),
              _WeekdayHeader(tr('THU'), isWeekend: false),
              _WeekdayHeader(tr('FRI'), isWeekend: false),
              _WeekdayHeader(tr('SAT'), isWeekend: true),
            ],
          ),

          const SizedBox(height: 10),

          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 60),
              child: Center(
                child: CircularProgressIndicator(color: primaryColor),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalGridCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 4,
                mainAxisSpacing: 6,
                childAspectRatio: 0.74,
              ),
              itemBuilder: (context, index) {

                if (index < startingOffset) {
                  return const SizedBox.shrink();
                }

                final dayNumber = index - startingOffset + 1;
                final cellDate = DateTime(
                  _currentMonth.year,
                  _currentMonth.month,
                  dayNumber,
                );

                final isSelected = cellDate.year == _selectedDay.year &&
                    cellDate.month == _selectedDay.month &&
                    cellDate.day == _selectedDay.day;

                final now = DateTime.now();
                final isToday = cellDate.year == now.year &&
                    cellDate.month == now.month &&
                    cellDate.day == now.day;

                final dayStatus = _getDayStatus(cellDate);

                return _buildCalendarDayCell(
                  date: cellDate,
                  dayNumber: dayNumber,
                  statusInfo: dayStatus,
                  isSelected: isSelected,
                  isToday: isToday,
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildCalendarDayCell({
    required DateTime date,
    required int dayNumber,
    required Map<String, dynamic> statusInfo,
    required bool isSelected,
    required bool isToday,
  }) {
    final label = statusInfo['label'] as String;
    final icon = statusInfo['icon'] as IconData?;
    final color = statusInfo['color'] as Color;
    final bgColor = statusInfo['bgColor'] as Color;
    final borderColor = statusInfo['borderColor'] as Color;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        setState(() {
          _selectedDay = date;
        });
        if (!TutorialController.instance.isActive &&
            BackendConfig.instance.isBrandHrms) {
          _fetchHrmsSelectedDayDetails(date);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEFF6FF) : bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF2563EB)
                : (isToday ? primaryColor : borderColor),
            width: isSelected ? 2.0 : (isToday ? 1.5 : 0.8),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF2563EB).withValues(alpha: 0.18),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2.5),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [

            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 2, top: 1),
                child: Text(
                  '$dayNumber',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.0,
                    fontWeight: isSelected || isToday
                        ? FontWeight.bold
                        : FontWeight.w600,
                    color: isSelected
                        ? const Color(0xFF1D4ED8)
                        : (isToday ? primaryColor : const Color(0xFF1E293B)),
                  ),
                ),
              ),
            ),

            if (icon != null)
              Icon(
                icon,
                size: 15,
                color: color,
              )
            else
              const SizedBox(height: 15),

            if (label.isNotEmpty)
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1.0,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              )
            else
              const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildDateDetailsCard() {
    final statusInfo = _getDayStatus(_selectedDay);
    final List<AttendanceRecord> daySessions =
        statusInfo['sessions'] as List<AttendanceRecord>;
    final status = statusInfo['status'] as String;
    final holidayName = statusInfo['holidayName'] as String?;

    String firstCheckIn = tr('not_marked');
    String lastCheckOut = tr('not_marked');
    String officeName = '';
    String? firstCheckInLoc;
    String? lastCheckOutLoc;
    int totalDurationSec = 0;
    bool isCarriedOverShift = false;

    if (!TutorialController.instance.isActive &&
        BackendConfig.instance.isBrandHrms) {
      final now = DateTime.now();
      final isToday = _selectedDay.year == now.year &&
          _selectedDay.month == now.month &&
          _selectedDay.day == now.day;
      final dayAtt = _hrmsSelectedDayAtt;
      final summary = isToday ? HrmsBackend.instance.latestSummary : null;

      if (dayAtt != null) {
        officeName = dayAtt.location.isNotEmpty
            ? dayAtt.location
            : dayAtt.shiftName;
        totalDurationSec = parseHrmsDurationSeconds(dayAtt.totalWorkHrs);
        if (totalDurationSec == 0) {
          totalDurationSec = parseHrmsDurationSeconds(dayAtt.actualWorkHrs);
        }
      } else if (summary != null) {
        officeName = summary.companyName.isNotEmpty
            ? summary.companyName
            : summary.shiftName;
      }

      if (totalDurationSec == 0 && summary != null) {
        totalDurationSec = parseHrmsDurationSeconds(summary.totalWorkHrs);
      }

      final rawIn = (dayAtt != null && dayAtt.firstIn.isNotEmpty)
          ? dayAtt.firstIn
          : (summary?.firstIn ?? '');
      final rawOut = (dayAtt != null && dayAtt.lastOut.isNotEmpty)
          ? dayAtt.lastOut
          : (summary?.lastOut ?? '');

      if (rawIn.isNotEmpty) {
        firstCheckIn = _formatHrmsPunchTime(rawIn, _selectedDay);
      }
      if (rawOut.isNotEmpty) {
        lastCheckOut = _formatHrmsPunchTime(rawOut, _selectedDay);
      }
    }

    if (daySessions.isNotEmpty) {
      final earliest = daySessions.last;
      final cinLocal = earliest.checkInTime.toLocal();
      final isStartDay = cinLocal.year == _selectedDay.year &&
          cinLocal.month == _selectedDay.month &&
          cinLocal.day == _selectedDay.day;

      isCarriedOverShift = !isStartDay;

      if (isStartDay) {
        firstCheckIn = _formatTime(earliest.checkInTime);
      } else {
        firstCheckIn = LanguageService.formatDateTimeWithDash(earliest.checkInTime);
      }

      officeName = earliest.officeSnapshotName;
      firstCheckInLoc = _formatSessionLocation(
        earliest.checkInAddress,
        earliest.officeSnapshotName,
      );

      final latestCheckoutSession = daySessions.firstWhere(
        (s) => s.checkOutTime != null,
        orElse: () => earliest,
      );

      if (latestCheckoutSession.checkOutTime != null) {
        final coutLocal = latestCheckoutSession.checkOutTime!.toLocal();
        final isEndDay = coutLocal.year == _selectedDay.year &&
            coutLocal.month == _selectedDay.month &&
            coutLocal.day == _selectedDay.day;
        if (isEndDay) {
          lastCheckOut = _formatTime(latestCheckoutSession.checkOutTime!);
        } else {
          lastCheckOut = LanguageService.formatDateTimeWithDash(latestCheckoutSession.checkOutTime!);
        }
        lastCheckOutLoc = _formatSessionLocation(
          latestCheckoutSession.checkOutAddress,
          latestCheckoutSession.officeSnapshotName,
        );
      } else if (latestCheckoutSession.status == 'CHECKED_IN' ||
          latestCheckoutSession.status == 'CARRIED_OVER') {
        lastCheckOut = tr('active_now');
      }

      for (final s in daySessions) {
        if (s.durationSeconds != null && s.durationSeconds! > 0) {
          totalDurationSec += s.durationSeconds!;
        } else if (s.checkOutTime != null) {
          totalDurationSec +=
              s.checkOutTime!.difference(s.checkInTime).inSeconds;
        } else {
          totalDurationSec +=
              DateTime.now().difference(s.checkInTime.toLocal()).inSeconds;
        }
      }
    }

    final hours = totalDurationSec ~/ 3600;
    final mins = (totalDurationSec % 3600) ~/ 60;

    return Container(
      key: TutorialController.instance.isActive
          ? TutorialController.instance.historySummaryKey
          : null,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.event, color: primaryColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _formatDateFull(_selectedDay),
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isCarriedOverShift
                          ? '${tr('continuous_shift_from')} ${daySessions.last.checkInTime.toLocal().day} ${tr('month_${daySessions.last.checkInTime.toLocal().month}')}, ${_formatTime(daySessions.last.checkInTime)}'
                          : (officeName.isNotEmpty
                              ? officeName
                              : (holidayName != null
                                  ? '${tr(holidayName)} (${tr('govt_holiday')})'
                                  : (status == 'WEEK_OFF'
                                      ? tr('scheduled_week_off')
                                      : tr('general_shift')))),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: holidayName != null
                            ? const Color(0xFF4338CA)
                            : (isCarriedOverShift
                                ? const Color(0xFF0F9D8A)
                                : Colors.grey.shade600),
                        fontWeight: (holidayName != null || isCarriedOverShift)
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildBadge(status),
                  if (daySessions.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () => _showSwipesBreakdownModal(
                        date: _selectedDay,
                        officeName: officeName,
                        sessions: daySessions,
                        totalWorkFormatted: totalDurationSec > 0
                            ? _formatDuration(totalDurationSec)
                            : '0 ${tr('unit_min')}',
                      ),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF7DD3FC)),
                        ),
                        child: const Icon(
                          Icons.visibility_outlined,
                          size: 17,
                          color: Color(0xFF0284C7),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),

          if (status == 'PRESENT_WEEK_OFF') ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF86EFAC)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 16, color: Color(0xFF16A34A)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tr('scheduled_week_off_active_work'),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if ((status == 'SHORTFALL' && !BackendConfig.instance.isBrandHrms) ||
              (!TutorialController.instance.isActive &&
                  BackendConfig.instance.isBrandHrms &&
                  _hrmsSelectedDayShortfall != null &&
                  _hrmsSelectedDayShortfall!.shortfalls.isNotEmpty)) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFCD34D)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 16, color: Color(0xFFD97706)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      BackendConfig.instance.isBrandHrms
                          ? '${tr('shortfall_notice')} (${_hrmsSelectedDayShortfall!.shortfalls.length})'
                          : '${tr('shortfall_notice')} • ${tr('short_by')} ${_formatWorkHours((28800 - totalDurationSec) ~/ 3600, ((28800 - totalDurationSec) % 3600) ~/ 60)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFECEFF1)),
          const SizedBox(height: 16),

          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildTimeMetric(
                    icon: Icons.login,
                    iconColor: Colors.green,
                    title: tr('check_in'),
                    timeValue: firstCheckIn,
                    location: firstCheckInLoc,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTimeMetric(
                    icon: Icons.logout,
                    iconColor: Colors.orange,
                    title: tr('check_out'),
                    timeValue: lastCheckOut,
                    location: lastCheckOutLoc,
                  ),
                ),
              ],
            ),
          ),

          if (totalDurationSec > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final badge = (totalDurationSec > 28800)
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFF59E0B)),
                          ),
                          child: Text(
                            '⚡ ${tr('overtime_badge')}: +${(totalDurationSec - 28800) ~/ 3600}${tr('unit_hr')} ${((totalDurationSec - 28800) % 3600) ~/ 60}${tr('unit_min')}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFB45309),
                            ),
                          ),
                        )
                      : null;

                  final workTimeContent = Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.timer_outlined,
                          size: 19, color: Color(0xFF475569)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '${tr('total_work_time')}: ',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF334155),
                                ),
                              ),
                              TextSpan(
                                text: _formatWorkHours(hours, mins),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  );

                  if (badge != null && constraints.maxWidth < 340) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        workTimeContent,
                        const SizedBox(height: 8),
                        badge,
                      ],
                    );
                  }

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(child: workTimeContent),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        badge,
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showSwipesBreakdownModal({
    required DateTime date,
    required String officeName,
    required List<AttendanceRecord> sessions,
    required String totalWorkFormatted,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.60,
          minChildSize: 0.35,
          maxChildSize: 0.88,
          builder: (context, scrollController) {
            return Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Column(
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
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('time_log'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatDateFull(date),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  if (officeName.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      officeName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Builder(
                    builder: (context) {
                      int modalWorkSec = 0;
                      for (final s in sessions) {
                        if (s.durationSeconds != null && s.durationSeconds! > 0) {
                          modalWorkSec += s.durationSeconds!;
                        } else if (s.checkOutTime != null) {
                          modalWorkSec += s.checkOutTime!.difference(s.checkInTime).inSeconds;
                        }
                      }
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          runSpacing: 4,
                          children: [
                            Text(
                              '${sessions.length} ${sessions.length > 1 ? tr('log_sessions') : tr('log_session')}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF334155),
                              ),
                            ),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                Text(
                                  '${tr('total')}: $totalWorkFormatted',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: primaryColor,
                                  ),
                                ),
                                if (modalWorkSec > 28800)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEF3C7),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                          color: const Color(0xFFF59E0B)),
                                    ),
                                    child: Text(
                                      '⚡ ${tr('overtime_badge')}: +${(modalWorkSec - 28800) ~/ 3600}${tr('unit_hr')} ${((modalWorkSec - 28800) % 3600) ~/ 60}${tr('unit_min')}',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFB45309),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      itemCount: sessions.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 14),
                      itemBuilder: (context, index) {
                        final session = sessions[index];
                        final isCurrent = (session.status == 'CHECKED_IN' ||
                                session.status == 'CARRIED_OVER') &&
                            session.checkOutTime == null;
                        final inLoc = _formatSessionLocation(
                          session.checkInAddress,
                          session.officeSnapshotName,
                        );
                        final outLoc = _formatSessionLocation(
                          session.checkOutAddress,
                          session.officeSnapshotName,
                        );
                        final isOvernightSession = session.checkOutTime != null &&
                            (session.checkInTime.toLocal().year != session.checkOutTime!.toLocal().year ||
                                session.checkInTime.toLocal().month != session.checkOutTime!.toLocal().month ||
                                session.checkInTime.toLocal().day != session.checkOutTime!.toLocal().day);

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '${tr('session')} #${sessions.length - index}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (isCurrent)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade50,
                                        borderRadius:
                                            BorderRadius.circular(12),
                                        border: Border.all(
                                            color: Colors.green.shade300),
                                      ),
                                      child: Text(
                                        tr('active_now'),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green,
                                        ),
                                      ),
                                    )
                                  else
                                    Text(
                                      session.durationSeconds != null
                                          ? '${tr('duration')}: ${_formatDuration(session.durationSeconds!)}'
                                          : '',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.login,
                                      size: 18, color: Colors.green),
                                  const SizedBox(width: 8),
                                  Text('${tr('check_in')}: ',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13)),
                                  Expanded(
                                    child: Text(
                                      session.checkInTime.toLocal().day != date.day || isOvernightSession
                                          ? LanguageService.formatDateTimeWithDash(session.checkInTime)
                                          : _formatTime(session.checkInTime),
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                              if (inLoc.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Padding(
                                  padding: const EdgeInsets.only(left: 26),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Icon(Icons.location_on_outlined,
                                          size: 14, color: Colors.green),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          inLoc,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: Colors.grey.shade700,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              if (session.checkOutTime != null) ...[
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(Icons.logout,
                                        size: 18, color: Colors.orange),
                                    const SizedBox(width: 8),
                                    Text('${tr('check_out')}: ',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13)),
                                    Expanded(
                                      child: Text(
                                        session.checkOutTime!.toLocal().day != date.day || isOvernightSession
                                            ? LanguageService.formatDateTimeWithDash(session.checkOutTime!)
                                            : _formatTime(session.checkOutTime!),
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  ],
                                ),
                                if (isOvernightSession || session.checkoutReason == 'FORCE_CHECKOUT_OUT_OF_RADIUS') ...[
                                  const SizedBox(height: 4),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 26),
                                    child: Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: [
                                        if (isOvernightSession)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFEF3C7),
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: const Color(0xFFF59E0B)),
                                            ),
                                            child: Text(
                                              tr('next_day'),
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFFB45309),
                                              ),
                                            ),
                                          ),
                                        if (session.checkoutReason == 'FORCE_CHECKOUT_OUT_OF_RADIUS')
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.red.shade50,
                                              borderRadius: BorderRadius.circular(4),
                                              border: Border.all(color: Colors.red.shade200),
                                            ),
                                            child: Text(
                                              tr('out_of_radius'),
                                              style: const TextStyle(
                                                color: Colors.red,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                                if (outLoc.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 26),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(Icons.location_on_outlined,
                                            size: 14, color: Colors.orange.shade700),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            outLoc,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: Colors.grey.shade700,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showMonthFilterPicker() {
    int selectedYear = _currentMonth.year;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final now = DateTime.now();
            final months = [
              tr('month_1'), tr('month_2'), tr('month_3'), tr('month_4'),
              tr('month_5'), tr('month_6'), tr('month_7'), tr('month_8'),
              tr('month_9'), tr('month_10'), tr('month_11'), tr('month_12')
            ];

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
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('select_month'),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              tr('view_full_records_desc'),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left, size: 22),
                          onPressed: () {
                            setModalState(() => selectedYear--);
                          },
                        ),
                        Text(
                          '$selectedYear',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right, size: 22),
                          onPressed: () {
                            setModalState(() => selectedYear++);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 1.6,
                    ),
                    itemCount: 12,
                    itemBuilder: (context, index) {
                      final monthNum = index + 1;
                      final isSelected = selectedYear == _currentMonth.year &&
                          monthNum == _currentMonth.month;
                      final isCurrentActualMonth = selectedYear == now.year &&
                          monthNum == now.month;

                      return InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          _loadAndShowMonthlyDetails(DateTime(selectedYear, monthNum, 1));
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primaryColor
                                : (isCurrentActualMonth
                                    ? const Color(0xFFE0F2FE)
                                    : const Color(0xFFF1F5F9)),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? primaryColor
                                  : (isCurrentActualMonth
                                      ? const Color(0xFF7DD3FC)
                                      : const Color(0xFFCBD5E1)),
                            ),
                          ),
                          child: Text(
                            months[index],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : (isCurrentActualMonth
                                      ? const Color(0xFF0284C7)
                                      : const Color(0xFF334155)),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _loadAndShowMonthlyDetails(DateTime targetMonth) async {
    if (_currentMonth.year == targetMonth.year &&
        _currentMonth.month == targetMonth.month &&
        _records.isNotEmpty) {
      _showMonthlyAttendanceModal(targetMonth, _records);
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: CircularProgressIndicator(color: primaryColor),
      ),
    );

    try {
      final startOfMonth = DateTime(targetMonth.year, targetMonth.month, 1);
      final daysInMonth = DateTime(targetMonth.year, targetMonth.month + 1, 0).day;
      final endOfMonth = DateTime(targetMonth.year, targetMonth.month, daysInMonth);

      final from = '${startOfMonth.year}-${startOfMonth.month.toString().padLeft(2, '0')}-01';
      final to = '${endOfMonth.year}-${endOfMonth.month.toString().padLeft(2, '0')}-${endOfMonth.day.toString().padLeft(2, '0')}';

      final records = await ApiService.getHistory(from: from, to: to);

      if (mounted) {
        Navigator.pop(context);
        setState(() {
          _currentMonth = targetMonth;
          _records = records;
          final targetDay = _selectedDay.day.clamp(1, daysInMonth);
          _selectedDay = DateTime(targetMonth.year, targetMonth.month, targetDay);
        });
        _showMonthlyAttendanceModal(targetMonth, records);
      }
    } catch (_) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('failed_load_month_attendance'))),
        );
      }
    }
  }

  void _showMonthlyAttendanceModal(DateTime month, List<AttendanceRecord> records) {
    final Map<String, List<AttendanceRecord>> groupedByDay = {};
    int totalWorkSec = 0;

    for (final r in records) {
      if (r.durationSeconds != null && r.durationSeconds! > 0) {
        totalWorkSec += r.durationSeconds!;
      } else if (r.checkOutTime != null) {
        totalWorkSec += r.checkOutTime!.difference(r.checkInTime).inSeconds;
      } else {
        totalWorkSec +=
            DateTime.now().difference(r.checkInTime.toLocal()).inSeconds;
      }

      final cin = r.checkInTime.toLocal();
      DateTime startDay = DateTime(cin.year, cin.month, cin.day);
      if (r.attendanceDay != null && r.attendanceDay!.isNotEmpty) {
        try {
          final parts = r.attendanceDay!.split('-');
          if (parts.length == 3) {
            startDay = DateTime(
              int.parse(parts[0]),
              int.parse(parts[1]),
              int.parse(parts[2]),
            );
          }
        } catch (_) {}
      }

      DateTime endDay;
      if (r.checkOutTime != null) {
        final cout = r.checkOutTime!.toLocal();
        endDay = DateTime(cout.year, cout.month, cout.day);
      } else if (r.status == 'CHECKED_IN' || r.status == 'CARRIED_OVER') {
        final now = DateTime.now();
        endDay = DateTime(now.year, now.month, now.day);
      } else {
        endDay = startDay;
      }

      if (endDay.isBefore(startDay)) {
        endDay = startDay;
      }

      DateTime cur = startDay;
      while (!cur.isAfter(endDay)) {
        if (cur.year == month.year && cur.month == month.month) {
          final dateKey =
              '${cur.year}-${cur.month.toString().padLeft(2, '0')}-${cur.day.toString().padLeft(2, '0')}';
          groupedByDay.putIfAbsent(dateKey, () => []).add(r);
        }
        cur = cur.add(const Duration(days: 1));
      }
    }

    final sortedDays = groupedByDay.keys.toList()..sort((a, b) => b.compareTo(a));
    final totalHours = totalWorkSec ~/ 3600;
    final totalMins = (totalWorkSec % 3600) ~/ 60;

    int shortfallDaysCount = 0;
    int fullPresentDaysCount = 0;
    for (final entry in groupedByDay.entries) {
      int daySec = 0;
      for (final s in entry.value) {
        if (s.durationSeconds != null && s.durationSeconds! > 0) {
          daySec += s.durationSeconds!;
        } else if (s.checkOutTime != null) {
          daySec += s.checkOutTime!.difference(s.checkInTime).inSeconds;
        }
      }
      final parts = entry.key.split('-');
      if (parts.length == 3) {
        final d = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
        final isWknd = d.weekday == DateTime.saturday || d.weekday == DateTime.sunday;
        if (!isWknd && daySec < 28800) {
          shortfallDaysCount++;
        } else {
          fullPresentDaysCount++;
        }
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          minChildSize: 0.45,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Column(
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
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('monthly_attendance_log'),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatMonthYear(month),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Summary metrics card
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                tr('present_days'),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$fullPresentDaysCount',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F9D8A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(height: 24, width: 1, color: const Color(0xFFCBD5E1)),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                tr('shortfall_days'),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$shortfallDaysCount',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFD97706),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(height: 24, width: 1, color: const Color(0xFFCBD5E1)),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                tr('total_work'),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                totalHours > 0 ? '$totalHours ${tr('unit_hr')} $totalMins ${tr('unit_min')}' : '0 ${tr('unit_min')}',
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 8),

                  Expanded(
                    child: records.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.event_busy_outlined, size: 48, color: Colors.grey.shade400),
                                const SizedBox(height: 12),
                                Text(
                                  '${tr('no_attendance_records')} ${_formatMonthYear(month)}',
                                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            controller: scrollController,
                            itemCount: sortedDays.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 12),
                            itemBuilder: (context, dayIdx) {
                              final dayKey = sortedDays[dayIdx];
                              final daySessions = groupedByDay[dayKey] ?? [];

                              int dayWorkSec = 0;
                              for (final s in daySessions) {
                                if (s.durationSeconds != null && s.durationSeconds! > 0) {
                                  dayWorkSec += s.durationSeconds!;
                                } else if (s.checkOutTime != null) {
                                  dayWorkSec += s.checkOutTime!.difference(s.checkInTime).inSeconds;
                                }
                              }
                              final dayH = dayWorkSec ~/ 3600;
                              final dayM = (dayWorkSec % 3600) ~/ 60;
                              final parsedDate = DateTime.tryParse(dayKey) ?? daySessions.first.checkInTime.toLocal();

                              return Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.02),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Day header
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE0F2FE),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Icon(Icons.calendar_today, size: 14, color: Color(0xFF0284C7)),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _formatDateFull(parsedDate),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF1E293B),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF1F5F9),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            '${daySessions.length} ${daySessions.length > 1 ? tr('log_sessions') : tr('log_session')}${dayWorkSec > 0 ? ' • ${_formatWorkHours(dayH, dayM)}' : ''}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF475569),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                                    const SizedBox(height: 8),

                                    // Sessions list for this day
                                    ...daySessions.asMap().entries.map((entry) {
                                      final sIndex = entry.key;
                                      final session = entry.value;
                                      final isCurrent = (session.status == 'CHECKED_IN' || session.status == 'CARRIED_OVER') && session.checkOutTime == null;
                                      final inLoc = _formatSessionLocation(
                                        session.checkInAddress,
                                        session.officeSnapshotName,
                                      );
                                      final outLoc = _formatSessionLocation(
                                        session.checkOutAddress,
                                        session.officeSnapshotName,
                                      );

                                      return Container(
                                        margin: EdgeInsets.only(top: sIndex > 0 ? 10 : 0),
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF8FAFC),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: const Color(0xFFECEFF1)),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  '${tr('session')} #${daySessions.length - sIndex}',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFF1E293B),
                                                  ),
                                                ),
                                                const Spacer(),
                                                if (isCurrent)
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: Colors.green.shade50,
                                                      borderRadius: BorderRadius.circular(10),
                                                      border: Border.all(color: Colors.green.shade300),
                                                    ),
                                                    child: Text(
                                                      tr('active_now'),
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        fontWeight: FontWeight.bold,
                                                        color: Colors.green,
                                                      ),
                                                    ),
                                                  )
                                                else if (session.checkoutReason == 'FORCE_CHECKOUT_OUT_OF_RADIUS')
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: Colors.red.shade50,
                                                      borderRadius: BorderRadius.circular(10),
                                                      border: Border.all(color: Colors.red.shade200),
                                                    ),
                                                    child: Text(
                                                      tr('out_of_radius'),
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        fontWeight: FontWeight.bold,
                                                        color: Colors.red,
                                                      ),
                                                    ),
                                                  )
                                                else if (session.durationSeconds != null)
                                                  Text(
                                                    _formatDuration(session.durationSeconds!),
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: Colors.grey.shade600,
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            // Check-in time & address
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                const Icon(Icons.login, size: 15, color: Colors.green),
                                                const SizedBox(width: 6),
                                                Text(
                                                  '${tr('check_in')}: ',
                                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                                ),
                                                Text(
                                                  session.checkInTime.toLocal().day != parsedDate.day
                                                      ? '${session.checkInTime.toLocal().day} ${tr('month_${session.checkInTime.toLocal().month}')}, ${_formatTime(session.checkInTime)}'
                                                      : _formatTime(session.checkInTime),
                                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                                ),
                                              ],
                                            ),
                                            if (inLoc.isNotEmpty) ...[
                                              const SizedBox(height: 3),
                                              Padding(
                                                padding: const EdgeInsets.only(left: 21),
                                                child: Row(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    const Icon(Icons.location_on_outlined, size: 14, color: primaryColor),
                                                    const SizedBox(width: 4),
                                                    Expanded(
                                                      child: Text(
                                                        inLoc,
                                                        style: TextStyle(
                                                          fontSize: 11.5,
                                                          color: Colors.grey.shade800,
                                                          fontWeight: FontWeight.w500,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                            const SizedBox(height: 6),
                                            // Check-out time & address
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                const Icon(Icons.logout, size: 15, color: Colors.orange),
                                                const SizedBox(width: 6),
                                                Text(
                                                  '${tr('check_out')}: ',
                                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                                ),
                                                Text(
                                                  session.checkOutTime != null
                                                      ? _formatTime(session.checkOutTime!)
                                                      : tr('active_not_checked_out'),
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: session.checkOutTime != null ? Colors.black87 : Colors.green,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            if (session.checkOutTime != null && outLoc.isNotEmpty) ...[
                                              const SizedBox(height: 3),
                                              Padding(
                                                padding: const EdgeInsets.only(left: 21),
                                                child: Row(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Icon(Icons.location_on_outlined, size: 14, color: Colors.orange.shade700),
                                                    const SizedBox(width: 4),
                                                    Expanded(
                                                      child: Text(
                                                        outLoc,
                                                        style: TextStyle(
                                                          fontSize: 11.5,
                                                          color: Colors.grey.shade800,
                                                          fontWeight: FontWeight.w500,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTimeMetric({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String timeValue,
    String? location,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 17, color: iconColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  timeValue,
                  maxLines: timeValue.contains('–') ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: timeValue.contains('–') ? 13 : 15,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ),
            ],
          ),
          if (location != null && location.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 13,
                  color: iconColor,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 6),
            const SizedBox(height: 15),
          ],
        ],
      ),
    );
  }

  Widget _buildBadge(String status) {
    String text;
    Color color;
    Color bg;

    switch (status) {
      case 'PRESENT_WEEK_OFF':
        text = tr('present_week_off_duty');
        color = const Color(0xFF15803D);
        bg = const Color(0xFFDCFCE7);
        break;
      case 'PRESENT':
        text = tr('present');
        color = const Color(0xFF15803D);
        bg = const Color(0xFFDCFCE7);
        break;
      case 'SHORTFALL':
        text = tr('shortfall');
        color = const Color(0xFFD97706);
        bg = const Color(0xFFFEF3C7);
        break;
      case 'HOLIDAY':
        text = tr('holiday');
        color = const Color(0xFF4338CA);
        bg = const Color(0xFFEEF2FF);
        break;
      case 'WEEK_OFF':
        text = tr('week_off');
        color = const Color(0xFF475569);
        bg = const Color(0xFFF1F5F9);
        break;
      case 'ABSENT':
        text = tr('absent');
        color = const Color(0xFFDC2626);
        bg = const Color(0xFFFEE2E2);
        break;
      default:
        text = tr('upcoming');
        color = const Color(0xFF64748B);
        bg = const Color(0xFFF8FAFC);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}

class _WeekdayHeader extends StatelessWidget {
  final String label;
  final bool isWeekend;
  const _WeekdayHeader(this.label, {this.isWeekend = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isWeekend
                ? const Color(0xFF64748B)
                : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }
}
