import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../core/env.dart';
import 'firm_access.dart' show FirmAccess;

class Company {
  const Company({required this.id, required this.name, this.jurisdiction, this.licenceExpiry, this.firm});
  final String id;
  final String name;
  final String? jurisdiction;
  final DateTime? licenceExpiry;

  /// What the firm that looks after it leaves open; null when there is no firm.
  final FirmAccess? firm;

  factory Company.fromJson(Map<String, dynamic> j) => Company(
    id: j['id'] as String,
    name: j['name'] as String,
    jurisdiction: j['jurisdiction'] as String?,
    licenceExpiry: DateTime.tryParse(j['licenceExpiry'] as String? ?? ''),
    firm: FirmAccess.read(j['firm']),
  );

  /// Whole days from [today] to the licence expiry; negative once expired.
  int? licenceDaysLeft(DateTime today) {
    final e = licenceExpiry;
    if (e == null) return null;
    return DateTime.utc(e.year, e.month, e.day).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  }
}

/// Companies added while trying the demo; gone when the app closes.
final demoAdded = <Company>[];

/// Sample data for demo mode only (no API_BASE).
List<Company> demoCompanies() => [
  Company(id: 'demo-1', name: 'Al Noor Trading LLC', jurisdiction: 'Dubai', licenceExpiry: DateTime.now().add(const Duration(days: 39))),
  Company(id: 'demo-2', name: 'Al Noor Services FZE', jurisdiction: 'RAKEZ', licenceExpiry: DateTime.now().add(const Duration(days: 240))),
  ...demoAdded,
];

/// Dropped when nothing shows it (sign-out leaves every screen), so one account's
/// companies can never appear under another.
final companiesProvider = FutureProvider.autoDispose<List<Company>>((ref) async {
  if (!Env.hasApi) return demoCompanies();
  final j = await ref.watch(apiClientProvider).send('/companies');
  return [for (final c in j['companies'] as List) Company.fromJson(c as Map<String, dynamic>)];
}, retry: (_, _) => null);

class SelectedCompany extends Notifier<String?> {
  @override
  String? build() => null;
  void select(String id) => state = id;
}

final selectedCompanyIdProvider = NotifierProvider.autoDispose<SelectedCompany, String?>(SelectedCompany.new);

/// The chosen company, or the first one.
final currentCompanyProvider = Provider.autoDispose<Company?>((ref) {
  final all = ref.watch(companiesProvider).value ?? const [];
  final id = ref.watch(selectedCompanyIdProvider);
  return all.where((c) => c.id == id).firstOrNull ?? all.firstOrNull;
});
