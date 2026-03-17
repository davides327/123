import 'package:flutter/material.dart';
import '../models/document.dart';
import '../services/api_service.dart';

class DocumentDownloadScreen extends StatefulWidget {
  const DocumentDownloadScreen({super.key});

  @override
  State<DocumentDownloadScreen> createState() => _DocumentDownloadScreenState();
}

class _DocumentDownloadScreenState extends State<DocumentDownloadScreen> {
  List<Document> documents = [];
  bool isLoading = true;
  List<int> downloadingIds = [];

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    setState(() => isLoading = true);
    try {
      final response = await ApiService.get('/member/documents');
      if (response['success']) {
        setState(() {
          documents = (response['data'] as List)
              .map((e) => Document.fromJson(e))
              .toList();
        });
      }
    } catch (e) {
      // 使用模拟数据
      setState(() {
        documents = [
          Document(
            id: 1,
            title: '伴隐小院推荐官手册',
            description: '包含平台规则、推广技巧、收益说明等完整指南',
            fileType: 'pdf',
            fileSize: '2.5 MB',
            category: '入门指南',
            downloadUrl: 'https://example.com/guide.pdf',
            createdAt: DateTime.now(),
          ),
          Document(
            id: 2,
            title: '小院拍摄技巧指南',
            description: '如何拍摄吸引人的小院照片和视频',
            fileType: 'pdf',
            fileSize: '5.8 MB',
            category: '内容创作',
            downloadUrl: 'https://example.com/photo-guide.pdf',
            createdAt: DateTime.now(),
          ),
          Document(
            id: 3,
            title: '文案写作模板合集',
            description: '100+条高转化推广文案模板',
            fileType: 'docx',
            fileSize: '1.2 MB',
            category: '内容创作',
            downloadUrl: 'https://example.com/templates.docx',
            createdAt: DateTime.now(),
          ),
          Document(
            id: 4,
            title: '2024年度优质小院清单',
            description: '精选50家最值得推荐的小院',
            fileType: 'xlsx',
            fileSize: '856 KB',
            category: '资源清单',
            downloadUrl: 'https://example.com/yard-list.xlsx',
            createdAt: DateTime.now(),
          ),
          Document(
            id: 5,
            title: '分销话术与FAQ',
            description: '常见问题回复话术及销售技巧',
            fileType: 'pdf',
            fileSize: '3.2 MB',
            category: '销售技巧',
            downloadUrl: 'https://example.com/sales-guide.pdf',
            createdAt: DateTime.now(),
          ),
        ];
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _downloadDocument(Document doc) async {
    setState(() => downloadingIds.add(doc.id));
    
    // 模拟下载延迟
    await Future.delayed(const Duration(seconds: 2));
    
    setState(() => downloadingIds.remove(doc.id));
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('《${doc.title}》下载完成')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('文档下载中心'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDocuments,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: documents.length,
                itemBuilder: (context, index) {
                  return _buildDocumentCard(documents[index]);
                },
              ),
            ),
    );
  }

  Widget _buildDocumentCard(Document doc) {
    final isDownloading = downloadingIds.contains(doc.id);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _getFileTypeColor(doc.fileType).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getFileTypeIcon(doc.fileType),
                    color: _getFileTypeColor(doc.fileType),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${doc.fileType.toUpperCase()} • ${doc.fileSize}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: isDownloading ? null : () => _downloadDocument(doc),
                  icon: isDownloading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download, size: 16),
                  label: Text(isDownloading ? '下载中' : '下载'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1a5f3c),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              doc.description,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                doc.category,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getFileTypeIcon(String fileType) {
    switch (fileType.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'docx':
      case 'doc':
        return Icons.description;
      case 'xlsx':
      case 'xls':
        return Icons.table_chart;
      case 'pptx':
      case 'ppt':
        return Icons.slideshow;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      case 'mp4':
      case 'mov':
        return Icons.video_file;
      default:
        return Icons.insert_drive_file;
    }
  }

  Color _getFileTypeColor(String fileType) {
    switch (fileType.toLowerCase()) {
      case 'pdf':
        return Colors.red;
      case 'docx':
      case 'doc':
        return Colors.blue;
      case 'xlsx':
      case 'xls':
        return Colors.green;
      case 'pptx':
      case 'ppt':
        return Colors.orange;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Colors.purple;
      case 'mp4':
      case 'mov':
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }
}
