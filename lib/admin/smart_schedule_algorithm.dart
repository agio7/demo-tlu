import 'package:flutter/material.dart';

class SmartScheduleAlgorithm {
  // Thuật toán sinh lịch học thông minh
  static List<Map<String, dynamic>> generateSchedule({
    required List<Map<String, dynamic>> assignments,
    required DateTime startDate,
    required DateTime endDate,
    required List<String> timeSlots,
    required List<String> weekdays,
    required List<String> rooms,
    required bool includeWeekends,
    required bool autoAssignRooms,
  }) {
    List<Map<String, dynamic>> schedule = [];
    
    // Sắp xếp assignments theo độ ưu tiên
    assignments.sort((a, b) {
      // Ưu tiên lớp có nhiều buổi/tuần hơn
      int sessionsCompare = (b['sessionsPerWeek'] as int).compareTo(a['sessionsPerWeek'] as int);
      if (sessionsCompare != 0) return sessionsCompare;
      
      // Ưu tiên lớp có nhiều tín chỉ hơn
      return (b['credits'] as int).compareTo(a['credits'] as int);
    });

    // Tạo ma trận conflict để tránh xung đột
    Map<String, Set<String>> conflicts = {};
    
    // Tạo lịch học
    DateTime currentDate = startDate;
    int weekNumber = 1;
    
    while (currentDate.isBefore(endDate)) {
      // Bỏ qua cuối tuần nếu không bao gồm
      if (!includeWeekends && (currentDate.weekday == 6 || currentDate.weekday == 7)) {
        currentDate = currentDate.add(const Duration(days: 1));
        continue;
      }

      // Tạo lịch cho từng ngày trong tuần
      for (int dayIndex = 0; dayIndex < weekdays.length; dayIndex++) {
        String weekday = weekdays[dayIndex];
        
        // Tìm ngày tương ứng với thứ trong tuần
        DateTime targetDate = _findDateForWeekday(currentDate, dayIndex + 1);
        if (targetDate.isAfter(endDate)) break;

        // Sinh lịch cho ngày này
        List<Map<String, dynamic>> daySchedule = _generateDaySchedule(
          assignments: assignments,
          date: targetDate,
          weekday: weekday,
          timeSlots: timeSlots,
          rooms: rooms,
          conflicts: conflicts,
          autoAssignRooms: autoAssignRooms,
          weekNumber: weekNumber,
        );

        schedule.addAll(daySchedule);
      }

      currentDate = currentDate.add(const Duration(days: 7));
      weekNumber++;
      
      // Giới hạn để tránh vòng lặp vô hạn
      if (weekNumber > 20) break;
    }

    return schedule;
  }

  static DateTime _findDateForWeekday(DateTime startDate, int targetWeekday) {
    int daysToAdd = (targetWeekday - startDate.weekday) % 7;
    if (daysToAdd < 0) daysToAdd += 7;
    return startDate.add(Duration(days: daysToAdd));
  }

