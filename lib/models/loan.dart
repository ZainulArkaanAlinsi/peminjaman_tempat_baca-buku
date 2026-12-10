import 'book.dart';
import 'json_util.dart';

/// Mirrors App\Enums\LoanStatus on the backend.
enum LoanStatus {
  pending('pending'),
  approved('approved'),
  rejected('rejected'),
  borrowed('borrowed'),
  overdue('overdue'),
  returnRequested('return_requested'),
  returned('returned'),
  cancelled('cancelled');

  const LoanStatus(this.value);
  final String value;

  static LoanStatus parse(String? value) => LoanStatus.values.firstWhere(
    (s) => s.value == value,
    orElse: () => LoanStatus.pending,
  );

  /// Counts against the member's loan limit (backend LoanStatus::active()).
  bool get isActive => switch (this) {
    pending || approved || borrowed || overdue || returnRequested => true,
    _ => false,
  };

  bool get isFinished => !isActive;

  /// Indonesian label, used when the API did not send `status_label`.
  String get label => switch (this) {
    pending => 'Menunggu persetujuan',
    approved => 'Siap diambil',
    rejected => 'Ditolak',
    borrowed => 'Dipinjam',
    overdue => 'Terlambat',
    returnRequested => 'Menunggu pengembalian',
    returned => 'Dikembalikan',
    cancelled => 'Dibatalkan',
  };
}

class Loan {
  const Loan({
    required this.id,
    required this.status,
    required this.statusLabel,
    this.book,
    this.copyCode,
    this.requestedAt,
    this.approvedAt,
    this.borrowedAt,
    this.dueAt,
    this.returnRequestedAt,
    this.returnedAt,
    this.cancelledAt,
    this.isLate = false,
    this.rejectionReason,
    this.memberNote,
    this.canCancel = false,
    this.canRequestReturn = false,
  });

  final int id;
  final LoanStatus status;
  final String statusLabel;
  final Book? book;
  final String? copyCode;
  final DateTime? requestedAt;
  final DateTime? approvedAt;
  final DateTime? borrowedAt;
  final DateTime? dueAt;
  final DateTime? returnRequestedAt;
  final DateTime? returnedAt;
  final DateTime? cancelledAt;
  final bool isLate;
  final String? rejectionReason;
  final String? memberNote;
  final bool canCancel;
  final bool canRequestReturn;

  factory Loan.fromJson(Map<String, dynamic> json) {
    final status = LoanStatus.parse(json['status'] as String?);
    return Loan(
      id: asInt(json['id']) ?? 0,
      status: status,
      statusLabel: (json['status_label'] as String?) ?? status.label,
      book: json['book'] is Map<String, dynamic>
          ? Book.fromJson(unwrap(json['book']))
          : null,
      copyCode: json['copy_code'] as String?,
      requestedAt: asDate(json['requested_at']),
      approvedAt: asDate(json['approved_at']),
      borrowedAt: asDate(json['borrowed_at']),
      dueAt: asDate(json['due_at']),
      returnRequestedAt: asDate(json['return_requested_at']),
      returnedAt: asDate(json['returned_at']),
      cancelledAt: asDate(json['cancelled_at']),
      isLate: json['is_late'] == true,
      rejectionReason: json['rejection_reason'] as String?,
      memberNote: json['member_note'] as String?,
      canCancel: json['can_cancel'] == true,
      canRequestReturn: json['can_request_return'] == true,
    );
  }
}
