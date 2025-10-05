import 'package:flutter/material.dart';
import 'smart_schedule_algorithm.dart';
import 'file_import_manager.dart';

class ScheduleGenerator extends StatefulWidget {
  const ScheduleGenerator({super.key});

  @override
  State<ScheduleGenerator> createState() => _ScheduleGeneratorState();
}

class _ScheduleGeneratorState extends State<ScheduleGenerator> {
  final _formKey = GlobalKey<FormState>();
  
  // Form controllers
  final _semesterController = TextEditingController();
  final _academicYearController = TextEditingController();
  
  // Selected values
  String _selectedSemester = 'Học kỳ 1';
  String _selectedAcademicYear = '2024-2025';
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 120));
  bool _includeWeekends = false;
  bool _autoAssignRooms = true;
  
  // Schedule generation settings
  List<String> _timeSlots = [
    '08:00-10:00',
    '10:30-12:30', 
    '14:00-16:00',
    '16:30-18:30',
  ];
  
  List<String> _weekdays = ['Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6'];
  List<String> _rooms = ['A101', 'A102', 'A103', 'Lab A', 'Lab B', 'B201', 'B202'];
  
  // Generated schedule data
  List<Map<String, dynamic>> _generatedSchedule = [];
  Map<String, dynamic>? _scheduleAnalysis;
  bool _isGenerating = false;
  
  // Imported assignments data
  List<Map<String, dynamic>> _importedAssignments = [];

  @override
  void dispose() {
    _semesterController.dispose();
    _academicYearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sinh lịch học tự động'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _generatedSchedule.isNotEmpty ? _saveSchedule : null,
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
                    'Sinh lịch học tự động',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tự động tạo lịch học dựa trên phân công giảng dạy',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Configuration Form
            _buildConfigurationForm(),
            const SizedBox(height: 24),

            // Import Data Section
            _buildImportDataSection(),
            const SizedBox(height: 24),

            // Class Assignment Section
            _buildClassAssignmentSection(),
            const SizedBox(height: 24),

            // Generate Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isGenerating ? null : _generateSchedule,
                icon: _isGenerating 
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.auto_awesome),
                label: Text(_isGenerating ? 'Đang sinh lịch...' : 'Sinh lịch học tự động'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Generated Schedule Preview
            if (_generatedSchedule.isNotEmpty) _buildSchedulePreview(),
            
            // Schedule Analysis
            if (_scheduleAnalysis != null) _buildScheduleAnalysis(),
          ],
        ),
      ),
    );
  }

  Widget _buildConfigurationForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Cấu hình học kỳ',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1976D2),
                ),
              ),
              const SizedBox(height: 16),
              
              // Semester Selection
              DropdownButtonFormField<String>(
                value: _selectedSemester,
                decoration: const InputDecoration(
                  labelText: 'Học kỳ',
                  prefixIcon: Icon(Icons.school),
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
              const SizedBox(height: 16),

              // Academic Year
              DropdownButtonFormField<String>(
                value: _selectedAcademicYear,
                decoration: const InputDecoration(
                  labelText: 'Năm học',
                  prefixIcon: Icon(Icons.calendar_today),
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
              const SizedBox(height: 16),

              // Date Range
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context, true),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Ngày bắt đầu',
                          prefixIcon: Icon(Icons.event),
                          border: OutlineInputBorder(),
                        ),
                        child: Text(
                          '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context, false),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Ngày kết thúc',
                          prefixIcon: Icon(Icons.event),
                          border: OutlineInputBorder(),
                        ),
                        child: Text(
                          '${_endDate.day}/${_endDate.month}/${_endDate.year}',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Options
              SwitchListTile(
                title: const Text('Bao gồm cuối tuần'),
                subtitle: const Text('Sinh lịch học cả thứ 7, chủ nhật'),
                value: _includeWeekends,
                onChanged: (value) {
                  setState(() {
                    _includeWeekends = value;
                  });
                },
                activeColor: const Color(0xFF1976D2),
              ),
              SwitchListTile(
                title: const Text('Tự động phân phòng'),
                subtitle: const Text('Hệ thống tự động gán phòng học'),
                value: _autoAssignRooms,
                onChanged: (value) {
                  setState(() {
                    _autoAssignRooms = value;
                  });
                },
                activeColor: const Color(0xFF1976D2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImportDataSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Import dữ liệu phân công',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1976D2),
                  ),
                ),
                const Spacer(),
                if (_importedAssignments.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.withOpacity(0.3)),
                    ),
                    child: Text(
                      '${_importedAssignments.length} lớp đã import',
                      style: const TextStyle(
                        color: Colors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Import button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _importData,
                icon: const Icon(Icons.upload_file),
                label: Text(_importedAssignments.isEmpty ? 'Import từ file Excel/CSV' : 'Import thêm dữ liệu'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Imported data preview
            if (_importedAssignments.isNotEmpty) _buildImportedDataPreview(),
          ],
        ),
      ),
    );
  }

  Widget _buildImportedDataPreview() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Dữ liệu đã import:',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF1976D2),
            ),
          ),
          const SizedBox(height: 8),
          ..._importedAssignments.take(5).map((assignment) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${assignment['class']} - ${assignment['subject']} (${assignment['teacher']})',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          if (_importedAssignments.length > 5)
            TextButton(
              onPressed: _viewAllImportedData,
              child: Text('Xem thêm ${_importedAssignments.length - 5} lớp khác'),
            ),
        ],
      ),
    );
  }

  Widget _buildClassAssignmentSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Phân công giảng dạy',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1976D2),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _addClassAssignment,
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Mock class assignments
            _buildClassAssignmentList(),
          ],
        ),
      ),
    );
  }

  Widget _buildClassAssignmentList() {
    final assignments = [
      {
        'class': 'CNTT01',
        'subject': 'Lập trình Java',
        'teacher': 'Nguyễn Văn A',
        'credits': 3,
        'sessionsPerWeek': 3,
        'duration': '15 tuần',
        'room': 'A101',
      },
      {
        'class': 'CNTT02',
        'subject': 'Cơ sở dữ liệu',
        'teacher': 'Trần Thị B',
        'credits': 3,
        'sessionsPerWeek': 2,
        'duration': '15 tuần',
        'room': 'A102',
      },
      {
        'class': 'CNTT03',
        'subject': 'Mạng máy tính',
        'teacher': 'Lê Văn C',
        'credits': 2,
        'sessionsPerWeek': 2,
        'duration': '15 tuần',
        'room': 'Lab A',
      },
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: assignments.length,
      itemBuilder: (context, index) {
        final assignment = assignments[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF1976D2).withOpacity(0.1),
              child: const Icon(Icons.class_, color: Color(0xFF1976D2)),
            ),
            title: Text('${assignment['class']} - ${assignment['subject']}'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Giảng viên: ${assignment['teacher']}'),
                Text('${assignment['sessionsPerWeek']} buổi/tuần • ${assignment['credits']} tín chỉ'),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _editClassAssignment(assignment),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _deleteClassAssignment(index),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSchedulePreview() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Lịch học đã sinh',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1976D2),
                  ),
                ),
                const Spacer(),
                Text(
                  '${_generatedSchedule.length} buổi học',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Schedule summary
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Lịch học đã được sinh thành công! Bạn có thể xem chi tiết và chỉnh sửa.',
                      style: TextStyle(color: Colors.green),
                    ),
                  ),
                  TextButton(
                    onPressed: _viewDetailedSchedule,
                    child: const Text('Xem chi tiết'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Quick preview
            _buildQuickPreview(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Xem trước lịch học:',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF1976D2),
          ),
        ),
        const SizedBox(height: 8),
        ..._generatedSchedule.take(5).map((schedule) {
          return Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Text(
                  '${schedule['date']}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 8),
                Text('${schedule['time']}'),
                const SizedBox(width: 8),
                Text('${schedule['class']} - ${schedule['subject']}'),
                const SizedBox(width: 8),
                Text('${schedule['teacher']}'),
                const SizedBox(width: 8),
                Text('${schedule['room']}'),
              ],
            ),
          );
        }).toList(),
        if (_generatedSchedule.length > 5)
          TextButton(
            onPressed: _viewDetailedSchedule,
            child: Text('Xem thêm ${_generatedSchedule.length - 5} buổi học khác'),
          ),
      ],
    );
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _endDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2026),
    );
    
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _addClassAssignment() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm phân công giảng dạy'),
        content: const Text('Tính năng thêm phân công giảng dạy đang được phát triển. Vui lòng quay lại sau!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _editClassAssignment(Map<String, dynamic> assignment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Chỉnh sửa ${assignment['class']}'),
        content: const Text('Tính năng chỉnh sửa phân công giảng dạy đang được phát triển. Vui lòng quay lại sau!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _deleteClassAssignment(int index) {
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
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đã xóa phân công giảng dạy')),
              );
            },
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  Future<void> _generateSchedule() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isGenerating = true;
    });

    // Simulate schedule generation process
    await Future.delayed(const Duration(seconds: 3));

    // Generate mock schedule data
    _generatedSchedule = _generateMockSchedule();

    setState(() {
      _isGenerating = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã sinh lịch học thành công!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  List<Map<String, dynamic>> _generateMockSchedule() {
    // Sử dụng dữ liệu đã import hoặc mock data
    List<Map<String, dynamic>> assignments = _importedAssignments.isNotEmpty 
        ? _importedAssignments 
        : _getDefaultAssignments();

    // Sử dụng thuật toán thông minh để sinh lịch
    List<Map<String, dynamic>> schedule = SmartScheduleAlgorithm.generateSchedule(
      assignments: assignments,
      startDate: _startDate,
      endDate: _endDate,
      timeSlots: _timeSlots,
      weekdays: _weekdays,
      rooms: _rooms,
      includeWeekends: _includeWeekends,
      autoAssignRooms: _autoAssignRooms,
    );

    // Tối ưu hóa lịch học
    schedule = SmartScheduleAlgorithm.optimizeSchedule(schedule);

    // Phân tích chất lượng lịch học
    _scheduleAnalysis = SmartScheduleAlgorithm.analyzeScheduleQuality(schedule);

    return schedule;
  }

  List<Map<String, dynamic>> _getDefaultAssignments() {
    return [
      {
        'class': 'CNTT01',
        'subject': 'Lập trình Java',
        'teacher': 'Nguyễn Văn A',
        'room': 'A101',
        'credits': 3,
        'sessionsPerWeek': 3,
      },
      {
        'class': 'CNTT02',
        'subject': 'Cơ sở dữ liệu',
        'teacher': 'Trần Thị B',
        'room': 'A102',
        'credits': 3,
        'sessionsPerWeek': 2,
      },
      {
        'class': 'CNTT03',
        'subject': 'Mạng máy tính',
        'teacher': 'Lê Văn C',
        'room': 'Lab A',
        'credits': 2,
        'sessionsPerWeek': 2,
      },
      {
        'class': 'CNTT04',
        'subject': 'Thực hành Java',
        'teacher': 'Nguyễn Văn A',
        'room': 'Lab B',
        'credits': 2,
        'sessionsPerWeek': 1,
      },
      {
        'class': 'KT01',
        'subject': 'Kỹ thuật phần mềm',
        'teacher': 'Phạm Thị D',
        'room': 'B201',
        'credits': 3,
        'sessionsPerWeek': 2,
      },
    ];
  }

  Future<void> _importData() async {
    final result = await Navigator.push<List<Map<String, dynamic>>>(
      context,
      MaterialPageRoute(
        builder: (context) => const FileImportManager(),
      ),
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        _importedAssignments.addAll(result);
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã import ${result.length} lớp học thành công'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _viewAllImportedData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dữ liệu đã import'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            itemCount: _importedAssignments.length,
            itemBuilder: (context, index) {
              final assignment = _importedAssignments[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF1976D2).withOpacity(0.1),
                  child: const Icon(Icons.class_, color: Color(0xFF1976D2)),
                ),
                title: Text('${assignment['class']} - ${assignment['subject']}'),
                subtitle: Text('${assignment['teacher']} • ${assignment['room']} • ${assignment['credits']} tín chỉ'),
                trailing: Text('${assignment['sessionsPerWeek']} buổi/tuần'),
              );
            },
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

  void _viewDetailedSchedule() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ScheduleDetailView(
          schedule: _generatedSchedule,
          semester: _selectedSemester,
          academicYear: _selectedAcademicYear,
        ),
      ),
    );
  }

  void _saveSchedule() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Lưu lịch học'),
        content: const Text('Bạn có chắc chắn muốn lưu lịch học này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã lưu lịch học thành công!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleAnalysis() {
    final analysis = _scheduleAnalysis!;
    final qualityScore = analysis['qualityScore'] as double;
    
    Color scoreColor;
    String scoreText;
    if (qualityScore >= 80) {
      scoreColor = Colors.green;
      scoreText = 'Xuất sắc';
    } else if (qualityScore >= 60) {
      scoreColor = Colors.orange;
      scoreText = 'Tốt';
    } else {
      scoreColor = Colors.red;
      scoreText = 'Cần cải thiện';
    }

    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Phân tích chất lượng lịch học',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1976D2),
              ),
            ),
            const SizedBox(height: 16),
            
            // Quality Score
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scoreColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: scoreColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.analytics, color: scoreColor, size: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Điểm chất lượng: ${qualityScore.toStringAsFixed(1)}/100',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: scoreColor,
                          ),
                        ),
                        Text(
                          scoreText,
                          style: TextStyle(
                            color: scoreColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Statistics
            Row(
              children: [
                Expanded(
                  child: _buildAnalysisCard(
                    'Tổng buổi học',
                    '${analysis['totalSessions']}',
                    Icons.schedule,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildAnalysisCard(
                    'Xung đột',
                    '${analysis['totalConflicts']}',
                    Icons.warning,
                    Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildAnalysisCard(
                    'Tải TB/GV',
                    '${analysis['averageTeacherWorkload'].toStringAsFixed(1)}',
                    Icons.person,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildAnalysisCard(
                    'Hiệu quả',
                    '${(analysis['totalSessions'] / (analysis['totalConflicts'] + 1)).toStringAsFixed(1)}',
                    Icons.trending_up,
                    Colors.purple,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisCard(String title, String value, IconData icon, Color color) {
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
}

class ScheduleDetailView extends StatelessWidget {
  final List<Map<String, dynamic>> schedule;
  final String semester;
  final String academicYear;

  const ScheduleDetailView({
    super.key,
    required this.schedule,
    required this.semester,
    required this.academicYear,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Lịch học $semester - $academicYear'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _editSchedule(context),
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () => _exportSchedule(context),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: schedule.length,
        itemBuilder: (context, index) {
          final session = schedule[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFF1976D2).withOpacity(0.1),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Color(0xFF1976D2),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text('${session['class']} - ${session['subject']}'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Giảng viên: ${session['teacher']}'),
                  Text('${session['date']} • ${session['time']} • ${session['room']}'),
                ],
              ),
              trailing: PopupMenuButton(
                itemBuilder: (context) => [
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
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete),
                        SizedBox(width: 8),
                        Text('Xóa'),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) => _handleScheduleAction(context, value, session),
              ),
            ),
          );
        },
      ),
    );
  }

  void _handleScheduleAction(BuildContext context, String action, Map<String, dynamic> session) {
    switch (action) {
      case 'edit':
        _editSession(context, session);
        break;
      case 'delete':
        _deleteSession(context, session);
        break;
    }
  }

  void _editSession(BuildContext context, Map<String, dynamic> session) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chỉnh sửa buổi học'),
        content: const Text('Tính năng chỉnh sửa buổi học đang được phát triển. Vui lòng quay lại sau!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _deleteSession(BuildContext context, Map<String, dynamic> session) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa buổi học'),
        content: const Text('Bạn có chắc chắn muốn xóa buổi học này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đã xóa buổi học')),
              );
            },
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  void _editSchedule(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chỉnh sửa lịch học'),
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

  void _exportSchedule(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xuất lịch học'),
        content: const Text('Tính năng xuất lịch học đang được phát triển. Vui lòng quay lại sau!'),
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
