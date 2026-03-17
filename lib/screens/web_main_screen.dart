import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import '../providers/yards_provider.dart';
import '../utils/theme.dart';
import '../utils/web_utils.dart';
import 'home_tab_v2.dart';
import 'messages_tab.dart';
import 'cart_tab.dart';
import 'profile_tab_v2.dart';
import 'search_screen_v2.dart';

/// Web主屏幕 - 响应式布局
class WebMainScreen extends StatefulWidget {
  const WebMainScreen({super.key});

  @override
  State<WebMainScreen> createState() => _WebMainScreenState();
}

class _WebMainScreenState extends State<WebMainScreen> {
  int _currentIndex = 0;
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }
  
  void _loadData() {
    context.read<YardsProvider>().loadYards();
    context.read<YardsProvider>().loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = PlatformUtils.isDesktopScreen(context);
    final isTablet = PlatformUtils.isTablet(context);
    
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Column(
        children: [
          // Web导航栏 (桌面显示)
          if (isDesktop) 
            WebNavigation(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
            ),
          
          // 搜索栏 (Web显示)
          if (kIsWeb) 
            _buildWebSearchBar(),
          
          // 主内容区
          Expanded(
            child: _buildMainContent(isDesktop, isTablet),
          ),
        ],
      ),
      
      // 底部导航 (移动端显示)
      bottomNavigationBar: !isDesktop ? WebBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ) : null,
    );
  }

  Widget _buildWebSearchBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          if (!PlatformUtils.isDesktopScreen(context))
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.home_work, color: Colors.white, size: 20),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SearchScreenV2()),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: AppTheme.textTertiary, size: 18),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        '搜索商品、小院、目的地...',
                        style: TextStyle(
                          color: AppTheme.textTertiary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    // 扫码图标
                    GestureDetector(
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('扫码功能开发中...'))),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.qr_code_scanner, size: 18, color: AppTheme.textSecondary),
                      ),
                    ),
                    const SizedBox(width: 4),
                    // 语音图标
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.mic, size: 16, color: AppTheme.primaryColor),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (PlatformUtils.isDesktopScreen(context)) ...[
            const SizedBox(width: 16),
            ElevatedButton.icon(
              onPressed: () {
                // 发布小院
              },
              icon: const Icon(Icons.add, size: 16),
              label: const Text('发布小院'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.notifications_outlined, size: 20),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMainContent(bool isDesktop, bool isTablet) {
    final tabs = [
      const HomeTabV2(),
      const MessagesTab(),
      const CartTab(),
      const ProfileTabV2(),
    ];
    
    return IndexedStack(
      index: _currentIndex,
      children: tabs,
    );
  }
}

/// Web首页 - 大屏优化
class WebHomePage extends StatelessWidget {
  const WebHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 1200;
    final isTablet = width >= 768 && width < 1200;
    
    return SingleChildScrollView(
      child: Column(
        children: [
          // Banner轮播 (桌面显示大图)
          if (isDesktop)
            _buildDesktopBanner()
          else
            _buildMobileBanner(),
          
          // 内容区
          Container(
            padding: ResponsivePadding.getHorizontal(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                // 分类
                _buildCategories(),
                const SizedBox(height: 32),
                // 热门推荐
                _buildSectionTitle('热门推荐'),
                const SizedBox(height: 16),
                _buildYardGrid(isDesktop, isTablet),
                const SizedBox(height: 32),
                // 特色主题
                _buildSectionTitle('特色主题'),
                const SizedBox(height: 16),
                _buildThemeCards(),
                const SizedBox(height: 48),
              ],
            ),
          ),
          
          // Web底部
          if (isDesktop) _buildWebFooter(),
        ],
      ),
    );
  }

  Widget _buildDesktopBanner() {
    return Container(
      height: 400,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryColor,
            AppTheme.primaryColor.withOpacity(0.8),
          ],
        ),
      ),
      child: Stack(
        children: [
          // 背景图片
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1510798831971-661eb04b3739?w=1920',
              fit: BoxFit.cover,
              color: Colors.black.withOpacity(0.3),
              colorBlendMode: BlendMode.darken,
            ),
          ),
          // 内容
          Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 800),
              padding: const EdgeInsets.all(48),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    '发现理想的小院',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '让每一次旅行都有家的温暖',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // 搜索框
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(50),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: '你想去哪里？',
                              prefixIcon: const Icon(Icons.search),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                          decoration: BoxDecoration(
                            color: AppTheme.accentColor,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: const Text(
                            '搜索',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildMobileBanner() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.primaryLight],
        ),
      ),
      child: const Center(
        child: Text(
          '伴隐小院',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildCategories() {
    final categories = [
      {'icon': Icons.landscape, 'label': '山景', 'color': Colors.green},
      {'icon': Icons.water, 'label': '水景', 'color': Colors.blue},
      {'icon': Icons.cottage, 'label': '田园', 'color': Colors.orange},
      {'icon': Icons.beach_access, 'label': '海滨', 'color': Colors.cyan},
      {'icon': Icons.local_fire_department, 'label': '热门', 'color': Colors.red},
      {'icon': Icons.star, 'label': '精选', 'color': Colors.amber},
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: categories.map((cat) {
        return Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: (cat['color'] as Color).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                cat['icon'] as IconData,
                color: cat['color'] as Color,
                size: 28,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              cat['label'] as String,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: () {},
          child: Row(
            children: [
              Text('查看更多', style: TextStyle(color: AppTheme.primaryColor)),
              Icon(Icons.arrow_forward_ios, size: 14, color: AppTheme.primaryColor),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildYardGrid(bool isDesktop, bool isTablet) {
    return Consumer<YardsProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final yards = provider.yards;
        final crossAxisCount = isDesktop ? 4 : (isTablet ? 3 : 2);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 0.8,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: yards.length.clamp(0, 8),
          itemBuilder: (context, index) {
            final yard = yards[index];
            return _buildYardCard(yard);
          },
        );
      },
    );
  }

  Widget _buildYardCard(dynamic yard) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: AspectRatio(
              aspectRatio: 1.2,
              child: Image.network(
                yard.coverImage ?? '',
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
                const SizedBox(height: 4),
                Text(
                  yard.location ?? '',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  maxLines: 1,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: Colors.amber),
                    Text(' ${yard.rating}'),
                    const Spacer(),
                    Text(
                      '¥${yard.pricePerNight.toInt()}',
                      style: const TextStyle(
                        fontSize: 16,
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

  Widget _buildThemeCards() {
    final themes = [
      {'title': '春日踏青', 'color': Colors.green},
      {'title': '夏日避暑', 'color': Colors.blue},
      {'title': '秋日赏月', 'color': Colors.orange},
      {'title': '冬日温泉', 'color': Colors.purple},
    ];

    return Row(
      children: themes.map((theme) {
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            height: 120,
            decoration: BoxDecoration(
              color: (theme['color'] as Color).withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: (theme['color'] as Color).withOpacity(0.3),
              ),
            ),
            child: Center(
              child: Text(
                theme['title'] as String,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: theme['color'] as Color,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWebFooter() {
    return Container(
      color: const Color(0xFFC41E3A),
      padding: const EdgeInsets.all(48),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildFooterColumn('关于我们', ['公司介绍', '联系我们', '加入我们']),
              _buildFooterColumn('帮助中心', ['预订流程', '常见问题', '退改政策']),
              _buildFooterColumn('商务合作', ['房东入驻', '广告投放', '企业合作']),
              _buildFooterColumn('关注我们', ['微信公众号', '微博', '抖音']),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooterColumn(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...items.map((item) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              item,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 13,
              ),
            ),
          );
        }),
      ],
    );
  }
}