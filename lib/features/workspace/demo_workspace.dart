import '../company/companies.dart';
import '../company/intake.dart';
import 'workspace.dart';

String _in(int days) => DateTime.now().add(Duration(days: days)).toIso8601String().substring(0, 10);

/// Sample data for demo mode only (no API_BASE). Changes live until the app closes.
class DemoWorkspace implements Workspace {
  final _documents = <Json>[
    {'id': 'doc-1', 'type': 'trade_licence', 'filename': 'trade-licence.pdf', 'size': 214000, 'createdAt': _in(-40)},
    {'id': 'doc-2', 'type': 'moa_aoa', 'filename': 'memorandum.pdf', 'size': 881000, 'createdAt': _in(-90)},
  ];
  final _requests = <Json>[
    {
      'id': 'req-1',
      'number': 'AV-REQ-DEMO0001',
      'companyId': 'demo-1',
      'companyName': 'Al Noor Trading LLC',
      'type': 'licence_renewal',
      'title': 'Renew the trade licence',
      'status': 'waiting_for_customer',
      'latestUpdate': 'Please send the tenancy contract.',
      'createdAt': _in(-3),
    },
  ];
  bool _unread = true;
  bool _referrerJoined = false;
  String? _referredBy;

  Json _referrals() {
    const rule = "You earn 20% of what each referred customer pays in their first 12 months.";
    final base = {'referredBy': _referredBy, 'canEnterCode': _referredBy == null, 'rule': rule};
    if (!_referrerJoined) return {'joined': false, ...base};
    return {
      'joined': true,
      ...base,
      'referrer': {
        'code': 'SARA24',
        'name': 'Sara Mansour',
        'status': 'active',
        'link': 'https://askvi.ae/r/SARA24',
        'shareText': 'I use AskVi for my UAE company. Sign up with my link: https://askvi.ae/r/SARA24 (or enter code SARA24 in the app).',
        'playStoreUrl': 'https://play.google.com/store/apps/details?id=ae.askvi.app&referrer=askvi_ref%3DSARA24',
      },
      'counts': {'visits': 14, 'appTaps': 3, 'signedUp': 2, 'appSignUps': 1, 'paying': 1, 'invites': 1},
      'paidTotalAed': 349,
      'rewardsAed': {'pending': 69.8, 'approved': 0, 'paid': 0},
      'people': [
        {'name': 'Omar H.', 'email': 'om•••@example.com', 'channel': 'link', 'platform': 'web', 'status': 'paid', 'signedUpAt': _in(-20), 'firstPaidAt': _in(-18),
          'paidTotal': 349, 'payments': [{'amount': 349, 'paidAt': _in(-18), 'plan': 'books', 'cycle': 'monthly'}], 'rewardTotal': 69.8, 'rewardStatus': 'pending'},
        {'name': 'Lina S.', 'email': 'li•••@example.com', 'channel': 'code', 'platform': 'android', 'status': 'signed_up', 'signedUpAt': _in(-2), 'firstPaidAt': null,
          'paidTotal': 0, 'payments': [], 'rewardTotal': 0, 'rewardStatus': 'none'},
      ],
      'invites': [{'email': 'fa•••@example.com', 'createdAt': _in(-5), 'joined': false}],
    };
  }

