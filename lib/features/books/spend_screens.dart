import '../vi/vi_agents.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/search_list.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/companies.dart';
import '../company/intake.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'books_screens.dart';
import 'forms.dart';
import 'money.dart';
import 'open_period.dart';
import 'sales_actions.dart';
import '../legal/ai_consent.dart';

/// As the website names them.
const expenseCategories = [
  'Office supplies',
  'Software and hosting',
  'Printing',
  'Travel and transport',
  'Meals and entertainment',
  'Professional services',
  'Utilities',
  'Marketing',
  'Shipping and delivery',
  'Bank charges',
  'Training',
  'Other',
];

/// Net and VAT, rounded the way the server rounds them. [fils] is the amount typed,
/// which either already includes VAT or has it added on top.
(int net, int tax) spendAmounts(int fils, String vat, bool includesVat) {
  final net = includesVat && vat == 'standard' ? (fils * 10000) ~/ 10500 : fils;
  return (net, vatOf(net, vat));
}

/// A reference the books accept: letters, numbers and hyphens ("HS/2026-0418" becomes "HS-2026-0418").
String cleanReference(String read) {
  final clean = read.replaceAll(RegExp('[^A-Za-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  return clean.length > 30 ? clean.substring(0, 30) : clean;
}

/// The VAT treatment to start from: a receipt that shows no VAT must not claim any back.
String readVat(Map found) {
  final lines = (found['lines'] as List? ?? const []).whereType<Map>();
  final read = lines.isEmpty ? null : lines.first['vatTreatment'];
  if ((found['taxMinor'] as Map?)?['value'] case final num tax when tax > 0) return 'standard';
  return const ['zero_rated', 'exempt', 'out_of_scope'].contains(read) ? '$read' : 'out_of_scope';
}

/// The supplier on file with this name, or a new one.
Future<String> supplierIdFor(Workspace workspace, String companyId, String name, String category) async {
  final saved = await workspace.get(sharedBooks(companyId, 'contacts?role=supplier&limit=200'));
  for (final contact in rowsOf(saved['contacts'])) {
    if ('${contact['legalName']}'.trim().toLowerCase() == name.toLowerCase()) return '${contact['id']}';
  }
  final made = await workspace.post(sharedBooks(companyId, 'contacts'), {
    'apiVersion': 'v1',
    'contact': {
      'legalName': name,
      'contactPerson': '',
      'email': '',
      'phone': '',
      'addressLine': 'United Arab Emirates',
      'country': 'AE',
      'trn': '',
      'paymentTerms': 'Net 30 days',
      'roles': 'supplier',
      // The server will not take a supplier without one.
      'defaultExpenseCategory': category,
      'openingBalance': '0.00',
      'currency': 'AED',
    },
  });
  return '${(made['contact'] as Map)['id']}';
}

class SpendScreen extends ConsumerWidget {
  const SpendScreen(this.kind, {super.key});

  /// `bill` or `expense`.
  final String kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final bills = kind == 'bill';
    return BooksPage(
      title: bills ? l.navBills : l.navExpenses,
      path: (id) => '/books/$id/spend',
      build_: (context, data, companyId) {
        final rows = rowsOf(data['documents']).where((d) => d['kind'] == kind).toList();
        return [
          if (data['canDraft'] == true) ...[
            ApButton(
              bills ? l.addBill : l.addExpense,
              icon: TI.plus,
              onPressed: () => context.go('/books/${bills ? 'bills' : 'expenses'}/new'),
            ),
            // Several receipts at once, each saved as a draft to check (the website's bulk expenses).
            if (!bills) ...[
              const SizedBox(height: AP.s2),
              ApButton(
                l.salesSeveralReceipts,
                icon: TI.upload,
                kind: BtnKind.secondary,
                onPressed: () => _severalReceipts(context, ref, companyId),
              ),
            ],
            const SizedBox(height: AP.s4),
          ],
          if (rows.isEmpty)
            ApMessage(title: bills ? l.noBills : l.noExpenses, icon: bills ? TI.bills : TI.expenses)
          else
            SearchList(
              rows: rows,
              capped: rowsOf(data['documents']).length >= 200,
              text: (d) => '${d['supplier']} ${d['category'] ?? ''} ${d['number'] ?? ''} ${d['reference'] ?? ''} ${dayText(context, d['issueDate'])} ${amountWords(d['total'])}',
              filters: [
                (l.statusUnpaid, (d) => d['status'] == 'unpaid'),
                (l.statusPaid, (d) => d['status'] == 'paid'),
                (l.statusSaved, (d) => d['status'] != 'unpaid' && d['status'] != 'paid'),
              ],
              builder: (shown) => Column(children: [
              for (final d in shown)
                ApRecord(
                  title: '${d['supplier']}',
                  fields: [
                    if ('${d['category'] ?? ''}'.isNotEmpty) (l.recCategory, Text('${d['category']}')),
                    (l.recDate, Text(dayText(context, d['issueDate']))),
                    (
                      l.statusLabel,
                      switch (d['status']) {
                        'paid' => ApBadge(l.statusPaid, kind: BadgeKind.pos),
                        'unpaid' => ApBadge(l.statusUnpaid, kind: BadgeKind.warn),
                        _ => ApBadge(l.statusSaved),
                      },
                    ),
                    (l.recTotal, Money(d['total'], bold: true)),
                  ],
                  // Only what can still be acted on opens.
                  onTap: switch (d['status']) {
                    'paid' => null,
                    'unpaid' => data['canPost'] == true ? () => _pay(context, ref, companyId, d) : null,
                    _ => data['canPost'] == true || data['canDraft'] == true
                        ? () => _saved(context, ref, companyId, d, post: data['canPost'] == true, draft: data['canDraft'] == true)
                        : null,
                  },
                ),
            ]),
            ),
        ];
      },
    );
  }

  Future<void> _pay(BuildContext context, WidgetRef ref, String companyId, Json d) => showPaymentSheet(
    context,
    ref,
    companyId: companyId,
    documentId: '${d['id']}',
    received: false,
    owed: (d['remaining'] as num).toInt(),
  );

  /// What can be done with one that is not yet in the books.
  Future<void> _saved(BuildContext context, WidgetRef ref, String companyId, Json d, {required bool post, required bool draft}) async {
    final l = context.l10n;
    final chosen = await showApSheet<String>(
      context,
      title: '${d['supplier']} · ${money(d['total'])}',
      builder: (c) => SheetMenu(
        [
          if (post) ApRow(title: l.recordInBooks, icon: TI.check, onTap: () => Navigator.pop(c, 'record')),
          if (draft) ApRow(title: l.editLabel, icon: TI.pencil, onTap: () => Navigator.pop(c, 'edit')),
          if (draft) ApRow(title: l.removeLabel, icon: TI.trash, danger: true, onTap: () => Navigator.pop(c, 'remove')),
        ],
      ),
    );
    if (chosen == null || !context.mounted) return;
    if (chosen == 'edit') return context.go('/books/${kind == 'bill' ? 'bills' : 'expenses'}/${d['id']}');
    if (chosen == 'remove') {
      final gone = await removeRecord(
        context,
        name: '${d['supplier']}',
        remove: () => ref.read(workspaceProvider).post(sharedBooks(companyId, 'spend/${d['id']}/archive'), const {}),
      );
      if (gone) ref.invalidate(remoteProvider);
      return;
    }
    await _record(context, ref, companyId, d);
  }

  Future<void> _record(BuildContext context, WidgetRef ref, String companyId, Json d) async {
    final l = context.l10n;
    final yes = await confirmFirst(
      context,
      title: l.recordInBooksTitle,
      body: l.recordInBooksBody('${d['supplier']}', money(d['total'])),
      action: l.recordInBooks,
      icon: TI.check,
    );
    if (!yes || !context.mounted) return;
    await attempt(context, () async {
      final workspace = ref.read(workspaceProvider);
      // No open period: the books can be opened here, as on the website.
      final period = await openPeriodOrAsk(context, workspace, companyId);
      await workspace.post(sharedBooks(companyId, 'journals'), {
        'op': 'post_document',
        'confirmed': true,
        'documentId': d['id'],
        'periodId': period,
        'idempotencyKey': 'app-issue-${d['id']}',
      });
    });
    ref.invalidate(remoteProvider);
  }
}

/// Net and VAT of one bill or expense line, exactly as the server works them out (spend-vat.ts):
/// an amount that includes VAT is turned into its net unit price first (rounded down), VAT is
/// rounded half up on the line.
(int net, int tax) spendLineAmounts(int quantity, int unitFils, String vat, bool inclusive, int rate) {
  final unit = inclusive && vat == 'standard' ? (unitFils * 10000) ~/ (10000 + rate) : unitFils;
  final net = quantity * unit;
  return (net, vat == 'standard' ? (net * rate + 5000) ~/ 10000 : 0);
}

Future<void> _severalReceipts(BuildContext context, WidgetRef ref, String companyId) async {
  final l = context.l10n;
  final saved = await showApSheet<int>(context, title: l.salesSeveralReceipts, builder: (_) => _BulkReceipts(companyId));
  if (saved != null && saved > 0 && context.mounted) {
    ref.invalidate(remoteProvider);
    toast(context, l.salesBulkSaved(saved));
  }
}

/// One line of a bill or expense, as the website's editor has them.
class _SpendLine {
  _SpendLine();
  final description = TextEditingController();
  final quantity = TextEditingController(text: '1');
  final price = TextEditingController();
  String category = 'Other';
  String vat = 'standard';
  bool inclusive = true;

  /// Whole quantities only: the books refuse 1.5 on a bill, as the website does.
  int? get count {
    final typed = cleanPrice(quantity.text);
    final n = typed == null ? null : num.parse(typed);
    return n != null && n == n.roundToDouble() && n >= 1 && n <= 1000000 ? n.toInt() : null;
  }

  String? get amount => cleanPrice(price.text);
  bool get ready => description.text.trim().isNotEmpty && count != null && amount != null && filsOf(amount!) > 0;
  (int, int) amounts(int rate) => ready ? spendLineAmounts(count!, filsOf(amount!), vat, inclusive, rate) : (0, 0);

  void dispose() {
    description.dispose();
    quantity.dispose();
    price.dispose();
  }
}

class NewSpendScreen extends ConsumerStatefulWidget {
  const NewSpendScreen(this.kind, {super.key, this.editId, this.scan = false});

  /// Opened from Home's Scan button: go straight to the camera.
  final bool scan;
  final String kind;

  /// The saved bill or expense being changed, or null for a new one.
  final String? editId;
  @override
  ConsumerState<NewSpendScreen> createState() => _NewSpendScreenState();
}

class _NewSpendScreenState extends ConsumerState<NewSpendScreen> {
  final _supplier = TextEditingController();
  final _reference = TextEditingController();
  final _lines = [_SpendLine()];
  final _once = OnceKey();
  DateTime _date = DateTime.now();
  int _dueDays = 30;
  String? _account;
  PickedDocument? _receipt;
  bool _reading = false;

  /// Typing it in instead of scanning: the scan card is put away.
  late bool _manual = widget.editId != null;

  /// Nothing useful came back from the last file.
  bool _notRead = false;

  /// The currency printed on it, when that is not AED.
  String? _foreign;
  bool _busy = false;
  bool _attaching = false;
  String? _error;

  /// What is being changed: its revision, and what the form does not show but keeps.
  int? _revision;
  String? _attachmentName;
  int _rate = 500;
  Object? _opening;

  bool get _bill => widget.kind == 'bill';

  /// Fills the form from a saved draft: every line, VAT treatment and amount mode, as the website's editor does.
  void _fill(Json saved) {
    if (_revision != null) return;
    final payload = (saved['payload'] as Map?) ?? const {};
    final revision = (saved['headRevision'] as num?)?.toInt();
    if (revision == null) return;
    _revision = revision;
    _rate = (payload['standardRateBasisPoints'] as num?)?.toInt() ?? 500;
    _opening = payload['opening'];
    _supplier.text = '${payload['supplierName'] ?? ''}';
    _reference.text = '${payload['supplierInvoiceNumber'] ?? ''}';
    final lines = rowsOf(payload['lines']);
    if (lines.isNotEmpty) {
      for (final line in _lines) {
        line.dispose();
      }
      _lines
        ..clear()
        ..addAll([
          for (final row in lines)
            _SpendLine()
              ..description.text = '${row['description'] ?? ''}'
              ..quantity.text = '${row['quantity'] ?? 1}'
              ..price.text = plainAmount((row['unitMinor'] as num?) ?? 0)
              ..category = expenseCategories.contains(row['category']) ? '${row['category']}' : 'Other'
              ..vat = '${row['vatTreatment'] ?? 'standard'}'
              ..inclusive = row['amountMode'] == 'inclusive',
        ]);
    }
    _date = DateTime.tryParse('${payload['issueDate']}') ?? _date;
    final due = DateTime.tryParse('${payload['dueDate']}');
    if (due != null) _dueDays = DateTime.utc(due.year, due.month, due.day).difference(DateTime.utc(_date.year, _date.month, _date.day)).inDays;
    _account = payload['paymentAccount'] as String?;
    _attachmentName = payload['attachmentName'] as String?;
  }

  @override
  void initState() {
    super.initState();
    if (!widget.scan) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final company = ref.read(currentCompanyProvider);
      if (mounted && company != null) _scan(company, ref.read(licencePickerProvider).camera);
    });
  }

  @override
  void dispose() {
    _supplier.dispose();
    _reference.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  /// Reads a photo or PDF and fills what it can. The person checks it before saving.
  Future<void> _scan(Company company, Future<PickedDocument?> Function() pick) async {
    if (_reading) return;
    final l = context.l10n;
    if (!await aiAllowed(context, ref) || !mounted) return;
    final file = await pick();
    if (file == null || !mounted) return;
    if (file.bytes.length > scanMaxBytes) return setState(() => _error = l.scanTooLarge);
    setState(() {
      _reading = true;
      _error = null;
      _receipt = file;
      _notRead = true;
      _foreign = null;
    });
    await attempt(context, () async {
      final answer = await ref.read(workspaceProvider).file(sharedBooks(company.id, 'spend/extract'), file);
      final found = (answer['extraction'] as Map?) ?? const {};
      Object? value(String field) => (found[field] as Map?)?['value'];
      if (!mounted) return;
      final line = _lines.first;
      setState(() {
        if (value('supplierName') case final String name) _supplier.text = name;
        if (value('invoiceNumber') case final String number) _reference.text = cleanReference(number);
        if (value('lineDescription') case final String text) line.description.text = text;
        if (value('grossMinor') case final num gross when gross > 0) {
          line.price.text = plainAmount(gross);
          line.quantity.text = '1';
          line.inclusive = true;
          line.vat = readVat(found);
        }
        _notRead = value('supplierName') == null && value('grossMinor') == null;
        final currency = found['documentCurrency'];
        _foreign = currency is String && currency != 'AED' ? currency : null;
        if (value('issueDate') case final String day) _date = DateTime.tryParse(day) ?? _date;
        if (found['category'] case final String category when expenseCategories.contains(category)) line.category = category;
      });
    });
    if (mounted) setState(() => _reading = false);
  }

  Future<String> _supplierId(Workspace workspace, String companyId, String name, String category) =>
      supplierIdFor(workspace, companyId, name, category);

  Future<void> _save(Company company, String? account) async {
    if (_busy) return;
    final l = context.l10n;
    final supplier = _supplier.text.trim();
    final reference = _reference.text.trim();
    if (supplier.length < 2 || _lines.any((line) => !line.ready)) {
      return setState(() => _error = _lines.any((line) => line.amount != null && line.count == null) ? l.spendWholeQuantity : l.spendIncomplete);
    }
    if (!RegExp(r'^[A-Za-z0-9-]{2,30}$').hasMatch(reference)) return setState(() => _error = l.referenceRule);
    if (!_bill && account == null) return setState(() => _error = l.chooseAccount);
    var net = 0, tax = 0;
    final lines = <Json>[];
    for (final line in _lines) {
      final (lineNet, lineTax) = line.amounts(_rate);
      net += lineNet;
      tax += lineTax;
      lines.add({
        'description': line.description.text.trim(),
        'quantity': line.count,
        'unitMinor': filsOf(line.amount!),
        'taxMinor': lineTax,
        'category': line.category,
        'vatTreatment': line.vat,
        // Only a standard-rated amount can include VAT; the others are the same either way.
        'amountMode': line.inclusive && line.vat == 'standard' ? 'inclusive' : 'exclusive',
      });
    }
    if (net + tax <= 0) return setState(() => _error = l.spendIncomplete);
    final payload = <String, dynamic>{
      'schemaVersion': 1,
      'spendKind': widget.kind,
      'issueDate': isoDay(_date),
      'dueDate': isoDay(_bill ? _date.add(Duration(days: _dueDays < 0 ? 0 : _dueDays)) : _date),
      'currency': 'AED',
      'supplierName': supplier,
      'supplierInvoiceNumber': reference,
      'standardRateBasisPoints': _rate,
      'paymentAccount': _bill ? null : account,
      'attachmentName': _receipt?.name ?? _attachmentName,
      'reviewed': true,
      // An opening bill stays one.
      if (_bill && _opening != null) 'opening': _opening,
      'lines': lines,
      'netMinor': net,
      'taxMinor': tax,
      'grossMinor': net + tax,
    };
    setState(() {
      _busy = true;
      _error = null;
    });
    final workspace = ref.read(workspaceProvider);
    String? id;
    await attempt(context, () async {
      final partyId = await _supplierId(workspace, company.id, supplier, _lines.first.category);
      if (widget.editId case final editing?) {
        await workspace.patch(sharedBooks(company.id, 'spend/$editing/draft'), {
          'apiVersion': 'v1',
          'expectedRevision': _revision,
          'idempotencyKey': _once.of(payload),
          'partyId': partyId,
          'payload': payload,
        });
        id = editing;
        return;
      }
      final saved = await workspace.post(sharedBooks(company.id, 'spend/drafts'), {
        'apiVersion': 'v1',
        'spendKind': widget.kind,
        'idempotencyKey': _once.of(payload),
        'partyId': partyId,
        'payload': payload,
      });
      id = saved['documentId'] as String? ?? (saved['document'] as Map?)?['id'] as String?;
    });
    if (!mounted) return;
    if (id == null) return setState(() => _busy = false);
    // The bill is saved even if keeping the photo with it fails.
    if (_receipt case final file?) {
      try {
        await workspace.file(sharedBooks(company.id, 'documents/$id/attachments'), file);
      } catch (_) {
        if (mounted) toast(context, l.receiptNotKept);
      }
    }
    if (!mounted) return;
    ref.invalidate(remoteProvider);
    toast(context, l.savedRecordNext);
    context.go('/books/${_bill ? 'bills' : 'expenses'}');
  }

  /// Adds a file to a saved bill or expense straight away (PDF, PNG, JPG or WebP, up to 8 MB, 10 a document).
  Future<void> _attach(String companyId, String documentId, Future<PickedDocument?> Function() pick) async {
    final l = context.l10n;
    final file = await pick();
    if (file == null || !mounted) return;
    if (file.bytes.length > 8 * 1024 * 1024) return toast(context, l.spendFileTooLarge);
    setState(() => _attaching = true);
    final done = await attempt(context, () => ref.read(workspaceProvider).file(sharedBooks(companyId, 'documents/$documentId/attachments'), file));
    if (!mounted) return;
    setState(() => _attaching = false);
    if (done) ref.invalidate(remoteProvider(sharedBooks(companyId, 'documents/$documentId/attachments')));
  }

  Future<void> _detach(String companyId, String documentId, Json file) async {
    final l = context.l10n;
    final sure = await confirmFirst(context, title: l.deleteTitle, body: l.deleteBody('${file['file_name']}'), action: l.delete, danger: true);
    if (!sure || !mounted) return;
    final done = await attempt(context, () => ref.read(workspaceProvider).delete(sharedBooks(companyId, 'documents/$documentId/attachments?id=${file['id']}')));
    if (done && mounted) ref.invalidate(remoteProvider(sharedBooks(companyId, 'documents/$documentId/attachments')));
  }

  /// The files kept with a saved bill or expense: open, add, remove (as the website's attachments panel).
  Widget _files(AppLocalizations l, Company company, String documentId, LicencePicker picker) {
    final path = sharedBooks(company.id, 'documents/$documentId/attachments');
    final data = ref.watch(remoteProvider(path)).value;
    final files = rowsOf(data?['attachments']);
    final canEdit = data?['canEdit'] == true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApSectionTitle(l.spendFiles),
        if (files.isEmpty)
          ApCard(child: ApRow(title: data == null ? l.loading : l.spendNoFiles, icon: TI.documents))
        else
          CardList([
            for (final f in files)
              ApRow(
                title: '${f['file_name']}',
                icon: TI.documents,
                onTap: () => openFile(context, ref, '$path?download=${f['id']}'),
                trailing: canEdit
                    ? IconButton(tooltip: l.delete, icon: Icon(TI.trash, size: 18, color: AP.neg), onPressed: () => _detach(company.id, documentId, f))
                    : Icon(TI.eye, size: 18, color: AP.t3),
              ),
          ]),
        if (canEdit && files.length < 10) ...[
          const SizedBox(height: AP.s2),
          if (picker.hasCamera) ...[
            ApButton(l.photographReceipt, icon: TI.camera, kind: BtnKind.ghost, loading: _attaching, onPressed: () => _attach(company.id, documentId, picker.camera)),
            const SizedBox(height: AP.s2),
            ApButton(l.choosePhoto, icon: TI.image, kind: BtnKind.ghost, loading: _attaching, onPressed: () => _attach(company.id, documentId, picker.gallery)),
            const SizedBox(height: AP.s2),
          ],
          ApButton(l.spendAddFile, icon: TI.upload, kind: BtnKind.ghost, loading: _attaching, onPressed: () => _attach(company.id, documentId, picker.file)),
        ],
      ],
    );
  }

  Widget _lineCard(AppLocalizations l, _SpendLine line, ValueChanged<String> changed) => OutlineCard(
    key: ObjectKey(line),
    padding: const EdgeInsets.all(14),
    child: Column(
      children: [
        ApTextField(controller: line.description, onChanged: changed, maxLength: 500, decoration: InputDecoration(labelText: l.lineDescription, counterText: '')),
        const SizedBox(height: AP.s2),
        PickField<String>(
          label: l.categoryLabel,
          value: line.category,
          options: {for (final c in expenseCategories) c: c},
          onChanged: (c) => setState(() => line.category = c),
        ),
        Row(
          children: [
            SizedBox(
              width: 88,
              child: ApTextField(controller: line.quantity, onChanged: changed, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: l.lineQuantity)),
            ),
            const SizedBox(width: AP.s2),
            Expanded(
              child: ApTextField(
                controller: line.price,
                onChanged: changed,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: '${l.linePrice} (AED)'),
              ),
            ),
          ],
        ),
        const SizedBox(height: AP.s2),
        Row(
          children: [
            Expanded(
              child: PickField<String>(
                label: l.vatLabel,
                value: line.vat,
                options: {'standard': l.vatStandard, 'zero_rated': l.vatZero, 'exempt': l.vatExempt, 'out_of_scope': l.vatOutOfScope},
                onChanged: (v) => setState(() => line.vat = v),
              ),
            ),
            if (_lines.length > 1)
              IconButton(
                tooltip: l.removeLine,
                icon: const Icon(TI.trash),
                onPressed: () {
                  setState(() => _lines.remove(line));
                  WidgetsBinding.instance.addPostFrameCallback((_) => line.dispose());
                },
              ),
          ],
        ),
        if (line.vat == 'standard')
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.amountIncludesVat),
            value: line.inclusive,
            onChanged: (v) => setState(() => line.inclusive = v),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final picker = ref.watch(licencePickerProvider);
    var net = 0, tax = 0;
    for (final line in _lines) {
      final (n, t) = line.amounts(_rate);
      net += n;
      tax += t;
    }
    void changed(String _) => setState(() => _error = null);
    Widget form(Company company) {
        final books = ref.watch(remoteProvider('/books/${company.id}')).value;
        final accounts = {for (final a in rowsOf(books?['bank'])) '${a['code']}': '${a['name']}'};
        final account = _account ?? accounts.keys.firstOrNull;
        // An account named on the website is kept as a choice.
        if (_account case final kept? when !accounts.containsKey(kept)) accounts[kept] = kept;
        final read = _receipt != null && !_reading && !_notRead;
        return FormFrame(
          foot: FormFoot(
            error: _error,
            onCancel: () => context.go('/books/${_bill ? 'bills' : 'expenses'}'),
            main: ApButton(
              widget.editId != null ? l.saveChanges : _bill ? l.saveBill : l.saveExpense,
              loading: _busy,
              onPressed: _reading ? null : () => _save(company, account),
            ),
          ),
          children: [
            _Segments(
              labels: [(TI.camera, l.scanReceiptTab), (null, l.enterManually)],
              selected: _manual ? 1 : 0,
              onChanged: (i) => setState(() => _manual = i == 1),
            ),
            if (!_manual) ...[
              const SizedBox(height: AP.s3),
              if (read)
                OutlineCard(
                  padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 6, 6),
                  child: Row(
                    children: [
                      const ViAgentFace(ViAgent.akash, size: 36),
                      const SizedBox(width: AP.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.viReadReceipt, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                            Text(l.checkWhatWasRead(_receipt!.name), style: TextStyle(color: AP.t2, fontSize: 12.5)),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _receipt = null),
                        style: TextButton.styleFrom(minimumSize: const Size(48, 48), foregroundColor: AP.link2),
                        child: Text(l.replaceLabel),
                      ),
                    ],
                  ),
                )
              else
                OutlineCard(
                  padding: const EdgeInsets.all(AP.s2),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final (icon, label, pick) in [
                            if (picker.hasCamera) (TI.camera, l.photographReceipt, picker.camera),
                            if (picker.hasCamera) (TI.image, l.choosePhoto, picker.gallery),
                            (TI.upload, l.chooseReceipt, picker.file),
                          ])
                            Expanded(child: _ScanWay(icon: icon, label: label, onTap: () => _scan(company, pick))),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AP.s2, AP.s1, AP.s2, AP.s2),
                        child: Text(l.scanHint, textAlign: TextAlign.center, style: TextStyle(color: AP.t3, fontSize: 12.5)),
                      ),
                    ],
                  ),
                ),
            ],
            if (_reading) ...[const SizedBox(height: AP.s3), const LinearProgressIndicator(), Text(l.readingReceipt)],
            if (_receipt != null && !_reading && _notRead) ...[
              const SizedBox(height: AP.s3),
              ApCard(child: ApRow(title: l.receiptNotRead, icon: TI.help)),
            ],
            if (_foreign case final currency? when !_reading) ...[
              const SizedBox(height: AP.s3),
              ApCard(child: ApRow(title: l.receiptForeign(currency), icon: TI.help)),
            ],
            const SizedBox(height: AP.s4),
            Column(
              children: [
                Text(l.totalAmount, style: TextStyle(fontSize: 13, color: AP.t3)),
                const SizedBox(height: 2),
                Money(net + tax, size: 30, weight: FontWeight.w600),
                const SizedBox(height: 2),
                Text(l.includesVat(money(tax)), style: TextStyle(fontSize: 12.5, color: AP.t3)),
              ],
            ),
            const SizedBox(height: AP.s4),
            OutlineCard(
              padding: const EdgeInsets.all(14),
              child: SheetForm(
                children: [
                  ApTextField(controller: _supplier, onChanged: changed, decoration: InputDecoration(labelText: l.supplierName)),
                  ApTextField(controller: _reference, onChanged: changed, decoration: InputDecoration(labelText: l.supplierReference)),
                  DateField(label: l.dateLabel, value: _date, onChanged: (d) => setState(() => _date = d)),
                  if (_bill)
                    PickField<int>(
                      label: l.paymentDue,
                      value: _dueDays,
                      options: {0: l.dueOnReceipt, 7: l.inDays(7), 14: l.inDays(14), 30: l.inDays(30), if (![0, 7, 14, 30].contains(_dueDays)) _dueDays: l.inDays(_dueDays)},
                      onChanged: (d) => setState(() => _dueDays = d),
                    )
                  else
                    PickField<String>(label: l.paidFrom, value: account, options: accounts, onChanged: (c) => setState(() => _account = c)),
                ],
              ),
            ),
            for (final line in _lines) ...[const SizedBox(height: AP.s3), _lineCard(l, line, changed)],
            const SizedBox(height: AP.s2),
            if (_lines.length < 100) Align(alignment: AlignmentDirectional.centerStart, child: AddChip(l.splitLines, onTap: () => setState(() => _lines.add(_SpendLine()..category = _lines.last.category)))),
            // With one line the figures at the top say it all.
            if (_lines.length > 1) ...[const SizedBox(height: AP.s2), TotalsCardLite([(l.netAmount, net), (l.vatLabel, tax), (l.totalAmount, net + tax)])],
            if (_rate != 500) Text(l.spendRateKept('${_rate / 100}'), style: TextStyle(color: AP.t2, fontSize: 13)),
            if (widget.editId case final editing?) ...[const SizedBox(height: AP.s2), _files(l, company, editing, picker)],
          ],
        );
    }
    final editing = widget.editId;
    return CompanyPage(
      title: editing == null ? (_bill ? l.actBill : l.actExpense) : (_bill ? l.editBill : l.editExpense),
      actions: (company) => [
        if (editing == null && !_bill)
          TextButton(
            onPressed: _busy || _reading ? null : () => _severalReceipts(context, ref, company.id),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48), foregroundColor: AP.link2, textStyle: const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['IBMPlexSansArabic'], fontSize: 13.5, fontWeight: FontWeight.w600)),
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(l.salesSeveralReceipts)),
          ),
      ],
      body: (company) {
        // The same tree before and after filling, so typing keeps its place.
        if (editing == null) return form(company);
        final path = sharedBooks(company.id, 'spend/$editing');
        return ApAsync<Json>(
          value: ref.watch(remoteProvider(path)),
          onRetry: () => ref.invalidate(remoteProvider(path)),
          data: (saved) {
            // Archived: it can be restored, as on the website, then changed.
            if (saved['lifecycleState'] == 'archived') return _Archived(companyId: company.id, documentId: editing, path: path);
            // Already in the books: as on the website, only a draft can be changed.
            final listed = rowsOf(ref.watch(remoteProvider('/books/${company.id}/spend')).value?['documents']);
            final status = listed.where((d) => d['id'] == editing).firstOrNull?['status'];
            if (status == 'paid' || status == 'unpaid') {
              return ApScroll(
                maxWidth: 640,
                children: [
                  ApMessage(title: l.spendPostedTitle, body: l.spendPostedBody, icon: TI.help),
                ],
              );
            }
            _fill(saved);
            return form(company);
          },
        );
      },
    );
  }
}

