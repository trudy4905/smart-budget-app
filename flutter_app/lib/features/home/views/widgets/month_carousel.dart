import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_app/core/theme/app_colors.dart';

class MonthCarousel extends StatefulWidget {
  final DateTime currentDate;
  final void Function(DateTime month) onMonthSelected;

  const MonthCarousel({
    super.key,
    required this.currentDate,
    required this.onMonthSelected,
  });

  @override
  State<MonthCarousel> createState() => MonthCarouselState();
}

class MonthCarouselState extends State<MonthCarousel> {
  static const double _pillWidth = 56.0;
  static const double _pillMarginH = 3.0;
  static const double _pillTotalWidth = _pillWidth + (_pillMarginH * 2);
  static const double _yearLabelWidth = 46.0;

  late final List<DateTime> _months;
  late final ScrollController _scrollCtrl;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final start = DateTime(now.year - 3, 1, 1);
    final end = DateTime(now.year + 2, 12, 1);

    _months = <DateTime>[];
    var cur = DateTime(start.year, start.month, 1);
    while (!cur.isAfter(end)) {
      _months.add(cur);
      cur = DateTime(cur.year, cur.month + 1, 1);
    }

    // 첫 프레임부터 이전 달이 왼쪽 첫 번째, 현재 달이 왼쪽 두 번째 칸에 오도록 초기 오프셋을 즉시 지정합니다.
    _scrollCtrl = ScrollController(
      initialScrollOffset: _offsetForPrevMonth(widget.currentDate),
    );
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  /// [targetDate]의 직전 달이 왼쪽 첫 번째 칸에 위치하도록 정확한 픽셀 오프셋을 계산합니다.
  double _offsetForPrevMonth(DateTime targetDate) {
    int prevYear = targetDate.year;
    int prevMonth = targetDate.month - 1;
    if (prevMonth == 0) {
      prevMonth = 12;
      prevYear--;
    }

    double offset = 0.0;
    int? lastYear;
    for (final m in _months) {
      if (lastYear != null && m.year != lastYear) {
        offset += _yearLabelWidth;
      }
      lastYear = m.year;

      if (m.year == prevYear && m.month == prevMonth) {
        return offset;
      }
      offset += _pillTotalWidth;
    }
    return 0.0;
  }

  void scrollToActive() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollCtrl.hasClients) return;
      final target = _offsetForPrevMonth(widget.currentDate)
          .clamp(0.0, _scrollCtrl.position.maxScrollExtent);
      _scrollCtrl.animateTo(
        target,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentDate = widget.currentDate;

    int? lastYear;
    final items = <Widget>[];
    for (final m in _months) {
      if (lastYear != null && m.year != lastYear) {
        items.add(SizedBox(
          width: _yearLabelWidth,
          child: Padding(
            padding: const EdgeInsets.only(left: 6, right: 2),
            child: Center(
              child: Text(
                '${m.year}년',
                maxLines: 1,
                overflow: TextOverflow.visible,
                style: GoogleFonts.notoSansKr(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textHint,
                ),
              ),
            ),
          ),
        ));
      }
      lastYear = m.year;
      final isActive = m.year == currentDate.year && m.month == currentDate.month;
      items.add(_monthPill(m, isActive));
    }

    return SizedBox(
      height: 40,
      child: SingleChildScrollView(
        controller: _scrollCtrl,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 12, right: 200),
        child: Row(children: items),
      ),
    );
  }

  Widget _monthPill(DateTime m, bool isActive) {
    return GestureDetector(
      onTap: () => widget.onMonthSelected(m),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: _pillWidth,
        margin: const EdgeInsets.symmetric(horizontal: _pillMarginH, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFD3E3FD) : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? Colors.transparent : const Color(0xFFE0E0E0),
          ),
        ),
        child: Center(
          child: Text(
            '${m.month}월',
            style: GoogleFonts.notoSansKr(
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
              color: isActive ? AppColors.textMain : AppColors.textSub,
            ),
          ),
        ),
      ),
    );
  }
}
