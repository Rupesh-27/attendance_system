import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/hrms_backend.dart';
import '../services/language_service.dart';

/// Displays BrandHRMS Permission types, open/closed requests, and apply/withdraw/cancel actions.
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  static const Color primaryColor = Color(0xFF0F9D8A);

  bool _isLoading = true;
  int _tabIndex = 0; // 0: Open, 1: Closed
  List<HrmsPermissionType> _types = [];
  List<HrmsPermissionItem> _openItems = [];
  List<HrmsPermissionItem> _closedItems = [];
  List<String> _managers = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        HrmsBackend.instance.getPermissionTypes(),
        HrmsBackend.instance.getPermissions(open: true),
        HrmsBackend.instance.getPermissions(open: false),
        HrmsBackend.instance.getReportingManagerNames(),
      ]);
      if (!mounted) return;
      setState(() {
        _types = results[0] as List<HrmsPermissionType>;
        _openItems = results[1] as List<HrmsPermissionItem>;
        _closedItems = results[2] as List<HrmsPermissionItem>;
        _managers = results[3] as List<String>;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeList = _tabIndex == 0 ? _openItems : _closedItems;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: Text(
          tr('hrms_permissions'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: _types.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _openApplyPermissionSheet,
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: Text(
                tr('hrms_apply_permission'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
      body: RefreshIndicator(
        onRefresh: _load,
        color: primaryColor,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: primaryColor))
            : ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  if (_managers.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.supervisor_account_outlined,
                              color: primaryColor, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${tr('hrms_reporting_manager')}: ${_managers.join(', ')}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_types.isNotEmpty) ...[
                    Text(
                      tr('hrms_permission_types'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _types
                          .map(
                            (t) => Chip(
                              backgroundColor: Colors.white,
                              side: BorderSide(
                                color: primaryColor.withValues(alpha: 0.3),
                              ),
                              label: Text(
                                '${t.name} (${t.maxHours}h / ${t.maxCounts})',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: _buildSegmentBtn(
                          label: '${tr('hrms_open')} (${_openItems.length})',
                          selected: _tabIndex == 0,
                          onTap: () => setState(() => _tabIndex = 0),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildSegmentBtn(
                          label: '${tr('hrms_closed')} (${_closedItems.length})',
                          selected: _tabIndex == 1,
                          onTap: () => setState(() => _tabIndex = 1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (activeList.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        tr('hrms_no_records'),
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                      ),
                    )
                  else
                    ...activeList.map(_buildPermissionCard),
                ],
              ),
      ),
    );
  }

  Widget _buildSegmentBtn({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? primaryColor : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: selected ? Colors.white : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionCard(HrmsPermissionItem item) {
    final normalized = item.status.trim().toLowerCase();
    final canWithdraw =
        normalized == 'pending' || normalized == 'cancellation pending';
    final canCancel = normalized == 'approved';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.typeName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.5,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.status,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${item.date}  •  ${item.fromTime} - ${item.toTime} (${item.totalHours}h)',
            style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
          ),
          if (item.reason.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              item.reason,
              style: const TextStyle(fontSize: 13, color: Color(0xFF334155)),
            ),
          ],
          if (canWithdraw || canCancel) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () =>
                    _confirmPermissionAction(item, withdraw: canWithdraw),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFDC2626),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                icon: Icon(
                  canWithdraw ? Icons.undo_rounded : Icons.cancel_outlined,
                  size: 16,
                ),
                label: Text(
                  canWithdraw ? tr('withdraw') : tr('cancel'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmPermissionAction(
    HrmsPermissionItem item, {
    required bool withdraw,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(withdraw ? tr('withdraw') : tr('cancel')),
        content: Text(
          '${item.typeName} (${item.date} ${item.fromTime}-${item.toTime})',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('back')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            child: Text(withdraw ? tr('withdraw') : tr('cancel')),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final res = withdraw
        ? await ApiService.withdrawPermissionBrandHrms(item.id)
        : await ApiService.cancelPermissionBrandHrms(item.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message']?.toString() ?? ''),
        backgroundColor:
            res['success'] == true ? primaryColor : const Color(0xFFDC2626),
      ),
    );
    if (res['success'] == true) {
      _load();
    }
  }

  Future<void> _openApplyPermissionSheet() async {
    if (_types.isEmpty) return;
    int selectedTypeId = _types.first.id;
    DateTime selectedDate = DateTime.now();
    TimeOfDay fromTime = const TimeOfDay(hour: 10, minute: 0);
    TimeOfDay toTime = const TimeOfDay(hour: 11, minute: 0);
    final reasonCtrl = TextEditingController();
    final remarksCtrl = TextEditingController();
    bool isSubmitting = false;
    String? errorMsg;

    String fmtHhMm(TimeOfDay t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

    String fmtYmd(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tr('hrms_apply_permission'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: selectedTypeId,
                  decoration: InputDecoration(
                    labelText: tr('hrms_permission_type'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: _types
                      .map(
                        (t) => DropdownMenuItem<int>(
                          value: t.id,
                          child: Text('${t.name} (${t.maxHours}h)'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => selectedTypeId = v);
                  },
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDate,
                      firstDate:
                          DateTime.now().subtract(const Duration(days: 30)),
                      lastDate: DateTime.now().add(const Duration(days: 90)),
                    );
                    if (picked != null) {
                      setModalState(() => selectedDate = picked);
                    }
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: tr('date'),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixIcon: const Icon(Icons.calendar_today, size: 18),
                    ),
                    child: Text(fmtYmd(selectedDate)),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: fromTime,
                          );
                          if (picked != null) {
                            setModalState(() => fromTime = picked);
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: tr('hrms_from_time'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(fmtHhMm(fromTime)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: toTime,
                          );
                          if (picked != null) {
                            setModalState(() => toTime = picked);
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: tr('hrms_to_time'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(fmtHhMm(toTime)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reasonCtrl,
                  decoration: InputDecoration(
                    labelText: tr('reason'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: remarksCtrl,
                  decoration: InputDecoration(
                    labelText: tr('hrms_remarks'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    errorMsg!,
                    style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (reasonCtrl.text.trim().isEmpty) {
                            setModalState(
                                () => errorMsg = tr('error_provide_reason'));
                            return;
                          }
                          setModalState(() {
                            isSubmitting = true;
                            errorMsg = null;
                          });
                          final res = await ApiService.applyPermissionBrandHrms(
                            permissionTypeId: selectedTypeId,
                            date: fmtYmd(selectedDate),
                            fromTime: fmtHhMm(fromTime),
                            toTime: fmtHhMm(toTime),
                            reason: reasonCtrl.text.trim(),
                            remarks: remarksCtrl.text.trim(),
                          );
                          if (!ctx.mounted) return;
                          if (res['success'] == true) {
                            Navigator.pop(ctx);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content:
                                      Text(res['message']?.toString() ?? ''),
                                  backgroundColor: primaryColor,
                                ),
                              );
                              _load();
                            }
                          } else {
                            setModalState(() {
                              isSubmitting = false;
                              errorMsg = res['message']?.toString() ??
                                  'Submission failed';
                            });
                          }
                        },
                  child: isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(tr('submit_request')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    reasonCtrl.dispose();
    remarksCtrl.dispose();
  }
}
