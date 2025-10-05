import 'package:flutter/material.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Báo cáo'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () => _showExportDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Stats
            const Text(
              'Báo cáo tổng hợp',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1976D2),
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.5,
              children: [
                _buildReportCard(
                  'Giờ giảng thực tế',
                  '1,245',
                  Icons.schedule,
                  Colors.blue,
                  () => _showReportDetails(context, 'Giờ giảng thực tế'),
                ),
                _buildReportCard(
                  'Giờ nghỉ dạy',
                  '45',
                  Icons.event_busy,
                  Colors.orange,
                  () => _showReportDetails(context, 'Giờ nghỉ dạy'),
                ),
                _buildReportCard(
                  'Giờ dạy bù',
                  '38',
                  Icons.sync,
                  Colors.green,
                  () => _showReportDetails(context, 'Giờ dạy bù'),
                ),
                _buildReportCard(
                  'Tỷ lệ chuyên cần',
                  '92%',
                  Icons.people_alt,
                  Colors.purple,
                  () => _showReportDetails(context, 'Tỷ lệ chuyên cần'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Report Types
            const Text(
              'Loại báo cáo',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1976D2),
              ),
            ),
            const SizedBox(height: 16),
            _buildReportTypesList(context),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(String title, String value, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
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
      ),
    );
  }

  Widget _buildReportTypesList(BuildContext context) {
    final reportTypes = [
      {
        'title': 'Báo cáo giờ giảng theo giảng viên',
        'description': 'Thống kê số giờ dạy của từng giảng viên',
        'icon': Icons.person,
        'color': Colors.blue,
      },
      {
        'title': 'Báo cáo giờ giảng theo lớp',
        'description': 'Thống kê số giờ học của từng lớp',
        'icon': Icons.class_,
        'color': Colors.green,
      },
      {
        'title': 'Báo cáo nghỉ dạy và dạy bù',
        'description': 'Thống kê các buổi nghỉ và dạy bù',
        'icon': Icons.event_busy,
        'color': Colors.orange,
      },
      {
        'title': 'Báo cáo chuyên cần sinh viên',
        'description': 'Thống kê tỷ lệ chuyên cần của sinh viên',
        'icon': Icons.people_alt,
        'color': Colors.purple,
      },
      {
        'title': 'Báo cáo tổng hợp học kỳ',
        'description': 'Báo cáo tổng hợp toàn bộ học kỳ',
        'icon': Icons.analytics,
        'color': Colors.red,
      },
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reportTypes.length,
      itemBuilder: (context, index) {
        final reportType = reportTypes[index];
        return _buildReportTypeCard(context, reportType);
      },
    );
  }

  Widget _buildReportTypeCard(BuildContext context, Map<String, dynamic> reportType) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: (reportType['color'] as Color).withOpacity(0.1),
          child: Icon(
            reportType['icon'],
            color: reportType['color'],
          ),
        ),
        title: Text(
          reportType['title'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(reportType['description']),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.visibility),
              onPressed: () => _showReportPreview(context, reportType),
            ),
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: () => _exportReport(context, reportType),
            ),
          ],
        ),
      ),
    );
  }

  void _showReportDetails(BuildContext context, String reportType) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Chi tiết $reportType'),
        content: Text('Chi tiết báo cáo $reportType đang được phát triển. Vui lòng quay lại sau!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showReportPreview(BuildContext context, Map<String, dynamic> reportType) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Xem trước ${reportType['title']}'),
        content: Text('Tính năng xem trước báo cáo đang được phát triển. Vui lòng quay lại sau!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _exportReport(BuildContext context, Map<String, dynamic> reportType) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Xuất ${reportType['title']}'),
        content: const Text('Tính năng xuất báo cáo đang được phát triển. Vui lòng quay lại sau!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showExportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xuất báo cáo'),
        content: const Text('Tính năng xuất báo cáo đang được phát triển. Vui lòng quay lại sau!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
}