  @override
  Future<Json> get(String path) async {
    final uri = Uri.parse(path);
    final parts = uri.pathSegments;
    if (path == '/profile') return {'email': 'sara@example.com', 'name': 'Sara Mansour', 'phone': '+971501234567'};
    if (path == '/notification-settings') return {'requests': true, 'tickets': true, 'dates': true};
    if (path == '/referrals') return _referrals();
    if (parts.isNotEmpty && parts.first == 'payroll') return _payroll(uri);
    if (parts.isNotEmpty && parts.first == 'tickets') return _tickets(parts);
    if (parts.isNotEmpty && parts.first == 'billing') {
      return {
        'companies': [
          {'id': 'c1', 'name': 'Al Noor Trading LLC', 'plan': {'tier': 'business', 'store': 'card', 'active': true, 'state': 'paid', 'cycle': 'yearly', 'periodEnd': _in(200), 'paymentFailed': false},
            'usage': {'plan': 'business', 'meterOn': true, 'invoices': {'used': 18, 'limit': null, 'remaining': null}, 'aiRequests': {'used': 142, 'limit': 500, 'remaining': 358}, 'aiActions': {'used': 61, 'limit': 500, 'remaining': 439}},
            'card': {'brand': 'visa', 'last4': '4417', 'expMonth': 8, 'expYear': 2028},
            'invoices': [{'number': 'AV-2026-0112', 'date': '2026-01-01', 'amountMinor': 418800, 'currency': 'AED', 'status': 'paid'}]},
          {'id': 'c2', 'name': 'Al Noor Services FZE', 'plan': {'tier': 'business', 'store': 'trial', 'active': true, 'state': 'trial', 'cycle': null, 'periodEnd': _in(23), 'paymentFailed': false}, 'trialEndsAt': _in(23),
            'usage': {'plan': 'business', 'meterOn': true, 'invoices': {'used': 2, 'limit': null, 'remaining': null}, 'aiRequests': {'used': 9, 'limit': 500, 'remaining': 491}, 'aiActions': {'used': 0, 'limit': 500, 'remaining': 500}}},
        ],
      };
    }
    if (parts.isNotEmpty && parts.first == 'inbox') {
      if (uri.queryParameters['email'] != null) return {'preset': {'id': 'titan', 'label': 'Titan', 'host': 'imap.titan.email', 'port': 993, 'help': 'Use your full email address and its usual password.'}};
      return {
        'allowed': true,
        'presets': [
          {'id': 'titan', 'label': 'Titan', 'host': 'imap.titan.email', 'port': 993, 'help': 'Use your full email address and its usual password.'},
          {'id': 'gmail', 'label': 'Gmail / Google Workspace', 'host': 'imap.gmail.com', 'port': 993, 'help': 'Use an app password, not your normal password.'},
        ],
        'connections': [{'id': 'm1', 'email': 'info@alnoor.example', 'host': 'imap.titan.email', 'status': 'active', 'lastError': null, 'lastCheckedAt': _in(0)}],
        'briefs': [
          {'id': 'b1', 'date': _in(0).substring(0, 10), 'mailCount': 12, 'summary': 'Al Noor asks for a quote by Thursday and DEWA sent a bill due 20 Dec.', 'items': [
            {'category': 'customer', 'from': 'Al Noor Trading', 'subject': 'Quote for 20 units', 'summary': 'Al Noor Trading asks for a quote for 20 units by Thursday.', 'action': 'reply', 'urgent': false},
            {'category': 'money', 'from': 'DEWA', 'subject': 'November bill', 'summary': 'DEWA electricity bill is due for payment.', 'action': 'add_bill', 'amount': 'AED 1,240.50', 'dueDate': '2026-12-20', 'urgent': false},
            {'category': 'government', 'from': 'FTA', 'subject': 'VAT return', 'summary': 'VAT return for the period ending 31 Dec must be filed by 28 Jan.', 'action': 'add_deadline', 'dueDate': '2027-01-28', 'urgent': false},
          ]},
        ],
      };
    }
    if (parts.length == 3 && parts.first == 'companies' && parts.last == 'delete') return {'canDelete': true, 'isOwner': true, 'blockers': <String>[]};
    if (path.contains('/api/accounting/') || parts.first == 'books') return _books(parts);
    switch (parts.first) {
      case 'chats' when parts.length == 1:
        return {
          'chats': [
            {'id': 'chat-1', 'kind': 'company', 'companyId': 'demo-1', 'title': 'When does the licence expire?', 'updatedAt': _in(-1)},
            {'id': 'chat-2', 'kind': 'all', 'companyId': null, 'title': 'What is due this month?', 'updatedAt': _in(-4)},
          ],
        };
      case 'chats' || 'conversations':
        if (parts.length == 2 && parts[1] == 'confirm') return {'kind': 'payroll_run', 'period': '2026-12', 'companyName': 'Al Noor Trading LLC'};
        return {
          'messages': [
            {'role': 'user', 'text': 'When does the licence expire?'},
            {'role': 'assistant', 'text': 'The trade licence expires in **39 days**. I can ask an advisor to renew it.'},
          ],
        };
      case 'home':
        return {
          'partial': false,
          'attention': [
            {
              'companyId': 'demo-1',
              'companyName': 'Al Noor Trading LLC',
              'band': 'urgent',
              'kind': 'licence_expiry',
              'title': 'Licence expiry',
              'dueDate': _in(39),
              'days': 39,
            },
            {
              'companyId': 'demo-2',
              'companyName': 'Al Noor Services FZE',
              'band': 'upcoming',
              'kind': 'visa_expiry',
              'title': 'Residence visa expiry',
              'dueDate': _in(120),
              'days': 120,
              'person': 'Sample Person',
            },
          ],
        };
      case 'companies' when parts.length == 2:
        final company = demoCompanies().where((c) => c.id == parts[1]).firstOrNull;
        return {
          'canEdit': true,
          'company': {
            'id': parts[1],
            'name': company?.name,
            'jurisdiction': company?.jurisdiction,
            'legalForm': 'LLC',
            'licenceNumber': '123456',
            'licenceExpiry': company?.licenceExpiry?.toIso8601String().substring(0, 10),
          },
          'activities': ['General trading'],
          'vat': {
            'status': 'registered', 'trn': '100445822100003', 'frequency': 'quarterly',
            'returns': [
              {'periodStart': '2026-10-01', 'periodEnd': '2026-12-31', 'dueDate': _in(49).substring(0, 10), 'days': 49, 'status': 'upcoming', 'filedOn': null},
              {'periodStart': '2026-07-01', 'periodEnd': '2026-09-30', 'dueDate': '2026-10-28', 'days': -43, 'status': 'filed', 'filedOn': '2026-10-22'},
            ],
          },
          'people': [
            {'name': 'Sample Owner', 'role': 'shareholder', 'ownership': 100},
            {'name': 'Sample Person', 'role': 'employee', 'jobTitle': 'Accountant'},
          ],
          'parties': [
            {'id': 'p-1', 'name': 'Sample Owner', 'kind': 'individual', 'roles': ['shareholder', 'manager'], 'ownership': 100, 'jobTitle': null},
            {'id': 'p-2', 'name': 'Sample Person', 'kind': 'individual', 'roles': ['employee'], 'ownership': null, 'jobTitle': 'Accountant'},
          ],
          'deadlines': [
            {'kind': 'licence_expiry', 'dueDate': _in(39), 'days': 39},
          ],
        };
      case 'companies' when parts.length == 3:
        return {'documents': _documents, 'total': _documents.length, 'hasMore': false};
      case 'requests' when parts.length == 1:
        return {'requests': _requests};
      case 'requests' when parts.length == 2:
        final request = _requests.firstWhere((r) => r['id'] == parts[1], orElse: () => _requests.first);
        return {
          ...request,
          'asked': 'Please renew our trade licence before it expires.',
          'items': [
            {'id': 'item-1', 'type': 'information', 'label': 'Office address', 'status': 'requested'},
          ],
          'updates': [
            {'body': 'Please send the tenancy contract.', 'at': _in(-1)},
          ],
          'files': [],
        };
      case 'notifications':
        return {
          'unread': _unread ? 1 : 0,
          'items': [
            {
              'id': 'n-1',
              'title': 'Your advisor needs something',
              'body': 'Renew the trade licence',
              'read': !_unread,
              'createdAt': _in(-1),
              'target': {'kind': 'request', 'id': 'req-1'},
            },
          ],
        };
      case 'settings':
        return {
          'canEdit': true,
          'profile': {'mobile': '+971501234567', 'address': 'Dubai', 'logo': null},
          'team': [
            {'id': 't-1', 'email': 'accounts@example.com', 'role': 'Accountant'},
          ],
        };
      case 'account':
        return {'erased': ['Al Noor Trading LLC'], 'leaving': <String>[], 'staff': false};
      case 'voice':
        return {'show': true, 'problem': null};
      case 'team':
        return {
          'invitationEnabled': true,
          'canManage': true,
          'team': [
            {'id': 'm-1', 'kind': 'owner', 'email': 'owner@example.com', 'accessRole': 'owner', 'status': 'active', 'canRevoke': false},
            {'id': 'g-1', 'kind': 'grant', 'email': 'accounts@example.com', 'accessRole': 'accountant', 'status': 'active', 'userId': 'u-2', 'canRevoke': true},
            {'id': 'i-1', 'kind': 'invitation', 'email': 'pro@example.com', 'accessRole': 'manager', 'status': 'pending', 'canRevoke': true},
          ],
        };
    }
    return {};
  }

