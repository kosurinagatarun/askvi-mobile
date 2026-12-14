import '../../design/widgets.dart';
import '../../l10n/l10n.dart';

String deadlineLabel(AppLocalizations l, Object? kind, [Object? fallback]) => switch (kind) {
  'licence_expiry' => l.kindLicence,
  'establishment_card_expiry' => l.kindEstablishment,
  'passport_expiry' => l.kindPassport,
  'visa_expiry' => l.kindVisa,
  'emirates_id_expiry' => l.kindEid,
  'corporate_tax_filing_due' => l.kindCt,
  'vat_return_due' => l.kindVat,
  _ => fallback is String && fallback.isNotEmpty ? fallback : l.kindOther,
};

/// The kinds a person can choose when uploading, in the order offered.
const uploadTypes = [
  'trade_licence',
  'certificate_of_incorporation',
  'moa_aoa',
  'board_resolution',
  'power_of_attorney',
  'share_certificate',
  'establishment_card',
  'vat_certificate',
  'corporate_tax_certificate',
  'lease_ejari',
  'passport',
  'emirates_id',
  'visa',
  'other',
];

String documentLabel(AppLocalizations l, Object? type) => switch (type) {
  'trade_licence' => l.docTradeLicence,
  'certificate_of_incorporation' => l.docIncorporation,
  'moa_aoa' || 'corporate_shareholder_moa' => l.docMoa,
  'board_resolution' => l.docResolution,
  'power_of_attorney' => l.docPoa,
  'share_certificate' => l.docShareCert,
  'establishment_card' => l.docEstablishment,
  'vat_certificate' => l.docVat,
  'corporate_tax_certificate' => l.docCt,
  'lease_ejari' => l.docLease,
  'passport' => l.docPassport,
  'emirates_id' => l.docEid,
  'visa' => l.docVisa,
  _ => l.docOther,
};

const requestTypes = [
  'licence_renewal',
  'licence_amendment',
  'shareholder_change',
  'manager_change',
  'activity_addition',
  'liquidation',
  'tax_support',
  'document_support',
  'other',
];

String requestTypeLabel(AppLocalizations l, Object? type) => switch (type) {
  'licence_amendment' => l.reqAmendment,
  'licence_renewal' => l.reqRenewal,
  'shareholder_change' => l.reqShareholder,
  'manager_change' => l.reqManager,
  'activity_addition' => l.reqActivity,
  'liquidation' => l.reqLiquidation,
  'tax_support' => l.reqTax,
  'document_support' => l.reqDocument,
  _ => l.reqOther,
};

ApBadge statusBadge(AppLocalizations l, Object? status) => switch (status) {
  'draft' => ApBadge(l.statusDraft),
  'submitted' => ApBadge(l.statusSubmitted, kind: BadgeKind.info),
  'assigned' => ApBadge(l.statusAssigned, kind: BadgeKind.info),
  'waiting_for_customer' => ApBadge(l.statusWaiting, kind: BadgeKind.warn),
  'ready_for_review' => ApBadge(l.statusReview, kind: BadgeKind.info),
  'completed' => ApBadge(l.statusCompleted, kind: BadgeKind.pos),
  'cancelled' => ApBadge(l.statusCancelled),
  _ => ApBadge(l.statusProgress, kind: BadgeKind.info),
};

String roleLabel(AppLocalizations l, Object? role) => switch (role) {
  'shareholder' => l.roleShareholder,
  'manager' => l.roleManager,
  'director' => l.roleDirector,
  'employee' => l.roleEmployee,
  'owner' => l.roleOwner,
  'ubo' || 'beneficial_owner' => l.roleUbo,
  'partner' => l.rolePartner,
  'investor' => l.roleInvestor,
  'signatory' => l.roleSignatory,
  'accountant' => l.roleAccountant,
  'compliance_manager' => l.roleCompliance,
  _ => '$role',
};
