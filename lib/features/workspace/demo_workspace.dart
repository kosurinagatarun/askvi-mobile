import 'dart:typed_data';
import '../company/companies.dart';
import '../company/intake.dart';
import '../../core/api_client.dart';
import 'workspace.dart';

String _in(int days) => DateTime.now().add(Duration(days: days)).toIso8601String().substring(0, 10);

/// Sample data for demo mode only (no API_BASE). Changes live until the app closes.
class DemoWorkspace implements Workspace {
  final _documents = <Json>[
    {'id': 'doc-1', 'type': 'trade_licence', 'filename': 'trade-licence.pdf', 'size': 214000, 'createdAt': _in(-40)},
    {'id': 'doc-2', 'type': 'moa_aoa', 'filename': 'memorandum.pdf', 'size': 881000, 'createdAt': _in(-90)},
  ];
  final _providers = <Json>[];
  final _quotes = <Json>[];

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

  /// Sales receipts, newest first (amounts in fils); the website's own list in demo form.
  final _receipts = <Json>[
    {'id': 'rcpt-1', 'number': 'SR-0001', 'date': _in(-2), 'customer': 'Walk-in customer', 'total': 31500, 'method': 'cash', 'status': 'paid'},
  ];

  static const _helpArticles = <Json>[
    {
      'id': 'add-employee',
      'category': 'payroll',
      'title': 'Add an employee',
      'summary': 'Add a new employee so you can pay salary and track visa dates.',
      'steps': [
        {'text': 'Open the Payroll tab.', 'appPath': '/payroll'},
        {'text': 'Tap Employees, then Add employee.'},
        {'text': 'Enter the name, salary and start date, then save.'},
      ],
      'tips': ['Add the visa and Emirates ID dates so Vi can remind you before they expire.'],
      'related': [
        {'id': 'create-invoice', 'title': 'Create an invoice'},
      ],
    },
    {
      'id': 'create-invoice',
      'category': 'sales',
      'title': 'Create an invoice',
      'summary': 'Make an invoice, save it and send it to your customer.',
      'steps': [
        {'text': 'Open Books, then Invoices.', 'appPath': '/books/invoices'},
        {'text': 'Tap New invoice and fill in the customer and lines.'},
        {'text': 'Tap Save and send to email it.'},
      ],
      'tips': <String>[],
      'related': [
        {'id': 'add-employee', 'title': 'Add an employee'},
      ],
    },
  ];

  Json _help(Uri uri) {
    final parts = uri.pathSegments;
    if (parts.length >= 2) {
      final found = _helpArticles.where((a) => a['id'] == parts[1]).firstOrNull;
      if (found == null) throw const ApiException(ApiError.notFound, code: 'Article not found');
      return found;
    }
    final q = (uri.queryParameters['q'] ?? '').trim().toLowerCase();
    Json brief(Json a) => {'id': a['id'], 'title': a['title'], 'summary': a['summary']};
    if (q.length < 2) {
      return {
        'query': '',
        'results': <Json>[],
        'categories': [
          {'id': 'sales', 'title': 'Sales', 'ar': 'المبيعات', 'count': 1},
          {'id': 'payroll', 'title': 'Payroll', 'ar': 'الرواتب', 'count': 1},
        ],
        'popular': [for (final a in _helpArticles) brief(a)],
      };
    }
    return {
      'query': q,
      'results': [
        for (final a in _helpArticles)
          if ('${a['title']} ${a['summary']}'.toLowerCase().contains(q)) {...brief(a), 'category': a['category']},
      ],
    };
  }
  String? _referredBy;
  bool _mfaOn = false;
  bool _mfaPending = false;
  final _deletedChats = <String>{};
  final _renewed = <String>{};
  final _apiKeys = <Json>[
    {'id': 'key-1', 'companyId': 'demo-1', 'companyName': 'Al Noor Trading LLC', 'name': 'Shop till', 'prefix': 'askvi_live_7Hq2', 'createdAt': _in(-30), 'lastUsedAt': _in(-1)},
  ];

  /// Older papers kept for the company, so the Documents list runs to a second page of 50.
  final _archive = <Json>[
    for (var i = 1; i <= 54; i++) {'id': 'arc-$i', 'type': 'other', 'filename': 'receipt-${i.toString().padLeft(3, '0')}.pdf', 'size': 48000, 'createdAt': _in(-120 - i)},
  ];

  /// An invitation to another company waiting for the demo person's email.
  final _invitations = <Json>[
    {
      'id': 'inv-team-1',
      'companyId': 'demo-3',
      'companyName': 'Desert Rose Events LLC',
      'email': 'sara@example.com',
      'role': 'accountant',
      'permissions': null,
      'expiresAt': '${_in(6)}T12:00:00.000Z',
    },
  ];

  Json? _openPeriod = {'id': 'period-1', 'start': '${DateTime.now().year}-01-01', 'end': '${DateTime.now().year}-12-31'};
  final _vatFiled = <String>{};
  final _templates = <Json>[
    {
      'id': 'tpl-1',
      'name': 'Emirates NBD salary upload',
      'delimiter': 'comma',
      'includeHeader': true,
      'wpsOnly': true,
      'columns': [
        {'field': 'employeeNo', 'header': 'Emp No'},
        {'field': 'name', 'header': 'Name'},
        {'field': 'account', 'header': 'IBAN'},
        {'field': 'net', 'header': 'Amount'},
      ],
    },
  ];
  Json _design = {'template': 'classic', 'accentColor': '#2563EB', 'logoDataUrl': null};