  Json _books(List<String> parts) {
    final invoice = {
      'id': 'inv-1',
      'number': 'INV-0007',
      'customer': 'Gulf Star Supplies LLC',
      'issueDate': _in(-12),
      'dueDate': _in(18),
      'total': 525000,
      'remaining': 525000,
      'status': 'unpaid',
    };
    if (parts.contains('vat201')) {
      return {
        'report': {
          'box8Total': {'amountMinor': 4200000},
          'box3ZeroRated': {'amountMinor': 0},
          'box4Exempt': {'amountMinor': 0},
          'box11Total': {'amountMinor': 1300000},
          'box12DueMinor': 210000,
          'box13RecoverableMinor': 65000,
          'box14PayableMinor': 145000,
        },
      };
    }
    if (parts.contains('pdf')) return {'fileName': 'INV-0007.pdf', 'data': 'JVBERi0xLjQ='};
    if (parts.contains('journals')) {
      return {
        'openPeriod': {'id': 'period-1'},
        'journals': [
          {
            'entryDate': _in(-12),
            'partyName': 'Gulf Star Supplies LLC',
            'documentRef': 'INV-0007',
            'sourceKind': 'invoice',
            'lines': [
              {'accountCode': '1100', 'debitMinor': '525000', 'creditMinor': '0'},
              {'accountCode': '4000', 'debitMinor': '0', 'creditMinor': '525000'},
            ],
          },
        ],
      };
    }
    if (parts.contains('accounts')) {
      return {
        'accounts': [
          {'code': '1000', 'name': 'Current account', 'active': true},
          {'code': '5000', 'name': 'Direct costs', 'active': true},
        ],
      };
    }
    if (parts.contains('items')) {
      return {
        'items': [
          {'name': 'Consulting day', 'sku': 'CONS-1', 'type': 'Service', 'sellingPrice': '1000.00', 'status': 'active'},
        ],
      };
    }
    if (parts.contains('estimates')) {
      return {
        'estimates': [
          {
            'id': 'est-1',
            'number': 'EST-1001',
            'customerId': 'cus-1',
            'issueDate': _in(-5),
            'status': 'issued',
            'lines': [
              {'id': 'l1', 'description': 'Set-up work', 'quantity': '2', 'unitPrice': '500', 'discount': '0.00', 'vatTreatment': 'standard'},
            ],
          },
        ],
      };
    }
    if (parts.contains('contacts')) {
      return {
        'contacts': [
          {'id': 'cus-1', 'legalName': 'Gulf Star Supplies LLC', 'email': 'accounts@example.com', 'phone': '+971501234567', 'addressLine': 'Deira, Dubai'},
        ],
      };
    }
    if (parts.contains('invoices')) {
      if (parts.length == 3) return {'canDraft': true, 'canPost': true, 'invoices': [invoice]};
      return {
        ...invoice,
        'canPost': true,
        'net': 500000,
        'tax': 25000,
        'lines': [
          {'description': 'Consulting, November', 'quantity': 5, 'unit': 100000, 'tax': 25000},
        ],
      };
    }
    if (parts.contains('spend')) {
      if (parts.last == 'b-2') {
        return {
          'headRevision': 1,
          'payload': {
            'spendKind': 'bill', 'issueDate': _in(-1), 'dueDate': _in(29), 'supplierName': 'Marina Print House', 'supplierInvoiceNumber': 'MPH-18',
            'standardRateBasisPoints': 500, 'paymentAccount': null, 'attachmentName': 'print.pdf',
            'lines': [
              {'description': 'Brochures', 'quantity': 1, 'unitMinor': 52500, 'taxMinor': 2500, 'category': 'Printing', 'vatTreatment': 'standard', 'amountMode': 'inclusive'},
            ],
          },
        };
      }
      return {
        'canDraft': true,
        'canPost': true,
        'documents': [
          {'id': 'b-1', 'remaining': 1050000, 'kind': 'bill', 'supplier': 'Desert Office Rentals', 'category': 'Rent', 'issueDate': _in(-8), 'total': 1050000, 'status': 'unpaid'},
          {'id': 'b-2', 'kind': 'bill', 'supplier': 'Marina Print House', 'category': 'Printing', 'issueDate': _in(-1), 'total': 52500, 'status': 'saved'},
          {'id': 'e-1', 'kind': 'expense', 'supplier': 'City Stationery', 'category': 'Office supplies', 'issueDate': _in(-3), 'total': 21000, 'status': 'paid'},
        ],
      };
    }
    if (parts.contains('bank') && parts.length == 4) {
      return {
        'balance': 8740000,
        'entries': [
          {'date': _in(-2), 'party': 'City Stationery', 'ref': 'E-102', 'in': 0, 'out': 21000, 'balance': 8740000},
          {'date': _in(-6), 'party': 'Gulf Star Supplies LLC', 'ref': 'INV-0006', 'in': 315000, 'out': 0, 'balance': 8761000},
        ],
      };
    }
    const owed = {'total': 525000, 'current': 525000, 'days30': 0, 'days60': 0, 'days90': 0, 'older': 0};
    return {
      'from': '${DateTime.now().year}-01-01',
      'to': _in(0),
      'profit': {'income': 4200000, 'expense': 1300000, 'net': 2900000},
      'balance': {'assets': 9265000, 'liabilities': 1195000, 'equity': 8070000, 'balances': true},
      'receivable': owed,
      'payable': {...owed, 'total': 1050000, 'current': 1050000},
      'bank': [
        {'code': '1000', 'name': 'Cash and bank', 'balance': 8740000},
      ],
    };
  }

