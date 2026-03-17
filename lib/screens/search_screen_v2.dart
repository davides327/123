import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/yards_provider.dart';
import '../models/yard.dart';
import '../utils/theme.dart';
import '../services/api_service.dart';
import '../widgets/empty_states.dart';
import 'yard_detail_screen_v2.dart';

/// 智能搜索页 V2
class SearchScreenV2 extends StatefulWidget {
  const SearchScreenV2({super.key});

  @override
  State<SearchScreenV2> createState() => _SearchScreenV2State();
}

class _SearchScreenV2State extends State<SearchScreenV2> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isSearching = false;
  List<Yard> _searchResults = [];
  List<String> _searchHistory = [];
  
  // 热门搜索
  final List<Map<String, dynamic>> _hotSearches = [
    {'text': '春日踏青', 'heat': '热', 'color': Colors.red},
    {'text': '亲子小院', 'heat': '新', 'color': Colors.blue},
    {'text': '网红打卡', 'heat': '热', 'color': Colors.orange},
    {'text': '温泉度假', 'heat': '', 'color': null},
    {'text': '山景小院', 'heat': '热', 'color': Colors.red},
    {'text': '田园生活', 'heat': '', 'color': null},
    {'text': '星空露营', 'heat': '新', 'color': Colors.blue},
    {'text': '古镇小院', 'heat': '', 'color': null},
  ];

  // 推荐主题
  final List<Map<String, dynamic>> _recommendTopics = [
    {'title': '春日赏花', 'icon': Icons.local_florist, 'color': Colors.pink},
    {'title': '避暑胜地', 'icon': Icons.ac_unit, 'color': Colors.blue},
    {'title': '海边度假', 'icon': Icons.beach_access, 'color': Colors.cyan},
    {'title': '亲子乐园', 'icon': Icons.child_care, 'color': Colors.orange},
    {'title': '团建聚会', 'icon': Icons.groups, 'color': Colors.purple},
    {'title': '情侣约会', 'icon': Icons.favorite, 'color': Colors.red},
  ];

  @override
  void initState() {
    super.initState();
    _loadSearchHistory();
    // 延迟聚焦搜索框
    Future.delayed(const Duration(milliseconds: 300), () {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('search_history') ?? [];
    setState(() {
      _searchHistory = saved.isNotEmpty ? saved : ['安吉', '莫干山', '杭州', '亲子', '温泉'];
    });
  }

  void _performSearch(String query) async {
    if (query.isEmpty) return;
    
    setState(() => _isSearching = true);
    
    try {
      // 调用搜索API
      final res = await ApiService.get('/yards?search=$query');
      if (res['success'] == true) {
        setState(() {
          _searchResults = (res['list'] as List).map((e) => Yard.fromJson(e)).toList();
        });
      }
    } catch (e) {
      // API调用失败，使用本地数据
      final yards = context.read<YardsProvider>().yards;
      setState(() {
        _searchResults = yards.where((y) => 
          y.name.contains(query) || 
          (y.location?.contains(query) ?? false)
        ).toList();
      });
    }
    
    setState(() => _isSearching = false);
    
    // 添加到历史记录
    if (!_searchHistory.contains(query)) {
      setState(() {
        _searchHistory.insert(0, query);
        if (_searchHistory.length > 20) {
          _searchHistory = _searchHistory.sublist(0, 20);
        }
      });
      final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('search_history', _searchHistory);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // 搜索栏
            _buildSearchHeader(),
            
            // 搜索内容
            Expanded(
              child: _searchController.text.isNotEmpty || _searchResults.isNotEmpty
                  ? _buildSearchResults()
                  : _buildDefaultContent(),
            ),
          ],
        ),
      ),
    );
  }

  /// 搜索头部
  Widget _buildSearchHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          // 返回按钮
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          ),
          const SizedBox(width: 12),
          
          // 搜索输入框
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                borderRadius: BorderRadius.circular(AppTheme.radiusRound),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: AppTheme.textTertiary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      focusNode: _focusNode,
                      decoration: const InputDecoration(
                        hintText: '搜索小院、目的地...',
                        hintStyle: TextStyle(color: AppTheme.textTertiary, fontSize: 14),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onSubmitted: _performSearch,
                      onChanged: (value) {
                        if (value.isEmpty) {
                          setState(() => _searchResults = []);
                        }
                      },
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        setState(() => _searchResults = []);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppTheme.textTertiary.withOpacity(0.3),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, size: 14, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // 语音搜索按钮
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.mic, color: AppTheme.primaryColor, size: 20),
          ),
        ],
      ),
    );
  }

  /// 默认内容（历史记录+热门搜索+推荐）
  Widget _buildDefaultContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 搜索历史
          if (_searchHistory.isNotEmpty) ...[
            _buildSectionHeader('历史搜索', onClear: () {
              setState(() => _searchHistory.clear());
            }),
            const SizedBox(height: 12),
            _buildHistoryTags(),
            const SizedBox(height: 24),
          ],
          
          // 热门搜索
          _buildSectionHeader('热门搜索'),
          const SizedBox(height: 12),
          _buildHotSearches(),
          const SizedBox(height: 24),
          
          // 推荐主题
          _buildSectionHeader('发现好去处'),
          const SizedBox(height: 12),
          _buildRecommendTopics(),
          const SizedBox(height: 24),
          
          // 附近推荐
          _buildSectionHeader('附近热门'),
          const SizedBox(height: 12),
          _buildNearbyRecommend(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onClear}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
        if (onClear != null)
          GestureDetector(
            onTap: onClear,
            child: Row(
              children: [
                Icon(Icons.delete_outline, size: 14, color: Colors.grey[500]),
                const SizedBox(width: 4),
                Text(
                  '清除',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// 历史搜索标签
  Widget _buildHistoryTags() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _searchHistory.map((text) {
        return GestureDetector(
          onTap: () {
            _searchController.text = text;
            _performSearch(text);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.history, size: 14, color: AppTheme.textTertiary),
                const SizedBox(width: 4),
                Text(
                  text,
                  style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  /// 热门搜索
  Widget _buildHotSearches() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Column(
        children: _hotSearches.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return GestureDetector(
            onTap: () {
              _searchController.text = item['text'];
              _performSearch(item['text']);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: index < _hotSearches.length - 1
                    ? Border(bottom: BorderSide(color: AppTheme.borderColor))
                    : null,
              ),
              child: Row(
                children: [
                  // 排名
                  Container(
                    width: 24,
                    alignment: Alignment.center,
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: index < 3 ? AppTheme.accentColor : AppTheme.textTertiary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // 搜索词
                  Expanded(
                    child: Text(
                      item['text'],
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  
                  // 热度标签
                  if (item['heat'].toString().isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: (item['color'] as Color).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        item['heat'],
                        style: TextStyle(
                          fontSize: 10,
                          color: item['color'] as Color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// 推荐主题
  Widget _buildRecommendTopics() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.2,
      ),
      itemCount: _recommendTopics.length,
      itemBuilder: (context, index) {
        final topic = _recommendTopics[index];
        return GestureDetector(
          onTap: () {
            _searchController.text = topic['title'];
            _performSearch(topic['title']);
          },
          child: Container(
            decoration: BoxDecoration(
              color: (topic['color'] as Color).withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              border: Border.all(
                color: (topic['color'] as Color).withOpacity(0.2),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(topic['icon'] as IconData, color: topic['color'] as Color, size: 32),
                const SizedBox(height: 8),
                Text(
                  topic['title'],
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 附近推荐
  Widget _buildNearbyRecommend() {
    final yards = context.watch<YardsProvider>().yards.take(4).toList();
    
    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: yards.length,
        itemBuilder: (context, index) {
          final yard = yards[index];
          return GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => YardDetailScreenV2(yardId: yard.id),
                ),
              );
            },
            child: Container(
              width: 140,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                boxShadow: AppTheme.shadowSmall,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppTheme.radiusLarge),
                    ),
                    child: CachedNetworkImage(
                      imageUrl: yard.coverImage ?? '',
                      height: 90,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          yard.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '¥${yard.pricePerNight.toInt()}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.accentColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// 搜索结果
  Widget _buildSearchResults() {
    if (_isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_searchResults.isEmpty) {
      return const NoSearchResultState(keyword: '');
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: MasonryGridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        itemCount: _searchResults.length,
        itemBuilder: (context, index) {
          final yard = _searchResults[index];
          return _buildResultCard(yard);
        },
      ),
    );
  }

  Widget _buildResultCard(Yard yard) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => YardDetailScreenV2(yardId: yard.id),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          boxShadow: AppTheme.shadowSmall,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppTheme.radiusLarge),
              ),
              child: AspectRatio(
                aspectRatio: 1.1,
                child: CachedNetworkImage(
                  imageUrl: yard.coverImage ?? '',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    yard.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 12, color: Colors.grey[400]),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          yard.location ?? '',
                          style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.star, size: 12, color: Colors.amber[600]),
                      Text(' ${yard.rating}', style: const TextStyle(fontSize: 12)),
                      const Spacer(),
                      Text(
                        '¥${yard.pricePerNight.toInt()}',
                        style: const TextStyle(
                          fontSize: 15,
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
      ),
    );
  }
}