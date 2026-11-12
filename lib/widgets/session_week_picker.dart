import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'soft_card.dart';

/// Filters existing sessions by their creation date; this is not a timetable.
class SessionWeekPicker extends StatefulWidget {
  const SessionWeekPicker({
    super.key,
    required this.anchor,
    required this.selected,
    required this.onChanged,
  });
  final DateTime anchor;
  final DateTime? selected;
  final ValueChanged<DateTime?> onChanged;

  @override
  State<SessionWeekPicker> createState() => _SessionWeekPickerState();
}

class _SessionWeekPickerState extends State<SessionWeekPicker> {
  late DateTime _week;
  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  void initState() {
    super.initState();
    _week = _startOfWeek(widget.anchor);
  }

  DateTime _startOfWeek(DateTime day) =>
      DateTime(day.year, day.month, day.day - day.weekday + 1);

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: widget.selected ?? _week,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    setState(() => _week = _startOfWeek(date));
    widget.onChanged(date);
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          IconButton(
            tooltip: 'Minggu sebelumnya',
            onPressed: () => setState(
              () => _week = DateTime(_week.year, _week.month, _week.day - 7),
            ),
            icon: const Icon(Icons.chevron_left, size: 20),
          ),
          Expanded(
            child: TextButton(
              onPressed: _pickDate,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${_months[_week.month - 1]} ${_week.year}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down, size: 18),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Minggu berikutnya',
            onPressed: () => setState(
              () => _week = DateTime(_week.year, _week.month, _week.day + 7),
            ),
            icon: const Icon(Icons.chevron_right, size: 20),
          ),
        ],
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          for (var index = 0; index < 7; index++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: _day(index),
              ),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          const Expanded(
            child: Text(
              'Tanggal pertemuan dibuat',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ),
          if (widget.selected != null)
            TextButton(
              onPressed: () => widget.onChanged(null),
              child: const Text(
                'Semua tanggal',
                style: TextStyle(fontSize: 11),
              ),
            ),
        ],
      ),
    ],
  );

  Widget _day(int index) {
    final date = DateTime(_week.year, _week.month, _week.day + index);
    final active = DateUtils.isSameDay(date, widget.selected);
    return Semantics(
      selected: active,
      button: true,
      label: '${date.day} ${_months[date.month - 1]} ${date.year}',
      child: SoftCard(
        padding: EdgeInsets.zero,
        onTap: () => widget.onChanged(active ? null : date),
        child: Container(
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.md),
            gradient: active
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.navyAccent, AppColors.navy],
                  )
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'][index],
                style: TextStyle(
                  fontSize: 10,
                  color: active ? Colors.white : AppColors.navy,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white : AppColors.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