  Json _payroll(Uri uri) {
    final parts = uri.pathSegments;
    final month = _in(0).substring(0, 7);
    if (parts.contains('inputs')) {
      return {
        'employees': [
          {
            'id': 'emp-1', 'name': 'Priya Menon', 'overtimeEligible': true,
            'input': {'employeeId': 'emp-1', 'dayOtHours': 0, 'nightOtHours': 0, 'bonus': '500.00', 'unpaidLeaveDays': 0, 'include': true, 'extras': [], 'deductions': []},
            'salary': {'basic': '8000.00', 'housing': '3000.00', 'transport': '1000.00'},
          },
        ],
      };
    }
    if (parts.contains('payments')) {
      return {
        'period': month, 'canRecord': true, 'canReview': true, 'canDownload': true,
        'payable': 1250000, 'reported': 0, 'verified': 0, 'unpaid': 1250000,
        'employees': [
          {'id': 'emp-1', 'name': 'Priya Menon', 'net': 1250000, 'status': 'unpaid'},
        ],
        'methods': [
          {'value': 'wps_bank', 'label': 'WPS bank transfer'},
        ],
        'payments': [
          {'id': 'pay-1', 'date': _in(-2), 'method': 'WPS bank transfer', 'provider': 'Emirates NBD', 'reference': 'SAL-11', 'amount': 1250000, 'status': 'reported', 'mine': false, 'note': '', 'proof': 'transfer-confirmation.pdf', 'proofUrl': 'https://example.test/proof.pdf'},
        ],
        'issues': [
          {'level': 'warning', 'scope': 'Priya Menon', 'message': 'Paid outside WPS, not included in the file'},
        ],
      };
    }
    if (parts.contains('employees') && parts.length > 3) {
      return {
        'employee': {
          'employeeNo': 'AV-0001', 'fullName': 'Priya Menon', 'nationality': 'India', 'status': 'active', 'joiningDate': _in(-900), 'jobTitle': 'Accountant',
          'department': 'Finance', 'jurisdiction': 'mainland', 'contractType': 'full_time', 'hoursPerDay': '8', 'overtimeEligible': true, 'payMethod': 'wps_bank',
          'agentRoutingCode': '123456789', 'gratuityEligible': true, 'leaveBalanceDays': '12.00', 'pensionApplicable': false, 'altEosScheme': false,
          'basic': '8000.00', 'housing': '3000.00', 'transport': '1000.00', 'other': '0.00', 'salaryEffectiveFrom': _in(-900),
        },
        'ibanMasked': 'AE•• •••• 4321',
        'hasPersonId': true,
      };
    }
    if (parts.contains('employees')) {
      return {
        'canEdit': true,
        'employees': [
          {
            'id': 'emp-1', 'number': 'AV-0001', 'name': 'Priya Menon', 'jobTitle': 'Accountant', 'status': 'active', 'joined': _in(-900),
            'salary': {'basic': 800000, 'housing': 300000, 'transport': 100000, 'other': 0, 'total': 1200000},
          },
        ],
      };
    }
    if (parts.last == 'settings') {
      return {
        'canEdit': true, 'canManage': true,
        'settings': {'jurisdiction': 'mainland', 'employerWpsId': '1234567890123', 'employerRoutingCode': '123456789', 'bankName': 'Emirates NBD', 'divisor': '30', 'dayOtRate': '1.25', 'nightOtRate': '1.5', 'deductionCapPct': '50'},
        'team': [
          {'userId': 'u1', 'email': 'owner@alnoor.example', 'you': true, 'invited': false, 'role': 'owner', 'assignable': ['payroll_admin', 'finance_reviewer', 'owner']},
          {'userId': 'u2', 'email': 'accounts@alnoor.example', 'you': false, 'invited': true, 'role': 'finance_reviewer', 'assignable': ['payroll_admin', 'finance_reviewer']},
        ],
      };
    }
    if (parts.contains('gratuity')) {
      if (uri.queryParameters.containsKey('join')) return {'amount': 1400000, 'years': '2.50', 'capped': false, 'message': null};
      return {
        'total': 1400000,
        'setAside': 1000000,
        'canSetAside': true,
        'rows': [
          {'name': 'Priya Menon', 'joined': _in(-900), 'basic': 800000, 'years': '2.47', 'amount': 1400000, 'message': null},
        ],
      };
    }
    if (parts.contains('runs') && parts.last == 'payslips') {
      return {
        'period': month,
        'approved': true,
        'payslips': [
          {
            'employeeId': 'emp-1', 'name': 'Priya Menon', 'number': 'AV-0001', 'jobTitle': 'Accountant', 'department': 'Finance',
            'method': 'Bank transfer', 'account': 'AE•• •••• 4821',
            'earnings': [{'label': 'Basic salary', 'amount': 1200000}, {'label': 'Bonus', 'amount': 50000}],
            'deductions': [], 'totalEarnings': 1250000, 'totalDeductions': 0, 'net': 1250000,
          },
        ],
      };
    }
    if (parts.contains('runs')) {
      return {
        'id': 'run-1', 'period': month, 'version': 1, 'status': 'calculated', 'due': _in(20), 'canCalculate': false, 'canApprove': true, 'canEditInputs': true, 'approved': true, 'canCorrect': true, 'correctionNote': null,
        'totals': {'employees': 1, 'grossRegular': 1200000, 'additions': 50000, 'deductions': 0, 'net': 1250000},
        'lines': [
          {'employeeId': 'emp-1', 'name': 'Priya Menon', 'number': 'AV-0001', 'grossRegular': 1200000, 'net': 1250000, 'warnings': []},
        ],
        'excluded': [],
      };
    }
    return {
      'canPrepare': true,
      'periods': [month],
      'activeEmployees': 1,
      'gratuity': 1400000,
      'runs': [
        {'id': 'run-1', 'period': month, 'version': 1, 'status': 'calculated', 'employees': 1, 'net': 1250000, 'due': _in(20)},
      ],
    };
  }

