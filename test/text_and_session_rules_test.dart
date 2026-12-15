import 'package:captain_link/models/link.dart';
import 'package:captain_link/models/text_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:captain_link/models/invite.dart';

void main() {
  group('titleCase', () {
    test('capitalises each word', () {
      expect(titleCase('upward facing dog'), 'Upward Facing Dog');
      expect(titleCase('sara'), 'Sara');
    });
    test('keeps the rest of each word and trims', () {
      expect(titleCase('  McGill curl-up '), 'McGill Curl-Up');
      expect(titleCase('push (heavy)'), 'Push (Heavy)');
    });
    test('leaves Arabic and numbers alone', () {
      expect(titleCase('يوم الصدر'), 'يوم الصدر');
      expect(titleCase('3/4 sit-up'), '3/4 Sit-Up');
    });
  });

  group('upcomingSession', () {
    final now = DateTime(2026, 12, 13, 15);
    Link link(DateTime? at, {bool dayOnly = false}) => Link(
      id: 'c_k',
      inviteId: 'i',
      coachId: 'c',
      clientId: 'k',
      type: LinkType.inGym,
      status: LinkStatus.active,
      weeklyTarget: 3,
      weekStart: DateTime.saturday,
      nextSessionAt: at,
      nextSessionDayOnly: dayOnly,
    );

    test('a future time is the next session', () {
      final at = DateTime(2026, 12, 14, 18);
      expect(link(at).upcomingSession(now), at);
    });
    test('a past time is not "next" any more', () {
      expect(link(DateTime(2026, 12, 10, 18)).upcomingSession(now), isNull);
    });
    test('no time set', () {
      expect(link(null).upcomingSession(now), isNull);
    });
    // Day without a time (decided Dec 15): "next" for that whole day.
    test('a day only stays next all of that day', () {
      final today = DateTime(2026, 12, 13); // midnight, now is 3 PM
      expect(link(today, dayOnly: true).upcomingSession(now), today);
      expect(link(today).upcomingSession(now), isNull);
    });
    test('a day only is gone the next day', () {
      final yesterday = DateTime(2026, 12, 12);
      expect(link(yesterday, dayOnly: true).upcomingSession(now), isNull);
    });
  });

  test('search matches Arabic typed with other letter forms', () {
    expect(searchKey('إطالة الظهر'), searchKey('اطاله الظهر'));
    expect(searchKey('ضَغْط'), searchKey('ضغط'));
    expect(searchKey('مستشفى'), searchKey('مستشفي'));
    expect(searchKey('Bench Press').contains(searchKey('bench')), isTrue);
  });

  test('invite codes: 6 clear characters, shown and typed loosely', () {
    final code = Invite.newCode();
    expect(code.length, 6);
    expect(code.split('').every(Invite.codeAlphabet.contains), isTrue);
    expect(Invite.showCode('K7P2QX'), 'K7P-2QX');
    expect(Invite.codeFromInput(' k7p-2qx '), 'K7P2QX');
    // Old 20-character ids (QR only) are left alone.
    expect(Invite.showCode('a' * 20), 'a' * 20);
  });
}