  static List<Map<String, dynamic>> _generateDaySchedule({
    required List<Map<String, dynamic>> assignments,
    required DateTime date,
    required String weekday,
    required List<String> timeSlots,
    required List<String> rooms,
    required Map<String, Set<String>> conflicts,
    required bool autoAssignRooms,
    required int weekNumber,
  }) {
    List<Map<String, dynamic>> daySchedule = [];
    Set<String> usedTimeSlots = {};
    Set<String> usedRooms = {};
    Set<String> usedTeachers = {};

    for (var assignment in assignments) {
      int sessionsPerWeek = assignment['sessionsPerWeek'] as int;
      
      // Tính toán xem lớp này có cần học trong tuần này không
      if (!_shouldHaveSessionThisWeek(assignment, weekNumber, sessionsPerWeek)) {
        continue;
      }

      // Tìm time slot phù hợp
      String? selectedTimeSlot = _findAvailableTimeSlot(
        assignment,
        timeSlots,
        usedTimeSlots,
        conflicts,
        weekday,
      );

      if (selectedTimeSlot == null) continue;

      // Tìm phòng học phù hợp
      String selectedRoom = autoAssignRooms
          ? _findAvailableRoom(assignment, rooms, usedRooms, conflicts, selectedTimeSlot)
          : assignment['room'] as String;

      if (selectedRoom.isEmpty) continue;

      // Kiểm tra xung đột giảng viên
      if (usedTeachers.contains(assignment['teacher'])) continue;

      // Tạo buổi học
      Map<String, dynamic> session = {
        'date': '${date.day}/${date.month}/${date.year}',
        'time': selectedTimeSlot,
        'class': assignment['class'],
        'subject': assignment['subject'],
        'teacher': assignment['teacher'],
        'room': selectedRoom,
        'weekday': weekday,
        'weekNumber': weekNumber,
        'sessionNumber': _getSessionNumber(assignment, weekNumber),
        'credits': assignment['credits'],
        'duration': '2 giờ',
        'status': 'scheduled',
      };

      daySchedule.add(session);

      // Cập nhật trạng thái đã sử dụng
      usedTimeSlots.add(selectedTimeSlot);
      usedRooms.add(selectedRoom);
      usedTeachers.add(assignment['teacher']);

      // Cập nhật conflicts
      _updateConflicts(conflicts, assignment, selectedTimeSlot, selectedRoom);
    }

    return daySchedule;
  }

  static bool _shouldHaveSessionThisWeek(Map<String, dynamic> assignment, int weekNumber, int sessionsPerWeek) {
    // Thuật toán phân bổ đều các buổi học trong tuần
    int classId = assignment['class'].hashCode;
    int baseWeek = (classId % 3) + 1; // Phân bổ theo 3 nhóm
    
    switch (sessionsPerWeek) {
      case 1:
        return weekNumber % 2 == baseWeek % 2; // Cách tuần
      case 2:
        return weekNumber % 2 == baseWeek % 2; // Cách tuần
      case 3:
        return true; // Mỗi tuần
      default:
        return weekNumber % 2 == baseWeek % 2;
    }
  }

  static String? _findAvailableTimeSlot(
    Map<String, dynamic> assignment,
    List<String> timeSlots,
    Set<String> usedTimeSlots,
    Map<String, Set<String>> conflicts,
    String weekday,
  ) {
    // Ưu tiên time slot phù hợp với loại môn học
    List<String> preferredSlots = _getPreferredTimeSlots(assignment);
    
    for (String slot in preferredSlots) {
      if (!usedTimeSlots.contains(slot) && !_hasConflict(conflicts, assignment, slot)) {
        return slot;
      }
    }

    // Nếu không có slot ưu tiên, tìm slot bất kỳ
    for (String slot in timeSlots) {
      if (!usedTimeSlots.contains(slot) && !_hasConflict(conflicts, assignment, slot)) {
        return slot;
      }
    }

    return null;
  }

  static List<String> _getPreferredTimeSlots(Map<String, dynamic> assignment) {
    String subject = assignment['subject'].toString().toLowerCase();
    
    if (subject.contains('thực hành') || subject.contains('lab')) {
      return ['14:00-16:00', '16:30-18:30']; // Ưu tiên chiều cho thực hành
    } else if (subject.contains('lý thuyết')) {
      return ['08:00-10:00', '10:30-12:30']; // Ưu tiên sáng cho lý thuyết
    } else {
      return ['08:00-10:00', '10:30-12:30', '14:00-16:00', '16:30-18:30'];
    }
  }

  static String _findAvailableRoom(
    Map<String, dynamic> assignment,
    List<String> rooms,
    Set<String> usedRooms,
    Map<String, Set<String>> conflicts,
    String timeSlot,
  ) {
    String preferredRoom = assignment['room'] as String;
    
    // Ưu tiên phòng được chỉ định
    if (!usedRooms.contains(preferredRoom) && !_hasRoomConflict(conflicts, preferredRoom, timeSlot)) {
      return preferredRoom;
    }

    // Tìm phòng phù hợp với loại môn học
    List<String> suitableRooms = _getSuitableRooms(assignment, rooms);
    
    for (String room in suitableRooms) {
      if (!usedRooms.contains(room) && !_hasRoomConflict(conflicts, room, timeSlot)) {
        return room;
      }
    }

    return '';
  }

