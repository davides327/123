import 'package:flutter/material.dart';
import '../models/yard.dart';
import '../utils/theme.dart';
import '../services/api_service.dart';

/// 预订页面
class BookingScreen extends StatefulWidget {
  final Yard yard;

  const BookingScreen({super.key, required this.yard});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime? checkInDate;
  DateTime? checkOutDate;
  int adults = 2;
  int children = 0;
  String? guestName;
  String? guestPhone;
  String? note;
  bool isLoading = false;
  
  // 购物金相关
  double shoppingGoldBalance = 0;
  double useShoppingGold = 0;
  bool useGold = false;

  int get nights {
    if (checkInDate == null || checkOutDate == null) return 0;
    return checkOutDate!.difference(checkInDate!).inDays;
  }

  double get totalPrice {
    return nights * widget.yard.pricePerNight;
  }
  
  double get finalPrice {
    final price = totalPrice - useShoppingGold;
    return price < 0 ? 0 : price;
  }
  
  @override
  void initState() {
    super.initState();
    _checkLoginAndLoadData();
  }
  
  Future<void> _checkLoginAndLoadData() async {
    try {
      final token = await ApiService.getToken();
      if (token == null) {
        // 未登录，提示并返回
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('请先登录后再预订')),
          );
          Navigator.pop(context);
        }
        return;
      }
      _loadShoppingGold();
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }
  
  Future<void> _loadShoppingGold() async {
    try {
      final res = await ApiService.get('/user/shopping-gold');
      if (res['success']) {
        setState(() {
          shoppingGoldBalance = res['account']['balance'] ?? 0;
        });
      }
    } catch (e) {
      // 未登录或获取失败，忽略
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('预订确认'),
        centerTitle: true,
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 小院信息卡片
            _buildYardCard(),
            const SizedBox(height: 16),

            // 日期选择
            _buildDateSection(),
            const SizedBox(height: 16),

            // 入住人数
            _buildGuestsSection(),
            const SizedBox(height: 16),

            // 联系信息
            _buildContactSection(),
            const SizedBox(height: 16),

            // 备注
            _buildNoteSection(),
            const SizedBox(height: 24),

            // 价格明细
            _buildPriceSection(),
            const SizedBox(height: 24),

            // 提交按钮
            _buildSubmitButton(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildYardCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              widget.yard.coverImage ?? '',
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 80,
                height: 80,
                color: Colors.grey[200],
                child: const Icon(Icons.home_work, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.yard.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.yard.location ?? '',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.star, size: 14, color: Colors.amber[600]),
                    const SizedBox(width: 2),
                    Text(
                      '${widget.yard.rating}',
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '¥${widget.yard.pricePerNight.toInt()}/晚',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.accentColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '入住日期',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildDateButton(
                  label: '入住',
                  date: checkInDate,
                  onTap: () => _selectDate(true),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildDateButton(
                  label: '离店',
                  date: checkOutDate,
                  onTap: () => _selectDate(false),
                ),
              ),
            ],
          ),
          if (nights > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.nights_stay, size: 16, color: AppTheme.primaryColor),
                  const SizedBox(width: 6),
                  Text(
                    '共 $nights 晚',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDateButton({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: date == null ? Colors.grey : AppTheme.primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  date != null
                      ? '${date.month}月${date.day}日'
                      : '请选择',
                  style: TextStyle(
                    fontSize: 15,
                    color: date == null ? Colors.grey : Colors.black,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(bool isCheckIn) async {
    final now = DateTime.now();
    final firstDate = isCheckIn ? now : (checkInDate ?? now);
    final initialDate = isCheckIn
        ? (checkInDate ?? now)
        : (checkOutDate ?? (checkInDate?.add(const Duration(days: 1)) ?? now.add(const Duration(days: 1))));

    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(now.year + 1),
      locale: const Locale('zh', 'CN'),
    );

    if (selected != null) {
      setState(() {
        if (isCheckIn) {
          checkInDate = selected;
          if (checkOutDate != null && !checkOutDate!.isAfter(checkInDate!)) {
            checkOutDate = checkInDate!.add(const Duration(days: 1));
          }
        } else {
          checkOutDate = selected;
        }
      });
    }
  }

  Widget _buildGuestsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '入住人数',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildGuestCounter('成人', adults, (v) => setState(() => adults = v)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildGuestCounter('儿童', children, (v) => setState(() => children = v)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGuestCounter(String label, int value, Function(int) onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        Row(
          children: [
            IconButton(
              onPressed: value > 0 ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove_circle_outline),
              iconSize: 28,
              color: AppTheme.primaryColor,
            ),
            Text('$value', style: const TextStyle(fontSize: 16)),
            IconButton(
              onPressed: value < 10 ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add_circle_outline),
              iconSize: 28,
              color: AppTheme.primaryColor,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildContactSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '联系信息',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            decoration: const InputDecoration(
              labelText: '入住人姓名',
              hintText: '请输入入住人姓名',
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => guestName = v,
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(
              labelText: '联系电话',
              hintText: '请输入联系电话',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.phone,
            onChanged: (v) => guestPhone = v,
          ),
        ],
      ),
    );
  }

  Widget _buildNoteSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '备注',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(
              hintText: '如有特殊需求请备注（选填）',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
            onChanged: (v) => note = v,
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '价格明细',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('房费 ¥${widget.yard.pricePerNight.toInt()} × $nights 晚'),
              Text('¥${totalPrice.toInt()}'),
            ],
          ),
          
          // 购物金抵扣选项
          if (shoppingGoldBalance > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B00).withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: useGold 
                    ? const Color(0xFFFF6B00) 
                    : Colors.grey[300]!,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            useGold = !useGold;
                            if (useGold) {
                              useShoppingGold = shoppingGoldBalance > totalPrice 
                                  ? totalPrice 
                                  : shoppingGoldBalance;
                            } else {
                              useShoppingGold = 0;
                            }
                          });
                        },
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: useGold 
                                  ? const Color(0xFFFF6B00) 
                                  : Colors.grey[400]!,
                              width: 2,
                            ),
                            color: useGold 
                                ? const Color(0xFFFF6B00) 
                                : Colors.transparent,
                          ),
                          child: useGold 
                              ? const Icon(
                                  Icons.check, 
                                  size: 14, 
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.card_giftcard,
                        size: 18,
                        color: Color(0xFFFF6B00),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '使用购物金抵扣',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                      Text(
                        '余额: ¥${shoppingGoldBalance.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                  if (useGold && useShoppingGold > 0) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '购物金抵扣',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          '-¥${useShoppingGold.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFF6B00),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
          
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '合计',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '¥${finalPrice.toInt()}',
                style: const TextStyle(
                  fontSize: 20,
                  color: AppTheme.accentColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    final canSubmit = checkInDate != null && checkOutDate != null && nights > 0;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: canSubmit && !isLoading ? _submitBooking : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.accentColor,
          disabledBackgroundColor: Colors.grey[300],
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                canSubmit ? '提交订单 ¥${finalPrice.toInt()}' : '请选择入住日期',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  Future<void> _submitBooking() async {
    if (guestName == null || guestName!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入入住人姓名')),
      );
      return;
    }

    if (guestPhone == null || guestPhone!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入联系电话')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // 创建订单
      final res = await ApiService.post('/bookings', body: {
        'yard_id': widget.yard.id,
        'check_in': checkInDate!.toIso8601String().split('T')[0],
        'check_out': checkOutDate!.toIso8601String().split('T')[0],
        'nights': nights,
        'adults': adults,
        'children': children,
        'guest_name': guestName,
        'guest_phone': guestPhone,
        'note': note,
      });

      if (res['success'] && useGold && useShoppingGold > 0) {
        // 使用购物金抵扣
        try {
          await ApiService.post('/shopping-gold/use', body: {
            'order_id': res['order_id'] ?? res['id'],
            'amount': useShoppingGold,
          });
        } catch (e) {
          // 购物金使用失败不影响订单
        }
      }

      if (res['success']) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('订单提交成功！')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('提交失败：$e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }
}