/// Two choices in one light bar, the current one raised.
class _Segments extends StatelessWidget {
  const _Segments({required this.labels, required this.selected, required this.onChanged});
  final List<(IconData?, String)> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: AP.surf3, borderRadius: BorderRadius.circular(14)),
    child: Row(
      children: [
        for (final (i, (icon, label)) in labels.indexed)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == selected,
              label: label,
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Container(
                    margin: const EdgeInsets.all(4),
                    padding: const EdgeInsets.symmetric(horizontal: AP.s2, vertical: 6),
                    decoration: BoxDecoration(color: i == selected ? AP.card : Colors.transparent, borderRadius: BorderRadius.circular(11)),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[Icon(icon, size: 17, color: i == selected ? AP.t1 : AP.t2), const SizedBox(width: 6)],
                        Flexible(child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, fontWeight: i == selected ? FontWeight.w600 : FontWeight.w500, color: i == selected ? AP.t1 : AP.t2))),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// One way to hand over a receipt: an icon with its words under it.
class _ScanWay extends StatelessWidget {
  const _ScanWay({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(14),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AP.tint, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 21, color: AP.link),
          ),
          const SizedBox(height: 7),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, height: 1.2, fontWeight: FontWeight.w500)),
        ],
      ),
    ),
  );
}