  /// Import data, as the website keeps it while the person works through the steps.
  final Json _import = {'source': null, 'files': <String, Json>{}, 'includePnl': true, 'job': null};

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
        {
          'name': 'Omar H.',
          'email': 'om•••@example.com',
          'channel': 'link',
          'platform': 'web',
          'status': 'paid',
          'signedUpAt': _in(-20),
          'firstPaidAt': _in(-18),
          'paidTotal': 349,
          'payments': [
            {'amount': 349, 'paidAt': _in(-18), 'plan': 'books', 'cycle': 'monthly'},
          ],
          'rewardTotal': 69.8,
          'rewardStatus': 'pending',
        },
        {
          'name': 'Lina S.',
          'email': 'li•••@example.com',
          'channel': 'code',
          'platform': 'android',
          'status': 'signed_up',
          'signedUpAt': _in(-2),
          'firstPaidAt': null,
          'paidTotal': 0,
          'payments': [],
          'rewardTotal': 0,
          'rewardStatus': 'none',
        },
      ],
      'invites': [
        {'email': 'fa•••@example.com', 'createdAt': _in(-5), 'joined': false},
      ],
    };
  }

  @override
  Future<Json> get(String path) async {
    final uri = Uri.parse(path);
    final parts = uri.pathSegments;
    if (path == '/profile') return {'email': 'sara@example.com', 'name': 'Sara Mansour', 'phone': '+971501234567'};
    if (path == '/notification-settings') return {'requests': true, 'tickets': true, 'dates': true};
    if (path == '/referrals') return _referrals();
    if (parts.isNotEmpty && parts.first == 'help') return _help(uri);
    if (parts.length == 3 && parts.first == 'books' && parts[2] == 'receipts') return {'canPost': true, 'receipts': _receipts};
    if (parts.isNotEmpty && parts.first == 'payroll') return _payroll(uri);
    if (parts.isNotEmpty && parts.first == 'tickets') return _tickets(parts);
    if (parts.isNotEmpty && parts.first == 'imports') return _importState();
    if (parts.isNotEmpty && parts.first == 'accounting-period') return {'openPeriod': _openPeriod};
    if (parts.length == 2 && parts.first == 'team' && parts[1] == 'invitations') return {'acceptanceEnabled': true, 'invitations': _invitations};
    if (parts.isNotEmpty && parts.first == 'billing') {
      return {
        'companies': [
          {
            'id': 'c1',
            'name': 'Al Noor Trading LLC',
            'plan': {'tier': 'business', 'store': 'card', 'active': true, 'state': 'paid', 'cycle': 'yearly', 'periodEnd': _in(200), 'paymentFailed': false},
            'usage': {
              'plan': 'business',
              'meterOn': true,
              'invoices': {'used': 18, 'limit': null, 'remaining': null},
              'aiRequests': {'used': 142, 'limit': 500, 'remaining': 358},
              'aiActions': {'used': 61, 'limit': 500, 'remaining': 439},
            },
            'card': {'brand': 'visa', 'last4': '4417', 'expMonth': 8, 'expYear': 2028},
            'invoices': [
              {'number': 'AV-2026-0112', 'date': '2026-01-01', 'amountMinor': 418800, 'currency': 'AED', 'status': 'paid'},
            ],
          },
          {
            'id': 'c2',
            'name': 'Al Noor Services FZE',
            'plan': {'tier': 'business', 'store': 'trial', 'active': true, 'state': 'trial', 'cycle': null, 'periodEnd': _in(23), 'paymentFailed': false},
            'trialEndsAt': _in(23),
            'usage': {
              'plan': 'business',
              'meterOn': true,
              'invoices': {'used': 2, 'limit': null, 'remaining': null},
              'aiRequests': {'used': 9, 'limit': 500, 'remaining': 491},
              'aiActions': {'used': 0, 'limit': 500, 'remaining': 500},
            },
          },
        ],
      };
    }
    if (parts.isNotEmpty && parts.first == 'inbox') {
      if (uri.queryParameters['email'] != null) {
        return {
          'preset': {'id': 'titan', 'label': 'Titan', 'host': 'imap.titan.email', 'port': 993, 'help': 'Use your full email address and its usual password.'},
        };
      }
      return {
        'allowed': true,
        'presets': [
          {'id': 'titan', 'label': 'Titan', 'host': 'imap.titan.email', 'port': 993, 'help': 'Use your full email address and its usual password.'},
          {'id': 'gmail', 'label': 'Gmail / Google Workspace', 'host': 'imap.gmail.com', 'port': 993, 'help': 'Use an app password, not your normal password.'},
        ],
        'connections': [
          {'id': 'm1', 'email': 'info@alnoor.example', 'host': 'imap.titan.email', 'status': 'active', 'lastError': null, 'lastCheckedAt': _in(0)},
        ],
        'briefs': [
          {
            'id': 'b1',
            'date': _in(0).substring(0, 10),
            'mailCount': 12,
            'summary': 'Al Noor asks for a quote by Thursday and DEWA sent a bill due 20 Dec.',
            'items': [
              {
                'category': 'customer',
                'from': 'Al Noor Trading',
                'subject': 'Quote for 20 units',
                'summary': 'Al Noor Trading asks for a quote for 20 units by Thursday.',
                'action': 'reply',
                'urgent': false,
              },
              {
                'category': 'money',
                'from': 'DEWA',
                'subject': 'November bill',
                'summary': 'DEWA electricity bill is due for payment.',
                'action': 'add_bill',
                'amount': 'AED 1,240.50',
                'dueDate': '2026-12-20',
                'urgent': false,
              },
              {
                'category': 'government',
                'from': 'FTA',
                'subject': 'VAT return',
                'summary': 'VAT return for the period ending 31 Dec must be filed by 28 Jan.',
                'action': 'add_deadline',
                'dueDate': '2027-01-28',
                'urgent': false,
              },
            ],
          },
        ],
      };
    }
    if (parts.length == 3 && parts.first == 'companies' && parts.last == 'delete') return {'canDelete': true, 'isOwner': true, 'blockers': <String>[]};
    if (path.contains('/api/accounting/') || parts.first == 'books') return _books(uri);
    if (parts.first == 'reminders') return _reminders();
    if (parts.length == 3 && parts.first == 'companies' && parts.last == 'invoice-packs') return _invoicePacks();
    if (parts.length == 4 && parts.first == 'companies' && parts.last == 'expiries') return _expiries();
    if (path == '/account/security') {
      return {
        'on': _mfaOn,
        'factors': [
          if (_mfaOn) {'id': 'factor-1', 'name': 'Authenticator 1', 'primary': true},
        ],
        'pending': [
          if (_mfaPending) {'id': 'factor-new'},
        ],
      };
    }
    if (parts.first == 'api-keys') {
      return {
        'companies': [
          for (final c in demoCompanies().take(2)) {'id': c.id, 'name': c.name},
        ],
        'maxPerCompany': 5,
        'baseUrl': 'https://api.askvi.ae/api/v1',
        'keys': _apiKeys,
      };
    }
    switch (parts.first) {
      case 'chats' when parts.length == 1:
        return {
          'chats': [
            {'id': 'chat-1', 'kind': 'company', 'companyId': 'demo-1', 'title': 'When does the licence expire?', 'updatedAt': _in(-1)},
            {'id': 'chat-2', 'kind': 'all', 'companyId': null, 'title': 'What is due this month?', 'updatedAt': _in(-4)},
          ].where((c) => !_deletedChats.contains(c['id'])).toList(),
        };
      case 'chats' || 'conversations':
        if (parts.length == 2 && parts[1] == 'confirm') return {'kind': 'payroll_run', 'period': '2026-12', 'companyName': 'Al Noor Trading LLC'};
        // A reopened chat brings back the Approve card that is still waiting, under the answer that made it.
        final waiting = uri.queryParameters['id'] == 'chat-2';
        return {
          'messages': [
            {'role': 'user', 'text': 'When does the licence expire?'},
            {
              'role': 'assistant',
              'text': 'The trade licence expires in **39 days**. I can ask an advisor to renew it.',
              if (waiting)
                'cards': [
                  {
                    'id': 'card-renew',
                    'title': 'Ask an advisor to renew the trade licence',
                    'token': 'demo-renew',
                    'rows': [
                      ['Company', 'Al Noor Trading LLC'],
                      ['Licence expires', _in(39)],
                    ],
                    'note': 'Nothing is sent until you press Approve.',
                  },
                ],
            },
          ],
        };
      case 'home':
        // With a company chosen, the website dashboard's money strip from its posted books.
        final money = uri.queryParameters['companyId'] == 'demo-1' ? {'owedToYou': 525000, 'youOwe': 1050000, 'cash': 8740000, 'profitThisYear': 2900000} : null;
        return {
          'money': ?money,
          'partial': false,
          'attention': [
            {'companyId': 'demo-1', 'companyName': 'Al Noor Trading LLC', 'band': 'urgent', 'kind': 'licence_expiry', 'title': 'Licence expiry', 'dueDate': _in(39), 'days': 39},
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
            'status': 'registered',
            'trn': '100445822100003',
            'frequency': 'quarterly',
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
            {
              'id': 'p-1',
              'name': 'Sample Owner',
              'kind': 'individual',
              'roles': ['shareholder', 'manager'],
              'ownership': 100,
              'jobTitle': null,
            },
            {
              'id': 'p-2',
              'name': 'Sample Person',
              'kind': 'individual',
              'roles': ['employee'],
              'ownership': null,
              'jobTitle': 'Accountant',
            },
          ],
          'deadlines': [
            {'kind': 'licence_expiry', 'dueDate': _in(39), 'days': 39},
          ],
        };
      case 'companies' when parts.length == 3:
        // 50 a page, newest first, optionally only file names with q (the website's Documents page).
        final q = (uri.queryParameters['q'] ?? '').toLowerCase();
        final offset = int.tryParse(uri.queryParameters['offset'] ?? '') ?? 0;
        final all = [..._documents, ..._archive].where((d) => q.isEmpty || '${d['filename']}'.toLowerCase().contains(q)).toList();
        final page = all.skip(offset).take(50).toList();
        final more = offset + page.length < all.length;
        return {'documents': page, 'total': all.length, 'hasMore': more, if (more) 'nextOffset': offset + page.length};
      case 'providers':
        return {
          'owner': true,
          'firm': null,
          'automatic': false,
          'providers': _providers,
          'requests': _quotes,
          'dates': [
            {'id': 'date-1', 'kind': 'licence_expiry', 'dueDate': _in(39)},
          ],
        };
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
        return {
          'erased': ['Al Noor Trading LLC'],
          'leaving': <String>[],
          'staff': false,
        };
      case 'dictate':
        return {'show': true};
      case 'voice':
        return {'show': true, 'problem': null};
      case 'team':
        return {
          'invitationEnabled': true,
          'canManage': true,
          'roles': [
            {
              'id': 'partner',
              'label': 'Partner',
              'hint': 'Everything except billing and ownership.',
              'actions': <Json>[],
            },
            {
              'id': 'manager',
              'label': 'Manager',
              'hint': 'Runs the company day to day.',
              'actions': [
                {'id': 'approve_payroll', 'label': 'Approve payroll'},
              ],
            },
            {
              'id': 'accountant',
              'label': 'Accountant',
              'hint': 'Books, VAT and reports.',
              'actions': [
                {'id': 'post_journals', 'label': 'Post journals'},
                {'id': 'file_vat', 'label': 'Mark VAT returns filed'},
              ],
            },
            {'id': 'compliance_manager', 'label': 'Compliance manager', 'hint': 'Licences, visas and documents.', 'actions': <Json>[]},
            {'id': 'staff', 'label': 'AskVi staff', 'hint': 'An AskVi advisor.', 'actions': <Json>[]},
          ],
          'team': [
            {'id': 'm-1', 'kind': 'owner', 'section': 'active', 'email': 'owner@example.com', 'accessRole': 'owner', 'status': 'active', 'statusLabel': 'Active', 'canRevoke': false},
            {
              'id': 'g-1',
              'kind': 'grant',
              'section': 'active',
              'email': 'accounts@example.com',
              'accessRole': 'accountant',
              'permissions': 'Post journals',
              'actions': ['post_journals'],
              'status': 'active',
              'statusLabel': 'Active',
              'userId': 'u-2',
              'canEdit': true,
              'canRevoke': true,
            },
            {
              'id': 'i-1',
              'kind': 'invitation',
              'section': 'pending',
              'email': 'pro@example.com',
              'accessRole': 'manager',
              'permissions': null,
              'status': 'pending',
              'statusLabel': 'Pending',
              'canRevoke': true,
            },
          ],
        };
    }
    return {};
  }

  Json _books(Uri uri) {
    final parts = uri.pathSegments;
    final query = uri.queryParameters;
    // What follows the company id: /books/{id}/… for the app's routes, /api/accounting/native/v1/companies/{id}/… for the website's.
    final rest = parts.first == 'books' ? parts.skip(2).toList() : parts.skip(6).toList();
    final first = rest.firstOrNull;
    // The Central Bank rate for a day, as the website's rate route answers (8 decimals).
    if (first == 'fx') {
      final rate = switch (query['base']) {
        'USD' => '367250000',
        'GBP' => '466120000',
        'INR' => '4320000',
        'SAR' => '97910000',
        _ => '401230000',
      };
      return {'rateUnscaled': rate, 'rateScale': 8, 'asOfDate': query['onDate'] ?? _in(0), 'usedLastAvailable': false};
    }
    if (first == 'vat') return _vat(query);
    if (first == 'documents' && rest.length == 3 && rest[2] == 'attachments') {
      if (query['download'] != null) return {'url': 'https://console.askvi.ae/api/files/token'};
      return {
        'canEdit': true,
        'attachments': [
          {'id': 'att-1', 'file_name': 'print.pdf', 'size': 120000},
        ],
      };
    }
    if (first == 'reports' && rest.length == 2) return _report(rest[1], query);
    if (first == 'ledger' && rest.length == 2 && rest[1] == 'accounts') return _chart();
    if (first == 'ledger') return _ledger(query['account'] ?? '1000', query['period'] ?? 'ytd');
    if (first == 'bank' && rest.length == 3 && rest[2] == 'reconcile') return _reconcile(rest[1]);
    if (first == 'credit-notes') {
      return {
        'creditNotes': [
          {
            'id': 'cn-1',
            'number': 'CN-0001',
            'customer': 'Gulf Star Supplies LLC',
            'date': _in(-9),
            'invoice': 'INV-0007',
            'invoiceId': 'inv-1',
            'status': 'issued',
            'total': 52500,
            'reason': 'Half a consulting day not used',
          },
          {
            'id': 'cn-2',
            'number': null,
            'customer': 'Gulf Star Supplies LLC',
            'date': _in(-1),
            'invoice': 'INV-0007',
            'invoiceId': 'inv-1',
            'status': 'saved',
            'total': 10500,
            'reason': 'Travel charged twice',
          },
        ],
      };
    }
    if (first == 'payments') {
      if (query['direction'] == 'out') {
        return {
          'open': {'total': 1050000},
          'payments': [
            {'id': 'po-1', 'who': 'City Stationery', 'date': _in(-3), 'method': 'Card', 'detail': 'Ends 4417', 'appliedTo': 'CS-1042', 'amount': 21000},
          ],
        };
      }
      return {
        'open': {'total': 525000},
        'payments': [
          {'id': 'pi-1', 'who': 'Gulf Star Supplies LLC', 'date': _in(-6), 'method': 'Bank transfer', 'detail': 'Emirates NBD', 'appliedTo': 'INV-0006', 'appliedId': null, 'amount': 315000},
          {'id': 'pi-2', 'who': 'Gulf Star Supplies LLC', 'date': _in(-30), 'method': 'Bank transfer', 'detail': null, 'appliedTo': 'INV-0004', 'appliedId': null, 'amount': 3276000},
        ],
      };
    }
    if (first == 'vendor-credits') {
      return {
        'canPost': true,
        'periodId': 'period-1',
        'total': 26250,
        'credits': [
          {'id': 'vc-1', 'supplier': 'Desert Office Rentals', 'reference': 'DOR-CR-3', 'date': _in(-4), 'bill': 'DOR-2026-11', 'amount': 26250},
        ],
        'bills': [
          {'id': 'b-1', 'supplier': 'Desert Office Rentals', 'reference': 'DOR-2026-12', 'remaining': 1050000},
        ],
        'expenseAccounts': [
          {'code': '5000', 'name': 'Direct costs'},
          {'code': '6100', 'name': 'Rent'},
          {'code': '6200', 'name': 'Office supplies'},
        ],
      };
    }
    if (first == 'contacts' && query['role'] == 'supplier') {
      // City Stationery is left out on purpose: a scanned receipt from it adds it as a new supplier.
      return {
        'contacts': [
          {
            'id': 'sup-1',
            'legalName': 'Desert Office Rentals',
            'email': 'leasing@example.com',
            'phone': '+97143334455',
            'addressLine': 'Business Bay, Dubai',
            'defaultExpenseCategory': 'Rent',
            'status': 'active',
          },
          {
            'id': 'sup-2',
            'legalName': 'Marina Print House',
            'email': 'orders@example.com',
            'phone': '',
            'addressLine': 'Dubai Marina, Dubai',
            'defaultExpenseCategory': 'Printing',
            'status': 'active',
          },
        ],
      };
    }
    if (first == 'settings') {
      return {
        'canEdit': true,
        'profile': {
          'legalName': 'Al Noor Trading LLC',
          'licenceNumber': '123456',
          'jurisdiction': 'Dubai',
          'legalForm': 'LLC',
          'incorporationDate': '2019-03-12',
          'vatStatus': 'Registered',
          'vatTrn': '100445822100003',
          'vatRegisteredSince': '2020-01-01',
          'vatFrequency': 'Quarterly',
          'ctStatus': 'Registered',
          'ctTrn': '100445822100003',
        },
        'settings': {
          'addressLine': 'Office 1204, Deira, Dubai',
          'phone': '+97142223344',
          'email': 'accounts@alnoor.example',
          'defaultTerms': 'Net 30 days',
          'defaultEmirate': 'Dubai',
          'defaultNotes': 'Thank you for your business.',
        },
      };
    }
    if (first == 'invoice-number') return {'suggestion': 'INV-0008'};
    if (first == 'invoice-design') {
      return {
        'canEdit': true,
        'design': _design,
      };
    }
    if (first == 'invoice-fields') {
      // A shipping and logistics company: the pack's shipment fields on the invoice, the charge type on each line.
      return {
        'canEdit': true,
        'setup': {
          'version': 1,
          'pack': 'logistics',
          'fields': [
            {'scope': 'invoice', 'key': 'shipment_ref', 'label': 'Shipment ref.', 'type': 'text', 'enabled': true},
            {'scope': 'invoice', 'key': 'bl_awb', 'label': 'B/L or AWB no.', 'type': 'text', 'enabled': true},
            {'scope': 'invoice', 'key': 'container', 'label': 'Container no.', 'type': 'text', 'hint': 'MSCU1234567', 'enabled': true},
            {'scope': 'invoice', 'key': 'pol', 'label': 'Port of loading', 'type': 'text', 'hint': 'Jebel Ali', 'enabled': true},
            {'scope': 'invoice', 'key': 'pod', 'label': 'Port of discharge', 'type': 'text', 'enabled': true},
            {'scope': 'invoice', 'key': 'vessel', 'label': 'Vessel / flight', 'type': 'text', 'enabled': false},
            {
              'scope': 'line',
              'key': 'charge_type',
              'label': 'Charge type',
              'type': 'list',
              'options': ['Freight', 'Handling', 'Customs clearance', 'Customs duty (paid for you)', 'Storage', 'Transport', 'Documentation', 'Other'],
              'enabled': true,
            },
          ],
        },
        'suggestedPack': null,
        'hasVatTrn': true,
      };
    }
    final invoice = {'id': 'inv-1', 'number': 'INV-0007', 'customer': 'Gulf Star Supplies LLC', 'issueDate': _in(-12), 'dueDate': _in(18), 'total': 525000, 'remaining': 525000, 'status': 'unpaid', 'currency': null, 'currencyTotal': null};
    // Invoiced in euro: the books hold the dirham at the Central Bank rate of the invoice date.
    final euro = {'id': 'inv-eur', 'number': 'INV-0008', 'customer': 'Atlas Handel GmbH', 'issueDate': _in(-4), 'dueDate': _in(26), 'total': 842583, 'remaining': 842583, 'status': 'unpaid', 'currency': 'EUR', 'currencyTotal': 210000};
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
        'source': 'ledger',
        'accounts': [
          {'id': 'acc-1000', 'code': '1000', 'name': 'Current account', 'kind': 'asset', 'active': true},
          {'id': 'acc-5000', 'code': '5000', 'name': 'Direct costs', 'kind': 'expense', 'active': true},
        ],
      };
    }
    if (parts.contains('items')) {
      return {
        'items': [
          {'id': '3f1b2c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d', 'name': 'Consulting day', 'sku': 'CONS-1', 'description': 'Consulting, per day', 'type': 'Service', 'sellingPrice': '1000.00', 'vatCategory': 'standard', 'unit': 'Each', 'status': 'active'},
          {'id': '5a6b7c8d-9e0f-4a1b-8c2d-3e4f5a6b7c8d', 'name': 'Ocean freight, 20ft container', 'sku': 'FRT-20', 'description': 'Ocean freight Jebel Ali, 20ft container', 'type': 'Service', 'sellingPrice': '2500.00', 'vatCategory': 'zero_rated', 'unit': 'Each', 'status': 'active'},
          {'id': '7c8d9e0f-1a2b-4c3d-8e4f-5a6b7c8d9e0f', 'name': 'Old storage rate', 'sku': 'STO-1', 'description': 'Storage per day', 'type': 'Service', 'sellingPrice': '90.00', 'vatCategory': 'standard', 'unit': 'Each', 'status': 'archived'},
        ],
      };
    }
    if (parts.contains('estimates')) {
      return {
        'customers': [
          {'id': 'cus-1', 'name': 'Gulf Star Supplies LLC'},
        ],
        'estimates': [
          {
            'id': 'est-1',
            'number': 'EST-1001',
            'customerId': 'cus-1',
            'issueDate': _in(-5),
            'expiryDate': _in(25),
            'paymentTerms': 'Net 14 days',
            'notes': 'Prices valid for 30 days.',
            'status': 'issued',
            'standardRateBasisPoints': 500,
            'discount': {'type': 'percent', 'value': '10'},
            'convertedInvoiceId': null,
            'convertedInvoiceNumber': null,
            'lines': [
              {'id': 'l1', 'productId': null, 'description': 'Set-up work', 'quantity': '2', 'unitPrice': '500', 'discount': '0.00', 'vatTreatment': 'standard'},
            ],
          },
        ],
      };
    }
    if (parts.contains('contacts')) {
      return {
        'contacts': [
          {'id': 'cus-1', 'legalName': 'Gulf Star Supplies LLC', 'email': 'accounts@example.com', 'phone': '+971501234567', 'addressLine': 'Deira, Dubai', 'trn': null, 'roles': 'customer', 'status': 'active'},
          {'id': '9a8b7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d', 'legalName': 'Gulf Freight Services LLC', 'email': 'ops@gulffreight.example', 'phone': '+97145550100', 'addressLine': 'Jebel Ali Free Zone, Dubai', 'trn': '100234567890123', 'roles': 'customer', 'status': 'active'},
        ],
      };
    }
    if (parts.contains('invoices')) {
      if (parts.length == 3) {
        return {
          'canDraft': true,
          'canPost': true,
          'currencies': const ['AED', 'USD', 'EUR', 'GBP', 'INR', 'SAR', 'CHF', 'JPY', 'BHD'],
          'invoices': [euro, invoice],
        };
      }
      if (parts.last == 'inv-log') {
        // A saved logistics invoice the app can change: shipment details, a saved product, a charge type, the customer's details.
        return {
          'id': 'inv-log',
          'number': null,
          'customer': 'Gulf Freight Services LLC',
          'issueDate': _in(-1),
          'dueDate': _in(29),
          'total': 262500,
          'remaining': 262500,
          'status': 'saved',
          'currency': null,
          'currencyTotal': null,
          'canDraft': true,
          'canPost': true,
          'editable': true,
          'termsDays': 30,
          'revision': 3,
          'net': 250000,
          'tax': 12500,
          'notes': null,
          'discounted': false,
          'email': 'ops@gulffreight.example',
          'customerId': '9a8b7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d',
          'billTo': {'email': 'ops@gulffreight.example', 'phone': '+97145550100', 'trn': '100234567890123', 'address': 'Jebel Ali Free Zone, Dubai', 'reference': 'PO-778'},
          'fields': [
            {'k': 'bl_awb', 'l': 'B/L or AWB no.', 'v': 'MSCU778899'},
            {'k': 'container', 'l': 'Container no.', 'v': 'MSCU1234567'},
          ],
          'credits': <Json>[],
          'foreign': null,
          'settlement': null,
          'currencies': const ['AED', 'USD', 'EUR', 'GBP', 'INR', 'SAR', 'CHF', 'JPY', 'BHD'],
          'form': {
            'discount': null,
            'lines': [
              {
                'description': 'Ocean freight Jebel Ali, 20ft container',
                'quantity': 1,
                'price': '2500.00',
                'vat': 'zero_rated',
                'productId': '5a6b7c8d-9e0f-4a1b-8c2d-3e4f5a6b7c8d',
                'fields': [
                  {'k': 'charge_type', 'l': 'Charge type', 'v': 'Freight'},
                ],
              },
            ],
          },
          'lines': [
            {'description': 'Ocean freight Jebel Ali, 20ft container', 'quantity': 1, 'unit': 250000, 'tax': 0, 'vat': 'zero_rated', 'productId': '5a6b7c8d-9e0f-4a1b-8c2d-3e4f5a6b7c8d', 'fields': <Json>[]},
          ],
        };
      }
      if (parts.last == 'inv-eur') {
        return {
          ...euro,
          'canDraft': true,
          'canPost': true,
          'editable': false,
          'termsDays': null,
          'revision': 1,
          'net': 802460,
          'tax': 40123,
          'notes': null,
          'discounted': false,
          'email': 'finance@atlas.example',
          'credits': <Json>[],
          'form': null,
          'currencies': const ['AED', 'USD', 'EUR', 'GBP', 'INR', 'SAR', 'CHF', 'JPY', 'BHD'],
          'foreign': {'net': 200000, 'tax': 10000, 'total': 210000, 'asOf': _in(-4), 'rate': 4.0123, 'rateText': '4.0123', 'lastAvailable': false},
          'settlement': {
            'currency': 'EUR',
            'exponent': 2,
            'remainingForeign': 210000,
            'remainingHome': 842583,
            'originRateUnscaled': '401230000',
            'originRateScale': 8,
            'originAsOf': _in(-4),
          },
          'lines': [
            {'description': 'Event staffing, Expo week', 'quantity': 4, 'unit': 50000, 'tax': 10000, 'vat': 'standard'},
          ],
        };
      }
      return {
        ...invoice,
        'canDraft': true,
        'canPost': true,
        'editable': false,
        'revision': 2,
        'net': 500000,
        'tax': 25000,
        'notes': null,
        'discounted': false,
        'email': 'accounts@example.com',
        'credits': <Json>[],
        'form': null,
        'foreign': null,
        'settlement': null,
        'currencies': const ['AED', 'USD', 'EUR', 'GBP', 'INR', 'SAR', 'CHF', 'JPY', 'BHD'],
        'lines': [
          {'description': 'Consulting, November', 'quantity': 5, 'unit': 100000, 'tax': 25000, 'vat': 'standard'},
        ],
      };
    }
    if (parts.contains('spend')) {
      if (parts.last == 'b-2') {
        return {
          'headRevision': 1,
          'lifecycleState': 'draft',
          'payload': {
            'spendKind': 'bill',
            'issueDate': _in(-1),
            'dueDate': _in(29),
            'supplierName': 'Marina Print House',
            'supplierInvoiceNumber': 'MPH-18',
            'standardRateBasisPoints': 500,
            'paymentAccount': null,
            'attachmentName': 'print.pdf',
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
        'name': 'Cash and bank',
        'currency': 'AED',
        'foreign': null,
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
        {'code': '1000', 'name': 'Cash and bank', 'balance': 8740000, 'currency': 'AED', 'foreign': null},
      ],
    };
  }

  Json _payroll(Uri uri) {
    final parts = uri.pathSegments;
    final month = _in(0).substring(0, 7);
    if (parts.length == 3 && parts[2] == 'history') return _payrollHistory(month);
    if (parts.length == 3 && parts[2] == 'templates') {
      return {
        'canEdit': true,
        'canDownload': true,
        'templates': _templates,
        'fields': [
          for (final (id, label) in const [
            ('employeeNo', 'Employee number'),
            ('name', 'Name'),
            ('routingCode', 'Routing code'),
            ('account', 'Account / IBAN'),
            ('net', 'Net salary'),
            ('currency', 'Currency'),
            ('basic', 'Basic salary'),
            ('period', 'Pay period'),
          ])
            {'id': id, 'label': label},
        ],
        'separators': [
          for (final (id, label) in const [('comma', 'Comma (CSV)'), ('semicolon', 'Semicolon'), ('tab', 'Tab'), ('pipe', 'Vertical bar')]) {'id': id, 'label': label},
        ],
        'starter': const ['employeeNo', 'name', 'routingCode', 'account', 'net', 'currency'],
        'maxColumns': 15,
      };
    }
    if (parts.contains('inputs')) {
      return {
        'employees': [
          {
            'id': 'emp-1',
            'name': 'Priya Menon',
            'overtimeEligible': true,
            'input': {'employeeId': 'emp-1', 'dayOtHours': 0, 'nightOtHours': 0, 'bonus': '500.00', 'unpaidLeaveDays': 0, 'include': true, 'extras': [], 'deductions': []},
            'salary': {'basic': '8000.00', 'housing': '3000.00', 'transport': '1000.00'},
          },
        ],
      };
    }
    if (parts.contains('payments')) {
      return {
        'period': month,
        'version': 1,
        'state': 'exported',
        'due': _in(20),
        'approvedAt': '${_in(-3)}T09:30:00.000Z',
        'approvedBy': 'owner@alnoor.example',
        'exportedAt': '${_in(-2)}T08:00:00.000Z',
        'canRecord': true,
        'canReview': true,
        'canDownload': true,
        'canExport': true,
        'canEditTemplates': true,
        'paidCount': 0,
        'pending': 1,
        'toReview': 1,
        'validation': {'records': 1, 'ok': true, 'fileTotal': 1250000, 'scrTotal': 1250000, 'payrollNet': 1250000},
        'employer': {'id': '1234567890123', 'routing': '123456789'},
        'templates': [
          for (final t in _templates) {'id': t['id'], 'name': t['name']},
        ],
        'journals': [_payrollJournal(month, 'accrual')],
        'audit': [
          {'id': 'au-2', 'at': '${_in(-2)}T08:00:00.000Z', 'by': 'owner@alnoor.example', 'action': 'WPS file downloaded', 'detail': 'SIF, 1 record'},
          {'id': 'au-1', 'at': '${_in(-3)}T09:30:00.000Z', 'by': 'owner@alnoor.example', 'action': 'Payroll approved', 'detail': '$month v1'},
        ],
        'payable': 1250000,
        'reported': 0,
        'verified': 0,
        'unpaid': 1250000,
        'employees': [
          {'id': 'emp-1', 'name': 'Priya Menon', 'net': 1250000, 'status': 'unpaid'},
        ],
        'methods': [
          {'value': 'wps_bank', 'label': 'WPS bank transfer'},
        ],
        'payments': [
          {
            'id': 'pay-1',
            'date': _in(-2),
            'method': 'WPS bank transfer',
            'provider': 'Emirates NBD',
            'reference': 'SAL-11',
            'amount': 1250000,
            'status': 'reported',
            'mine': false,
            'note': '',
            'proof': 'transfer-confirmation.pdf',
            'proofUrl': 'https://example.test/proof.pdf',
          },
        ],
        'issues': [
          {'level': 'warning', 'scope': 'Priya Menon', 'message': 'Paid outside WPS, not included in the file'},
        ],
      };
    }
    if (parts.contains('employees') && parts.length > 3 && parts[1] == 'demo-2') {
      // In the second company the demo person is a finance reviewer: the website's read-only view, no form.
      return {
        'canEdit': false,
        'view': {
          'name': 'Priya Menon',
          'number': 'AV-0001',
          'nationality': 'India',
          'jobTitle': 'Accountant',
          'status': 'active',
          'joined': _in(-900),
          'gross': 1200000,
          'paidBy': 'WPS · bank account',
          'account': 'AE•• •••• 4321',
          'missingWps': false,
          'blocked': null,
        },
      };
    }
    if (parts.contains('employees') && parts.length > 3) {
      return {
        'canEdit': true,
        'employee': {
          'employeeNo': 'AV-0001',
          'fullName': 'Priya Menon',
          'nationality': 'India',
          'status': 'active',
          'joiningDate': _in(-900),
          'jobTitle': 'Accountant',
          'department': 'Finance',
          'jurisdiction': 'mainland',
          'contractType': 'full_time',
          'hoursPerDay': '8',
          'overtimeEligible': true,
          'payMethod': 'wps_bank',
          'agentRoutingCode': '123456789',
          'gratuityEligible': true,
          'leaveBalanceDays': '12.00',
          'pensionApplicable': false,
          'altEosScheme': false,
          'basic': '8000.00',
          'housing': '3000.00',
          'transport': '1000.00',
          'other': '0.00',
          'salaryEffectiveFrom': _in(-900),
        },
        'ibanMasked': 'AE•• •••• 4321',
        'hasPersonId': true,
      };
    }
    if (parts.contains('employees')) {
      return {
        'canEdit': true,
        'missingWps': 0,
        'blocked': 0,
        'employees': [
          {
            'id': 'emp-1',
            'number': 'AV-0001',
            'name': 'Priya Menon',
            'jobTitle': 'Accountant',
            'status': 'active',
            'joined': _in(-900),
            'paidBy': 'WPS · bank account',
            'account': 'AE•• •••• 4321',
            'missingWps': false,
            'blocked': null,
            'salary': {'basic': 800000, 'housing': 300000, 'transport': 100000, 'other': 0, 'total': 1200000},
          },
        ],
      };
    }
    if (parts.last == 'reports') return _payrollReports(month, uri.queryParameters);
    if (parts.last == 'settings') {
      return {
        'canEdit': true,
        'canManage': true,
        'autoDraftDay': 25,
        'roles': [
          {'id': 'owner', 'label': 'Owner'},
          {'id': 'payroll_admin', 'label': 'Payroll admin'},
          {'id': 'finance_reviewer', 'label': 'Finance reviewer'},
        ],
        'settings': {
          'jurisdiction': 'mainland',
          'employerWpsId': '1234567890123',
          'employerRoutingCode': '123456789',
          'bankName': 'Emirates NBD',
          'divisor': '30',
          'dayOtRate': '1.25',
          'nightOtRate': '1.5',
          'deductionCapPct': '50',
        },
        'team': [
          {
            'userId': 'u1',
            'email': 'owner@alnoor.example',
            'you': true,
            'invited': false,
            'role': 'owner',
            'assignable': ['payroll_admin', 'finance_reviewer', 'owner'],
          },
          {
            'userId': 'u2',
            'email': 'accounts@alnoor.example',
            'you': false,
            'invited': true,
            'role': 'finance_reviewer',
            'assignable': ['payroll_admin', 'finance_reviewer'],
          },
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
            'employeeId': 'emp-1',
            'name': 'Priya Menon',
            'number': 'AV-0001',
            'jobTitle': 'Accountant',
            'department': 'Finance',
            'method': 'Bank transfer',
            'account': 'AE•• •••• 4821',
            'earnings': [
              {'label': 'Basic salary', 'amount': 1200000},
              {'label': 'Bonus', 'amount': 50000},
            ],
            'deductions': [],
            'totalEarnings': 1250000,
            'totalDeductions': 0,
            'net': 1250000,
          },
        ],
      };
    }
    if (parts.contains('runs')) {
      return {
        'id': 'run-1',
        'period': month,
        'version': 1,
        'status': 'calculated',
        'due': _in(20),
        'canCalculate': false,
        'canApprove': true,
        'canEditInputs': true,
        'approved': true,
        'canCorrect': true,
        'correctionNote': null,
        'totals': {'employees': 1, 'grossRegular': 1200000, 'additions': 50000, 'deductions': 0, 'net': 1250000},
        'lines': [
          {'employeeId': 'emp-1', 'name': 'Priya Menon', 'number': 'AV-0001', 'grossRegular': 1200000, 'net': 1250000, 'warnings': []},
        ],
        'excluded': [],
      };
    }
    return {
      'canPrepare': true,
      'canPayments': true,
      'canReviewPayments': true,
      'periods': [month],
      'activeEmployees': 1,
      'gratuity': 1400000,
      'current': {
        'period': month,
        'status': 'calculated',
        'daysLeft': 20,
        'grossRegular': 1200000,
        'additions': 50000,
        'deductions': 0,
        'cost': 1250000,
        'monthlyGross': 1200000,
        'net': 1250000,
      },
      'chart': [
        for (var i = 5; i >= 0; i--)
          {
            'label': _monthLabel(i),
            'value': i == 0 ? 1250000 : 1200000,
            'kind': i == 0 ? 'draft' : (i == 1 ? 'approved' : 'verified'),
          },
      ],
      'checks': [
        {'tone': 'good', 'text': 'Every employee has a WPS account.'},
        {'tone': 'warn', 'text': 'Priya Menon has a bonus this month: check it before approving.'},
      ],
      'stand': {
        'inactive': 0,
        'basic': 800000,
        'awaitingApproval': [month],
        'awaitingPayment': 0,
        'awaitingPaymentRuns': 0,
        'reportedCount': 0,
        'reported': 0,
        'verifiedCount': 5,
        'verified': 6000000,
      },
      'activity': [
        {'id': 'ac-1', 'action': 'Payroll calculated', 'detail': '$month, 1 employee', 'by': 'owner@alnoor.example', 'at': '${_in(-1)}T10:00:00.000Z', 'icon': 'check'},
        {'id': 'ac-2', 'action': 'Payslips downloaded', 'detail': 'Priya Menon', 'by': 'owner@alnoor.example', 'at': '${_in(-30)}T10:00:00.000Z', 'icon': 'download'},
      ],
      'runs': [
        {'id': 'run-1', 'period': month, 'version': 1, 'status': 'calculated', 'employees': 1, 'net': 1250000, 'due': _in(20)},
      ],
    };
  }

  /// The demo company's posted books, one trial balance every report below agrees with (fils).
  static const _trial = [
    ('1000', 'Current account', 'asset', 8740000, 0),
    ('1100', 'Accounts receivable', 'asset', 525000, 0),
    ('2000', 'Accounts payable', 'liability', 0, 1050000),
    ('2200', 'VAT payable', 'liability', 0, 145000),
    ('3000', 'Share capital', 'equity', 0, 5170000),
    ('4000', 'Sales', 'income', 0, 4200000),
    ('5000', 'Direct costs', 'expense', 229000, 0),
    ('6100', 'Rent', 'expense', 1050000, 0),
    ('6200', 'Office supplies', 'expense', 21000, 0),
  ];

  static int _signed(String kind, int debit, int credit) => kind == 'asset' || kind == 'expense' ? debit - credit : credit - debit;

  Json _report(String kind, Map<String, String> query) {
    final today = _in(0);
    final asAt = kind == 'balance-sheet' || kind == 'trial-balance' || kind == 'receivables' || kind == 'payables' || kind == 'overview';
    final head = {
      'kind': kind,
      'asAt': asAt,
      'period': query['period'] ?? 'ytd',
      'start': query['start'] ?? '${today.substring(0, 4)}-01-01',
      'end': query['end'] ?? today,
      'asOf': query['asOf'] ?? today,
      'available': true,
      'balanced': null,
    };
    List<Json> rows(String k) => [
      for (final (code, name, kind, d, c) in _trial)
        if (kind == k) {'kind': 'row', 'code': code, 'name': name, 'minor': _signed(kind, d, c)},
    ];
    final Json body = switch (kind) {
      'profit-and-loss' => {
        'headline': [
          {'key': 'revenue', 'minor': 4200000},
          {'key': 'netProfit', 'minor': 2900000},
          {'key': 'netMargin', 'percent': 69.0},
        ],
        'lines': [
          {'kind': 'group', 'key': 'income'},
          ...rows('income'),
          {'kind': 'sum', 'key': 'totalIncome', 'minor': 4200000},
          {'kind': 'group', 'key': 'operatingExpenses'},
          ...rows('expense'),
          {'kind': 'sum', 'key': 'totalOperatingExpenses', 'minor': 1300000},
          {'kind': 'total', 'key': 'netProfit', 'minor': 2900000},
        ],
      },
      'balance-sheet' => {
        'balanced': true,
        'headline': [
          {'key': 'totalAssets', 'minor': 9265000},
          {'key': 'totalLiabilities', 'minor': 1195000},
          {'key': 'netWorth', 'minor': 8070000},
        ],
        'lines': [
          {'kind': 'group', 'key': 'assets'},
          ...rows('asset'),
          {'kind': 'sum', 'key': 'totalAssets', 'minor': 9265000},
          {'kind': 'group', 'key': 'liabilities'},
          ...rows('liability'),
          {'kind': 'sum', 'key': 'totalLiabilities', 'minor': 1195000},
          {'kind': 'group', 'key': 'equity'},
          ...rows('equity'),
          {'kind': 'row', 'key': 'currentYearEarnings', 'year': today.substring(0, 4), 'minor': 2900000},
          {'kind': 'sum', 'key': 'totalEquity', 'minor': 8070000},
          {'kind': 'total', 'key': 'totalLiabilitiesAndEquity', 'minor': 9265000},
        ],
      },
      'trial-balance' => {
        'balanced': true,
        'headline': [
          {'key': 'totalDebit', 'minor': 10565000},
          {'key': 'totalCredit', 'minor': 10565000},
        ],
        'lines': [
          for (final (code, name, _, d, c) in _trial) {'kind': 'row', 'code': code, 'name': name, 'debit': d, 'credit': c},
          {'kind': 'total', 'key': 'totals', 'debit': 10565000, 'credit': 10565000},
        ],
      },
      'cash-flow' => {
        'headline': [
          {'key': 'cashIn', 'minor': 3591000},
          {'key': 'cashOut', 'minor': 21000},
          {'key': 'netChange', 'minor': 3570000},
        ],
        'lines': [
          {'kind': 'row', 'key': 'cashAtStart', 'minor': 5170000},
          for (final (section, inflow, outflow) in const [('operating', 3591000, 21000), ('investing', 0, 0), ('financing', 0, 0)]) ...[
            {'kind': 'group', 'key': section},
            {'kind': 'row', 'key': 'cashReceived', 'minor': inflow},
            {'kind': 'row', 'key': 'cashPaid', 'minor': -outflow},
            {'kind': 'sum', 'key': '${section}Net', 'minor': inflow - outflow},
          ],
          {'kind': 'total', 'key': 'netChangeInCash', 'minor': 3570000},
          {'kind': 'total', 'key': 'cashAtEnd', 'minor': 8740000},
        ],
      },
      'receivables' => {
        'headline': [
          {'key': 'totalReceivable', 'minor': 525000},
          {'key': 'pastDue', 'minor': 0},
        ],
        'lines': [
          {
            'kind': 'total',
            'key': 'buckets',
            'buckets': [525000, 0, 0, 0, 0],
            'minor': 525000,
          },
          {
            'kind': 'row',
            'name': 'Gulf Star Supplies LLC',
            'minor': 525000,
            'buckets': [525000, 0, 0, 0, 0],
          },
        ],
      },
      'payables' => {
        'headline': [
          {'key': 'totalPayable', 'minor': 1050000},
          {'key': 'pastDue', 'minor': 0},
        ],
        'lines': [
          {
            'kind': 'total',
            'key': 'buckets',
            'buckets': [1050000, 0, 0, 0, 0],
            'minor': 1050000,
          },
          {
            'kind': 'row',
            'name': 'Desert Office Rentals',
            'minor': 1050000,
            'buckets': [1050000, 0, 0, 0, 0],
          },
        ],
      },
      'overview' => {
        'headline': [
          {'key': 'cash', 'minor': 8740000},
          {'key': 'owedToYou', 'minor': 525000},
          {'key': 'overdueInvoices', 'count': 0, 'minor': 0},
          {'key': 'youOwe', 'minor': 1050000},
          {'key': 'overdueBills', 'count': 0, 'minor': 0},
          {'key': 'profitThisYear', 'minor': 2900000},
          {'key': 'vatThisQuarter', 'minor': 145000},
        ],
        'lines': <Json>[],
      },
      _ => {'available': false, 'headline': <Json>[], 'lines': <Json>[]},
    };
    final report = {...head, ...body};
    // Profit and loss and the balance sheet compare with a year earlier or the period just before, as the website.
    if (kind == 'profit-and-loss' || kind == 'balance-sheet') {
      report['compareModes'] = ['year', 'period'];
      report['priorAvailable'] = true;
      final mode = query['compare'];
      if (mode == 'year' || mode == 'period') {
        String back(Object? iso) {
          final d = DateTime.tryParse('$iso') ?? DateTime.now();
          return (mode == 'year' ? DateTime(d.year - 1, d.month, d.day) : d.subtract(const Duration(days: 365))).toIso8601String().substring(0, 10);
        }

        report['compare'] = {'mode': mode, 'start': back(head['start']), 'end': back(head['end']), 'asOf': back(head['asOf'])};
        // A year that went a little less well: four fifths of today's figures.
        Json prior(Json row) => row['minor'] is int ? {...row, 'prior': (row['minor'] as int) * 4 ~/ 5} : row;
        report['headline'] = [for (final h in rowsOf(report['headline'])) prior(h)];
        report['lines'] = [for (final line in rowsOf(report['lines'])) line['kind'] == 'group' ? line : prior(line)];
      }
    }
    final format = query['format'];
    if ((format == 'pdf' || format == 'csv' || format == 'xlsx') && kind != 'overview') {
      // A tiny file of the right kind: PDF header, CSV text, or the ZIP header an xlsx starts with.
      final data = switch (format) {
        'csv' => 'QWNjb3VudCxBbW91bnQKU2FsZXMsNDIwMDAuMDAK',
        'xlsx' => 'UEsDBBQAAAAIAA==',
        _ => 'JVBERi0xLjQ=',
      };
      report['file'] = {'fileName': 'askvi-$kind-$today.$format', 'data': data};
    }
    return report;
  }

  Json _chart() {
    const kinds = ['asset', 'liability', 'equity', 'income', 'expense'];
    return {
      'canEdit': true,
      'kinds': kinds,
      'totals': {for (final k in kinds) k: _trial.where((a) => a.$3 == k).fold(0, (s, a) => s + _signed(k, a.$4, a.$5))},
      'identity': {'assets': 9265000, 'liabilities': 1195000, 'equity': 5170000, 'earnings': 2900000, 'balanced': true},
      'accounts': [
        for (final (code, name, kind, d, c) in _trial)
          {
            'id': 'acc-$code',
            'code': code,
            'name': name,
            'kind': kind,
            'active': true,
            'detail': switch (kind) {
              'asset' => code == '1000' ? 'Bank' : 'Accounts receivable',
              'liability' => 'Current liability',
              'equity' => 'Equity',
              'income' => 'Revenue',
              _ => 'Operating expense',
            },
            'balance': _signed(kind, d, c),
            'bank': code == '1000',
            'currency': 'AED',
            'foreign': null,
            'canRename': true,
            'canSwitchOff': false,
          },
      ],
    };
  }

  Json _ledger(String wanted, String period) {
    final account = _trial.where((a) => a.$1 == wanted).firstOrNull ?? _trial.first;
    final (code, name, kind, d, c) = account;
    final bank = code == '1000';
    return {
      'period': period, 'start': '${_in(0).substring(0, 4)}-01-01', 'end': _in(0),
      'account': {'code': code, 'name': name, 'kind': kind},
      'accounts': [
        for (final a in _trial) {'code': a.$1, 'name': a.$2, 'kind': a.$3},
      ],
      'available': true,
      'opening': bank ? 5170000 : 0,
      'closing': _signed(kind, d, c),
      // Newest first, as the website ledger.
      'entries': bank
          ? [
              {'journalId': 'j-3', 'date': _in(-2), 'ref': 'E-102', 'party': 'City Stationery', 'source': 'expense', 'reversal': false, 'debit': 0, 'credit': 21000, 'running': 8740000},
              {'journalId': 'j-2', 'date': _in(-6), 'ref': 'INV-0006', 'party': 'Gulf Star Supplies LLC', 'source': 'payment', 'reversal': false, 'debit': 315000, 'credit': 0, 'running': 8761000},
              {'journalId': 'j-1', 'date': _in(-30), 'ref': 'INV-0004', 'party': 'Gulf Star Supplies LLC', 'source': 'payment', 'reversal': false, 'debit': 3276000, 'credit': 0, 'running': 8446000},
            ]
          : [
              {'journalId': 'j-$code', 'date': _in(-12), 'ref': 'JE-$code', 'party': '', 'source': 'journal', 'reversal': false, 'debit': d, 'credit': c, 'running': _signed(kind, d, c)},
            ],
    };
  }

  Json _reconcile(String code) => {
    'canEdit': true,
    'account': {'code': code, 'name': _trial.where((a) => a.$1 == code).firstOrNull?.$2 ?? code},
    'lines': [
      {
        'id': 'bl-1',
        'date': _in(-6),
        'description': 'TRANSFER GULF STAR SUPPLIES',
        'reference': 'FT2611',
        'amount': 315000,
        'status': 'matched',
        'matchedJournalId': 'j-2',
        'matchedLabel': 'Gulf Star Supplies LLC',
        'suggestedJournalId': null,
        'suggestedLabel': null,
      },
      {
        'id': 'bl-2',
        'date': _in(-2),
        'description': 'POS CITY STATIONERY',
        'reference': '',
        'amount': -21000,
        'status': 'open',
        'matchedJournalId': null,
        'matchedLabel': null,
        'suggestedJournalId': 'j-3',
        'suggestedLabel': 'City Stationery',
      },
      {
        'id': 'bl-3',
        'date': _in(-1),
        'description': 'MONTHLY ACCOUNT FEE',
        'reference': '',
        'amount': -5250,
        'status': 'open',
        'matchedJournalId': null,
        'matchedLabel': null,
        'suggestedJournalId': null,
        'suggestedLabel': null,
      },
    ],
    'movements': [
      {'journalId': 'j-3', 'date': _in(-2), 'amount': -21000, 'label': 'City Stationery', 'matched': false},
      {'journalId': 'j-2', 'date': _in(-6), 'amount': 315000, 'label': 'Gulf Star Supplies LLC', 'matched': true},
      {'journalId': 'j-1', 'date': _in(-30), 'amount': 3276000, 'label': 'Gulf Star Supplies LLC', 'matched': true},
      {'journalId': 'j-0', 'date': _in(-60), 'amount': 5170000, 'label': 'Share capital', 'matched': true},
    ],
    'reconciliations': [
      {'statementEnd': _in(-29), 'statementBalance': 8446000, 'finishedAt': _in(-28)},
    ],
  };

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  /// "Dec 2026" for [back] months before this one, as the website's cost chart labels its points.
  static String _monthLabel(int back) {
    final now = DateTime.now();
    final d = DateTime(now.year, now.month - back);
    return '${_months[d.month - 1]} ${d.year}';
  }

  /// One payroll journal as the website prepares it: the salary cost, or the payment that clears it.
  Json _payrollJournal(String period, String source) => {
    'id': 'pj-$source',
    'description': source == 'accrual' ? 'Payroll $period' : 'Salaries paid $period',
    'date': source == 'accrual' ? _in(-1) : _in(0),
    'source': source,
    'status': 'prepared',
    'balanced': true,
    'total': 1250000,
    'waitingForPayment': source == 'payment',
    'canPost': true,
    'lines': source == 'accrual'
        ? [
            {'account': '6000 Salaries and wages', 'debit': 1250000, 'credit': 0},
            {'account': '2300 Salaries payable', 'debit': 0, 'credit': 1250000},
          ]
        : [
            {'account': '2300 Salaries payable', 'debit': 1250000, 'credit': 0},
            {'account': '1000 Current account', 'debit': 0, 'credit': 1250000},
          ],
  };

  /// The website's Payroll history: every run version, journals and ledger, and the audit log.
  Json _payrollHistory(String month) {
    final now = DateTime.now();
    final last = DateTime(now.year, now.month - 1).toIso8601String().substring(0, 7);
    return {
      'runs': [
        {'id': 'run-1', 'period': month, 'version': 1, 'state': 'calculated', 'revision': false, 'replacedBy': null, 'employees': 1, 'grossRegular': 1200000, 'net': 1250000, 'approvedAt': null, 'approvedBy': null, 'approved': false, 'canRevise': false},
        {
          'id': 'run-0',
          'period': last,
          'version': 2,
          'state': 'verified',
          'revision': true,
          'replacedBy': null,
          'employees': 1,
          'grossRegular': 1200000,
          'net': 1200000,
          'approvedAt': '${_in(-33)}T09:00:00.000Z',
          'approvedBy': 'owner@alnoor.example',
          'approved': true,
          'canRevise': false,
        },
        {'id': 'run-00', 'period': last, 'version': 1, 'state': 'superseded', 'revision': false, 'replacedBy': 2, 'employees': 1, 'grossRegular': 1200000, 'net': 1150000, 'approvedAt': '${_in(-35)}T09:00:00.000Z', 'approvedBy': 'owner@alnoor.example', 'approved': true, 'canRevise': false},
      ],
      'journals': [_payrollJournal(month, 'accrual'), {..._payrollJournal(last, 'payment'), 'status': 'posted', 'canPost': false, 'waitingForPayment': false}],
      'ledger': [
        {'account': '6000 Salaries and wages', 'balance': 1200000},
        {'account': '2300 Salaries payable', 'balance': 0},
        {'account': '1000 Current account', 'balance': -1200000},
      ],
      'audit': [
        {'id': 'au-3', 'at': '${_in(-1)}T10:00:00.000Z', 'by': 'owner@alnoor.example', 'action': 'Payroll calculated', 'detail': '$month v1', 'runId': 'run-1'},
        {'id': 'au-2', 'at': '${_in(-31)}T10:00:00.000Z', 'by': 'accounts@alnoor.example', 'action': 'Payment verified', 'detail': 'SAL-10', 'runId': 'run-0'},
        {'id': 'au-1', 'at': '${_in(-33)}T09:00:00.000Z', 'by': 'owner@alnoor.example', 'action': 'Payroll approved', 'detail': '$last v2', 'runId': 'run-0'},
      ],
    };
  }

  /// The VAT 201 worksheet for a period, every box as the website shows it, and the returns on record.
  Json _vat(Map<String, String> query) {
    final start = query['start'] ?? '${_in(0).substring(0, 4)}-10-01';
    final end = query['end'] ?? '${_in(0).substring(0, 4)}-12-31';
    Json row(int amount, int vat) => {'amountMinor': amount, 'vatMinor': vat};
    final year = DateTime.now().year;
    final filings = [
      {'id': 'vat-q4', 'periodStart': '$year-10-01', 'periodEnd': '$year-12-31', 'dueDate': '${year + 1}-01-28', 'status': _vatFiled.contains('vat-q4') ? 'filed' : 'upcoming', 'filedOn': _vatFiled.contains('vat-q4') ? _in(0) : null},
      {'id': 'vat-q3', 'periodStart': '$year-07-01', 'periodEnd': '$year-09-30', 'dueDate': '$year-10-28', 'status': 'filed', 'filedOn': '$year-10-22'},
    ];
    final body = <String, dynamic>{
      'start': start,
      'end': end,
      'report': {
        'box1': [
          {'box': '1b', 'emirate': 'Dubai', 'row': row(3600000, 180000)},
          {'box': '1c', 'emirate': 'Sharjah', 'row': row(600000, 30000)},
        ],
        'box1Unassigned': row(0, 0),
        'unassignedCount': 0,
        'box3ZeroRated': row(0, 0),
        'box4Exempt': row(0, 0),
        'box8Total': row(4200000, 210000),
        'box9Expenses': row(1300000, 65000),
        'box11Total': row(1300000, 65000),
        'box12DueMinor': 210000,
        'box13RecoverableMinor': 65000,
        'box14PayableMinor': 145000,
        'documentCount': 14,
      },
      'filings': filings,
      'canMarkFiled': true,
    };
    final format = query['format'];
    if (format == 'pdf' || format == 'csv' || format == 'xlsx') {
      body['file'] = {
        'fileName': 'askvi-vat201-$start-$end.$format',
        'data': switch (format) {
          'csv' => 'Qm94LEFtb3VudApCb3ggOCw0MjAwMC4wMAo=',
          'xlsx' => 'UEsDBBQAAAAIAA==',
          _ => 'JVBERi0xLjQ=',
        },
      };
    }
    return body;
  }

  /// Import data's state, in the shape the website's import keeps (QuickBooks is connected in the demo).
  Json _importState() {
    final source = _import['source'] as String?;
    final files = (_import['files'] as Map).cast<String, Json>();
    final job = _import['job'] as Json?;
    final hasAccounts = files.containsKey('accounts') || files.containsKey('trialBalance');
    return {
      'source': source,
      'providers': {
        'quickbooks': {'configured': true, 'connected': true, 'name': 'Al Noor Trading (QuickBooks)'},
        'zoho': {'configured': true, 'connected': false, 'name': null},
      },
      'files': files,
      'accounts': hasAccounts
          ? [
              {'key': 'a-1', 'name': 'Emirates NBD current', 'sourceType': 'Bank', 'guessed': false, 'control': null, 'bank': true, 'kind': 'asset'},
              {'key': 'a-2', 'name': 'Accounts Receivable (A/R)', 'sourceType': 'Accounts receivable', 'guessed': false, 'control': 'receivable', 'bank': false, 'kind': 'asset'},
              {'key': 'a-3', 'name': 'Sales of Product Income', 'sourceType': 'Income', 'guessed': false, 'control': null, 'bank': false, 'kind': 'income'},
              {'key': 'a-4', 'name': 'Ask My Accountant', 'sourceType': '', 'guessed': true, 'control': null, 'bank': false, 'kind': (_import['kinds'] as Map?)?['a-4'] ?? ''},
            ]
          : <Json>[],
      'missingKind': hasAccounts && (_import['kinds'] as Map?)?['a-4'] == null ? 1 : 0,
      'asOf': '${DateTime.now().year - 1}-12-31',
      'includePnl': _import['includePnl'] == true,
      'openPeriod': _openPeriod,
      'trialBalance': files.containsKey('trialBalance') ? {'debit': 9265000, 'credit': 9265000} : null,
      'openDocs': {
        'invoices': files.containsKey('openInvoices') ? {'count': 3, 'total': 1260000} : {'count': 0, 'total': 0},
        'bills': files.containsKey('openBills') ? {'count': 1, 'total': 1050000} : {'count': 0, 'total': 0},
      },
      'credits': {'count': 0, 'customers': 0, 'total': 0},
      'itemErrors': {'count': 0, 'first': <Json>[]},
      'contactErrors': {'count': 0, 'first': <Json>[]},
      'hasAnything': files.isNotEmpty,
      'canImport': files.isNotEmpty && job?['state'] != 'running',
      'job': job,
    };
  }

  Json _importStep(Json body) {
    final files = (_import['files'] as Map).cast<String, Json>();
    switch (body['op']) {
      case 'source':
        _import['source'] = body['source'];
      case 'kind':
        _import['kinds'] = {...?(_import['kinds'] as Map?), '${body['key']}': body['kind']};
      case 'options':
        if (body['includePnl'] is bool) _import['includePnl'] = body['includePnl'];
      case 'clear':
        files.remove(body['kind']);
      case 'reset':
        _import
          ..['source'] = null
          ..['files'] = <String, Json>{}
          ..['job'] = null
          ..remove('kinds');
      case 'load':
        // What QuickBooks sent: the chart, customers, suppliers and the trial balance.
        for (final (kind, name, count) in const [('accounts', 'QuickBooks chart of accounts', 42), ('trialBalance', 'QuickBooks trial balance', 38), ('customers', 'QuickBooks customers', 17), ('vendors', 'QuickBooks suppliers', 9)]) {
          files[kind] = {'name': name, 'count': count, 'problems': <String>[]};
        }
      case 'connect':
        return {'url': 'https://console.askvi.ae/api/mobile/v1/imports/connect?ticket=demo', 'returnScheme': 'ae.askvi.app'};
      case 'template':
        return {
          'file': {'fileName': 'askvi-${body['kind']}-template.csv', 'data': 'TmFtZSxUeXBlCg=='},
        };
      case 'run':
        _import['job'] = {
          'state': 'done',
          'progress': null,
          'result': {
            'accountsCreated': 38,
            'accountsReused': 4,
            'accountsFailed': <String>[],
            'contactsCreated': 26,
            'contactsFailed': <String>[],
            'opening': 'posted',
            'openingLines': 38,
          },
        };
    }
    return _importState();
  }

  /// QuickBooks history, one step at a time, as the website's history route answers.
  Json _qboHistory(Json body) {
    final year = DateTime.now().year;
    return switch (body['op']) {
      'dry_run' => {
        'ok': true,
        'transactions': 412,
        'byType': {'Invoice': 180, 'Payment': 151, 'Bill': 48, 'JournalEntry': 33},
        'accounts': {'create': 6},
        'askviBook': {'freshBookNeeded': false, 'journals': 0},
      },
      'prepare' => {
        'ok': true,
        'months': [
          for (var m = 1; m <= 3; m++) {'start': '$year-${'$m'.padLeft(2, '0')}-01', 'end': DateTime(year, m + 1, 0).toIso8601String().substring(0, 10)},
        ],
      },
      'opening' || 'month' => {
        'ok': true,
        'results': {'posted': 24, 'replayed': 0, 'changed': 0, 'failed': 0},
        'failures': <String>[],
      },
      'fx' => {'ok': true, 'accounts': <Json>[]},
      'check' => {'ok': true, 'asOf': body['end'], 'accounts': 42, 'differences': <Json>[]},
      _ => {'ok': true},
    };
  }

  Json _payrollReports(String month, Map<String, String> query) {
    final export = query['export'];
    if (export != null) return {'fileName': 'payroll-$export-$month.csv', 'data': 'RW1wbG95ZWUsTmV0ClByaXlhIE1lbm9uLDEyNTAwLjAw'};
    return {
      'runs': [
        {'id': 'run-1', 'period': month, 'version': 1, 'approved': true},
      ],
      'selected': 'run-1',
      'compareId': null,
      'period': month,
      'version': 1,
      'approved': true,
      'summary': {
        'employees': 1,
        'basic': 800000,
        'allowances': 400000,
        'grossRegular': 1200000,
        'overtime': 0,
        'bonus': 50000,
        'extras': 0,
        'unpaidLeave': 0,
        'authorisedDeductions': 0,
        'deductions': 0,
        'net': 1250000,
        'due': _in(20),
      },
      'payslips': [
        {'employeeId': 'emp-1', 'name': 'Priya Menon', 'number': 'AV-0001', 'jobTitle': 'Accountant', 'net': 1250000},
      ],
      'variance': null,
      'exports': [
        for (final (kind, ready) in const [
          ('summary', true),
          ('salary', true),
          ('bank', true),
          ('wps-validation', true),
          ('payment-status', true),
          ('unpaid', true),
          ('variance', false),
          ('gratuity', true),
          ('journal', true),
          ('audit', true),
        ])
          {'kind': kind, 'available': ready, 'note': ready ? null : 'Not yet'},
      ],
    };
  }

  Json _reminders() {
    Json item(String id, String companyId, String companyName, String kind, String title, int days, String? person) {
      final paused = _renewed.contains(id);
      return {
        'id': id,
        'companyId': companyId,
        'companyName': companyName,
        'kind': kind,
        'title': title,
        'dueDate': _in(days),
        'days': days,
        'person': person,
        'owned': true,
        'paused': paused,
        'canMarkRenewed': !paused,
      };
    }

    return {
      'follows': true,
      'items': [
        item('rem-1', 'demo-1', 'Al Noor Trading LLC', 'licence_expiry', 'Trade licence expiry', 39, null),
        item('rem-2', 'demo-2', 'Al Noor Services FZE', 'visa_expiry', 'Residence visa expiry', 120, 'Sample Person'),
      ],
      'kinds': [
        {'kind': 'licence_expiry', 'label': 'Trade licence expiry', 'email': true},
        {'kind': 'establishment_card_expiry', 'label': 'Establishment card expiry', 'email': true},
        {'kind': 'passport_expiry', 'label': 'Passport expiry', 'email': true},
        {'kind': 'visa_expiry', 'label': 'Residence visa expiry', 'email': true},
        {'kind': 'emirates_id_expiry', 'label': 'Emirates ID expiry', 'email': true},
        {'kind': 'vat_return_due', 'label': 'VAT return due', 'email': true},
        {'kind': 'corporate_tax_filing_due', 'label': 'Corporate tax filing due', 'email': false},
      ],
      'teams': [
        {
          'companyId': 'demo-1',
          'companyName': 'Al Noor Trading LLC',
          'members': [
            {'userId': 'u1', 'email': 'owner@alnoor.example', 'chosen': true},
            {'userId': 'u2', 'email': 'accounts@alnoor.example', 'chosen': false},
          ],
        },
      ],
    };
  }

  Json _invoicePacks() => {
    'suggested': 'trading',
    'packs': [
      {
        'id': 'trading',
        'name': 'Trading',
        'fields': [
          {'scope': 'line', 'key': 'hs_code', 'label': 'HS code', 'enabled': true},
          {'scope': 'invoice', 'key': 'po_number', 'label': 'Purchase order', 'enabled': true},
        ],
      },
      {
        'id': 'logistics',
        'name': 'Shipping and logistics',
        'fields': [
          {'scope': 'invoice', 'key': 'shipment_ref', 'label': 'Shipment ref.', 'enabled': true},
          {'scope': 'invoice', 'key': 'bl_awb', 'label': 'B/L or AWB no.', 'enabled': true},
          {'scope': 'line', 'key': 'charge_type', 'label': 'Charge type', 'enabled': true},
        ],
      },
      {
        'id': 'services',
        'name': 'Professional services',
        'fields': [
          {'scope': 'invoice', 'key': 'project', 'label': 'Project', 'enabled': true},
        ],
      },
    ],
  };

  /// The website People page's identity dates, for the same parties the company record lists.
  Json _expiries() {
    Json id(String status, int? days) => {'status': status, 'expiry': days == null ? null : _in(days), 'days': days};
    return {
      'people': [
        {
          'partyId': 'p-1',
          'name': 'Sample Owner',
          'kind': 'individual',
          'nationality': 'United Arab Emirates',
          'dateOfBirth': '1980-05-14',
          'roles': ['shareholder', 'manager'],
          'ownership': 100,
          'employment': null,
          'passport': id('present', 610),
          'visa': id('not_provided', null),
          'emiratesId': id('present', 410),
        },
        {
          'partyId': 'p-2',
          'name': 'Sample Person',
          'kind': 'individual',
          'nationality': 'India',
          'dateOfBirth': '1991-11-02',
          'roles': ['employee'],
          'ownership': null,
          'employment': {'jobTitle': 'Accountant', 'status': 'active'},
          'passport': id('present', 820),
          'visa': id('present', 120),
          'emiratesId': id('present', 118),
        },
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
    if (parts.length == 1) {
      return {
        'tickets': [ticket],
      };
    }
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
  Future<Json> put(String path, Json body) async {
    if (path.endsWith('/invoice-design') && body['design'] is Map) {
      _design = {...(body['design'] as Map).cast<String, dynamic>()};
      return {'saved': true, 'design': _design};
    }
    return {'saved': true};
  }

  @override
  Future<Json> patch(String path, Json body) async => {'saved': true};

  @override
  Future<Json> file(String path, PickedDocument document) async {
    final uri = Uri.parse(path);
    if (uri.pathSegments.firstOrNull == 'imports') {
      // A file from the old system: its rows are counted for the step it belongs to.
      (_import['files'] as Map)['${uri.queryParameters['kind']}'] = {'name': document.name, 'count': 12, 'problems': <String>[]};
      return _importState();
    }
    if (uri.path.endsWith('/attachments')) return {'id': 'att-new', 'file_name': document.name};
    return _read(path);
  }

  Json _read(String path) => path.endsWith('/reconcile')
      // A bank statement read the website's way: its rows for the import step.
      ? {
          'rows': [
            {'date': _in(-1), 'description': 'MONTHLY ACCOUNT FEE', 'reference': '', 'amountMinor': '-5250'},
            {'date': _in(0), 'description': 'TRANSFER GULF STAR SUPPLIES', 'reference': 'FT2615', 'amountMinor': '525000'},
          ],
          'problems': <String>[],
          'tooMany': false,
        }
      : {
          'extraction': {
            'supplierName': {'value': 'City Stationery'},
            'invoiceNumber': {'value': 'CS-1042'},
            'lineDescription': {'value': 'Paper and pens'},
            'grossMinor': {'value': 21000},
            'taxMinor': {'value': 1000},
            'issueDate': {'value': _in(-3)},
            'category': 'Office supplies',
          },
        };

  @override
  Future<Json> post(String path, Json body, {Duration? wait}) async {
    if (path == '/tickets') return {'id': 'tkt-1'};
    if (path.startsWith('/books/') && path.endsWith('/receipts')) {
      final lines = (body['lines'] as List? ?? const []).whereType<Map>();
      final net = lines.fold<int>(0, (sum, l) => sum + (((num.tryParse('${l['unitPrice']}') ?? 0) * 100).round() * ((l['quantity'] as num?) ?? 1).toInt()));
      final vat = lines.fold<int>(0, (sum, l) => sum + (l['vat'] == 'standard' ? ((((num.tryParse('${l['unitPrice']}') ?? 0) * 100).round() * ((l['quantity'] as num?) ?? 1).toInt()) * 0.05).round() : 0));
      final n = _receipts.length + 1;
      final id = 'rcpt-$n';
      final number = 'SR-${'$n'.padLeft(4, '0')}';
      _receipts.insert(0, {'id': id, 'number': number, 'date': body['date'] ?? _in(0), 'customer': body['customerName'] ?? '', 'total': net + vat, 'method': body['method'] ?? 'cash', 'status': 'paid'});
      return {'id': id, 'number': number, 'total': net + vat};
    }
    if (path == '/links/web') return {'url': 'https://console.askvi.ae/open?t=demo', 'expiresInSeconds': 300};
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
    if (path.startsWith('/team/invitations/')) {
      _invitations.removeWhere((i) => path.endsWith('/${i['id']}'));
      return {'ok': true, 'accepted': body['action'] == 'accept'};
    }
    if (path.startsWith('/imports/')) return _importStep(body);
    if (path.endsWith('/api/accounting/connect/quickbooks/history')) return _qboHistory(body);
    if (path.startsWith('/accounting-period/')) {
      final opened = _openPeriod == null;
      _openPeriod ??= {'id': 'period-1', 'start': '${DateTime.now().year}-01-01', 'end': '${DateTime.now().year}-12-31'};
      return {'openPeriod': _openPeriod, 'opened': opened};
    }
    if (path == '/account' && body['action'] == 'cancel_plans') return {'ok': true, 'cancelled': 1};
    if (path.startsWith('/books/') && path.endsWith('/vat')) {
      _vatFiled.add('${body['filingId']}');
      return {'filed': true, 'filings': _vat(const {})['filings']};
    }
    if (path.startsWith('/books/') && path.endsWith('/credit-notes')) return {'id': 'cn-3', 'saved': true};
    if (path.startsWith('/payroll/') && path.endsWith('/journals')) return {'saved': true, 'posted': 1};
    if (path.startsWith('/payroll/') && path.endsWith('/templates')) {
      if (body['action'] == 'delete') {
        _templates.removeWhere((t) => t['id'] == body['templateId']);
        return {'saved': true};
      }
      final id = 'tpl-${_templates.length + 1}';
      _templates.add({'id': id, 'name': body['name'], 'delimiter': body['delimiter'], 'includeHeader': body['includeHeader'], 'wpsOnly': body['wpsOnly'], 'columns': body['columns']});
      return {'id': id};
    }
    if (path.startsWith('/payroll/') && path.endsWith('/template')) return {'fileName': 'salaries-${_in(0).substring(0, 7)}.csv', 'data': 'RW1wIE5vLE5hbWUsSUJBTixBbW91bnQK'};
    if (path.startsWith('/payroll/') && path.contains('/payslips/')) return {'fileName': 'sample.pdf', 'data': 'JVBERg=='};
    if (path.startsWith('/payroll/') && path.endsWith('/sif')) return {'fileName': 'sample.SIF', 'data': 'U0NS'};
    if (path.startsWith('/payroll/')) return path.endsWith('/runs') ? {'id': 'run-1'} : {'saved': true, 'booksProblem': null};
    if (path.startsWith('/books/') && path.endsWith('/invoices')) return {'id': 'inv-1'};
    if (path.startsWith('/books/') && path.endsWith('/pdf')) {
      final number = switch (body['id']) {
        'cn-1' => 'CN-0001',
        'est-1' => 'EST-1001',
        'rcpt-1' => 'SR-0001',
        _ => 'INV-0007',
      };
      return {'fileName': '$number.pdf', 'data': 'JVBERi0xLjQ='};
    }
    if (path.startsWith('/reminders/') && path.endsWith('/renewed')) {
      _renewed.add(path.split('/')[2]);
      return {'saved': true, 'pausedDays': 30};
    }
    if (path == '/account/security') {
      switch (body['action']) {
        case 'enroll':
          _mfaPending = true;
          return {'id': 'factor-new', 'secret': 'JBSWY3DPEHPK3PXP', 'uri': 'otpauth://totp/AskVi:sara@example.com?secret=JBSWY3DPEHPK3PXP&issuer=AskVi'};
        case 'verify':
          _mfaPending = false;
          _mfaOn = true;
          return {'tokens': null};
        case 'remove':
          _mfaOn = false;
          return {'removed': true, 'tokens': null};
        default:
          _mfaPending = false;
          return {'removed': true};
      }
    }
    if (path == '/api-keys') {
      final company = demoCompanies().where((c) => c.id == body['companyId']).firstOrNull;
      final n = _apiKeys.length + 1;
      _apiKeys.insert(0, {
        'id': 'key-$n',
        'companyId': body['companyId'],
        'companyName': company?.name ?? 'Company',
        'name': body['name'],
        'prefix': 'askvi_live_D3m$n',
        'createdAt': _in(0),
        'lastUsedAt': null,
      });
      return {'key': 'askvi_live_D3m${n}x9QpL2vK7sT4wZ8bN1cR6'};
    }
    if (path.contains('/api/accounting/') && path.endsWith('/banking')) {
      return body['op'] == 'import' ? {'added': (body['rows'] as List? ?? const []).length, 'skipped': 0} : {'saved': true};
    }
    if (path.contains('/api/accounting/') && (path.endsWith('/accounts') || path.endsWith('/accounts/manage'))) {
      return {
        'account': {'id': 'acc-new', 'code': body['action'] == 'rename' ? '1000' : '1300', 'name': body['name'], 'kind': body['kind'] ?? 'asset', 'active': body['active'] ?? true},
      };
    }
    if (path.endsWith('/documents/drafts') || path.endsWith('/spend/drafts')) return {'documentId': 'doc-new'};
    if (path.contains('/api/accounting/') && path.endsWith('/contacts')) {
      return {
        'contact': {'id': 'sup-new'},
      };
    }
    // Demo answers that show what the real Vi agent returns: figure tiles and an Approve card.
    final asked = '${body['message'] ?? ''}'.toLowerCase();
    if (path == '/conversations/turn' && asked.contains('profit')) {
      return {
        'conversationId': 'demo-chat',
        'steps': 3,
        'stepList': [
          {'label': 'Reading your accounts', 'state': 'done'},
          {'label': 'Checking invoices', 'state': 'done'},
          {'label': 'Checking expenses', 'state': 'done'},
        ],
        'answer':
            'Your business made a **profit of AED 196,119.87** so far this year.\nIncome: AED 1,912,891.02 · Expenses: AED 1,716,771.15 · Net profit: AED 196,119.87\nPeriod: 1 Jan – 14 Dec 2026\n\n| Top income | Amount AED |\n|---|---:|\n| Services | 1,896,427.41 |\n| Sales - retail | 16,463.61 |\n\n[Open Profit and Loss](/app/accounting/reports/profit-and-loss)',
      };
    }
    if (path == '/conversations/turn' && asked.contains('customer')) {
      return {
        'conversationId': 'demo-chat',
        'answer': 'Here it is. Check the card and press **Approve** to add **Gulf Star Trading LLC**. Payment terms are Net 30 days by default.',
        'cards': [
          {
            'id': 'card-1',
            'title': 'Add customer Gulf Star Trading LLC',
            'token': 'demo',
            'rows': [
              ['Name', 'Gulf Star Trading LLC'],
              ['Email', 'accounts@gulfstar.example'],
              ['Payment terms', 'Net 30 days'],
              ['Address', 'United Arab Emirates'],
            ],
            'note': 'Nothing is saved until you press Approve.',
          },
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
    if (path == '/providers') {
      switch (body['do']) {
        case 'save':
          _providers.removeWhere((p) => p['id'] == body['id']);
          _providers.add({...body, 'id': body['id'] ?? 'prov-${_providers.length + 1}'});
        case 'remove':
          _providers.removeWhere((p) => p['id'] == body['id']);
        case 'ask':
          _quotes.insert(0, {'id': 'quote-${_quotes.length + 1}', 'kind': 'licence_expiry', 'provider': _providers.first['name'], 'status': 'sent', 'createdAt': _in(0)});
          return {'message': 'Vi will write to ${_providers.first['name']} in a few minutes.'};
      }
      return {'message': 'Saved.'};
    }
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
    _documents.insert(0, {'id': 'doc-${_documents.length + 1}', 'type': type, 'filename': document.name, 'size': document.bytes.length, 'createdAt': _in(0), 'expiry': expiry});
  }

  @override
  Future<Json> attach(PickedDocument document, {String? companyId}) async => {'id': 'file-${document.name}', 'name': document.name};

  @override
  Future<String> hear(PickedDocument audio, String sessionId) async => 'When does my trade licence expire?';

  @override
  Future<Json> sendBytes(String path, Uint8List bytes) async => {'lines': <String>[], 'partial': 'when does my trade licence expire'};

  @override
  Future<Json> dictateWhole(PickedDocument audio, String language) async => {'id': 'demo-dictation'};

  @override
Future<void> delete(String path) async {
    final uri = Uri.parse(path);
    if (uri.path == '/chats') {
      _deletedChats.add('${uri.queryParameters['id']}');
      return;
    }
    if (path.startsWith('/api-keys/')) {
      _apiKeys.removeWhere((k) => path.endsWith('/${k['id']}'));
      return;
    }
    _documents.removeWhere((d) => path.endsWith('/${d['id']}'));
  }
}
