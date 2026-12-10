import 'package:buku_siap_pinjam/models/app_notification.dart';
import 'package:buku_siap_pinjam/models/book.dart';
import 'package:buku_siap_pinjam/models/loan.dart';
import 'package:buku_siap_pinjam/models/paged.dart';
import 'package:buku_siap_pinjam/models/review.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Book.fromJson', () {
    test('parses the full API shape', () {
      final book = Book.fromJson({
        'id': 7,
        'slug': 'bumi',
        'title': 'Bumi',
        'author': 'Tere Liye, Penulis Dua',
        'publisher': 'Gramedia',
        'isbn': '9786020332956',
        'published_year': 2014,
        'pages': 440,
        'description': 'Fantasi.',
        'cover_url': 'http://x/cover.jpg',
        'categories': [
          {'name': 'Fantasi', 'slug': 'fantasi'},
          {'name': 'Fiksi', 'slug': 'fiksi'},
        ],
        'copies_total': 3,
        'copies_available': 2,
        'is_available': true,
        'rating': 4.5,
        'rating_count': 12,
        'has_digital': true,
        'is_favorite': true,
      });
      expect(book.id, 7);
      expect(book.slug, 'bumi');
      expect(book.author, 'Tere Liye, Penulis Dua');
      expect(book.category, 'Fantasi');
      expect(book.categories, ['Fantasi', 'Fiksi']);
      expect(book.copiesAvailable, 2);
      expect(book.stockLabel, '2 dari 3 eksemplar tersedia');
      expect(book.isAvailable, isTrue);
      expect(book.rating, 4.5);
      expect(book.ratingCount, 12);
      expect(book.hasDigital, isTrue);
      expect(book.isFavorite, isTrue);
      expect(book.publishedYear, 2014);
      expect(book.pages, 440);
    });

    test('tolerates missing optional fields and joins authors list', () {
      final book = Book.fromJson({
        'id': 1,
        'slug': 's',
        'title': 'T',
        'authors': [
          {'name': 'A', 'slug': 'a'},
          {'name': 'B', 'slug': 'b'},
        ],
        'rating': null,
        'has_digital': null,
        'copies_available': 0,
        'copies_total': 2,
      });
      expect(book.author, 'A, B');
      expect(book.rating, isNull);
      expect(book.hasDigital, isFalse);
      expect(book.isFavorite, isFalse);
      expect(book.isAvailable, isFalse);
      expect(book.coverUrl, '');
      expect(book.category, '');
    });

    test('stockLabel is null when stock is unknown', () {
      expect(
        Book.fromJson({'id': 1, 'slug': 's', 'title': 'T'}).stockLabel,
        isNull,
      );
    });
  });

  group('LoanStatus', () {
    test('parses every backend value', () {
      const values = {
        'pending': LoanStatus.pending,
        'approved': LoanStatus.approved,
        'rejected': LoanStatus.rejected,
        'borrowed': LoanStatus.borrowed,
        'overdue': LoanStatus.overdue,
        'return_requested': LoanStatus.returnRequested,
        'returned': LoanStatus.returned,
        'cancelled': LoanStatus.cancelled,
      };
      expect(values.length, LoanStatus.values.length);
      values.forEach((raw, status) {
        expect(LoanStatus.parse(raw), status);
        expect(status.value, raw);
      });
    });

    test('isActive mirrors LoanStatus::active() on the backend', () {
      const active = {
        LoanStatus.pending,
        LoanStatus.approved,
        LoanStatus.borrowed,
        LoanStatus.overdue,
        LoanStatus.returnRequested,
      };
      for (final s in LoanStatus.values) {
        expect(s.isActive, active.contains(s), reason: s.value);
        expect(s.isFinished, !active.contains(s), reason: s.value);
      }
    });

    test('labels are Indonesian and unknown values fall back to pending', () {
      expect(LoanStatus.approved.label, 'Siap diambil');
      expect(LoanStatus.overdue.label, 'Terlambat');
      expect(LoanStatus.parse('nonsense'), LoanStatus.pending);
      expect(LoanStatus.parse(null), LoanStatus.pending);
    });
  });

  group('Loan.fromJson', () {
    for (final status in LoanStatus.values) {
      test('parses status ${status.value}', () {
        final loan = Loan.fromJson({
          'id': 5,
          'status': status.value,
          'status_label': 'Label ${status.value}',
          'book': {'id': 2, 'slug': 'b', 'title': 'B', 'author': 'X'},
          'copy_code': 'B-001',
          'requested_at': '2026-12-01T08:00:00+00:00',
          'due_at': '2026-12-15T23:59:59+00:00',
          'is_late': status == LoanStatus.overdue,
          'rejection_reason': status == LoanStatus.rejected ? 'Penuh' : null,
          'can_cancel': status == LoanStatus.pending,
          'can_request_return': status == LoanStatus.borrowed,
        });
        expect(loan.id, 5);
        expect(loan.status, status);
        expect(loan.statusLabel, 'Label ${status.value}');
        expect(loan.book?.title, 'B');
        expect(loan.copyCode, 'B-001');
        expect(loan.requestedAt, isNotNull);
        expect(loan.dueAt, isNotNull);
        expect(loan.isLate, status == LoanStatus.overdue);
        expect(loan.canCancel, status == LoanStatus.pending);
        expect(loan.canRequestReturn, status == LoanStatus.borrowed);
        expect(loan.returnedAt, isNull);
      });
    }

    test('falls back to the local label when status_label is absent', () {
      final loan = Loan.fromJson({'id': 1, 'status': 'borrowed'});
      expect(loan.statusLabel, 'Dipinjam');
      expect(loan.book, isNull);
    });
  });

  group('Paged / Review / AppNotification', () {
    test('Paged reads Laravel meta', () {
      final page = Paged.fromJson({
        'data': [
          {'id': 1, 'slug': 'a', 'title': 'A'},
        ],
        'meta': {'current_page': 1, 'last_page': 3, 'total': 50},
      }, Book.fromJson);
      expect(page.items, hasLength(1));
      expect(page.hasMore, isTrue);
      expect(page.total, 50);
    });

    test('Paged without meta is a single page', () {
      final page = Paged.fromJson({'data': <dynamic>[]}, Book.fromJson);
      expect(page.hasMore, isFalse);
      expect(page.items, isEmpty);
    });

    test('notification list exposes meta.unread', () {
      final page = Paged.fromJson({
        'data': [
          {
            'id': 'abc',
            'title': 'Disetujui',
            'body': 'Ambil bukumu',
            'read': false,
            'loan_id': 4,
            'book_slug': 'bumi',
            'created_at': '2026-12-01T08:00:00+00:00',
          },
        ],
        'meta': {'current_page': 1, 'last_page': 1, 'unread': 3},
      }, AppNotification.fromJson);
      expect(page.unread, 3);
      final n = page.items.single;
      expect(n.read, isFalse);
      expect(n.loanId, 4);
      expect(n.asRead().read, isTrue);
    });

    test('Review parses author and ownership', () {
      final r = Review.fromJson({
        'id': 2,
        'rating': 5,
        'body': 'Bagus',
        'author': 'Sari',
        'is_mine': true,
      });
      expect(r.rating, 5);
      expect(r.isMine, isTrue);
      expect(r.copyWith(isMine: false).isMine, isFalse);
    });
  });
}
