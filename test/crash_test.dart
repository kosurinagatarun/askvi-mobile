import 'package:askvi_app/core/crash.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each fault goes once, a run is capped, and a failed send is swallowed', () async {
    final sent = <Map<String, String>>[];
    var broken = false;
    final reporter = CrashReporter(
      send: (body) async {
        if (broken) throw StateError('offline');
        sent.add(body);
      },
      version: () async => '1.0.0+10',
    );
    await reporter.report(StateError('boom'), StackTrace.current);
    await reporter.report(StateError('boom'), StackTrace.current);
    expect(sent.single['version'], '1.0.0+10');
    expect(sent.single['platform'], 'android');
    broken = true;
    await reporter.report('second', null);
    broken = false;
    for (var i = 0; i < 20; i++) {
      await reporter.report('fault $i', null);
    }
    expect(sent.length, CrashReporter.most - 1);
  });
}
