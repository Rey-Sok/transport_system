import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class MyDatePicker extends StatefulWidget {
  final DateTime? initialValue;
  final ValueChanged<DateTime?> onDateChanged;
  final String? dialogTitle;

  const MyDatePicker({
    super.key,
    this.initialValue,
    required this.onDateChanged,
    this.dialogTitle,
  });

  @override
  State<MyDatePicker> createState() => _MyDatePickerState();
}

class _MyDatePickerState extends State<MyDatePicker> {
  DateTime? _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  // បើកប្រតិទិនសម្រាប់ជ្រើសរើសថ្ងៃ
  Future<void> _openDatePicker() async {
    final DateTime? picked = await showDialog<DateTime>(
      context: context,
      builder: (_) => _DateDialog(
        title: widget.dialogTitle ?? 'ជ្រើសរើសថ្ងៃកំណើត',
        initialDate: _value ?? DateTime(2000, 1, 1),
        firstDate: DateTime(1900),
        lastDate: DateTime.now(),
      ),
    );

    if (!mounted) return;

    if (picked != null && picked != _value) {
      setState(() {
        _value = picked;
      });
      widget.onDateChanged(picked);
    }
  }

  // បង្ហាញថ្ងៃខែជាទម្រង់ ថ្ងៃ/ខែ/ឆ្នាំ (ឧទាហរណ៍ 05/03/2000)
  String _formatDate(DateTime? date) {
    if (date == null) return 'ជ្រើសរើសថ្ងៃខែឆ្នាំ';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  // ដកចេញពេលដែលបានជ្រើសរើស
  void _clearDate() {
    setState(() {
      _value = null;
    });
    widget.onDateChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _openDatePicker,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.cardLen),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                _formatDate(_value),
                style: TextStyle(
                  color: _value == null
                      ? AppColors.textSecondary
                      : Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
            Row(
              children: [
                // ប៊ូតុងលុប (បង្ហាញលុះត្រាតែបានជ្រើសរើសថ្ងៃ)
                if (_value != null)
                  GestureDetector(
                    onTap: _clearDate,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Icon(
                        Icons.close,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                    ),
                  ),
                // រូបតំណាងប្រតិទិន
                const Icon(
                  Icons.calendar_today,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// Dialog ប្រតិទិន (ស្ទីលតាមរូប)
// =====================================================================
class _DateDialog extends StatefulWidget {
  final String title;
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  const _DateDialog({
    required this.title,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  @override
  State<_DateDialog> createState() => _DateDialogState();
}

class _DateDialogState extends State<_DateDialog> {
  // ពណ៌តាមរូប
  static const Color _ink = Color(0xFF0B1220); // អក្សរខ្មៅ
  static const Color _slate = Color(0xFF64748B); // ថ្ងៃមិនអាចជ្រើស
  static const Color _faint = Color(0xFFB4BBC7); // ថ្ងៃខែមុន/ក្រោយ
  static const Color _surface = Color(0xFFF6F7F9); // ផ្ទៃប៊ូតុង
  static const Color _line = Color(0xFFE2E5EA); // ស៊ុម
  static const Color _navy = Color(0xFF111827); // ប៊ូតុងរក្សាទុក / ថ្ងៃបានជ្រើស

  static const double _rowHeight = 44;
  static const double _bodyHeight = 36 + _rowHeight * 6;

  static const List<String> _months = [
    'មករា',
    'កុម្ភៈ',
    'មីនា',
    'មេសា',
    'ឧសភា',
    'មិថុនា',
    'កក្កដា',
    'សីហា',
    'កញ្ញា',
    'តុលា',
    'វិច្ឆិកា',
    'ធ្នូ',
  ];

  // អាទិត្យ ចន្ទ អង្គារ ពុធ ព្រហស្បតិ៍ សុក្រ សៅរ៍
  static const List<String> _weekdays = ['អា', 'ច', 'អ', 'ព', 'ព្រ', 'សុ', 'ស'];

  late final DateTime _first;
  late final DateTime _last;
  late DateTime _selected;
  late DateTime _month; // ថ្ងៃទី 1 នៃខែដែលកំពុងបង្ហាញ
  bool _showYears = false;
  ScrollController? _yearController;

  @override
  void initState() {
    super.initState();
    _first = DateUtils.dateOnly(widget.firstDate);
    _last = DateUtils.dateOnly(widget.lastDate);

    var initial = DateUtils.dateOnly(widget.initialDate);
    if (initial.isBefore(_first)) initial = _first;
    if (initial.isAfter(_last)) initial = _last;

    _selected = initial;
    _month = DateTime(initial.year, initial.month);
  }

  @override
  void dispose() {
    _yearController?.dispose();
    super.dispose();
  }

  bool get _canPrev =>
      !_showYears && _month.isAfter(DateTime(_first.year, _first.month));

  bool get _canNext =>
      !_showYears && _month.isBefore(DateTime(_last.year, _last.month));

  void _shiftMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
    });
  }

  void _toggleYears() {
    if (_showYears) {
      setState(() => _showYears = false);
      return;
    }
    final index = _last.year - _month.year;
    final offset = (((index ~/ 3) - 1) * 52.0)
        .clamp(0.0, double.infinity)
        .toDouble();
    _yearController?.dispose();
    _yearController = ScrollController(initialScrollOffset: offset);
    setState(() => _showYears = true);
  }

  void _pickYear(int year) {
    var m = DateTime(year, _month.month);
    final firstM = DateTime(_first.year, _first.month);
    final lastM = DateTime(_last.year, _last.month);
    if (m.isAfter(lastM)) m = lastM;
    if (m.isBefore(firstM)) m = firstM;
    setState(() {
      _month = m;
      _showYears = false;
    });
  }

  void _pickDay(DateTime date) {
    setState(() {
      _selected = date;
      _month = DateTime(date.year, date.month);
    });
  }

  // ប៊ូតុងព្រួញ (ឆ្វេង/ស្ដាំ)
  Widget _arrowButton(IconData icon, VoidCallback? onTap) {
    return Material(
      color: _surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: _line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 18, color: onTap == null ? _faint : _ink),
        ),
      ),
    );
  }

  // ក្បាល: ព្រួញ + ខែ/ឆ្នាំ
  Widget _buildHeader() {
    return Row(
      children: [
        _arrowButton(Icons.arrow_back, _canPrev ? () => _shiftMonth(-1) : null),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: _toggleYears,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${_months[_month.month - 1]} ${_month.year}',
                    style: const TextStyle(color: _ink, fontSize: 16),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _showYears
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 18,
                    color: _slate,
                  ),
                ],
              ),
            ),
          ),
        ),
        _arrowButton(
          Icons.arrow_forward,
          _canNext ? () => _shiftMonth(1) : null,
        ),
      ],
    );
  }

  // ក្រឡាថ្ងៃនីមួយៗ
  Widget _dayCell(DateTime date) {
    final inMonth = date.month == _month.month;
    final disabled = date.isBefore(_first) || date.isAfter(_last);
    final selected = DateUtils.isSameDay(date, _selected);

    Color textColor;
    if (selected) {
      textColor = Colors.white;
    } else if (!inMonth) {
      textColor = _faint;
    } else if (disabled) {
      textColor = _slate;
    } else {
      textColor = _ink;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: disabled ? null : () => _pickDay(date),
      child: Center(
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: selected
              ? BoxDecoration(
                  color: _navy,
                  borderRadius: BorderRadius.circular(10),
                )
              : null,
          child: Text(
            '${date.day}',
            style: TextStyle(color: textColor, fontSize: 16),
          ),
        ),
      ),
    );
  }

  // ប្រតិទិនប្រចាំខែ (6 ជួរ)
  Widget _buildCalendar() {
    final leading = _month.weekday % 7; // អាទិត្យ = 0
    final start = DateTime(_month.year, _month.month, 1 - leading);

    return Column(
      children: [
        SizedBox(
          height: 36,
          child: Row(
            children: [
              for (final d in _weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      d,
                      style: const TextStyle(color: _slate, fontSize: 14),
                    ),
                  ),
                ),
            ],
          ),
        ),
        for (int r = 0; r < 6; r++)
          SizedBox(
            height: _rowHeight,
            child: Row(
              children: [
                for (int c = 0; c < 7; c++)
                  Expanded(
                    child: _dayCell(
                      DateTime(start.year, start.month, start.day + r * 7 + c),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  // បញ្ជីឆ្នាំ (ចុចលើខែ/ឆ្នាំ ដើម្បីបើក)
  Widget _buildYears() {
    final years = [for (int y = _last.year; y >= _first.year; y--) y];

    return GridView.builder(
      controller: _yearController,
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisExtent: 44,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: years.length,
      itemBuilder: (_, i) {
        final year = years[i];
        final isSelected = year == _month.year;

        return GestureDetector(
          onTap: () => _pickYear(year),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? _navy : _surface,
              borderRadius: BorderRadius.circular(10),
              border: isSelected ? null : Border.all(color: _line),
            ),
            child: Text(
              '$year',
              style: TextStyle(
                color: isSelected ? Colors.white : _ink,
                fontSize: 15,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ចំណងជើង
              Text(
                widget.title,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              _buildHeader(),

              const SizedBox(height: 12),

              SizedBox(
                height: _bodyHeight,
                child: _showYears ? _buildYears() : _buildCalendar(),
              ),

              const SizedBox(height: 16),

              // ប៊ូតុងខាងក្រោម
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SizedBox(
                    height: 48,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: _surface,
                        foregroundColor: _ink,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: const BorderSide(color: _line),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'បោះបង់',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 48,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: _navy,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context, _selected),
                      child: const Text(
                        'រក្សាទុក',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
