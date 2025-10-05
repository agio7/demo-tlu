import 'package:flutter/material.dart';

class ScheduleManagement extends StatelessWidget {
  const ScheduleManagement({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Lịch trình'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddScheduleDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _showCalendarView(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Stats
            Row(
              children: [
                Expanded(
                  child: _buildStatCard('Tổng lớp học', '45', Icons.class_, Colors.blue),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard('Đang học', '38', Icons.school, Colors.green),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard('Nghỉ học', '5', Icons.event_busy, Colors.orange),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard('Dạy bù', '12', Icons.sync, Colors.purple),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Filter Options
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: 'Học kỳ 1 - 2024',
                    decoration: const InputDecoration(
                      labelText: 'Học kỳ',
                      border: OutlineInputBorder(),
                    ),
                    items: ['Học kỳ 1 - 2024', 'Học kỳ 2 - 2024'].map((semester) {
                      return DropdownMenuItem(
                        value: semester,
                        child: Text(semester),
                      );
                    }).toList(),
                    onChanged: (value) {},
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: 'Tất cả',
                    decoration: const InputDecoration(
                      labelText: 'Khoa',
                      border: OutlineInputBorder(),
                    ),
                    items: ['Tất cả', 'Khoa CNTT', 'Khoa Kỹ thuật'].map((dept) {
                      return DropdownMenuItem(
                        value: dept,
                        child: Text(dept),
                      );
                    }).toList(),
                    onChanged: (value) {},
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Schedule List
            _buildScheduleList(context),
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

  Widget _buildScheduleList(BuildContext context) {
    final schedules = [
      {
        'class': 'CNTT01',
        'subject': 'Lập trình Java',
        'teacher': 'Nguyễn Văn A',
        'room': 'A101',
        'time': 'T2, T4, T6 - 08:00-10:00',
        'status': 'active',
        'students': 35,
      },
      {
        'class': 'CNTT02',
        'subject': 'Cơ sở dữ liệu',
        'teacher': 'Trần Thị B',
        'room': 'A102',
        'time': 'T3, T5 - 10:30-12:30',
        'status': 'active',
        'students': 32,
      },
      {
        'class': 'CNTT03',
        'subject': 'Mạng máy tính',
        'teacher': 'Lê Văn C',
        'room': 'Lab A',
        'time': 'T2, T4 - 14:00-16:00',
        'status': 'pending',
        'students': 28,
      },
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: schedules.length,
      itemBuilder: (context, index) {
        final schedule = schedules[index];
        return _buildScheduleCard(context, schedule);
      },
    );
  }

  Widget _buildScheduleCard(BuildContext context, Map<String, dynamic> schedule) {
    final isActive = schedule['status'] == 'active';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isActive ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
          child: Icon(
            Icons.schedule,
            color: isActive ? Colors.green : Colors.orange,
          ),
        ),
        title: Text(
          '${schedule['class']} - ${schedule['subject']}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Giảng viên: ${schedule['teacher']}'),
            Text('${schedule['room']} - ${schedule['time']}'),
            Text('${schedule['students']} sinh viên'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isActive ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isActive ? Colors.green : Colors.orange,
                ),
              ),
              child: Text(
                isActive ? 'Đang học' : 'Chờ bắt đầu',
                style: TextStyle(
                  color: isActive ? Colors.green : Colors.orange,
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
                  value: 'attendance',
                  child: Row(
                    children: [
                      Icon(Icons.people_alt),
                      SizedBox(width: 8),
                      Text('Điểm danh'),
                    ],
                  ),
                ),
              ],
              onSelected: (value) => _handleScheduleAction(context, value, schedule),
            ),
          ],
        ),
      ),
    );
  }

  void _handleScheduleAction(BuildContext context, String action, Map<String, dynamic> schedule) {
    switch (action) {
      case 'view':
        _showScheduleDetails(context, schedule);
        break;
      case 'edit':
        _showEditScheduleDialog(context, schedule);
        break;
      case 'attendance':
        _showAttendanceDialog(context, schedule);
        break;
    }
  }

  void _showScheduleDetails(BuildContext context, Map<String, dynamic> schedule) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Chi tiết lịch học - ${schedule['class']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lớp: ${schedule['class']}'),
            Text('Môn: ${schedule['subject']}'),
            Text('Giảng viên: ${schedule['teacher']}'),
            Text('Phòng: ${schedule['room']}'),
            Text('Thời gian: ${schedule['time']}'),
            Text('Sinh viên: ${schedule['students']}'),
            Text('Trạng thái: ${schedule['status'] == 'active' ? 'Đang học' : 'Chờ bắt đầu'}'),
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

  void _showEditScheduleDialog(BuildContext context, Map<String, dynamic> schedule) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Chỉnh sửa lịch học - ${schedule['class']}'),
        content: const Text('Tính năng chỉnh sửa lịch học đang được phát triển. Vui lòng quay lại sau!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showAttendanceDialog(BuildContext context, Map<String, dynamic> schedule) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Điểm danh - ${schedule['class']}'),
        content: const Text('Tính năng điểm danh đang được phát triển. Vui lòng quay lại sau!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showAddScheduleDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm lịch học mới'),
        content: const Text('Tính năng thêm lịch học mới đang được phát triển. Vui lòng quay lại sau!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showCalendarView(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xem lịch tổng quan'),
        content: const Text('Tính năng xem lịch tổng quan đang được phát triển. Vui lòng quay lại sau!'),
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
