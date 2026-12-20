import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/late_request_model.dart';
import '../models/user_model.dart';

/// Central application state for authentication and late-return requests.
///
/// Persists registered users, active login session, and late-return requests
/// locally using [SharedPreferences] (which maps to browser localStorage on Web
/// and native preferences on Android).
class HostelSafeStore extends ChangeNotifier {
  HostelSafeStore({this.enablePersistence = true}) {
    _seedInitialData();
  }

  static const _usersKey = 'hostelsafe_users_v1';
  static const _requestsKey = 'hostelsafe_requests_v1';
  static const _currentUserKey = 'hostelsafe_current_user_v1';

  final bool enablePersistence;
  final List<AppUser> _users = [];
  final List<LateRequest> _requests = [];
  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  List<LateRequest> get allRequests => List.unmodifiable(_requests);

  List<LateRequest> get pendingRequests =>
      _requests.where((r) => r.isPending).toList(growable: false);

  List<LateRequest> get completedRequests =>
      _requests.where((r) => r.isSafe).toList(growable: false);

  List<LateRequest> requestsForStudent(String studentId) {
    return _requests
        .where((r) => r.studentId == studentId)
        .toList(growable: false);
  }

  /// Loads persisted data from [SharedPreferences] if available.
  Future<void> init() async {
    if (!enablePersistence) return;
    try {
      final prefs = await SharedPreferences.getInstance();

      final usersJson = prefs.getString(_usersKey);
      if (usersJson != null) {
        final decoded = jsonDecode(usersJson) as List<dynamic>;
        _users
          ..clear()
          ..addAll(
            decoded.map(
              (item) => AppUser.fromJson(item as Map<String, dynamic>),
            ),
          );
      }

      final requestsJson = prefs.getString(_requestsKey);
      if (requestsJson != null) {
        final decoded = jsonDecode(requestsJson) as List<dynamic>;
        _requests
          ..clear()
          ..addAll(
            decoded.map(
              (item) => LateRequest.fromJson(item as Map<String, dynamic>),
            ),
          );
      }

      final savedUserId = prefs.getString(_currentUserKey);
      if (savedUserId != null) {
        for (final user in _users) {
          if (user.id == savedUserId) {
            _currentUser = user;
            break;
          }
        }
      }

      notifyListeners();
    } catch (_) {
      // Keep seeded in-memory data if storage cannot be read.
    }
  }

