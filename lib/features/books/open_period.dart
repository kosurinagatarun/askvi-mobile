import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'forms.dart' show confirmFirst;
import 'money.dart' show sharedBooks;

/// The app's route for the accounting period: GET says which one is open, POST opens the books
/// exactly as opening Books on the website does (book, UAE chart and an open period).
String accountingPeriodPath(String companyId) => '/accounting-period/$companyId';

/// Opens the books for this company. Answers with the open period's id.
Future<String> openBooksPeriod(Workspace workspace, String companyId) async {
  final answer = await workspace.post(accountingPeriodPath(companyId), const {});
  final id = (answer['openPeriod'] as Map?)?['id'];
  if (id is String && id.isNotEmpty) return id;
  throw const ApiException(ApiError.unavailable);
}

/// The accounting period money is posted into. When none is open, the person is asked
/// whether to open the books here, in the app, and the posting carries on.
/// Use in place of `openPeriodId(workspace, companyId, l.noOpenPeriod)` wherever money is posted.
Future<String> openPeriodOrAsk(BuildContext context, Workspace workspace, String companyId) async {
  final l = context.l10n;
  final data = await workspace.get(sharedBooks(companyId, 'journals'));
  final id = (data['openPeriod'] as Map?)?['id'];
  if (id is String && id.isNotEmpty) return id;
  if (!context.mounted) throw ApiException(ApiError.rejected, code: l.noOpenPeriod);
  final yes = await confirmFirst(context, title: l.periodOpenTitle, body: l.periodOpenBody, action: l.periodOpenAction, icon: TI.books);
  if (!yes) throw ApiException(ApiError.rejected, code: l.noOpenPeriod);
  return openBooksPeriod(workspace, companyId);
}

/// Books settings: the period money is posted into, and opening the books when there is none.
class AccountingPeriodPanel extends ConsumerStatefulWidget {
  const AccountingPeriodPanel({super.key, required this.companyId});
  final String companyId;
  @override
  ConsumerState<AccountingPeriodPanel> createState() => _AccountingPeriodPanelState();
}

class _AccountingPeriodPanelState extends ConsumerState<AccountingPeriodPanel> {
  bool _busy = false;

  Future<void> _open() async {
    final l = context.l10n;
    setState(() => _busy = true);
    final done = await attempt(context, () => openBooksPeriod(ref.read(workspaceProvider), widget.companyId));
    if (!mounted) return;
    setState(() => _busy = false);
    if (!done) return;
    ref.invalidate(remoteProvider(accountingPeriodPath(widget.companyId)));
    ref.invalidate(remoteProvider(sharedBooks(widget.companyId, 'journals')));
    toast(context, l.periodOpened);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final value = ref.watch(remoteProvider(accountingPeriodPath(widget.companyId)));
    final period = value.value?['openPeriod'] as Map?;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApSectionTitle(l.periodTitle),
        CardList([
          ApRow(
            title: l.periodOpenLabel,
            subtitle: value.isLoading
                ? l.loading
                : period == null
                    ? (value.hasError ? l.retry : l.periodNone)
                    : '${dayText(context, period['start'])} – ${dayText(context, period['end'])}',
            icon: TI.calendar,
            onTap: value.hasError ? () => ref.invalidate(remoteProvider(accountingPeriodPath(widget.companyId))) : null,
            trailing: period != null ? ApBadge(l.periodOpenBadge, kind: BadgeKind.pos) : null,
          ),
        ]),
        if (value.hasValue && period == null) ...[
          const SizedBox(height: AP.s3),
          ApButton(l.periodOpenAction, icon: TI.lockOpen, loading: _busy, onPressed: _open),
        ],
      ],
    );
  }
}
