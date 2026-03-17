import 'package:flutter/material.dart';
import '../utils/theme.dart';

/// 在线客服页面
class CustomerServiceScreen extends StatefulWidget {
  const CustomerServiceScreen({super.key});

  @override
  State<CustomerServiceScreen> createState() => _CustomerServiceScreenState();
}

class _CustomerServiceScreenState extends State<CustomerServiceScreen> {
  final _messageController = TextEditingController();
  final List<_ChatMessage> _messages = [];
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    // 初始欢迎消息
    _messages.add(_ChatMessage(
      content: '您好！欢迎咨询伴隐小院 🏡\n\n我是您的专属客服小伴，很高兴为您服务！\n\n请问有什么可以帮助您的吗？',
      isFromUser: false,
      time: DateTime.now(),
    ));
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(_ChatMessage(
        content: text,
        isFromUser: true,
        time: DateTime.now(),
      ));
      _messageController.clear();
      _isTyping = true;
    });

    // 模拟客服回复
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() {
        _isTyping = false;
        _messages.add(_ChatMessage(
          content: _generateReply(text),
          isFromUser: false,
          time: DateTime.now(),
        ));
      });
    });
  }

  String _generateReply(String userMessage) {
    final lowerMsg = userMessage.toLowerCase();
    
    if (lowerMsg.contains('预订') || lowerMsg.contains('预定') || lowerMsg.contains('预约')) {
      return '预订小院非常简单！\n\n📱 预订步骤：\n1. 打开APP选择心仪的小院\n2. 选择入住日期\n3. 填写入住人信息\n4. 使用购物金抵扣（会员专享）\n5. 确认支付即可\n\n💡 提示：成为推荐官可享9折优惠！';
    }
    
    if (lowerMsg.contains('退款') || lowerMsg.contains('取消')) {
      return '我们的退款政策如下：\n\n✅ 入住前7天取消：全额退款\n✅ 入住前3-7天取消：退80%\n✅ 入住前1-3天取消：退50%\n❌ 入住当天取消：不可退款\n\n💰 退款将在3-5个工作日原路返回。';
    }
    
    if (lowerMsg.contains('推荐官') || lowerMsg.contains('分销') || lowerMsg.contains('佣金')) {
      return '成为伴隐推荐官享受多重权益！\n\n🎁 半年会员 ¥3000\n• 3000购物金\n• 10-30%佣金分成\n• 免费换住2-3个月\n\n🎁 全年会员 ¥5000\n• 5000购物金\n• 10-40%佣金分成\n• AI口播智能体\n\n点击APP底部"推荐官"了解详情！';
    }
    
    if (lowerMsg.contains('换住')) {
      return '小院换住是会员专属权益！\n\n📍 换住规则：\n• 使用购物金兑换全国小院\n• 2-3个月自由换住\n• 需提前7天预约\n• 节假日除外\n\n在"个人中心-小院换住"页面即可申请！';
    }
    
    if (lowerMsg.contains('直播')) {
      return '直播带货佣金政策：\n\n💰 半年会员：10-30%\n💰 全年会员：10-40%\n📅 每月自动结算\n💵 满100元可提现\n\n🎁 额外补贴：\n• 每个商品每月补贴50-60元\n• 最多20个商品';
    }
    
    if (lowerMsg.contains('人工')) {
      return '正在为您转接人工客服...\n\n⏰ 当前排队人数：3人\n预计等待时间：2分钟\n\n您也可以拨打24小时客服热线：\n📞 400-888-8888';
    }
    
    return '感谢您的咨询！\n\n您可能想了解：\n• 🏡 如何预订小院\n• 💰 退款政策\n• 🌟 推荐官权益\n• 🏠 小院换住规则\n\n或者拨打客服热线：400-888-8888';
  }

  void _sendQuickMessage(String text) {
    _messageController.text = text;
    _sendMessage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('在线客服'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.phone),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('客服热线：400-888-8888')),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 头部提示
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.support_agent, color: AppTheme.primaryColor),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '伴隐小院客服中心',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '专业客服团队 · 7×24小时在线',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // 快捷问题
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildQuickChip('如何预订'),
                  _buildQuickChip('退款政策'),
                  _buildQuickChip('推荐官'),
                  _buildQuickChip('换住规则'),
                  _buildQuickChip('直播佣金'),
                  _buildQuickChip('人工客服'),
                ],
              ),
            ),
          ),
          
          // 聊天区域
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (_isTyping && index == _messages.length) {
                  return _buildTypingIndicator();
                }
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),
          
          // 联系方式卡片
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildContactItem(Icons.phone, '400-888-8888'),
                _buildContactItem(Icons.chat, 'banyinkefu'),
                _buildContactItem(Icons.email, 'service@banyin.com'),
              ],
            ),
          ),
          
          // 输入框
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: '请输入您的问题...',
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _sendMessage,
                    icon: const Icon(Icons.send),
                    color: AppTheme.primaryColor,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickChip(String text) {
    return GestureDetector(
      onTap: () => _sendQuickMessage(text),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            color: AppTheme.primaryColor,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(_ChatMessage message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: message.isFromUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isFromUser)
            CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.accentColor,
              child: const Text('👩', style: TextStyle(fontSize: 16)),
            ),
          if (!message.isFromUser) const SizedBox(width: 8),
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.7,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: message.isFromUser ? AppTheme.primaryColor : Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              message.content,
              style: TextStyle(
                color: message.isFromUser ? Colors.white : Colors.black87,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
          if (message.isFromUser) const SizedBox(width: 8),
          if (message.isFromUser)
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.grey[300],
              child: const Text('👤', style: TextStyle(fontSize: 16)),
            ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppTheme.accentColor,
            child: const Text('👩', style: TextStyle(fontSize: 16)),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDot(0),
                _buildDot(1),
                _buildDot(2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + index * 150),
      builder: (context, value, child) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: Colors.grey[400]!.withOpacity(value),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }

  Widget _buildContactItem(IconData icon, String text) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已复制：$text')),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 24),
          const SizedBox(height: 4),
          Text(text, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}

class _ChatMessage {
  final String content;
  final bool isFromUser;
  final DateTime time;

  _ChatMessage({
    required this.content,
    required this.isFromUser,
    required this.time,
  });
}
