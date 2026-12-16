import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../data/models/record.dart';
import '../../l10n/l10n.dart';
import '../views/dashboard/widgets/dashboard_record_row.dart';
import '../views/home/widgets/record_entry_bottom_sheet.dart';

/// 기록 상세 시트를 연다 (타임라인 한 줄, AI 코치 근거 칩).
/// 밀어서 지운 기록은 시트에서 바로 빼고, 다 지우면 시트를 닫는다.
/// 각 줄의 메뉴에서 기록을 고치거나 지울 수 있다.
Future<void> showRecordDetailSheet(BuildContext context, List<Record> records) {
  return showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    backgroundColor: kCanvas,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(kRadiusXl)),
    ),
    builder: (_) => RecordDetailSheet(records: records),
  );
}

class RecordDetailSheet extends StatefulWidget {
  final List<Record> records;

  const RecordDetailSheet({super.key, required this.records});

  @override
  State<RecordDetailSheet> createState() => _RecordDetailSheetState();
}

class _RecordDetailSheetState extends State<RecordDetailSheet> {
  // 시트를 연 순간의 목록을 들고 있으므로, 지운 기록은 여기서 직접 빼야
  // Dismissible이 트리에 남지 않는다 ("dismissed Dismissible still in tree").
  late final List<Record> _records = [...widget.records];

  void _remove(Record record) {
    setState(() => _records.removeWhere((r) => r.id == record.id));
    if (_records.isEmpty) Navigator.of(context).pop();
  }

  Future<void> _edit(Record record) async {
    final updated = await showRecordEntrySheet(context, editing: record);
    if (updated == null || !mounted) return;
    setState(() {
      final i = _records.indexWhere((r) => r.id == record.id);
      if (i >= 0) _records[i] = updated;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.rowUpdated)));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final r in _records)
            DashboardRecordRow(
              key: ValueKey(r.id),
              record: r,
              onDeleted: () => _remove(r),
              onEdit: () => _edit(r),
            ),
        ],
      ),
    );
  }
}
