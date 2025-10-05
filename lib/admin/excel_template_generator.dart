import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ExcelTemplateGenerator {
  // Tạo template Excel mẫu (dưới dạng CSV để dễ đọc)
  static String generateTemplate() {
    return '''Mã lớp,Tên môn học,Giảng viên,Phòng học,Số tín chỉ,Số buổi/tuần
CNTT01,Lập trình Java,Nguyễn Văn A,A101,3,3
CNTT02,Cơ sở dữ liệu,Trần Thị B,A102,3,2
CNTT03,Mạng máy tính,Lê Văn C,Lab A,2,2
CNTT04,Thực hành Java,Nguyễn Văn A,Lab B,2,1
KT01,Kỹ thuật phần mềm,Phạm Thị D,B201,3,2
KT02,Quản lý dự án,Hoàng Văn E,B202,2,2
KT03,Kiến trúc phần mềm,Vũ Thị F,B203,3,2''';
  }

  // Hiển thị dialog với template
  static void showTemplateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Template Excel mẫu'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Định dạng file Excel/CSV:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1976D2),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'File phải có các cột theo thứ tự sau:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              const Text('1. Mã lớp (VD: CNTT01)'),
              const Text('2. Tên môn học (VD: Lập trình Java)'),
              const Text('3. Giảng viên (VD: Nguyễn Văn A)'),
              const Text('4. Phòng học (VD: A101)'),
              const Text('5. Số tín chỉ (VD: 3)'),
              const Text('6. Số buổi/tuần (VD: 2)'),
              const SizedBox(height: 16),
              const Text(
                'Dữ liệu mẫu:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      generateTemplate(),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _copyTemplateToClipboard(context);
            },
            child: const Text('Sao chép'),
          ),
        ],
      ),
    );
  }

  static void _copyTemplateToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: generateTemplate()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã sao chép template vào clipboard'),
        backgroundColor: Colors.green,
      ),
    );
  }
}
