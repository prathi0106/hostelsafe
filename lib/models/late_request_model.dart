/// Arrival lifecycle of a late return request.
enum RequestStatus { pending, safe }

/// Represents a student's late return notice submitted to the warden.
class LateRequest {
  const LateRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.roomNumber,
    required this.hostelBlock,
    required this.reason,
    required this.expectedArrivalTime,
    required this.submittedAt,
    required this.status,
    this.arrivedAt,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String roomNumber;
  final String hostelBlock;
  final String reason;
  final String expectedArrivalTime;
  final DateTime submittedAt;
  final RequestStatus status;
  final DateTime? arrivedAt;

  bool get isPending => status == RequestStatus.pending;
  bool get isSafe => status == RequestStatus.safe;

  LateRequest copyWith({
    RequestStatus? status,
    DateTime? arrivedAt,
  }) {
    return LateRequest(
      id: id,
      studentId: studentId,
      studentName: studentName,
      roomNumber: roomNumber,
      hostelBlock: hostelBlock,
      reason: reason,
      expectedArrivalTime: expectedArrivalTime,
      submittedAt: submittedAt,
      status: status ?? this.status,
      arrivedAt: arrivedAt ?? this.arrivedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'roomNumber': roomNumber,
      'hostelBlock': hostelBlock,
      'reason': reason,
      'expectedArrivalTime': expectedArrivalTime,
      'submittedAt': submittedAt.toIso8601String(),
      'status': status.name,
      'arrivedAt': arrivedAt?.toIso8601String(),
    };
  }

  factory LateRequest.fromJson(Map<String, dynamic> json) {
    final arrivedAtRaw = json['arrivedAt'] as String?;
    return LateRequest(
      id: json['id'] as String,
      studentId: json['studentId'] as String,
      studentName: json['studentName'] as String,
      roomNumber: json['roomNumber'] as String,
      hostelBlock: json['hostelBlock'] as String,
      reason: json['reason'] as String,
      expectedArrivalTime: json['expectedArrivalTime'] as String,
      submittedAt: DateTime.parse(json['submittedAt'] as String),
      status: json['status'] == RequestStatus.safe.name
          ? RequestStatus.safe
          : RequestStatus.pending,
      arrivedAt: arrivedAtRaw == null ? null : DateTime.parse(arrivedAtRaw),
    );
  }
}
