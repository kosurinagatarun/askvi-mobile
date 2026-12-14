import 'package:askvi_app/features/lock/device_lock.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'app_helpers.dart';

class FakeLock implements DeviceLock {
  bool on = false, willUnlock = true;
  int asked = 0;
  @override
  Future<bool> available() async => true;
  @override
  Future<bool> authenticate(String reason) async {
    asked++;
    return willUnlock;
  }

  @override
  Future<bool> enabled() async => on;
  @override
  Future<void> setEnabled(bool value) async => on = value;
}

final l = lookupAppLocalizations(const Locale('en'));

Future<FakeLock> start(WidgetTester t) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final lock = FakeLock();
  await t.pumpWidget(ProviderScope(
    overrides: [deviceLockProvider.overrideWithValue(lock), lockAfterProvider.overrideWithValue(Duration.zero)],
    child: const AskViApp(),
  ));
  await t.pumpAndSettle();
  await signInDemo(t);
  return lock;
}

Future<void> leaveAndComeBack(WidgetTester t) async {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    t.binding.handleAppLifecycleStateChanged(state);
  }
  await t.pumpAndSettle();
}

void main() {
  testWidgets('turned on in Settings, it covers the app after leaving it', (t) async {
    final lock = await start(t);
    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/more/settings');
    await t.pumpAndSettle();
    await t.tap(find.byType(Switch));
    await t.pumpAndSettle();
    expect(lock.on, true);

    lock.willUnlock = false;
    await leaveAndComeBack(t);
    expect(find.text(l.lockedTitle), findsOneWidget);
    expect(find.byType(Switch), findsNothing, reason: 'nothing underneath is shown');

    lock.willUnlock = true;
    await t.tap(find.text(l.unlock));
    await t.pumpAndSettle();
    expect(find.text(l.lockedTitle), findsNothing);
    expect(find.byType(Switch), findsOneWidget, reason: 'same place as before');
  });

  testWidgets('someone who cannot unlock can only sign out', (t) async {
    final lock = await start(t);
    lock
      ..on = true
      ..willUnlock = false;
    await leaveAndComeBack(t);
    await t.tap(find.text(l.signOut));
    await t.pumpAndSettle();
    expect(find.text(l.createAccount), findsOneWidget);
  });

  testWidgets('off by default', (t) async {
    final lock = await start(t);
    await leaveAndComeBack(t);
    expect(find.text(l.lockedTitle), findsNothing);
    expect(lock.asked, 0);
  });
}
