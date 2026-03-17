import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../services/api_service.dart';

/// 主播开播页面
class LiveStreamerScreen extends StatefulWidget {
  const LiveStreamerScreen({super.key});

  @override
  State<LiveStreamerScreen> createState() => _LiveStreamerScreenState();
}

class _LiveStreamerScreenState extends State<LiveStreamerScreen> {
  final _titleController = TextEditingController();
  bool isCreating = false;
  bool isLive = false;
  Map<String, dynamic>? roomInfo;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _createLive() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入直播标题')),
      );
      return;
    }

    setState(() => isCreating = true);
    try {
      final res = await ApiService.post('/live/create', body: {
        'title': _titleController.text,
      });

      if (res['success']) {
        setState(() {
          roomInfo = res;
          isCreating = false;
        });
        _showReadyToStreamDialog();
      }
    } catch (e) {
      setState(() => isCreating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('创建失败: $e')),
      );
    }
  }

  Future<void> _startLive() async {
    if (roomInfo == null) return;

    try {
      await ApiService.post('/live/${roomInfo!['room_id']}/start', body: {});
      setState(() => isLive = true);
      _showLiveStreamingView();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('开始直播失败: $e')),
      );
    }
  }

  Future<void> _endLive() async {
    if (roomInfo == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('结束直播'),
        content: const Text('确定要结束直播吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('继续直播'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('结束直播'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ApiService.post('/live/${roomInfo!['room_id']}/end', body: {});
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('直播已结束')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('结束失败: $e')),
        );
      }
    }
  }

  void _showReadyToStreamDialog() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('准备开播', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            const Text('推流地址（复制到OBS/直播软件）：'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      roomInfo!['push_url'] ?? '',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('已复制')),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _startLive();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('开始直播', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLiveStreamingView() {
    // 实际直播需要集成腾讯云等SDK
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => WillPopScope(
        onWillPop: () async => false,
        child: Dialog.fullscreen(
          child: Container(
            color: Colors.black,
            child: SafeArea(
              child: Column(
                children: [
                  // 顶部信息栏
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.black.withOpacity(0.5),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.grey[700],
                          child: const Icon(Icons.person, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _titleController.text,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                              const Row(
                                children: [
                                  Icon(Icons.fiber_manual_record, color: Colors.red, size: 12),
                                  SizedBox(width: 4),
                                  Text('直播中', style: TextStyle(color: Colors.red, fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: _endLive,
                        ),
                      ],
                    ),
                  ),
                  
                  // 直播画面区域（实际应集成SDK）
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.videocam, size: 64, color: Colors.grey),
                          const SizedBox(height: 20),
                          Text(
                            '直播中...\n（需要集成腾讯云直播SDK）',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey[400]),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            '推流地址：${roomInfo?['push_url'] ?? ''}',
                            style: TextStyle(color: Colors.grey[600], fontSize: 10),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // 底部操作栏
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.black.withOpacity(0.5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildLiveActionButton(Icons.flip_camera_ios, '切换'),
                        _buildLiveActionButton(Icons.mic_off, '静音'),
                        _buildLiveActionButton(Icons.spa, '美颜'),
                        _buildLiveActionButton(Icons.more_vert, '更多'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLiveActionButton(IconData icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          backgroundColor: Colors.grey[800],
          child: Icon(icon, color: Colors.white),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 10)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('我要开播'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '直播标题',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: '给你的直播起个好标题...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              maxLength: 30,
            ),
            const SizedBox(height: 20),
            const Text(
              '直播封面',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate, size: 48, color: Colors.grey[400]),
                  const SizedBox(height: 8),
                  Text('点击上传封面', style: TextStyle(color: Colors.grey[500])),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              '直播须知',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildNoticeItem('1. 直播内容需符合社区规范'),
            _buildNoticeItem('2. 禁止传播违法违规内容'),
            _buildNoticeItem('3. 保持网络稳定，确保直播流畅'),
            _buildNoticeItem('4. 积极互动，营造良好氛围'),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isCreating ? null : _createLive,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isCreating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('创建直播间', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoticeItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(Icons.check_circle, size: 16, color: AppTheme.primaryColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: 14, color: Colors.grey[700])),
          ),
        ],
      ),
    );
  }
}
