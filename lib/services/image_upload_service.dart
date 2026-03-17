import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'api_service.dart';

/// 图片上传服务 - 通过后端API上传
class ImageUploadService {
  final ImagePicker _picker = ImagePicker();
  
  /// 选择单张图片
  Future<File?> pickImage({
    ImageSource source = ImageSource.gallery,
    double maxWidth = 1920,
    double maxHeight = 1080,
    int quality = 85,
  }) async {
    final XFile? image = await _picker.pickImage(
      source: source,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: quality,
    );
    
    if (image != null) {
      return File(image.path);
    }
    return null;
  }
  
  /// 选择多张图片
  Future<List<File>> pickMultiImages({
    int maxCount = 9,
  }) async {
    final List<XFile> images = await _picker.pickMultiImage();
    
    if (images.length > maxCount) {
      return images.take(maxCount).map((x) => File(x.path)).toList();
    }
    
    return images.map((x) => File(x.path)).toList();
  }
  
  /// 拍照
  Future<File?> takePhoto() async {
    return pickImage(source: ImageSource.camera);
  }
  
  /// 上传图片到后端（Base64格式）
  Future<UploadResult> uploadImage(File file, {
    String type = 'general',
    bool isOwner = false,
    Function(double)? onProgress,
  }) async {
    try {
      // 读取文件并转换为base64
      final bytes = await file.readAsBytes();
      final base64Image = 'data:image/${_getExt(file)};base64,${base64Encode(bytes)}';
      
      // 调用后端API
      final endpoint = isOwner ? '/owner/upload' : '/upload/image';
      final response = await ApiService.post(endpoint, body: {
        'image': base64Image,
        'type': type,
      }, auth: true);
      
      // 模拟进度回调
      if (onProgress != null) {
        onProgress(1.0);
      }
      
      if (response['success'] == true) {
        return UploadResult(
          success: true,
          url: response['url'],
          filename: response['filename'],
        );
      } else {
        return UploadResult(
          success: false,
          error: response['error'] ?? '上传失败',
        );
      }
    } catch (e) {
      return UploadResult(
        success: false,
        error: '上传异常: $e',
      );
    }
  }
  
  /// 批量上传
  Future<List<UploadResult>> uploadMultiple(
    List<File> files, {
    String type = 'general',
    bool isOwner = false,
    Function(int current, int total)? onProgress,
  }) async {
    final results = <UploadResult>[];
    
    for (int i = 0; i < files.length; i++) {
      if (onProgress != null) {
        onProgress(i + 1, files.length);
      }
      
      final result = await uploadImage(files[i], type: type, isOwner: isOwner);
      results.add(result);
    }
    
    return results;
  }
  
  /// 压缩图片并上传（简化版）
  Future<UploadResult> uploadCompressed(File file, {
    String type = 'general',
    bool isOwner = false,
    int quality = 85,
  }) async {
    // 简化处理，实际使用 flutter_image_compress
    return uploadImage(file, type: type, isOwner: isOwner);
  }
  
  /// 获取上传凭证
  Future<Map<String, dynamic>?> getUploadToken() async {
    try {
      final response = await ApiService.post('/upload/token', auth: true);
      if (response['success'] == true) {
        return {
          'token': response['token'],
          'uploadUrl': response['uploadUrl'],
          'maxSize': response['maxSize'],
        };
      }
      return null;
    } catch (e) {
      return null;
    }
  }
  
  // ============ 内部方法 ============
  
  String _getExt(File file) {
    final ext = file.path.split('.').last.toLowerCase();
    if (ext == 'jpg') return 'jpeg';
    return ext;
  }
}

/// 上传结果
class UploadResult {
  final bool success;
  final String? url;
  final String? filename;
  final String? error;
  
  UploadResult({
    required this.success,
    this.url,
    this.filename,
    this.error,
  });
}
