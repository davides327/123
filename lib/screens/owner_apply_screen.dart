import 'package:flutter/material.dart';

/// 小院主入驻申请页面
class OwnerApplyScreen extends StatefulWidget {
  const OwnerApplyScreen({super.key});

  @override
  State<OwnerApplyScreen> createState() => _OwnerApplyScreenState();
}

class _OwnerApplyScreenState extends State<OwnerApplyScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  int _currentStep = 0;
  
  // 表单数据
  String _ownerName = '';
  String _phone = '';
  String _idCard = '';
  String _yardName = '';
  String _location = '';
  String _address = '';
  double _area = 0;
  bool _hasFarm = false;
  double _farmArea = 0;
  List<String> _facilities = [];
  String _description = '';
  List<String> _images = [];

  final List<String> _facilityOptions = [
    '独立卫浴', '空调', 'WiFi', '停车场', 
    '厨房', '烧烤区', '茶室', '观景露台',
    '农田', '果园', '菜地', '鱼塘'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('小院入驻申请'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // 步骤指示器
          _buildStepIndicator(),
          
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: _buildCurrentStep(),
              ),
            ),
          ),
          
          // 底部按钮
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      color: Colors.white,
      child: Row(
        children: [
          _buildStepItem(0, '基本信息', Icons.person),
          _buildStepLine(0),
          _buildStepItem(1, '小院信息', Icons.home),
          _buildStepLine(1),
          _buildStepItem(2, '资质上传', Icons.verified),
        ],
      ),
    );
  }

  Widget _buildStepItem(int step, String label, IconData icon) {
    final isActive = _currentStep >= step;
    final isCurrent = _currentStep == step;
    
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFF1a5f3c) : Colors.grey[200],
              shape: BoxShape.circle,
              border: isCurrent 
                  ? Border.all(color: const Color(0xFF1a5f3c), width: 3)
                  : null,
            ),
            child: Icon(
              icon,
              color: isActive ? Colors.white : Colors.grey,
              size: 20,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isActive ? const Color(0xFF1a5f3c) : Colors.grey,
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepLine(int step) {
    return Expanded(
      child: Container(
        height: 2,
        color: _currentStep > step 
            ? const Color(0xFF1a5f3c) 
            : Colors.grey[300],
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildBasicInfoStep();
      case 1:
        return _buildYardInfoStep();
      case 2:
        return _buildQualificationStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildBasicInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '经营者信息',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        
        _buildTextField(
          label: '真实姓名',
          hint: '请输入您的真实姓名',
          onSaved: (v) => _ownerName = v ?? '',
          validator: (v) => v?.isEmpty ?? true ? '请输入姓名' : null,
        ),
        
        _buildTextField(
          label: '联系电话',
          hint: '请输入手机号码',
          keyboardType: TextInputType.phone,
          onSaved: (v) => _phone = v ?? '',
          validator: (v) => v?.length != 11 ? '请输入正确手机号' : null,
        ),
        
        _buildTextField(
          label: '身份证号',
          hint: '请输入18位身份证号',
          onSaved: (v) => _idCard = v ?? '',
          validator: (v) => v?.length != 18 ? '请输入正确身份证号' : null,
        ),
        
        const SizedBox(height: 20),
        
        // 入驻须知
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1a5f3c).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info_outline, color: const Color(0xFF1a5f3c)),
                  const SizedBox(width: 8),
                  const Text(
                    '入驻须知',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1a5f3c),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildNoticeItem('✓ 2026-2028年免加盟费'),
              _buildNoticeItem('✓ 签约年限≥3年'),
              _buildNoticeItem('✓ 平台抽成10%-15%'),
              _buildNoticeItem('✓ 需提供完整资质证明'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildYardInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '小院信息',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        
        _buildTextField(
          label: '小院名称',
          hint: '给您的田园小院起个名字',
          onSaved: (v) => _yardName = v ?? '',
          validator: (v) => v?.isEmpty ?? true ? '请输入小院名称' : null,
        ),
        
        _buildTextField(
          label: '所在地区',
          hint: '如：浙江省杭州市余杭区',
          onSaved: (v) => _location = v ?? '',
          validator: (v) => v?.isEmpty ?? true ? '请输入所在地区' : null,
        ),
        
        _buildTextField(
          label: '详细地址',
          hint: '街道/村/门牌号',
          onSaved: (v) => _address = v ?? '',
          validator: (v) => v?.isEmpty ?? true ? '请输入详细地址' : null,
        ),
        
        _buildTextField(
          label: '院落面积（㎡）',
          hint: '请输入院落面积',
          keyboardType: TextInputType.number,
          onSaved: (v) => _area = double.tryParse(v ?? '0') ?? 0,
        ),
        
        const SizedBox(height: 16),
        
        // 是否有田地
        Row(
          children: [
            const Text('是否有配套田地/果园'),
            const Spacer(),
            Switch(
              value: _hasFarm,
              activeColor: const Color(0xFF1a5f3c),
              onChanged: (v) => setState(() => _hasFarm = v),
            ),
          ],
        ),
        
        if (_hasFarm)
          _buildTextField(
            label: '田地面积（亩）',
            hint: '如：2.5',
            keyboardType: TextInputType.number,
            onSaved: (v) => _farmArea = double.tryParse(v ?? '0') ?? 0,
          ),
        
        const SizedBox(height: 20),
        
        // 配套设施
        const Text(
          '配套设施',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _facilityOptions.map((facility) {
            final isSelected = _facilities.contains(facility);
            return FilterChip(
              label: Text(facility),
              selected: isSelected,
              selectedColor: const Color(0xFF1a5f3c).withOpacity(0.2),
              checkmarkColor: const Color(0xFF1a5f3c),
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _facilities.add(facility);
                  } else {
                    _facilities.remove(facility);
                  }
                });
              },
            );
          }).toList(),
        ),
        
        const SizedBox(height: 20),
        
        // 小院描述
        _buildTextField(
          label: '小院介绍',
          hint: '介绍您的田园小院特色，如环境、周边、故事等',
          maxLines: 5,
          onSaved: (v) => _description = v ?? '',
        ),
      ],
    );
  }

  Widget _buildQualificationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '资质上传',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        
        // 身份证正面
        _buildUploadCard(
          title: '身份证正面',
          icon: Icons.badge_outlined,
          isRequired: true,
        ),
        
        // 身份证反面
        _buildUploadCard(
          title: '身份证反面',
          icon: Icons.badge_outlined,
          isRequired: true,
        ),
        
        // 小院照片
        _buildUploadCard(
          title: '小院实景照片（至少3张）',
          icon: Icons.photo_camera_outlined,
          isRequired: true,
        ),
        
        // 产权证明
        _buildUploadCard(
          title: '小院产权证明或租赁合同',
          icon: Icons.home_outlined,
          isRequired: true,
        ),
        
        // 营业执照（如有）
        _buildUploadCard(
          title: '营业执照（如有）',
          icon: Icons.business_outlined,
          isRequired: false,
        ),
        
        const SizedBox(height: 20),
        
        // 协议确认
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Checkbox(
                    value: true,
                    activeColor: const Color(0xFF1a5f3c),
                    onChanged: (v) {},
                  ),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: '我已阅读并同意',
                        children: [
                          TextSpan(
                            text: '《小院主入驻协议》',
                            style: const TextStyle(
                              color: Color(0xFF1a5f3c),
                              decoration: TextDecoration.underline,
                            ),
                          ),
                          const TextSpan(text: '和'),
                          TextSpan(
                            text: '《平台服务条款》',
                            style: const TextStyle(
                              color: Color(0xFF1a5f3c),
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUploadCard({
    required String title,
    required IconData icon,
    required bool isRequired,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.grey[400], size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (isRequired)
                      const Text(
                        ' *',
                        style: TextStyle(color: Colors.red),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '点击上传',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.upload_file, color: const Color(0xFF1a5f3c)),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    FormFieldSetter<String>? onSaved,
    FormFieldValidator<String>? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextFormField(
            decoration: InputDecoration(
              hintText: hint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF1a5f3c)),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            keyboardType: keyboardType,
            maxLines: maxLines,
            onSaved: onSaved,
            validator: validator,
          ),
        ],
      ),
    );
  }

  Widget _buildNoticeItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          color: Colors.grey[700],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (_currentStep > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() => _currentStep--);
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF1a5f3c)),
                    foregroundColor: const Color(0xFF1a5f3c),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('上一步'),
                ),
              ),
            if (_currentStep > 0) const SizedBox(width: 12),
            Expanded(
              flex: _currentStep == 0 ? 2 : 1,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1a5f3c),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : Text(_currentStep == 2 ? '提交申请' : '下一步'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleNext() async {
    if (_formKey.currentState?.validate() ?? false) {
      _formKey.currentState?.save();
      
      if (_currentStep < 2) {
        setState(() => _currentStep++);
      } else {
        // 提交申请
        setState(() => _isLoading = true);
        
        // 模拟提交
        await Future.delayed(const Duration(seconds: 2));
        
        setState(() => _isLoading = false);
        
        if (mounted) {
          _showSuccessDialog();
        }
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF1a5f3c).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                size: 50,
                color: Color(0xFF1a5f3c),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '申请已提交',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '我们将在3-5个工作日内完成审核，请保持电话畅通',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
}
