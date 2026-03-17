import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/api_service.dart';

class OwnerYardsScreen extends StatefulWidget {
  const OwnerYardsScreen({super.key});

  @override
  State<OwnerYardsScreen> createState() => _OwnerYardsScreenState();
}

class _OwnerYardsScreenState extends State<OwnerYardsScreen> {
  List<dynamic> yards = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadYards();
  }

  Future<void> loadYards() async {
    try {
      final res = await ApiService.get('/owner/yards');
      if (res['success'] == true) {
        setState(() {
          yards = res['list'] ?? [];
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      body: yards.isEmpty
          ? _EmptyState(onAdd: _showAddYardDialog)
          : RefreshIndicator(
              onRefresh: loadYards,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: yards.length + 1,
                itemBuilder: (context, index) {
                  if (index == yards.length) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: ElevatedButton.icon(
                        onPressed: _showAddYardDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('添加新小院'),
                      ),
                    );
                  }
                  return _YardCard(
                    yard: yards[index],
                    onEdit: () => _showEditYardDialog(yards[index]),
                    onManageRooms: () => _showManageRooms(yards[index]['id']),
                  );
                },
              ),
            ),
      floatingActionButton: yards.isNotEmpty
          ? FloatingActionButton(
              onPressed: _showAddYardDialog,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  void _showAddYardDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AddYardBottomSheet(
        onSubmit: (data) async {
          try {
            final res = await ApiService.post('/owner/yards', body: data);
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('添加成功！')),
            );
            loadYards();
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('添加失败: $e')),
            );
          }
        },
      ),
    );
  }

  void _showEditYardDialog(Map<String, dynamic> yard) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AddYardBottomSheet(
        yard: yard,
        onSubmit: (data) async {
          try {
            await ApiService.put('/owner/yards/${yard['id']}', body: data);
            Navigator.pop(context);
            loadYards();
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('更新失败: $e')),
            );
          }
        },
      ),
    );
  }

  void _showManageRooms(int yardId) {
    // TODO: 房型管理
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('房型管理功能开发中')),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.home_work_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            '还没有小院',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            '添加您的小院开始经营',
            style: TextStyle(fontSize: 14, color: Colors.grey[400]),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('添加小院'),
          ),
        ],
      ),
    );
  }
}

class _YardCard extends StatelessWidget {
  final Map<String, dynamic> yard;
  final VoidCallback onEdit;
  final VoidCallback onManageRooms;

  const _YardCard({
    required this.yard,
    required this.onEdit,
    required this.onManageRooms,
  });

  @override
  Widget build(BuildContext context) {
    final status = yard['is_available'] == 1 ? '营业中' : '审核中';
    final statusColor = yard['is_available'] == 1 ? Colors.green : Colors.orange;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 图片区域
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: CachedNetworkImage(
                  imageUrl: yard['cover_image'] ?? '',
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    height: 150,
                    color: Colors.grey[200],
                  ),
                  errorWidget: (_, __, ___) => Container(
                    height: 150,
                    color: Colors.grey[200],
                    child: const Icon(Icons.home_work, size: 50, color: Colors.grey),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
          
          // 信息区域
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        yard['name'] ?? '未命名小院',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') onEdit();
                        if (value == 'rooms') onManageRooms();
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'edit', child: Text('编辑')),
                        const PopupMenuItem(value: 'rooms', child: Text('房型管理')),
                        const PopupMenuItem(value: 'delete', child: Text('删除', style: TextStyle(color: Colors.red))),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 16, color: Colors.grey[500]),
                    const SizedBox(width: 4),
                    Text(
                      yard['location'] ?? '未知位置',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '¥${yard['price_per_night']}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFF6B00),
                      ),
                    ),
                    Text('/晚', style: TextStyle(color: Colors.grey[400])),
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text('${yard['rating']}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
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
}

class _AddYardBottomSheet extends StatefulWidget {
  final Map<String, dynamic>? yard;
  final Function(Map<String, dynamic>) onSubmit;

  const _AddYardBottomSheet({this.yard, required this.onSubmit});

  @override
  State<_AddYardBottomSheet> createState() => _AddYardBottomSheetState();
}

class _AddYardBottomSheetState extends State<_AddYardBottomSheet> {
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _addressController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _coverController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.yard != null) {
      _nameController.text = widget.yard!['name'] ?? '';
      _locationController.text = widget.yard!['location'] ?? '';
      _addressController.text = widget.yard!['address'] ?? '';
      _priceController.text = widget.yard!['price_per_night']?.toString() ?? '';
      _descriptionController.text = widget.yard!['description'] ?? '';
      _coverController.text = widget.yard!['cover_image'] ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.yard == null ? '添加小院' : '编辑小院',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    _buildTextField('小院名称', _nameController, '请输入小院名称'),
                    _buildTextField('所在位置', _locationController, '如：浙江·安吉'),
                    _buildTextField('详细地址', _addressController, '详细地址'),
                    _buildTextField('每晚价格', _priceController, '价格', keyboardType: TextInputType.number),
                    _buildTextField('封面图片', _coverController, '图片URL'),
                    _buildTextField('详细介绍', _descriptionController, '小院详细介绍', maxLines: 4),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_nameController.text.isEmpty || _priceController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('请填写完整信息')),
                      );
                      return;
                    }
                    widget.onSubmit({
                      'name': _nameController.text,
                      'location': _locationController.text,
                      'address': _addressController.text,
                      'price': double.tryParse(_priceController.text) ?? 0,
                      'description': _descriptionController.text,
                      'coverImage': _coverController.text,
                    });
                  },
                  child: Text(widget.yard == null ? '提交审核' : '保存修改'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, String hint, 
      {TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            decoration: InputDecoration(
              hintText: hint,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ],
      ),
    );
  }
}