  Json _tickets(List<String> parts) {
    if (parts.length > 2 && parts[1] == 'files') return {'url': 'https://console.askvi.ae/api/files/token'};
    final ticket = {
      'id': 'tkt-1',
      'number': 'AV-TKT-1A2B3C4D',
      'subject': 'Invoice total looks wrong',
      'category': 'books',
      'status': 'waiting_customer',
      'company': 'Al Noor Trading LLC',
      'lastActivityAt': _in(-1),
    };
    if (parts.length == 1) return {'tickets': [ticket]};
    return {
      ...ticket,
      'canReply': true,
      'canClose': true,
      'canReopen': false,
      'canRate': false,
      'messages': [
        {'id': 'm1', 'mine': true, 'from': 'customer', 'body': 'The VAT on INV-0007 seems too high.', 'at': _in(-2)},
        {'id': 'm2', 'mine': false, 'from': 'staff', 'name': 'Sara, AskVi', 'body': 'Could you send us the invoice?', 'at': _in(-1)},
      ],
      'files': [
        {'id': 'f1', 'name': 'inv-0007.pdf'},
      ],
    };
  }

  @override
  Future<void> ticketFile(String ticketId, PickedDocument document, {String? messageId}) async {}

  @override
  Future<Json> put(String path, Json body) async => {'saved': true};

