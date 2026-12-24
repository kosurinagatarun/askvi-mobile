import 'package:askvi_app/core/api_client.dart';
import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'workspace_test.dart' as ws show Fake, opened, start, tap;

final l = lookupAppLocalizations(const Locale('en'));
const stopped = 'You have used all 30 AI requests for this month. They reset on 1 January. Upgrade to Starter for more.';

Json company({Json? plan, String on = 'free', int used = 197, int? limit = 30, bool staff = false}) => {
  'id': 'c1',
  'name': 'Ashford Trading LLC',
  'plan': plan,
  if (staff) 'staff': true,
  'usage': {
    'plan': on,
    'meterOn': true,
    'periodEnd': '2026-12-31T20:00:00.000Z',
    'invoices': {'used': 0, 'limit': 0, 'remaining': 0},
    'aiRequests': {'used': used, 'limit': limit, 'remaining': 0},
    'aiActions': {'used': 0, 'limit': 0, 'remaining': 0},
  },
};
Json plan(String state, {String tier = 'starter', bool active = false}) =>
    {'tier': tier, 'store': 'card', 'active': active, 'state': state, 'cycle': 'monthly', 'periodEnd': '2027-01-18T14:01:09Z', 'paymentFailed': false};

class Billing extends ws.Fake {
  Billing(this.row);
  final Json row;
  @override
  Future<Json> get(String path) async => path == '/billing' ? {'companies': [row]} : super.get(path);
}

class Limited extends ws.Fake {
  Limited([this.says = stopped]);
  final String says;
  @override
  Future<Json> post(String path, Json body, {Duration? wait}) async => path == '/chats/approve' || path.startsWith('/conversations/turn')
      ? throw ApiException(ApiError.rejected, code: says)
      : super.post(path, body, wait: wait);
}