  static List<String> _getSuitableRooms(Map<String, dynamic> assignment, List<String> rooms) {
    String subject = assignment['subject'].toString().toLowerCase();
    
    if (subject.contains('thực hành') || subject.contains('lab')) {
      return rooms.where((room) => room.toLowerCase().contains('lab')).toList();
    } else {
      return rooms.where((room) => !room.toLowerCase().contains('lab')).toList();
    }
  }

  static bool _hasConflict(Map<String, Set<String>> conflicts, Map<String, dynamic> assignment, String timeSlot) {
    String key = '${assignment['teacher']}_$timeSlot';
    return conflicts[key]?.contains(assignment['class']) ?? false;
  }

  static bool _hasRoomConflict(Map<String, Set<String>> conflicts, String room, String timeSlot) {
    String key = '${room}_$timeSlot';
    return conflicts[key]?.isNotEmpty ?? false;
  }

  static void _updateConflicts(Map<String, Set<String>> conflicts, Map<String, dynamic> assignment, String timeSlot, String room) {
    // Cập nhật conflict cho giảng viên
    String teacherKey = '${assignment['teacher']}_$timeSlot';
    conflicts[teacherKey] ??= <String>{};
    conflicts[teacherKey]!.add(assignment['class']);

    // Cập nhật conflict cho phòng học
    String roomKey = '${room}_$timeSlot';
    conflicts[roomKey] ??= <String>{};
    conflicts[roomKey]!.add(assignment['class']);
  }

  static int _getSessionNumber(Map<String, dynamic> assignment, int weekNumber) {
    int sessionsPerWeek = assignment['sessionsPerWeek'] as int;
    return ((weekNumber - 1) * sessionsPerWeek) + 1;
  }

  // Thuật toán tối ưu hóa lịch học
  static List<Map<String, dynamic>> optimizeSchedule(List<Map<String, dynamic>> schedule) {
    // Sắp xếp theo ngày và giờ
    schedule.sort((a, b) {
      int dateCompare = a['date'].compareTo(b['date']);
      if (dateCompare != 0) return dateCompare;
      return a['time'].compareTo(b['time']);
    });

    // Tối ưu hóa phân bổ phòng học
    _optimizeRoomAssignment(schedule);

    // Tối ưu hóa phân bổ thời gian
    _optimizeTimeAssignment(schedule);

    return schedule;
  }

  static void _optimizeRoomAssignment(List<Map<String, dynamic>> schedule) {
    // Nhóm các buổi học theo ngày và giờ
    Map<String, List<Map<String, dynamic>>> groupedSessions = {};
    
    for (var session in schedule) {
      String key = '${session['date']}_${session['time']}';
      groupedSessions[key] ??= [];
      groupedSessions[key]!.add(session);
    }

    // Tối ưu hóa phòng học cho từng nhóm
    for (var group in groupedSessions.values) {
      if (group.length > 1) {
        _optimizeRoomForGroup(group);
      }
    }
  }

  static void _optimizeRoomForGroup(List<Map<String, dynamic>> group) {
    // Sắp xếp theo độ ưu tiên phòng học
    group.sort((a, b) {
      String roomA = a['room'] as String;
      String roomB = b['room'] as String;
      
      // Ưu tiên phòng Lab cho thực hành
      bool isLabA = roomA.toLowerCase().contains('lab');
      bool isLabB = roomB.toLowerCase().contains('lab');
      
      String subjectA = a['subject'].toString().toLowerCase();
      String subjectB = b['subject'].toString().toLowerCase();
      
      bool needsLabA = subjectA.contains('thực hành') || subjectA.contains('lab');
      bool needsLabB = subjectB.contains('thực hành') || subjectB.contains('lab');
      
      if (needsLabA && isLabA && !needsLabB) return -1;
      if (needsLabB && isLabB && !needsLabA) return 1;
      
      return 0;
    });
  }