  @override
  Future<Json> patch(String path, Json body) async => {'saved': true};

  @override
  Future<Json> file(String path, PickedDocument document) async => {
    'extraction': {
      'supplierName': {'value': 'City Stationery'},
      'invoiceNumber': {'value': 'CS-1042'},
      'lineDescription': {'value': 'Paper and pens'},
      'grossMinor': {'value': 21000},
      'issueDate': {'value': _in(-3)},
      'category': 'Office supplies',
    },
  };

  @override
  Future<Json> post(String path, Json body, {Duration? wait}) async {
    if (path == '/tickets') return {'id': 'tkt-1'};
    if (path == '/referrals/join') {
      _referrerJoined = true;
      return {'ok': true, 'code': 'SARA24'};
    }
    if (path == '/referrals/claim') {
      final code = '${body['code']}';
      if (code == 'SARA24') return {'ok': false, 'result': 'own_code', 'message': 'That is your own code. Share it with others instead.'};
      if (code != 'RAVI88') return {'ok': false, 'result': 'unknown_code', 'message': 'We could not find that code. Check it and try again.'};
      _referredBy = 'Ravi K.';
      return {'ok': true, 'result': 'claimed', 'message': 'Thanks. Your account is now linked to the person who invited you.'};
    }
    if (path.startsWith('/tickets/')) return {'messageId': 'm3'};
    if (path.startsWith('/payroll/') && path.contains('/payslips/')) return {'fileName': 'sample.pdf', 'data': 'JVBERg=='};
    if (path.startsWith('/payroll/') && path.endsWith('/sif')) return {'fileName': 'sample.SIF', 'data': 'U0NS'};
    if (path.startsWith('/payroll/')) return path.endsWith('/runs') ? {'id': 'run-1'} : {'saved': true, 'booksProblem': null};
    if (path.startsWith('/books/') && path.endsWith('/invoices')) return {'id': 'inv-1'};
    if (path.endsWith('/documents/drafts') || path.endsWith('/spend/drafts')) return {'documentId': 'doc-new'};
    if (path.contains('/api/accounting/') && path.endsWith('/contacts')) return {'contact': {'id': 'sup-new'}};
    // Demo answers that show what the real Vi agent returns: figure tiles and an Approve card.
    final asked = '${body['message'] ?? ''}'.toLowerCase();
    if (path == '/conversations/turn' && asked.contains('profit')) {
      return {
        'conversationId': 'demo-chat',
        'answer': 'Your business made a **profit of AED 196,119.87** so far this year.\nIncome: AED 1,912,891.02 · Expenses: AED 1,716,771.15 · Net profit: AED 196,119.87\nPeriod: 1 Jan – 14 Dec 2026\n\n| Top income | Amount AED |\n|---|---:|\n| Services | 1,896,427.41 |\n| Sales - retail | 16,463.61 |\n\n[Open Profit and Loss](/app/accounting/reports/profit-and-loss)',
      };
    }
    if (path == '/conversations/turn' && asked.contains('customer')) {
      return {
        'conversationId': 'demo-chat',
        'answer': 'Here it is. Check the card and press **Approve** to add **Gulf Star Trading LLC**. Payment terms are Net 30 days by default.',
        'cards': [
          {'id': 'card-1', 'title': 'Add customer Gulf Star Trading LLC', 'token': 'demo', 'rows': [['Name', 'Gulf Star Trading LLC'], ['Email', 'accounts@gulfstar.example'], ['Payment terms', 'Net 30 days'], ['Address', 'United Arab Emirates']], 'note': 'Nothing is saved until you press Approve.'},
        ],
      };
    }
    if (path == '/chats/attachments/document') {
      final d = _documents.where((x) => x['id'] == body['documentId']).firstOrNull;
      return {'id': 'att-${body['documentId']}', 'name': d?['filename'] ?? 'Document.pdf'};
    }
    if (path == '/chats/report') return {'ok': true};
    if (path == '/chats/approve') return {'ok': true, 'message': 'Customer Gulf Star Trading LLC added.', 'link': '/app/accounting/sales/customers'};
    if (path == '/conversations/turn' || path == '/chats/all' || path == '/chats/general') {
      return {'answer': 'This is a **demo answer**. Sign in to a real account to ask Vi about your records.', 'conversationId': 'demo-chat'};
    }
    if (path == '/notifications') _unread = false;
    if (path == '/requests') {
      _requests.insert(0, {
        'id': 'req-${_requests.length + 1}',
        'number': 'AV-REQ-DEMO000${_requests.length + 1}',
        'companyId': body['companyId'],
        'companyName': demoCompanies().where((c) => c.id == body['companyId']).firstOrNull?.name ?? '',
        'type': body['type'],
        'title': body['words'],
        'status': 'assigned',
        'createdAt': _in(0),
      });
      return {'requestId': _requests.first['id']};
    }
    return {'saved': true};
  }

  @override
  Future<void> upload(String companyId, String type, PickedDocument document, {String? expiry}) async {
    _documents.insert(0, {
      'id': 'doc-${_documents.length + 1}',
      'type': type,
      'filename': document.name,
      'size': document.bytes.length,
      'createdAt': _in(0),
      'expiry': expiry,
    });
  }

  @override
  Future<Json> attach(PickedDocument document, {String? companyId}) async => {'id': 'file-${document.name}', 'name': document.name};

  @override
  Future<String> hear(PickedDocument audio, String sessionId) async => 'When does my trade licence expire?';

  @override
  Future<void> delete(String path) async => _documents.removeWhere((d) => path.endsWith('/${d['id']}'));
}
