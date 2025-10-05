import 'package:flutter/material.dart';

class ClassManagementScreen extends StatefulWidget {
  const ClassManagementScreen({super.key});

  @override
  State<ClassManagementScreen> createState() => _ClassManagementScreenState();
}

class _ClassManagementScreenState extends State<ClassManagementScreen> {
  String _selectedSemester = 'Học kỳ 1 - 2024';
  String _selectedDepartment = 'Tất cả';
  String _searchQuery = '';

  final List<String> _semesters = [
    'Học kỳ 1 - 2024',
    'Học kỳ 2 - 2024',
    'Học kỳ hè - 2024',
  ];

  final List<String> _departments = [
    'Tất cả',
    'Khoa CNTT',
    'Khoa Kỹ thuật',
    'Khoa Kinh tế',
    'Khoa Ngoại ngữ',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Lớp học'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addNewClass,
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Column(
              children: [
                // Search Bar
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm lớp học...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                
                // Filter Chips
                Row(
                  children: [
                    Expanded(
                      child: FilterChip(
                        label: Text(_selectedSemester),
                        selected: true,
                        onSelected: (selected) {
                          if (selected) _showSemesterDialog();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilterChip(
                        label: Text(_selectedDepartment),
                        selected: true,
                        onSelected: (selected) {
                          if (selected) _showDepartmentDialog();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Classes List
          Expanded(
            child: _buildClassesList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewClass,
        icon: const Icon(Icons.add),
        label: const Text('Thêm lớp mới'),
        backgroundColor: const Color(0xFF1976D2),
      ),
    );
  }

  Widget _buildClassesList() {
    final classes = _getFilteredClasses();
    
    if (classes.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.class_,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Không tìm thấy lớp học nào',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: classes.length,
      itemBuilder: (context, index) {
        final classInfo = classes[index];
        return _buildClassCard(classInfo);
      },
    );
  }

  Widget _buildClassCard(Map<String, dynamic> classInfo) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: _getClassColor(classInfo['status']).withOpacity(0.1),
          child: Icon(
            Icons.class_,
            color: _getClassColor(classInfo['status']),
          ),
        ),
        title: Text(
          classInfo['name'],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          '${classInfo['subject']} - ${classInfo['teacher']}',
        ),
        trailing: _buildClassStatusChip(classInfo['status']),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildClassDetailRow('Mã lớp:', classInfo['code']),
                _buildClassDetailRow('Số sinh viên:', '${classInfo['studentCount']}'),
                _buildClassDetailRow('Phòng học:', classInfo['room']),
                _buildClassDetailRow('Lịch học:', classInfo['schedule']),
                _buildClassDetailRow('Học kỳ:', classInfo['semester']),
                _buildClassDetailRow('Trạng thái:', _getStatusText(classInfo['status'])),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _viewClassDetails(classInfo),
                        icon: const Icon(Icons.visibility),
                        label: const Text('Xem chi tiết'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _editClass(classInfo),
                        icon: const Icon(Icons.edit),
                        label: const Text('Chỉnh sửa'),
                      ),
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

  Widget _buildClassDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassStatusChip(String status) {
    Color color;
    String text;
    
    switch (status) {
      case 'active':
        color = Colors.green;
        text = 'Đang học';
        break;
      case 'completed':
        color = Colors.blue;
        text = 'Đã kết thúc';
        break;
      case 'pending':
        color = Colors.orange;
        text = 'Chờ bắt đầu';
        break;
      case 'cancelled':
        color = Colors.red;
        text = 'Đã hủy';
        break;
      default:
        color = Colors.grey;
        text = 'Không xác định';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredClasses() {
    final allClasses = [
      {
        'name': 'CNTT01',
        'code': 'CNTT01-2024-1',
        'subject': 'Lập trình Java',
        'teacher': 'Nguyễn Văn A',
        'studentCount': 35,
        'room': 'A101',
        'schedule': 'T2, T4, T6 - 08:00-10:00',
        'semester': 'Học kỳ 1 - 2024',
        'status': 'active',
      },
      {
        'name': 'CNTT02',
        'code': 'CNTT02-2024-1',
        'subject': 'Cơ sở dữ liệu',
        'teacher': 'Trần Thị B',
        'studentCount': 32,
        'room': 'A102',
        'schedule': 'T3, T5 - 10:30-12:30',
        'semester': 'Học kỳ 1 - 2024',
        'status': 'active',
      },
      {
        'name': 'CNTT03',
        'code': 'CNTT03-2024-1',
        'subject': 'Mạng máy tính',
        'teacher': 'Lê Văn C',
        'studentCount': 28,
        'room': 'Lab A',
        'schedule': 'T2, T4 - 14:00-16:00',
        'semester': 'Học kỳ 1 - 2024',
        'status': 'pending',
      },
      {
        'name': 'KT01',
        'code': 'KT01-2024-1',
        'subject': 'Kinh tế học',
        'teacher': 'Phạm Thị D',
        'studentCount': 40,
        'room': 'B201',
        'schedule': 'T3, T5 - 08:00-10:00',
        'semester': 'Học kỳ 1 - 2024',
        'status': 'active',
      },
      {
        'name': 'CNTT04',
        'code': 'CNTT04-2023-2',
        'subject': 'Lập trình Web',
        'teacher': 'Hoàng Văn E',
        'studentCount': 30,
        'room': 'A103',
        'schedule': 'T2, T4, T6 - 16:30-18:30',
        'semester': 'Học kỳ 2 - 2023',
        'status': 'completed',
      },
    ];

    return allClasses.where((classInfo) {
      final matchesSearch = _searchQuery.isEmpty ||
          (classInfo['name']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) ?? false) ||
          (classInfo['subject']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) ?? false) ||
          (classInfo['teacher']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
      
      final matchesSemester = classInfo['semester'] == _selectedSemester;
      
      // Logic lọc theo khoa dựa trên tên lớp
      bool matchesDepartment = true;
      if (_selectedDepartment != 'Tất cả') {
        final className = classInfo['name']?.toString() ?? '';
        if (_selectedDepartment == 'Khoa CNTT') {
          matchesDepartment = className.startsWith('CNTT');
        } else if (_selectedDepartment == 'Khoa Kỹ thuật') {
          matchesDepartment = className.startsWith('KT');
        } else if (_selectedDepartment == 'Khoa Kinh tế') {
          matchesDepartment = className.startsWith('KT');
        } else if (_selectedDepartment == 'Khoa Ngoại ngữ') {
          matchesDepartment = className.startsWith('NN');
        }
      }
      
      return matchesSearch && matchesSemester && matchesDepartment;
    }).toList();
  }

  Color _getClassColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'active':
        return 'Đang học';
      case 'completed':
        return 'Đã kết thúc';
      case 'pending':
        return 'Chờ bắt đầu';
      case 'cancelled':
        return 'Đã hủy';
      default:
        return 'Không xác định';
    }
  }

  void _addNewClass() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm lớp học mới'),
        content: const Text('Tính năng thêm lớp học mới đang được phát triển. Vui lòng quay lại sau!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _viewClassDetails(Map<String, dynamic> classInfo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Chi tiết lớp ${classInfo['name']}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildClassDetailRow('Mã lớp:', classInfo['code']),
              _buildClassDetailRow('Môn học:', classInfo['subject']),
              _buildClassDetailRow('Giảng viên:', classInfo['teacher']),
              _buildClassDetailRow('Số sinh viên:', '${classInfo['studentCount']}'),
              _buildClassDetailRow('Phòng học:', classInfo['room']),
              _buildClassDetailRow('Lịch học:', classInfo['schedule']),
              _buildClassDetailRow('Học kỳ:', classInfo['semester']),
              _buildClassDetailRow('Trạng thái:', _getStatusText(classInfo['status'])),
            ],
          ),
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

  void _editClass(Map<String, dynamic> classInfo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Chỉnh sửa lớp ${classInfo['name']}'),
        content: const Text('Tính năng chỉnh sửa lớp học đang được phát triển. Vui lòng quay lại sau!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bộ lọc'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _selectedSemester,
              decoration: const InputDecoration(labelText: 'Học kỳ'),
              items: _semesters.map((semester) {
                return DropdownMenuItem(
                  value: semester,
                  child: Text(semester),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedSemester = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedDepartment,
              decoration: const InputDecoration(labelText: 'Khoa'),
              items: _departments.map((department) {
                return DropdownMenuItem(
                  value: department,
                  child: Text(department),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedDepartment = value!;
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Áp dụng'),
          ),
        ],
      ),
    );
  }

  void _showSemesterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chọn học kỳ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _semesters.map((semester) {
            return ListTile(
              title: Text(semester),
              leading: Radio<String>(
                value: semester,
                groupValue: _selectedSemester,
                onChanged: (value) {
                  setState(() {
                    _selectedSemester = value!;
                  });
                  Navigator.pop(context);
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showDepartmentDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chọn khoa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _departments.map((department) {
            return ListTile(
              title: Text(department),
              leading: Radio<String>(
                value: department,
                groupValue: _selectedDepartment,
                onChanged: (value) {
                  setState(() {
                    _selectedDepartment = value!;
                  });
                  Navigator.pop(context);
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
