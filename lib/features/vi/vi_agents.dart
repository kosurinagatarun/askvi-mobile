import 'package:flutter/material.dart';

/// The three AI teammates shown on the website. Only a name and a small photo are added to
/// the chat; the answer itself still comes from Vi, unchanged.
enum ViAgent {
  akash('Akash', 'assets/photos/agents/akash.webp', Color(0xFF16A34A)),
  raya('Raya', 'assets/photos/agents/raya.webp', Color(0xFFEA7A12)),
  sarah('Sarah', 'assets/photos/agents/sarah.webp', Color(0xFF2563EB));

  const ViAgent(this.name, this.photo, this.colour);
  final String name;
  final String photo;
  final Color colour;

  String get fullName => 'AI $name';

  /// What the thinking line says while this teammate works.
  String working(bool arabic) => switch (this) {
    akash => arabic ? 'يراجع دفاترك' : 'Reading your books',
    raya => arabic ? 'يراجع الرواتب' : 'Checking payroll',
    sarah => arabic ? 'تراجع الامتثال' : 'Checking compliance',
  };
}

final _payroll = RegExp(
  r'payroll|salary|salaries|wps|gratuity|end of service|leave|payslip|employee|staff|wage|'
  r'رواتب|راتب|مكافأة|إجازة|موظف',
  caseSensitive: false,
);
final _compliance = RegExp(
  r'complian|vat|corporate tax|\bct\b|trade licen|licen[sc]e|visa|emirates id|labou?r card|'
  r'expir|renew|penalt|fta|ejari|insurance|mohre|esr|ubo|'
  r'ضريب|رخصة|تأشيرة|هوية|تجديد|غرام|امتثال',
  caseSensitive: false,
);
final _accounting = RegExp(
  r'invoice|bill|expense|revenue|sales|profit|loss|balance|ledger|book|journal|bank|'
  r'receivable|payable|customer|supplier|vendor|quote|cash|report|reconcil|'
  r'فاتورة|مصروف|إيراد|أرباح|حساب|دفتر|عميل|مورد',
  caseSensitive: false,
);

/// Which teammate a question belongs to, or null (then Vi answers as today, with no name).
/// Payroll words win over compliance (gratuity and leave are payroll), compliance over accounting.
ViAgent? pickViAgent(String question) {
  if (_payroll.hasMatch(question)) return ViAgent.raya;
  if (_compliance.hasMatch(question)) return ViAgent.sarah;
  if (_accounting.hasMatch(question)) return ViAgent.akash;
  return null;
}

/// A small round photo.
class ViAgentFace extends StatelessWidget {
  const ViAgentFace(this.agent, {super.key, this.size = 22});
  final ViAgent agent;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipOval(
      child: Image.asset(
        agent.photo,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: (size * 3).round(),
      ),
    ),
  );
}
