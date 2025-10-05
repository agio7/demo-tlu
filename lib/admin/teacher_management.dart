import 'package:flutter/material.dart';

class TeacherManagement extends StatelessWidget {
  const TeacherManagement({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Giảng viên'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddTeacherDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Statistics Cards
            Row(
              children: [
                Expanded(
                  child: _buildStatCard('Tổng giảng viên', '128', Icons.people, Colors.blue),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard('Đang dạy', '95', Icons.school, Colors.green),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard('Nghỉ dạy', '8', Icons.event_busy, Colors.orange),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard('Dạy bù', '12', Icons.sync, Colors.purple),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Search and Filter
            TextField(
              decoration: InputDecoration(
                hintText: 'Tìm kiếm giảng viên...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
            const SizedBox(height: 16),

            // Teachers List
            _buildTeachersList(context),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String count, IconData icon, Color color) {
    return Container(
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
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: 8),
          Text(
            count,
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
    );
  }

  Widget _buildTeachersList(BuildContext context) {
    final teachers = [
      {
        'name': 'Nguyễn Văn A',
        'department': 'Khoa CNTT',
        'email': 'nguyenvana@tlu.edu.vn',
        'phone': '0123456789',
        'status': 'active',
        'classes': 3,
      },
      {
        'name': 'Trần Thị B',
        'department': 'Khoa CNTT',
        'email': 'tranthib@tlu.edu.vn',
        'phone': '0123456790',
        'status': 'active',
        'classes': 2,
      },
      {
        'name': 'Lê Văn C',
        'department': 'Khoa Kỹ thuật',
        'email': 'levanc@tlu.edu.vn',
        'phone': '0123456791',
        'status': 'inactive',
        'classes': 0,
      },
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: teachers.length,
      itemBuilder: (context, index) {
        final teacher = teachers[index];
        return _buildTeacherCard(context, teacher);
      },
    );
  }

  Widget _buildTeacherCard(BuildContext context, Map<String, dynamic> teacher) {
    final isActive = teacher['status'] == 'active';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isActive ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
          child: Icon(
            Icons.person,
            color: isActive ? Colors.green : Colors.grey,
          ),
        ),
        title: Text(
          teacher['name'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(teacher['department']),
            Text('${teacher['classes']} lớp đang dạy'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isActive ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isActive ? Colors.green : Colors.grey,
                ),
              ),
              child: Text(
                isActive ? 'Hoạt động' : 'Không hoạt động',
                style: TextStyle(
                  color: isActive ? Colors.green : Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton(
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'view',
                  child: Row(
                    children: [
                      Icon(Icons.visibility),
                      SizedBox(width: 8),
                      Text('Xem chi tiết'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit),
                      SizedBox(width: 8),
                      Text('Chỉnh sửa'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'schedule',
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today),
                      SizedBox(width: 8),
                      Text('Xem lịch dạy'),
                    ],
                  ),
                ),
              ],
              onSelected: (value) => _handleTeacherAction(context, value, teacher),
            ),
          ],
        ),
      ),
    );
  }

  void _handleTeacherAction(BuildContext context, String action, Map<String, dynamic> teacher) {
    switch (action) {
      case 'view':
        _showTeacherDetails(context, teacher);
        break;
      case 'edit':
        _showEditTeacherDialog(context, teacher);
        break;
      case 'schedule':
        _showTeacherSchedule(context, teacher);
        break;
    }
  }

  void _showTeacherDetails(BuildContext context, Map<String, dynamic> teacher) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Chi tiết giảng viên'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tên: ${teacher['name']}'),
            Text('Khoa: ${teacher['department']}'),
            Text('Email: ${teacher['email']}'),
            Text('SĐT: ${teacher['phone']}'),
            Text('Trạng thái: ${teacher['status'] == 'active' ? 'Hoạt động' : 'Không hoạt động'}'),
            Text('Số lớp đang dạy: ${teacher['classes']}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showEditTeacherDialog(BuildContext context, Map<String, dynamic> teacher) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Chỉnh sửa giảng viên'),
        content: const Text('Tính năng chỉnh sửa giảng viên đang được phát triển. Vui lòng quay lại sau!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showTeacherSchedule(BuildContext context, Map<String, dynamic> teacher) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Lịch dạy - ${teacher['name']}'),
        content: const Text('Tính năng xem lịch dạy giảng viên đang được phát triển. Vui lòng quay lại sau!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showAddTeacherDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm giảng viên mới'),
        content: const Text('Tính năng thêm giảng viên mới đang được phát triển. Vui lòng quay lại sau!'),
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