  Future<void> _saveToStorage() async {
    if (!enablePersistence) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _usersKey,
        jsonEncode(_users.map((u) => u.toJson()).toList()),
      );
      await prefs.setString(
        _requestsKey,
        jsonEncode(_requests.map((r) => r.toJson()).toList()),
      );
      if (_currentUser != null) {
        await prefs.setString(_currentUserKey, _currentUser!.id);
      } else {
        await prefs.remove(_currentUserKey);
      }
    } catch (_) {
      // Ignore persistence errors in restricted test environments.
    }
  }

  /// Signs in an existing Student or Warden. Returns an error message on failure,
  /// or `null` when sign-in succeeds.
  String? login({
    required String email,
    required String password,
    required UserRole role,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    for (final user in _users) {
      if (user.email.toLowerCase() == normalizedEmail &&
          user.role == role &&
          user.password == password) {
        _currentUser = user;
        notifyListeners();
        _saveToStorage();
        return null;
      }
    }
    return role == UserRole.student
        ? 'Invalid student email or password.'
        : 'Invalid warden email or password.';
  }

  /// Registers a new Student account and signs them in immediately.
  /// Returns an error message if the email is already registered.
  String? registerStudent({
    required String name,
    required String email,
    required String password,
    required String roomNumber,
    required String hostelBlock,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final alreadyExists = _users.any(
      (u) => u.email.toLowerCase() == normalizedEmail,
    );
    if (alreadyExists) {
      return 'An account with this email already exists.';
    }

    final newUser = AppUser(
      id: 'stu_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      password: password,
      role: UserRole.student,
      roomNumber: roomNumber.trim(),
      hostelBlock: hostelBlock.trim(),
    );

    _users.add(newUser);
    _currentUser = newUser;
    notifyListeners();
    _saveToStorage();
    return null;
  }

  /// Signs out the current user.
  void logout() {
    _currentUser = null;
    notifyListeners();
    _saveToStorage();
  }

  /// Submits a new late-return request for the currently signed-in student.
  void submitLateRequest({
    required String reason,
    required String expectedArrivalTime,
  }) {
    final student = _currentUser;
    if (student == null || student.isWarden) return;

    final request = LateRequest(
      id: 'req_${DateTime.now().microsecondsSinceEpoch}',
      studentId: student.id,
      studentName: student.name,
      roomNumber: student.roomNumber,
      hostelBlock: student.hostelBlock,
      reason: reason.trim(),
      expectedArrivalTime: expectedArrivalTime.trim(),
      submittedAt: DateTime.now(),
      status: RequestStatus.pending,
    );

    _requests.insert(0, request);
    notifyListeners();
    _saveToStorage();
  }

  /// Marks a pending late-return request as safe (completed).
  void markAsSafe(String requestId) {
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index == -1) return;

    _requests[index] = _requests[index].copyWith(
      status: RequestStatus.safe,
      arrivedAt: DateTime.now(),
    );
    notifyListeners();
    _saveToStorage();
  }

  void _seedInitialData() {
    _users.addAll([
      const AppUser(
        id: 'stu_1',
        name: 'Aarav Sharma',
        email: 'student@hostelsafe.edu',
        password: 'password123',
        role: UserRole.student,
        roomNumber: '204',
        hostelBlock: 'Block A',
      ),
      const AppUser(
        id: 'stu_2',
        name: 'Priya Nair',
        email: 'priya@hostelsafe.edu',
        password: 'password123',
        role: UserRole.student,
        roomNumber: '112',
        hostelBlock: 'Block B',
      ),
      const AppUser(
        id: 'war_1',
        name: 'Warden Verma',
        email: 'warden@hostelsafe.edu',
        password: 'warden123',
        role: UserRole.warden,
      ),
    ]);

    final now = DateTime.now();
    _requests.addAll([
      LateRequest(
        id: 'req_1',
        studentId: 'stu_1',
        studentName: 'Aarav Sharma',
        roomNumber: '204',
        hostelBlock: 'Block A',
        reason: 'Evening robotics lab project testing',
        expectedArrivalTime: '11:15 PM',
        submittedAt: now.subtract(const Duration(minutes: 35)),
        status: RequestStatus.pending,
      ),
      LateRequest(
        id: 'req_2',
        studentId: 'stu_2',
        studentName: 'Priya Nair',
        roomNumber: '112',
        hostelBlock: 'Block B',
        reason: 'Central library exam preparation',
        expectedArrivalTime: '10:45 PM',
        submittedAt: now.subtract(const Duration(hours: 1, minutes: 20)),
        status: RequestStatus.pending,
      ),
      LateRequest(
        id: 'req_3',
        studentId: 'stu_1',
        studentName: 'Aarav Sharma',
        roomNumber: '204',
        hostelBlock: 'Block A',
        reason: 'Inter-college hackathon wrap-up',
        expectedArrivalTime: '11:00 PM',
        submittedAt: now.subtract(const Duration(days: 1, hours: 2)),
        status: RequestStatus.safe,
        arrivedAt: now.subtract(const Duration(days: 1, hours: 1, minutes: 10)),
      ),
    ]);
  }
}

/// InheritedNotifier wrapper so widgets can listen to [HostelSafeStore].
class HostelSafeScope extends InheritedNotifier<HostelSafeStore> {
  const HostelSafeScope({
    super.key,
    required HostelSafeStore store,
    required super.child,
  }) : super(notifier: store);

  static HostelSafeStore of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<HostelSafeScope>();
    assert(scope != null, 'No HostelSafeScope found in widget tree.');
    return scope!.notifier!;
  }
}