  static void _optimizeTimeAssignment(List<Map<String, dynamic>> schedule) {
    // Tối ưu hóa thời gian học để giảm thiểu khoảng cách
    Map<String, List<Map<String, dynamic>>> teacherSessions = {};
    
    for (var session in schedule) {
      String teacher = session['teacher'] as String;
      teacherSessions[teacher] ??= [];
      teacherSessions[teacher]!.add(session);
    }

    // Sắp xếp các buổi học của từng giảng viên
    for (var sessions in teacherSessions.values) {
      sessions.sort((a, b) {
        int dateCompare = a['date'].compareTo(b['date']);
        if (dateCompare != 0) return dateCompare;
        return a['time'].compareTo(b['time']);
      });
    }
  }

  // Phân tích và đánh giá chất lượng lịch học
  static Map<String, dynamic> analyzeScheduleQuality(List<Map<String, dynamic>> schedule) {
    Map<String, int> conflicts = _countConflicts(schedule);
    Map<String, int> teacherWorkload = _calculateTeacherWorkload(schedule);
    Map<String, int> roomUtilization = _calculateRoomUtilization(schedule);
    
    int totalConflicts = conflicts.values.fold(0, (sum, count) => sum + count);
    double averageWorkload = teacherWorkload.values.isEmpty 
        ? 0 
        : teacherWorkload.values.reduce((a, b) => a + b) / teacherWorkload.length;
    
    return {
      'totalSessions': schedule.length,
      'totalConflicts': totalConflicts,
      'averageTeacherWorkload': averageWorkload,
      'conflictDetails': conflicts,
      'teacherWorkload': teacherWorkload,
      'roomUtilization': roomUtilization,
      'qualityScore': _calculateQualityScore(totalConflicts, averageWorkload, schedule.length),
    };
  }

  static Map<String, int> _countConflicts(List<Map<String, dynamic>> schedule) {
    Map<String, int> conflicts = {};
    
    for (int i = 0; i < schedule.length; i++) {
      for (int j = i + 1; j < schedule.length; j++) {
        var session1 = schedule[i];
        var session2 = schedule[j];
        
        // Kiểm tra xung đột giảng viên
        if (session1['teacher'] == session2['teacher'] && 
            session1['date'] == session2['date'] && 
            session1['time'] == session2['time']) {
          conflicts['teacher_conflict'] = (conflicts['teacher_conflict'] ?? 0) + 1;
        }
        
        // Kiểm tra xung đột phòng học
        if (session1['room'] == session2['room'] && 
            session1['date'] == session2['date'] && 
            session1['time'] == session2['time']) {
          conflicts['room_conflict'] = (conflicts['room_conflict'] ?? 0) + 1;
        }
      }
    }
    
    return conflicts;
  }

  static Map<String, int> _calculateTeacherWorkload(List<Map<String, dynamic>> schedule) {
    Map<String, int> workload = {};
    
    for (var session in schedule) {
      String teacher = session['teacher'] as String;
      workload[teacher] = (workload[teacher] ?? 0) + 1;
    }
    
    return workload;
  }

  static Map<String, int> _calculateRoomUtilization(List<Map<String, dynamic>> schedule) {
    Map<String, int> utilization = {};
    
    for (var session in schedule) {
      String room = session['room'] as String;
      utilization[room] = (utilization[room] ?? 0) + 1;
    }
    
    return utilization;
  }

  static double _calculateQualityScore(int conflicts, double averageWorkload, int totalSessions) {
    if (totalSessions == 0) return 0;
    
    double conflictPenalty = conflicts / totalSessions * 100;
    double workloadScore = averageWorkload > 20 ? 50 : 100; // Giảng viên không nên dạy quá 20 buổi
    
    return (100 - conflictPenalty) * workloadScore / 100;
  }
}