void main() {
  testWidgets('a cancelled plan reads as Free, with no wrong end date, and the limit says to upgrade', (t) async {
    await ws.start(t, '/more/billing', fake: Billing(company(plan: plan('canceled'))));
    expect(find.text('AskVi Free'), findsOneWidget);
    expect(find.text(l.noPaidPlan), findsOneWidget);
    expect(find.text(l.planWasCancelled('Starter')), findsOneWidget);
    expect(find.text(l.planEnded), findsNothing);
    expect(find.textContaining('18 Jan'), findsNothing);
    expect(find.text(l.usageAllUsed(30)), findsOneWidget);
    expect(find.textContaining('197'), findsNothing);
    expect(find.text(l.aiOnlyUsedUp), findsOneWidget);
    expect(find.textContaining('Upgrade for more AI.'), findsOneWidget);
    expect(find.textContaining('AI resets on 1 Jan 2027.'), findsOneWidget);
    await ws.tap(t, find.widgetWithText(ApButton, l.upgradePlan));
    expect(find.text(l.upgradeBody), findsOneWidget);
    expect(find.text(l.upgradeStep1), findsOneWidget);
    expect(find.textContaining('AED'), findsNothing);
    expect(ws.opened, isEmpty);
    await ws.tap(t, find.widgetWithText(ApButton, l.done));
    expect(find.text(l.upgradeBody), findsNothing);
  });

  testWidgets('a lapsed plan keeps its real end date', (t) async {
    await ws.start(t, '/more/billing', fake: Billing(company(plan: plan('lapsed'), used: 2)));
    expect(find.textContaining('Your Starter plan ended on'), findsOneWidget);
    expect(find.text(l.usageOf(2, 30)), findsOneWidget);
    expect(find.text(l.aiOnlyUsedUp), findsNothing);
  });

  testWidgets('staff are told no limit applies', (t) async {
    await ws.start(t, '/more/billing', fake: Billing(company(plan: plan('canceled'), staff: true)));
    expect(find.text(l.usageStaff(197)), findsOneWidget);
    expect(find.text(l.usageStaffNote), findsOneWidget);
    expect(find.text(l.aiOnlyUsedUp), findsNothing);
  });

  testWidgets('the top plan has no Upgrade button', (t) async {
    await ws.start(t, '/more/billing', fake: Billing(company(plan: plan('paid', tier: 'premium', active: true), on: 'premium', used: 1000, limit: 1000)));
    expect(find.text('AskVi Business Plus'), findsOneWidget);
    expect(find.text(l.upgradePlan), findsNothing);
    expect(find.text(l.aiOnlyUsedUp), findsOneWidget);
    expect(find.textContaining('Upgrade for more AI.'), findsNothing);
  });

  for (final state in ['paid', 'payment_retrying']) {
    testWidgets('a company its firm pays for sees who to ask, and nothing to buy ($state)', (t) async {
      final row = company(plan: {'tier': 'business', 'store': 'firm', 'firm': 'Ashford Advisory', 'active': true, 'state': state, 'cycle': null, 'periodEnd': null, 'paymentFailed': false}, on: 'business', used: 300, limit: 300);
      await ws.start(t, '/more/billing', fake: Billing({...row, 'trialEndsAt': '2027-01-18T14:01:09Z'}));
      expect(find.text(l.firmPlanTitle), findsOneWidget);
      expect(find.text(l.firmPlanNote('Ashford Advisory')), findsOneWidget);
      expect(find.text(state == 'paid' ? l.planActive : l.firmPlanPaused), findsOneWidget);
      expect(find.text(l.upgradePlan), findsNothing);
      for (final word in ['pgrade', 'AED', 'ubscribe', 'rice', 'Free month', 'renews']) {
        expect(find.textContaining(word), findsNothing, reason: word);
      }
    });
  }

  testWidgets('at the limit, Vi sends a firm\'s customer to the firm, not to an upgrade', (t) async {
    await ws.start(t, '/vi', fake: Limited('You have used all 300 AI requests for this month. They reset on 22 January. Ashford Advisory looks after your plan. Ask them if you need more.'));
    await t.enterText(find.byType(TextField).last, 'How much VAT do I owe?');
    await t.pumpAndSettle();
    await t.tap(find.byTooltip(l.viSend).last);
    await t.pumpAndSettle();
    expect(find.textContaining('Ashford Advisory looks after your plan.'), findsOneWidget);
    expect(find.text(l.upgradePlan), findsNothing);
  });

  testWidgets('Vi chat stops at the limit and offers Upgrade', (t) async {
    await ws.start(t, '/vi', fake: Limited());
    await t.enterText(find.byType(TextField).last, 'How much VAT do I owe?');
    await t.testTextInput.receiveAction(TextInputAction.newline);
    await t.pumpAndSettle();
    final send = find.byTooltip(l.viSend);
    await t.tap(send.last);
    await t.pumpAndSettle();
    for (final agree in [l.aiNotAllowed]) {
      if (find.text(agree).evaluate().isNotEmpty) {
        await t.tap(find.text(agree).last);
        await t.pumpAndSettle();
      }
    }
    expect(find.textContaining(stopped), findsOneWidget);
    expect(find.text(l.aiOnlyUsedUp), findsOneWidget);
    expect(find.textContaining(l.viNotSent), findsNothing);
    await ws.tap(t, find.text(l.upgradePlan));
    expect(find.text(l.upgradeBody), findsOneWidget);
  });

  testWidgets('on the top plan the chat still says only the AI is used up, with no Upgrade', (t) async {
    await ws.start(t, '/vi', fake: Limited('You have used all 1000 AI requests for this month. They reset on 11 January.'));
    await t.enterText(find.byType(TextField).last, 'How much VAT do I owe?');
    await t.pumpAndSettle();
    await t.tap(find.byTooltip(l.viSend).last);
    await t.pumpAndSettle();
    expect(find.text(l.aiOnlyUsedUp), findsOneWidget);
    expect(find.text(l.upgradePlan), findsNothing);
  });

  test('only a limit sentence asks for an upgrade', () {
    expect(const ApiException(ApiError.rejected, code: stopped).needsUpgrade, isTrue);
    expect(const ApiException(ApiError.unavailable, code: 'On the Free plan the AI answers questions but cannot do the work for you. Upgrade to Starter for more.').needsUpgrade, isTrue);
    expect(const ApiException(ApiError.rejected, code: 'Enter a question.').needsUpgrade, isFalse);
    expect(const ApiException(ApiError.offline).needsUpgrade, isFalse);
  });
}