/// Net, VAT and total under the lines.
class TotalsCardLite extends StatelessWidget {
  const TotalsCardLite(this.rows, {super.key});
  final List<(String, int)> rows;
  @override
  Widget build(BuildContext context) => ApCard(
    padding: const EdgeInsets.all(AP.s4),
    child: Column(
      children: [
        for (final (label, value) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AP.s3,
                children: [
                  Text(label, style: TextStyle(color: AP.t2)),
                  Money(value, bold: true),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

/// An archived bill or expense: restore it to the drafts (the website's Restore), then it can be changed.
class _Archived extends ConsumerWidget {
  const _Archived({required this.companyId, required this.documentId, required this.path});
  final String companyId;
  final String documentId;
  final String path;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ApScroll(
      maxWidth: 640,
      children: [
        ApMessage(title: l.spendArchived, icon: TI.help),
        const SizedBox(height: AP.s3),
        ApButton(
          l.spendRestore,
          icon: TI.refresh,
          onPressed: () async {
            if (await attempt(context, () => ref.read(workspaceProvider).post(sharedBooks(companyId, 'spend/$documentId/restore'), const {}))) {
              ref.invalidate(remoteProvider(path));
            }
          },
        ),
      ],
    );
  }
}

/// One receipt in a batch: what was read from it, and whether it was saved.
class _Receipt {
  _Receipt(this.file);
  final PickedDocument file;
  String supplier = '';
  String reference = '';
  String description = '';
  int gross = 0;
  DateTime? date;
  String category = 'Other';
  String vat = 'standard';
  bool reading = true;
  String? state; // null, 'saved' or a reason it was not saved

  bool get complete => supplier.trim().length >= 2 && RegExp(r'^[A-Za-z0-9-]{2,30}$').hasMatch(reference.trim()) && gross > 0;
}

/// Several receipts read one after another and saved as draft expenses. Nothing reaches the books until
/// each one is checked and recorded, as with one receipt.
class _BulkReceipts extends ConsumerStatefulWidget {
  const _BulkReceipts(this.companyId);
  final String companyId;
  @override
  ConsumerState<_BulkReceipts> createState() => _BulkReceiptsState();
}

class _BulkReceiptsState extends ConsumerState<_BulkReceipts> {
  final _receipts = <_Receipt>[];
  String? _account;
  bool _busy = false;

  Future<void> _add(Future<PickedDocument?> Function() pick) async {
    final l = context.l10n;
    if (!await aiAllowed(context, ref) || !mounted) return;
    final file = await pick();
    if (file == null || !mounted) return;
    if (file.bytes.length > scanMaxBytes) return toast(context, l.scanTooLarge);
    final receipt = _Receipt(file);
    setState(() => _receipts.add(receipt));
    try {
      final answer = await ref.read(workspaceProvider).file(sharedBooks(widget.companyId, 'spend/extract'), file);
      final found = (answer['extraction'] as Map?) ?? const {};
      Object? value(String field) => (found[field] as Map?)?['value'];
      if (value('supplierName') case final String name) receipt.supplier = name;
      if (value('invoiceNumber') case final String number) receipt.reference = cleanReference(number);
      if (value('lineDescription') case final String text) receipt.description = text;
      if (value('grossMinor') case final num gross when gross > 0) receipt.gross = gross.toInt();
      receipt.vat = readVat(found);
      if (value('issueDate') case final String day) receipt.date = DateTime.tryParse(day);
      if (found['category'] case final String category when expenseCategories.contains(category)) receipt.category = category;
    } catch (_) {
      receipt.state = l.salesReceiptIncomplete;
    }
    if (mounted) setState(() => receipt.reading = false);
  }

  Future<void> _save(String? account) async {
    if (_busy) return;
    final l = context.l10n;
    if (account == null) return toast(context, l.chooseAccount);
    setState(() => _busy = true);
    final workspace = ref.read(workspaceProvider);
    var saved = 0;
    for (final r in _receipts.where((r) => r.state == null && r.complete)) {
      final (net, tax) = spendAmounts(r.gross, r.vat, true);
      final day = isoDay(r.date ?? DateTime.now());
      final payload = <String, dynamic>{
        'schemaVersion': 1,
        'spendKind': 'expense',
        'issueDate': day,
        'dueDate': day,
        'currency': 'AED',
        'supplierName': r.supplier.trim(),
        'supplierInvoiceNumber': r.reference.trim(),
        'standardRateBasisPoints': 500,
        'paymentAccount': account,
        'attachmentName': r.file.name,
        'reviewed': true,
        'lines': [
          {
            'description': r.description.trim().isEmpty ? r.supplier.trim() : r.description.trim(),
            'quantity': 1,
            'unitMinor': r.gross,
            'taxMinor': tax,
            'category': r.category,
            'vatTreatment': r.vat,
            'amountMode': r.vat == 'standard' ? 'inclusive' : 'exclusive',
          },
        ],
        'netMinor': net,
        'taxMinor': tax,
        'grossMinor': net + tax,
      };
      try {
        final partyId = await supplierIdFor(workspace, widget.companyId, r.supplier.trim(), r.category);
        final made = await workspace.post(sharedBooks(widget.companyId, 'spend/drafts'), {
          'apiVersion': 'v1',
          'spendKind': 'expense',
          // The same receipt sent again is saved once.
          'idempotencyKey': 'app-bulk-${r.reference.trim()}-${r.gross}-$day',
          'partyId': partyId,
          'payload': payload,
        });
        final id = made['documentId'] as String? ?? (made['document'] as Map?)?['id'] as String?;
        if (id != null) {
          try {
            await workspace.file(sharedBooks(widget.companyId, 'documents/$id/attachments'), r.file);
          } catch (_) {}
        }
        r.state = 'saved';
        saved++;
      } catch (e) {
        r.state = l.salesNotSaved;
      }
      if (mounted) setState(() {});
    }
    if (!mounted) return;
    Navigator.of(context).pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final picker = ref.watch(licencePickerProvider);
    final books = ref.watch(remoteProvider('/books/${widget.companyId}')).value;
    final accounts = {for (final a in rowsOf(books?['bank'])) '${a['code']}': '${a['name']}'};
    final account = _account ?? accounts.keys.firstOrNull;
    final ready = _receipts.where((r) => !r.reading && r.state == null && r.complete).length;
    final reading = _receipts.any((r) => r.reading);
    return SheetForm(
      children: [
        Text(l.salesBulkIntro, style: TextStyle(color: AP.t2, fontSize: 13.5, height: 1.45)),
        PickField<String>(label: l.paidFrom, value: account, options: accounts, onChanged: (c) => setState(() => _account = c)),
        if (_receipts.isNotEmpty)
          CardList([
            for (final r in _receipts)
              ApRow(
                title: r.supplier.isEmpty ? r.file.name : r.supplier,
                subtitle: r.reading
                    ? l.readingReceipt
                    : r.state == 'saved'
                        ? l.savedRecordNext
                        : r.state ?? (r.complete ? joined([r.reference, r.category]) : l.salesReceiptIncomplete),
                icon: r.state == 'saved' ? TI.checkCircle : TI.expenses,
                trailing: r.gross > 0 ? Money(r.gross, bold: true) : null,
              ),
          ]),
        if (picker.hasCamera) ApButton(l.choosePhoto, icon: TI.image, kind: BtnKind.secondary, onPressed: _busy ? null : () => _add(picker.gallery)),
        Row(
          children: [
            if (picker.hasCamera) ...[
              Expanded(child: ApButton(l.photographReceipt, icon: TI.camera, kind: BtnKind.secondary, onPressed: _busy ? null : () => _add(picker.camera))),
              const SizedBox(width: AP.s2),
            ],
            Expanded(child: ApButton(l.salesAddReceipt, icon: TI.upload, kind: BtnKind.secondary, onPressed: _busy ? null : () => _add(picker.file))),
          ],
        ),
        ApButton(l.salesSaveDrafts(ready), icon: TI.check, loading: _busy, onPressed: ready == 0 || reading ? null : () => _save(account)),
      ],
    );
  }
}
