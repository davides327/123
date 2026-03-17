import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/yards_provider.dart';
import '../models/yard.dart';
import '../utils/theme.dart';
import '../utils/page_transitions.dart';
import '../widgets/empty_states.dart';
import '../widgets/skeleton_widgets.dart';
import 'yard_detail_screen_v2.dart';

class YardsTab extends StatefulWidget {
  const YardsTab({super.key});

  @override
  State<YardsTab> createState() => _YardsTabState();
}

class _YardsTabState extends State<YardsTab> {
  String? _selectedCity;
  List<String> _cities = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadData();
  }

  void _loadData() {
    final provider = context.read<YardsProvider>();
    provider.loadYards().then((_) {
      _updateCities(provider.yards);
    });
  }

  void _updateCities(List<Yard> yards) {
    final citySet = <String>{};
    for (var yard in yards) {
      if (yard.location != null && yard.location!.isNotEmpty) {
        // 提取城市名（格式：省份·城市）
        final parts = yard.location!.split('·');
        if (parts.isNotEmpty) {
          citySet.add(parts.last);
        }
      }
    }
    setState(() {
      _cities = ['全部', ...citySet.toList()..sort()];
    });
  }

  List<Yard> _filterYards(List<Yard> yards) {
    if (_selectedCity == null || _selectedCity == '全部') {
      return yards;
    }
    return yards.where((yard) {
      if (yard.location == null) return false;
      return yard.location!.contains(_selectedCity!);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('全国小院', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<YardsProvider>(
        builder: (context, provider, _) {
          // 加载中状态
          if (provider.isLoading && provider.yards.isEmpty) {
            return const ListSkeleton(itemCount: 5);
          }

          // 错误状态
          if (provider.error != null && provider.yards.isEmpty) {
            return ErrorState(
              title: '加载失败',
              subtitle: provider.error,
              onRetry: () => _loadData(),
            );
          }

          // 空状态
          if (provider.yards.isEmpty) {
            return const EmptyState(
              title: '暂无小院',
              subtitle: '敬请期待更多小院上线',
              icon: Icons.home_work_outlined,
            );
          }

          final filteredYards = _filterYards(provider.yards);

          return RefreshIndicator(
            color: AppTheme.primaryColor,
            onRefresh: () => provider.loadYards(),
            child: CustomScrollView(
              slivers: [
                // 城市列表
                SliverToBoxAdapter(
                  child: _buildCityFilter(),
                ),
                
                // 小院数量提示
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Row(
                      children: [
                        Icon(Icons.home_work_outlined, size: 18, color: AppTheme.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          '共 ${filteredYards.length} 个小院',
                          style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // 小院网格列表
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.72,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _YardGridItem(yard: filteredYards[index]),
                      childCount: filteredYards.length,
                    ),
                  ),
                ),
                
                // 底部留白
                const SliverToBoxAdapter(child: SizedBox(height: 20)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCityFilter() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.location_on_outlined, size: 18, color: AppTheme.primaryColor),
                const SizedBox(width: 6),
                const Text(
                  '选择城市',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _cities.length,
              itemBuilder: (context, index) {
                final city = _cities[index];
                final isSelected = (_selectedCity ?? '全部') == city;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCity = city),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.primaryColor : Colors.grey[100],
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSelected ? AppTheme.primaryColor : Colors.transparent,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        city,
                        style: TextStyle(
                          fontSize: 13,
                          color: isSelected ? Colors.white : AppTheme.textPrimary,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _YardGridItem extends StatelessWidget {
  final Yard yard;

  const _YardGridItem({required this.yard});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          FadeUpPageRoute(page: YardDetailScreenV2(yardId: yard.id)),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 图片
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Stack(
                children: [
                  CachedNetworkImage(
                    imageUrl: yard.coverImage ?? '',
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      height: 120,
                      color: Colors.grey[200],
                    ),
                    errorWidget: (_, __, ___) => Container(
                      height: 120,
                      color: Colors.grey[200],
                      child: const Icon(Icons.home_work, size: 40, color: Colors.grey),
                    ),
                  ),
                  // 会员价标签
                  if (yard.memberPrice > 0 && yard.memberPrice < yard.pricePerNight)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.accentColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          '会员价',
                          style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // 内容
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 名称
                    Text(
                      yard.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    
                    // 位置
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 12, color: AppTheme.textTertiary),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            yard.location ?? '',
                            style: TextStyle(fontSize: 11, color: AppTheme.textTertiary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    
                    // 价格
                    Row(
                      children: [
                        if (yard.originalPrice > yard.pricePerNight)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Text(
                              '¥${yard.originalPrice.toInt()}',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppTheme.textTertiary,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ),
                        const Text(
                          '¥',
                          style: TextStyle(fontSize: 12, color: AppTheme.primaryColor, fontWeight: FontWeight.w500),
                        ),
                        Text(
                          '${yard.pricePerNight.toInt()}',
                          style: const TextStyle(fontSize: 18, color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
                        ),
                        Text('/晚', style: TextStyle(fontSize: 10, color: AppTheme.textTertiary)),
                      ],
                    ),
                    
                    // 评分
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 12, color: AppTheme.accentColor),
                        const SizedBox(width: 2),
                        Text(
                          yard.rating.toString(),
                          style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                        ),
                        const Spacer(),
                        if (yard.capacity > 0)
                          Row(
                            children: [
                              Icon(Icons.people_outline, size: 12, color: AppTheme.textTertiary),
                              const SizedBox(width: 2),
                              Text(
                                '${yard.capacity}人',
                                style: TextStyle(fontSize: 10, color: AppTheme.textTertiary),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
