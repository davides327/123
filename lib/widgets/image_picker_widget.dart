import 'dart:io';
import 'package:flutter/material.dart';
import '../services/image_upload_service.dart';

/// 图片选择/上传组件
/// 用于小院详情页、商品详情页、用户头像等
class ImagePickerWidget extends StatefulWidget {
  final List<String> initialImages;
  final int maxCount;
  final Function(List<String>) onImagesChanged;
  final String? folder;
  final bool readOnly;

  const ImagePickerWidget({
    super.key,
    this.initialImages = const [],
    this.maxCount = 9,
    required this.onImagesChanged,
    this.folder,
    this.readOnly = false,
  });

  @override
  State<ImagePickerWidget> createState() => _ImagePickerWidgetState();
}

class _ImagePickerWidgetState extends State<ImagePickerWidget> {
  final ImageUploadService _uploadService = ImageUploadService();
  final List<_ImageItem> _images = [];
  bool _isUploading = false;
  int _uploadProgress = 0;

  @override
  void initState() {
    super.initState();
    // 初始化已有图片
    _images.addAll(
      widget.initialImages.map((url) => _ImageItem(url: url, isRemote: true)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final itemWidth = (MediaQuery.of(context).size.width - 48) / 3;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 标题
        if (!widget.readOnly)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                const Text(
                  '上传图片',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '(${_images.length}/${widget.maxCount})',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        
        // 上传进度
        if (_isUploading)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1a5f3c).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(Color(0xFF1a5f3c)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '正在上传图片...',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      ),
                      Text(
                        '$_uploadProgress%',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF1a5f3c),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        
        // 图片网格
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            // 已上传的图片
            ..._images.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return _buildImageItem(item, index, itemWidth);
            }),
            
            // 添加按钮
            if (!widget.readOnly && _images.length < widget.maxCount)
              _buildAddButton(itemWidth),
          ],
        ),
        
        // 提示文字
        if (!widget.readOnly)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              '支持JPG、PNG格式，单张不超过10MB',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildImageItem(_ImageItem item, int index, double width) {
    return GestureDetector(
      onTap: () {
        // 预览图片
        _previewImage(index);
      },
      child: Container(
        width: width,
        height: width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          image: item.isRemote
              ? DecorationImage(
                  image: NetworkImage(item.url!),
                  fit: BoxFit.cover,
                )
              : DecorationImage(
                  image: FileImage(item.file!),
                  fit: BoxFit.cover,
                ),
        ),
        child: !widget.readOnly
            ? Stack(
                children: [
                  // 删除按钮
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => _removeImage(index),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  // 主图标签
                  if (index == 0)
                    Positioned(
                      bottom: 4,
                      left: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1a5f3c),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          '封面',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              )
            : null,
      ),
    );
  }

  Widget _buildAddButton(double width) {
    return GestureDetector(
      onTap: _showImageSourceSheet,
      child: Container(
        width: width,
        height: width,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.grey[300]!,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 32,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 4),
            Text(
              '添加图片',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF1a5f3c)),
              title: const Text('拍照'),
              onTap: () {
                Navigator.pop(context);
                _takePhoto();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF1a5f3c)),
              title: const Text('从相册选择'),
              onTap: () {
                Navigator.pop(context);
                _pickFromGallery();
              },
            ),
            const Divider(height: 1),
            ListTile(
              title: const Text(
                '取消',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _takePhoto() async {
    final file = await _uploadService.takePhoto();
    if (file != null) {
      await _uploadImage(file);
    }
  }

  Future<void> _pickFromGallery() async {
    final remaining = widget.maxCount - _images.length;
    final files = await _uploadService.pickMultiImages(maxCount: remaining);
    
    for (final file in files) {
      await _uploadImage(file);
    }
  }

  Future<void> _uploadImage(File file) async {
    setState(() {
      _isUploading = true;
      _uploadProgress = 0;
    });
    
    final result = await _uploadService.uploadImage(
      file,
      type: widget.folder ?? 'general',
      onProgress: (progress) {
        setState(() {
          _uploadProgress = (progress * 100).round();
        });
      },
    );
    
    setState(() {
      _isUploading = false;
      _uploadProgress = 0;
    });
    
    if (result.success && result.url != null) {
      setState(() {
        _images.add(_ImageItem(url: result.url, isRemote: true));
      });
      _notifyChange();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('上传失败: ${result.error}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
    _notifyChange();
  }

  void _previewImage(int initialIndex) {
    // 图片预览功能
    final urls = _images
        .where((item) => item.url != null)
        .map((item) => item.url!)
        .toList();
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ImagePreviewScreen(
          images: urls,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  void _notifyChange() {
    final urls = _images
        .where((item) => item.url != null)
        .map((item) => item.url!)
        .toList();
    widget.onImagesChanged(urls);
  }
}

/// 图片项
class _ImageItem {
  final String? url;
  final File? file;
  final bool isRemote;

  _ImageItem({this.url, this.file, required this.isRemote});
}

/// 图片预览页面
class ImagePreviewScreen extends StatelessWidget {
  final List<String> images;
  final int initialIndex;

  const ImagePreviewScreen({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: PageView.builder(
        controller: PageController(initialPage: initialIndex),
        itemCount: images.length,
        itemBuilder: (context, index) {
          return InteractiveViewer(
            minScale: 0.5,
            maxScale: 4.0,
            child: Center(
              child: Image.network(
                images[index],
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                      color: Colors.white,
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
