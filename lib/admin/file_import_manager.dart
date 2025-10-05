import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'excel_template_generator.dart';

class FileImportManager extends StatefulWidget {
  const FileImportManager({super.key});

  @override
  State<FileImportManager> createState() => _FileImportManagerState();
}

class _FileImportManagerState extends State<FileImportManager> {
  List<Map<String, dynamic>> _importedData = [];
  bool _isLoading = false;
  String? _selectedFileName;
  String? _errorMessage;
  int _totalRows = 0;
  int _validRows = 0;
  int _invalidRows = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import dữ liệu phân công'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _downloadTemplate,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Import dữ liệu phân công giảng dạy',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Upload file Excel/CSV để import dữ liệu lớp học và giảng viên',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // File Upload Section
            _buildFileUploadSection(),
            const SizedBox(height: 24),

            // Import Results
            if (_importedData.isNotEmpty) _buildImportResults(),
            
            // Error Message
            if (_errorMessage != null) _buildErrorMessage(),
          ],
        ),
      ),
      floatingActionButton: _importedData.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _confirmImport,
              icon: const Icon(Icons.check),
              label: const Text('Xác nhận Import'),
              backgroundColor: const Color(0xFF1976D2),
            )
          : null,
    );
  }

  Widget _buildFileUploadSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chọn file dữ liệu',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1976D2),
              ),
            ),
            const SizedBox(height: 16),

            // File picker button
            InkWell(
              onTap: _isLoading ? null : _pickFile,
              child: Container(
                width: double.infinity,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey[300]!,
                    style: BorderStyle.solid,
                    width: 2,
                  ),
                ),
                child: _isLoading
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 8),
                            Text('Đang xử lý file...'),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _selectedFileName != null ? Icons.check_circle : Icons.cloud_upload,
                            size: 48,
                            color: _selectedFileName != null ? Colors.green : Colors.grey,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _selectedFileName != null 
                                ? 'File đã chọn: $_selectedFileName'
                                : 'Nhấn để chọn file Excel/CSV',
                            style: TextStyle(
                              fontSize: 16,
                              color: _selectedFileName != null ? Colors.green : Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (_selectedFileName == null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Hỗ trợ: .xlsx, .xls, .csv',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),

            // Instructions
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Hướng dẫn:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• File phải có các cột: Mã lớp, Tên môn học, Giảng viên, Phòng học, Số tín chỉ, Số buổi/tuần',
                    style: TextStyle(fontSize: 12),
                  ),
                  Text(
                    '• Tải template mẫu để biết định dạng chính xác',
                    style: TextStyle(fontSize: 12),
                  ),
                  Text(
                    '• Dữ liệu sẽ được validate trước khi import',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImportResults() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Kết quả import',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1976D2),
              ),
            ),
            const SizedBox(height: 16),

            // Statistics
            Row(
              children: [
                Expanded(
                  child: _buildStatCard('Tổng dòng', '$_totalRows', Icons.table_rows, Colors.blue),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard('Hợp lệ', '$_validRows', Icons.check_circle, Colors.green),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard('Lỗi', '$_invalidRows', Icons.error, Colors.red),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Data preview
            const Text(
              'Xem trước dữ liệu:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF1976D2),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 300,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.builder(
                itemCount: _importedData.length > 10 ? 10 : _importedData.length,
                itemBuilder: (context, index) {
                  final data = _importedData[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: data['isValid'] ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                      child: Icon(
                        data['isValid'] ? Icons.check : Icons.error,
                        color: data['isValid'] ? Colors.green : Colors.red,
                        size: 20,
                      ),
                    ),
                    title: Text('${data['class']} - ${data['subject']}'),
                    subtitle: Text('${data['teacher']} • ${data['room']} • ${data['credits']} tín chỉ'),
                    trailing: data['isValid'] 
                        ? null 
                        : Text(
                            data['error'] ?? '',
                            style: const TextStyle(color: Colors.red, fontSize: 12),
                          ),
                  );
                },
              ),
            ),
            if (_importedData.length > 10)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  'Hiển thị 10 dòng đầu tiên. Tổng cộng ${_importedData.length} dòng.',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Card(
      color: Colors.red.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.error, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  _errorMessage = null;
                });
              },
              icon: const Icon(Icons.close, color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls', 'csv'],
        allowMultiple: false,
      );

      if (result != null) {
        setState(() {
          _isLoading = true;
          _errorMessage = null;
          _selectedFileName = result.files.first.name;
        });

        // Simulate file processing
        await Future.delayed(const Duration(seconds: 2));

        // Mock data processing
        await _processFile(result.files.first);

        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Lỗi khi chọn file: $e';
      });
    }
  }

  Future<void> _processFile(PlatformFile file) async {
    try {
      // Mock data - trong thực tế sẽ đọc từ file Excel/CSV
      List<Map<String, dynamic>> mockData = [
        {
          'class': 'CNTT01',
          'subject': 'Lập trình Java',
          'teacher': 'Nguyễn Văn A',
          'room': 'A101',
          'credits': 3,
          'sessionsPerWeek': 3,
          'isValid': true,
          'error': null,
        },
        {
          'class': 'CNTT02',
          'subject': 'Cơ sở dữ liệu',
          'teacher': 'Trần Thị B',
          'room': 'A102',
          'credits': 3,
          'sessionsPerWeek': 2,
          'isValid': true,
          'error': null,
        },
        {
          'class': 'CNTT03',
          'subject': 'Mạng máy tính',
          'teacher': 'Lê Văn C',
          'room': 'Lab A',
          'credits': 2,
          'sessionsPerWeek': 2,
          'isValid': true,
          'error': null,
        },
        {
          'class': 'CNTT04',
          'subject': 'Thực hành Java',
          'teacher': 'Nguyễn Văn A',
          'room': 'Lab B',
          'credits': 2,
          'sessionsPerWeek': 1,
          'isValid': true,
          'error': null,
        },
        {
          'class': 'KT01',
          'subject': 'Kỹ thuật phần mềm',
          'teacher': 'Phạm Thị D',
          'room': 'B201',
          'credits': 3,
          'sessionsPerWeek': 2,
          'isValid': true,
          'error': null,
        },
        {
          'class': 'KT02',
          'subject': 'Quản lý dự án',
          'teacher': '', // Invalid - missing teacher
          'room': 'B202',
          'credits': 2,
          'sessionsPerWeek': 2,
          'isValid': false,
          'error': 'Thiếu thông tin giảng viên',
        },
        {
          'class': '', // Invalid - missing class
          'subject': 'Kiến trúc phần mềm',
          'teacher': 'Hoàng Văn E',
          'room': 'B203',
          'credits': 3,
          'sessionsPerWeek': 2,
          'isValid': false,
          'error': 'Thiếu mã lớp học',
        },
      ];

      // Validate data
      List<Map<String, dynamic>> validatedData = [];
      int validCount = 0;
      int invalidCount = 0;

      for (var data in mockData) {
        String? error = _validateRow(data);
        if (error != null) {
          data['isValid'] = false;
          data['error'] = error;
          invalidCount++;
        } else {
          data['isValid'] = true;
          data['error'] = null;
          validCount++;
        }
        validatedData.add(data);
      }

      setState(() {
        _importedData = validatedData;
        _totalRows = mockData.length;
        _validRows = validCount;
        _invalidRows = invalidCount;
      });

    } catch (e) {
      setState(() {
        _errorMessage = 'Lỗi khi xử lý file: $e';
      });
    }
  }

  String? _validateRow(Map<String, dynamic> data) {
    if (data['class'] == null || data['class'].toString().isEmpty) {
      return 'Thiếu mã lớp học';
    }
    if (data['subject'] == null || data['subject'].toString().isEmpty) {
      return 'Thiếu tên môn học';
    }
    if (data['teacher'] == null || data['teacher'].toString().isEmpty) {
      return 'Thiếu thông tin giảng viên';
    }
    if (data['room'] == null || data['room'].toString().isEmpty) {
      return 'Thiếu phòng học';
    }
    if (data['credits'] == null || data['credits'] < 1) {
      return 'Số tín chỉ không hợp lệ';
    }
    if (data['sessionsPerWeek'] == null || data['sessionsPerWeek'] < 1) {
      return 'Số buổi/tuần không hợp lệ';
    }
    return null;
  }

  void _downloadTemplate() {
    ExcelTemplateGenerator.showTemplateDialog(context);
  }

  void _confirmImport() {
    if (_validRows == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không có dữ liệu hợp lệ để import'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận import'),
        content: Text(
          'Bạn có chắc chắn muốn import $_validRows dòng dữ liệu hợp lệ?\n'
          '$_invalidRows dòng có lỗi sẽ bị bỏ qua.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _performImport();
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }

  void _performImport() {
    // Filter valid data
    List<Map<String, dynamic>> validData = _importedData
        .where((data) => data['isValid'] == true)
        .toList();

    // Remove validation fields
    for (var data in validData) {
      data.remove('isValid');
      data.remove('error');
    }

    // Return to previous screen with imported data
    Navigator.pop(context, validData);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã import thành công $_validRows dòng dữ liệu'),
        backgroundColor: Colors.green,
      ),
    );
  }
}
