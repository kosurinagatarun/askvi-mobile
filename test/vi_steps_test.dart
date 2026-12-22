import 'package:askvi_app/features/vi/vi_chat.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:flutter_test/flutter_test.dart';

class _Server implements Workspace {
  _Server({required this.live});
  final bool live;
  int asked = 0;
  @override
  Future<Json> get(String path) async {
    asked++;
    if (!live) throw StateError('old server');
    return {'steps': [{'id': '1', 'label': 'Checking invoices', 'state': 'running'}]};
  }

  @override
  Future<Json> post(String path, Json body, {Duration? wait}) async {
    if (path == '/conversations') return {};
    await Future<void>.delayed(const Duration(seconds: 5));
    return {'answer': 'ok', 'steps': 1, 'stepList': live ? [{'label': 'Checking invoices', 'state': 'done'}] : null};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  for (final live in [true, false]) {
    testWidgets('steps while Vi works, server ${live ? 'with' : 'without'} them', (t) async {
      final server = _Server(live: live);
      final chat = ViChat(server)..start(ViScope.company, company: 'c1');
      chat.send('Who has not paid me?');
      await t.pump(const Duration(seconds: 3));
      expect(chat.liveSteps.length, live ? 1 : 0);
      // An older server is asked once, not again and again.
      if (!live) expect(server.asked, 1);
      await t.pump(const Duration(seconds: 3));
      expect(chat.busy, false);
      expect(chat.liveSteps, isEmpty);
      expect(chat.messages.last.stepList.length, live ? 1 : 0);
      expect(chat.messages.last.steps, 1);
      final before = server.asked;
      await t.pump(const Duration(seconds: 5));
      expect(server.asked, before);
      chat.dispose();
    });
  }
}
