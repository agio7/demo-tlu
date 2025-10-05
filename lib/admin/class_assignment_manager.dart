import 'package:flutter/material.dart';

class ClassAssignmentManager extends StatefulWidget {
  const ClassAssignmentManager({super.key});

  @override
  State<ClassAssignmentManager> createState() => _ClassAssignmentManagerState();
}

class _ClassAssignmentManagerState extends State<ClassAssignmentManager> {
  final _formKey = GlobalKey<FormState>();
  final _classController = TextEditingController();
  final _subjectController = TextEditingController();
  final _creditsController = TextEditingController();
  final _sessionsController = TextEditingController();
  
  String _selectedTeacher = '';
  String _selectedRoom = '';
  String _selectedSemester = 'Học kỳ 1';
  String _selectedAcademicYear = '2024-2025';
  
  List<Map<String, dynamic>> _assignments = [];
  bool _isEditing = false;
  int _editingIndex = -1;

  final List<String> _teachers = [
    'Nguyễn Văn A',
    'Trần Thị B', 
    'Lê Văn C',
    'Phạm Thị D',
    'Hoàng Văn E',
  ];

  final List<String> _rooms = [
    'A101', 'A102', 'A103', 'A104',
    'Lab A', 'Lab B', 'Lab C',
    'B201', 'B202', 'B203',
  ];

  @override
  void initState() {
    super.initState();
    _loadMockAssignments();
  }

  @override
  void dispose() {
    _classController.dispose();
    _subjectController.dispose();
    _creditsController.dispose();
    _sessionsController.dispose();
    super.dispose();
  }

