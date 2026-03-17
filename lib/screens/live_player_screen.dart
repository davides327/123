import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../services/api_service.dart';

/// 直播间观看页面
class LivePlayerScreen extends StatefulWidget {
  final int roomId;

  const LivePlayerScreen({super.key, required this.roomId});

  @override
  State<LivePlayerScreen> createState() => _LivePlayerScreenState();
}

class _LivePlayerScreenState extends State<LivePlayerScreen> {
  Map<String, dynamic>? roomInfo;
  List<dynamic> comments = [];
  final _commentController = TextEditingController();
  bool isLoading = true;
  bool isLiked = false;
  int likeCount = 0;

  @override
  void initState() {
    super.initState();
    _loadRoomInfo();
    _loadComments();
    // 定时刷新弹幕
    Future.delayed(const Duration(seconds: 3), _autoRefreshComments);
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadRoomInfo() async {
    try {
      final res = await ApiService.get('/live/${widget.roomId}');
      setState(() {
        roomInfo = res['room'];
        likeCount = roomInfo?['like_count'] ?? 0;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> _loadComments() async {
    try {
      final res = await ApiService.get('/live/${widget.roomId}/comments?limit=50');
      setState(() {
        comments = res['list'] ?? [];
      });
    } catch (e) {
      // 忽略错误
    }
  }

  void _autoRefreshComments() async {
    while (mounted) {
      await Future.delayed(const Duration(seconds: 5));
      if (mounted) {
        _loadComments();
      }
    }
  }

  Future<void> _sendComment() async {
    final content = _commentController.text.trim();
    if (content.isEmpty) return;

    try {
      await ApiService.post('/live/${widget.roomId}/comment', body: {
        'content': content,
      });
      _commentController.clear();
      _loadComments();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('发送失败: $e')),
      );
    }
  }

  Future<void> _like() async {
    try {
      await ApiService.post('/live/${widget.roomId}/like', body: {});
      setState(() {
        isLiked = true;
        likeCount++;
      });
    } catch (e) {
      // 忽略错误
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : roomInfo == null
              ? const Center(child: Text('直播间不存在', style: TextStyle(color: Colors.white)))
              : _buildLiveView(),
    );
  }

  Widget _buildLiveView() {
    return SafeArea(
      child: Column(
        children: [
          // 直播画面（实际需集成SDK）
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                // 视频区域
                Container(
                  color: Colors.grey[900],
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.play_circle_outline, size: 64, color: Colors.white54),
                        const SizedBox(height: 16),
                        Text(
                          '直播中（需集成腾讯云播放SDK）',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          roomInfo?['play_url'] ?? '',
                          style: TextStyle(color: Colors.grey[600], fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // 顶部信息栏
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.grey[700],
                          backgroundImage: roomInfo?['host_avatar'] != null
                              ? NetworkImage(roomInfo!['host_avatar'])
                              : null,
                          child: roomInfo?['host_avatar'] == null
                              ? const Icon(Icons.person, color: Colors.white)
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                roomInfo?['host_name'] ?? '主播',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '${roomInfo?['viewer_count'] ?? 0}人观看',
                                style: TextStyle(color: Colors.grey[300], fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.fiber_manual_record, color: Colors.white, size: 8),
                              SizedBox(width: 4),
                              Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 12)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // 右侧操作栏
                Positioned(
                  right: 12,
                  bottom: 100,
                  child: Column(
                    children: [
                      _buildActionButton(
                        icon: isLiked ? Icons.favorite : Icons.favorite_border,
                        label: '$likeCount',
                        color: isLiked ? Colors.pink : Colors.white,
                        onTap: _like,
                      ),
                      const SizedBox(height: 16),
                      _buildActionButton(
                        icon: Icons.shopping_bag,
                        label: '商品',
                        onTap: _showProductList,
                      ),
                      const SizedBox(height: 16),
                      _buildActionButton(
                        icon: Icons.share,
                        label: '分享',
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // 弹幕区域
          Expanded(
            flex: 2,
            child: Container(
              color: Colors.black,
              child: Column(
                children: [
                  // 弹幕列表
                  Expanded(
                    child: ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      itemCount: comments.length,
                      itemBuilder: (context, index) {
                        final comment = comments[comments.length - 1 - index];
                        return _buildCommentItem(comment);
                      },
                    ),
                  ),
                  
                  // 输入框
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      border: Border(top: BorderSide(color: Colors.grey[800]!)),
                    ),
                    child: SafeArea(
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _commentController,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: '说点什么...',
                                hintStyle: TextStyle(color: Colors.grey[500]),
                                filled: true,
                                fillColor: Colors.grey[800],
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.send, color: Colors.white),
                            onPressed: _sendComment,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    Color color = Colors.white,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.black.withOpacity(0.5),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildCommentItem(Map<String, dynamic> comment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '${comment['nickname'] ?? '游客'}: ',
              style: TextStyle(
                color: Colors.yellow[700],
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            TextSpan(
              text: comment['content'] ?? '',
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  void _showProductList() {
    // 显示直播挂载的商品
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '直播推荐商品',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text(
                '暂无挂载商品',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
