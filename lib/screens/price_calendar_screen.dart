import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../services/api_service.dart';

/// 价格日历页面
class PriceCalendarScreen extends StatefulWidget {
  final int yardId;
  final String yardName;

  const PriceCalendarScreen({
    super.key,
    required this.yardId,
    required this.yardName,
  });

  @override
  State<PriceCalendarScreen> createState() => _PriceCalendarScreenState();
}

class _PriceCalendarScreenState extends State<PriceCalendarScreen> {
  late DateTime _currentMonth;
  List<dynamic> calendar = [];
  double basePrice = 0;
  bool isLoading = true;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime.now();
    _loadCalendar();
  }

  Future<void> _loadCalendar() async {
    setState(() => isLoading = true);
    try {
      final res = await ApiService.get(
        '/yards/${widget.yardId}/calendar',
        queryParams: {
          'year': _currentMonth.year.toString(),
          'month': (_currentMonth.month).toString(),
        },
      );
      
      setState(() {
        calendar = res['calendar'] ?? [];
        basePrice = res['base_price'] ?? 0;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void _prevMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
    });
    _loadCalendar();
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
    });
    _loadCalendar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(widget.yardName),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // 月份切换
          _buildMonthHeader(),
          
          // 日历
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildCalendar(),
          ),
          
          // 底部说明
          _buildLegend(),
        ],
      ),
    );
  }

  Widget _buildMonthHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: _prevMonth,
          ),
          Text(
            '${_currentMonth.year}年${_currentMonth.month}月',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: _nextMonth,
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return Column(
      children: [
        // 星期标题
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          color: Colors.white,
          child: Row(
            children: ['日', '一', '二', '三', '四', '五', '六']
                .map((d) => Expanded(
                      child: Center(
                        child: Text(
                          d,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: d == '日' || d == '六'
                                ? Colors.red[400]
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
        ),
        
        // 日历网格
        Expanded(
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.all(8),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1,
              ),
              itemCount: _getDaysInMonth() + _getFirstWeekday(),
              itemBuilder: (context, index) {
                final day = index - _getFirstWeekday() + 1;
                
                if (day < 1) return const SizedBox();
                if (day > _getDaysInMonth()) return const SizedBox();
                
                final dateStr = '${_currentMonth.year}-${_currentMonth.month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
                final dayData = calendar.firstWhere(
                  (d) => d['date'] == dateStr,
                  orElse: () => {'date': dateStr, 'status': 'available', 'price': basePrice},
                );
                
                return _buildDayCell(day, dayData);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDayCell(int day, Map<String, dynamic> dayData) {
    final status = dayData['status'] ?? 'available';
    final price = dayData['price'] ?? basePrice;
    final date = DateTime(_currentMonth.year, _currentMonth.month, day);
    final isToday = _isToday(date);
    final isPast = date.isBefore(DateTime.now().subtract(const Duration(days: 1)));
    
    Color bgColor = Colors.white;
    Color textColor = AppTheme.textPrimary;
    Color? borderColor;
    
    if (isPast) {
      bgColor = Colors.grey[100]!;
      textColor = Colors.grey[400]!;
    } else if (status == 'booked') {
      bgColor = Colors.red[50]!;
      textColor = Colors.red;
    } else if (status == 'blocked') {
      bgColor = Colors.grey[200]!;
      textColor = Colors.grey;
    }
    
    if (isToday) {
      borderColor = AppTheme.primaryColor;
    }
    
    return GestureDetector(
      onTap: isPast || status == 'booked' || status == 'blocked'
          ? null
          : () => _onDateSelected(date),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: borderColor != null
              ? Border.all(color: borderColor, width: 2)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$day',
              style: TextStyle(
                fontSize: 14,
                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                color: textColor,
              ),
            ),
            if (!isPast && status != 'blocked')
              Text(
                '¥${price.toInt()}',
                style: TextStyle(
                  fontSize: 10,
                  color: status == 'booked' ? Colors.red : Colors.grey[500],
                ),
              ),
            if (status == 'booked' && !isPast)
              Container(
                margin: const EdgeInsets.only(top: 2),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  '满',
                  style: TextStyle(fontSize: 8, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _onDateSelected(DateTime date) {
    setState(() {
      if (_startDate == null || (_startDate != null && _endDate != null)) {
        _startDate = date;
        _endDate = null;
      } else if (date.isBefore(_startDate!)) {
        _startDate = date;
      } else {
        _endDate = date;
      }
    });
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && 
           date.month == now.month && 
           date.day == now.day;
  }

  int _getFirstWeekday() {
    return DateTime(_currentMonth.year, _currentMonth.month, 1).weekday % 7;
  }

  int _getDaysInMonth() {
    return DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildLegendItem(Colors.white, Colors.grey, '可订'),
          _buildLegendItem(Colors.red[50]!, Colors.red, '已满'),
          _buildLegendItem(Colors.grey[200]!, Colors.grey, '不可订'),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color bgColor, Color textColor, String label) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: textColor.withOpacity(0.3)),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 12, color: textColor)),
      ],
    );
  }
}