  void _loadMockAssignments() {
    _assignments = [
      {
        'class': 'CNTT01',
        'subject': 'Lập trình Java',
        'teacher': 'Nguyễn Văn A',
        'credits': 3,
        'sessionsPerWeek': 3,
        'room': 'A101',
        'semester': 'Học kỳ 1',
        'academicYear': '2024-2025',
        'duration': '15 tuần',
      },
      {
        'class': 'CNTT02',
        'subject': 'Cơ sở dữ liệu',
        'teacher': 'Trần Thị B',
        'credits': 3,
        'sessionsPerWeek': 2,
        'room': 'A102',
        'semester': 'Học kỳ 1',
        'academicYear': '2024-2025',
        'duration': '15 tuần',
      },
      {
        'class': 'CNTT03',
        'subject': 'Mạng máy tính',
        'teacher': 'Lê Văn C',
        'credits': 2,
        'sessionsPerWeek': 2,
        'room': 'Lab A',
        'semester': 'Học kỳ 1',
        'academicYear': '2024-2025',
        'duration': '15 tuần',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Phân công Giảng dạy'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAssignmentForm,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedSemester,
                    decoration: const InputDecoration(
                      labelText: 'Học kỳ',
                      border: OutlineInputBorder(),
                    ),
                    items: ['Học kỳ 1', 'Học kỳ 2', 'Học kỳ hè'].map((semester) {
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
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedAcademicYear,
                    decoration: const InputDecoration(
                      labelText: 'Năm học',
                      border: OutlineInputBorder(),
                    ),
                    items: ['2023-2024', '2024-2025', '2025-2026'].map((year) {
                      return DropdownMenuItem(
                        value: year,
                        child: Text(year),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedAcademicYear = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),

          // Assignments List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _assignments.length,
              itemBuilder: (context, index) {
                final assignment = _assignments[index];
                return _buildAssignmentCard(assignment, index);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAssignmentForm,
        icon: const Icon(Icons.add),
        label: const Text('Thêm phân công'),
        backgroundColor: const Color(0xFF1976D2),
      ),
    );
  }

  Widget _buildAssignmentCard(Map<String, dynamic> assignment, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF1976D2).withOpacity(0.1),
          child: const Icon(Icons.class_, color: Color(0xFF1976D2)),
        ),
        title: Text(
          '${assignment['class']} - ${assignment['subject']}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${assignment['teacher']} • ${assignment['room']}'),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('Lớp:', assignment['class']),
                _buildDetailRow('Môn học:', assignment['subject']),
                _buildDetailRow('Giảng viên:', assignment['teacher']),
                _buildDetailRow('Phòng học:', assignment['room']),
                _buildDetailRow('Số tín chỉ:', '${assignment['credits']}'),
                _buildDetailRow('Số buổi/tuần:', '${assignment['sessionsPerWeek']}'),
                _buildDetailRow('Thời lượng:', assignment['duration']),
                _buildDetailRow('Học kỳ:', assignment['semester']),
                _buildDetailRow('Năm học:', assignment['academicYear']),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _editAssignment(index),
                        icon: const Icon(Icons.edit),
                        label: const Text('Chỉnh sửa'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _deleteAssignment(index),
                        icon: const Icon(Icons.delete),
                        label: const Text('Xóa'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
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

  Widget _buildDetailRow(String label, String value) {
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

  void _showAssignmentForm() {
    _resetForm();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _buildAssignmentForm(),
    );
  }

  Widget _buildAssignmentForm() {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  _isEditing ? 'Chỉnh sửa phân công' : 'Thêm phân công mới',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1976D2),
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Class Code
            TextFormField(
              controller: _classController,
              decoration: const InputDecoration(
                labelText: 'Mã lớp',
                prefixIcon: Icon(Icons.class_),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng nhập mã lớp';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Subject
            TextFormField(
              controller: _subjectController,
              decoration: const InputDecoration(
                labelText: 'Tên môn học',
                prefixIcon: Icon(Icons.book),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng nhập tên môn học';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Teacher Selection
            DropdownButtonFormField<String>(
              value: _selectedTeacher.isEmpty ? null : _selectedTeacher,
              decoration: const InputDecoration(
                labelText: 'Giảng viên',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              items: _teachers.map((teacher) {
                return DropdownMenuItem(
                  value: teacher,
                  child: Text(teacher),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedTeacher = value!;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng chọn giảng viên';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Room Selection
            DropdownButtonFormField<String>(
              value: _selectedRoom.isEmpty ? null : _selectedRoom,
              decoration: const InputDecoration(
                labelText: 'Phòng học',
                prefixIcon: Icon(Icons.room),
                border: OutlineInputBorder(),
              ),
              items: _rooms.map((room) {
                return DropdownMenuItem(
                  value: room,
                  child: Text(room),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedRoom = value!;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng chọn phòng học';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Credits and Sessions
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _creditsController,
                    decoration: const InputDecoration(
                      labelText: 'Số tín chỉ',
                      prefixIcon: Icon(Icons.credit_card),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Nhập số tín chỉ';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _sessionsController,
                    decoration: const InputDecoration(
                      labelText: 'Số buổi/tuần',
                      prefixIcon: Icon(Icons.schedule),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Nhập số buổi';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveAssignment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _isEditing ? 'Cập nhật' : 'Thêm phân công',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _resetForm() {
    _classController.clear();
    _subjectController.clear();
    _creditsController.clear();
    _sessionsController.clear();
    _selectedTeacher = '';
    _selectedRoom = '';
    _isEditing = false;
    _editingIndex = -1;
  }

  void _editAssignment(int index) {
    final assignment = _assignments[index];
    _classController.text = assignment['class'];
    _subjectController.text = assignment['subject'];
    _creditsController.text = assignment['credits'].toString();
    _sessionsController.text = assignment['sessionsPerWeek'].toString();
    _selectedTeacher = assignment['teacher'];
    _selectedRoom = assignment['room'];
    _isEditing = true;
    _editingIndex = index;
    
    _showAssignmentForm();
  }

  void _deleteAssignment(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa phân công'),
        content: const Text('Bạn có chắc chắn muốn xóa phân công giảng dạy này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _assignments.removeAt(index);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã xóa phân công giảng dạy'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  void _saveAssignment() {
    if (!_formKey.currentState!.validate()) return;

    final assignment = {
      'class': _classController.text,
      'subject': _subjectController.text,
      'teacher': _selectedTeacher,
      'room': _selectedRoom,
      'credits': int.parse(_creditsController.text),
      'sessionsPerWeek': int.parse(_sessionsController.text),
      'semester': _selectedSemester,
      'academicYear': _selectedAcademicYear,
      'duration': '15 tuần',
    };

    if (_isEditing) {
      setState(() {
        _assignments[_editingIndex] = assignment;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã cập nhật phân công giảng dạy'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      setState(() {
        _assignments.add(assignment);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã thêm phân công giảng dạy'),
          backgroundColor: Colors.green,
        ),
      );
    }

    Navigator.pop(context);
    _resetForm();
  }
}
