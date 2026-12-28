import 'package:code_pavlos/models/stage.dart';
import 'package:code_pavlos/models/user_progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  var today = DateTime(2027, 1, 10);
  Future<UserProgress> open() async {
    final p = UserProgress(now: () => today);
    await p.load();
    return p;
  }

  setUp(() {
    today = DateTime(2027, 1, 10);
    SharedPreferences.setMockInitialValues({});
  });

  test('όρια σταδίων', () {
    const expected = {0: 1, 99: 1, 100: 2, 199: 2, 200: 3, 399: 3, 400: 4, 900: 4};
    expected.forEach((points, stage) {
      expect(Stage.forPoints(points).number, stage, reason: '$points πόντοι');
    });
    expect(Stage.champion.next, isNull);
  });

  test('αρχικός χρήστης όπως στο prototype', () async {
    final p = await open();
    expect([p.points, p.gymVisits, p.scansToday, p.stage.number], [120, 2, 3, 2]);
    expect(p.progress, closeTo(0.6, 0.001));
  });

  test('το check-in δίνει 20 πόντους και μένει μετά το κλείσιμο', () async {
    await (await open()).recordCheckIn();
    final reopened = await open();
    expect([reopened.points, reopened.gymVisits], [140, 3]);
  });

  test('σάρωση: +10 υγιεινή, 0 μη υγιεινή', () async {
    final p = await open();
    expect(await p.recordScan(healthy: true), 10);
    expect(await p.recordScan(healthy: false), 0);
    expect([p.points, p.scansToday], [130, 5]);
  });

  test('οι σαρώσεις μηδενίζονται τη νέα μέρα', () async {
    final p = await open();
    today = DateTime(2027, 1, 11);
    expect(p.scansToday, 0);
    await p.recordScan(healthy: true);
    expect((await open()).scansToday, 1);
  });

  test('στο τελευταίο στάδιο η πρόοδος είναι πλήρης', () async {
    final p = await open();
    await p.setPoints(450);
    expect(p.progress, 1);
  });

  test('ειδοποιεί τις οθόνες όταν αλλάζουν οι πόντοι', () async {
    final p = await open();
    var calls = 0;
    p.addListener(() => calls++);
    await p.recordCheckIn();
    expect(calls, 1);
  });
}
