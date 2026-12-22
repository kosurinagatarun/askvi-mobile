import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/icons.dart';
import '../../design/chrome.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/companies.dart';
import '../company/intake.dart';
import '../workspace/parts.dart' show CardList;
import '../workspace/workspace.dart';
import '../legal/ai_consent.dart';
import '../support/upgrade.dart';
import 'vi_chat.dart';
import 'vi_steps.dart';
import 'vi_cards.dart';
import 'vi_links.dart';
import 'vi_table.dart';
import 'dictation.dart';
import 'vi_documents_picker.dart';
import '../books/forms.dart' show confirmFirst;
import '../help/help_data.dart' show viPrefillProvider;
import 'package:image_picker/image_picker.dart';
import 'vi_agents.dart';

/// The kinds of file a chat message accepts (as on the website: Excel and CSV sheets too, for bulk imports).
final viFilePickerProvider = Provider<Future<PickedDocument?> Function()>(
  (ref) => () async {
    final f = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'jpg', 'jpeg', 'png', 'xlsx', 'csv'],
    );
    return f == null ? null : PickedDocument(f.name, await f.readAsBytes());
  },
);

/// A photo from the phone's gallery for a chat message (resized, like camera photos).
final viPhotoPickerProvider = Provider<Future<PickedDocument?> Function()>(
  (ref) => () async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 2500,
      maxHeight: 2500,
      imageQuality: 85,
    );
    return x == null ? null : PickedDocument(x.name, await x.readAsBytes());
  },
);

/// A message reads in its own language's direction, whatever the app is set to.
TextDirection viDirection(String text) {
  final first = RegExp(
    r'[A-Za-z\u0590-\u08FF\uFB1D-\uFEFC]',
  ).firstMatch(text)?.group(0);
  return first != null && first.codeUnitAt(0) >= 0x590
      ? TextDirection.rtl
      : TextDirection.ltr;
}

/// A question typed somewhere else, such as search, to be asked in a new chat.
class ViAsk extends Notifier<String?> {
  @override
  String? build() => null;
  void ask(String text) => state = text;
  void taken() => state = null;
}

final viAskProvider = NotifierProvider<ViAsk, String?>(ViAsk.new);

/// How often a general chat is checked for a reply from the AskVi team.
const viTeamCheck = Duration(seconds: 10);

/// The longest recording the server accepts comfortably.

/// Wider windows keep past chats beside the conversation.
const _historyBeside = 1280.0;

class ViScreen extends ConsumerStatefulWidget {
  const ViScreen({super.key});
  @override
  ConsumerState<ViScreen> createState() => _ViScreenState();
}

class _ViScreenState extends ConsumerState<ViScreen> {
  late final ViChat _chat = ViChat(
    ref.read(workspaceProvider),
    onSaved: () {
      if (mounted) ref.invalidate(remoteProvider('/chats'));
    },
  );
  final _words = TextEditingController();
  // The box is one thin line (plus, the words, mic) until the person taps it; then it opens to the words on top
  // and plus / mic / send underneath, and it folds back after Send (owner, 2026-12-19).
  final _focus = FocusNode();
  final _fieldKey = GlobalKey();
  bool _wasOpen = false;
  bool get _open =>
      _focus.hasFocus ||
      _words.text.isNotEmpty ||
      _chat.files.isNotEmpty ||
      _chat.attaching ||
      _dict.phase != DictationPhase.idle;
  void _foldCheck() {
    if (mounted && _open != _wasOpen) setState(() {});
  }

  /// Until the person asks or chooses something, the chat follows the company on screen.
  bool _chosen = false;

  /// The company last seen on the app's screens, to notice when the person switches.
  String? _appCompany;

  /// A company chat moves with the app: after a switch or a newly added company, Ask Vi
  /// must not go on saving into the one before.
  void _followCompany(String? id) {
    if (id == null) return;
    final before = _appCompany;
    _appCompany = id;
    if (before == null || before == id || !_chosen) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _appCompany != id) return;
      if (_chat.scope == ViScope.company && _chat.companyId != id) _start(ViScope.company, id);
    });
  }

  /// False while another tab is on screen.
  bool _showing = true;
  Timer? _team;
  // Voice typing: live words while you speak, tidied text when you stop (our own speech service).
  late final DictationController _dict =
      DictationController(
        workspace: ref.read(workspaceProvider),
        words: _words,
        maxLetters: viMaxLetters,
        strings: () => context.l10n,
      )..addListener(() {
        if (mounted) setState(() {});
      });

  @override
  void initState() {
    super.initState();
    _focus.addListener(_foldCheck);
    _words.addListener(_foldCheck);
    _team = Timer.periodic(viTeamCheck, (_) {
      final away = WidgetsBinding.instance.lifecycleState;
      if (_showing && (away == null || away == AppLifecycleState.resumed))
        _chat.checkTeam();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _takePrefill());
  }

  /// A question handed over from the Help screens ("Ask Vi about this"): put it in the box, ready to send.
  void _takePrefill() {
    if (!mounted) return;
    final text = ref.read(viPrefillProvider);
    if (text == null || text.isEmpty) return;
    ref.read(viPrefillProvider.notifier).set(null);
    setState(() {
      _chosen = true;
      _words.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    });
  }

  @override
  void dispose() {
    _team?.cancel();
    _chat.dispose();
    _dict.dispose();
    _words.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// The chat on screen was deleted from the history: a fresh one takes its place.
  void _closeDeleted(String id) {
    if (mounted && _chat.conversationId == id)
      _start(_chat.scope, _chat.companyId);
  }

  void _start(ViScope scope, [String? company]) {
    _chosen = true;
    _words.clear();
    _chat.start(scope, company: company);
  }

  Future<void> _send([String? suggestion]) async {
    final text = suggestion ?? _words.text;
    if (text.trim().isEmpty || _chat.busy || _chat.attaching) return;
    if (!await aiAllowed(context, ref)) {
      // A tapped suggestion or a question from Search stays in the box.
      if (mounted && suggestion != null) _words.text = suggestion;
      return;
    }
    if (!mounted || _chat.busy) return;
    _chosen = true;
    if (suggestion == null) _words.clear();
    // Fold the box back to its thin line.
    _focus.unfocus();
    await _chat.send(text);
  }

  /// One attach option from the menu above the paperclip.
  Future<void> _attachFrom(Future<PickedDocument?> Function() pick) async {
    final l = context.l10n;
    if (!await aiAllowed(context, ref) || !mounted) return;
    final document = await pick();
    if (document == null || !mounted) return;
    if (document.bytes.length > scanMaxBytes)
      return toast(context, l.scanTooLarge);
    _chosen = true;
    await attempt(context, () => _chat.attach(document));
  }

  /// "From your AskVi documents": pick saved company documents and attach them.
  Future<void> _attachSaved() async {
    final company = _chat.companyId;
    if (company == null) return;
    if (!await aiAllowed(context, ref) || !mounted) return;
    final picked = await showViDocumentPicker(context, company);
    if (picked == null || !mounted) return;
    _chosen = true;
    for (final d in picked) {
      if (!mounted) return;
      await attempt(context, () => _chat.attachSaved(d.id, d.name));
    }
  }

  Future<void> _openPast(Json row) {
    _chosen = true;
    _words.clear();
    return _chat.open(row);
  }

  Future<void> _chooseScope(List<Company> companies) async {
    final l = context.l10n;
    await showApSheet<void>(
      window: true,
      context,
      title: l.viScopeTitle,
      builder: (c) {
        void pick(ViScope scope, [String? id]) {
          Navigator.pop(c);
          _start(scope, id);
        }

        return SheetMenu([
          for (final company in companies)
            ApRow(
              title: company.name,
              subtitle: l.viCompanyNote,
              icon: TI.company,
              onTap: () => pick(ViScope.company, company.id),
            ),
          if (companies.length > 1)
            ApRow(
              title: l.viAllCompanies,
              subtitle: l.viAllNote,
              icon: TI.overview,
              onTap: () => pick(ViScope.all),
            ),
          ApRow(
            title: l.viGeneral,
            subtitle: l.viGeneralNote,
            icon: TI.star,
            onTap: () => pick(ViScope.general),
          ),
        ]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    ref.listen<String?>(viPrefillProvider, (_, next) {
      if (next != null) _takePrefill();
    });
    final loaded = ref.watch(companiesProvider);
    final companies = loaded.value ?? const <Company>[];
    final current = ref.watch(currentCompanyProvider);
    _followCompany(current?.id);
    final wide = MediaQuery.sizeOf(context).width >= _historyBeside;
    _showing = TickerMode.of(context);
    if (ref.watch(viAskProvider) != null && !loaded.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final text = mounted ? ref.read(viAskProvider) : null;
        if (text == null) return;
        ref.read(viAskProvider.notifier).taken();
        final company = ref.read(currentCompanyProvider);
        _start(
          company == null ? ViScope.general : ViScope.company,
          company?.id,
        );
        _send(text);
      });
    }
    return ListenableBuilder(
      listenable: _chat,
      builder: (context, _) {
        if (!_chosen) {
          _chat.scope = current == null ? ViScope.general : ViScope.company;
          _chat.companyId = current?.id;
        }
        final scopeName = switch (_chat.scope) {
          ViScope.company =>
            companies.where((c) => c.id == _chat.companyId).firstOrNull?.name ??
                '',
          ViScope.all => l.viAllCompanies,
          ViScope.general => l.viGeneral,
        };
        final empty =
            _chat.messages.isEmpty && _chat.failure == null && !_chat.busy;
        // Tap anywhere that is not the box, or pull down, to put the keyboard away; an empty box then folds to its thin line.
        Widget away(Widget child) => GestureDetector(
          behavior: HitTestBehavior.translucent,
          excludeFromSemantics: true,
          onTap: _focus.unfocus,
          onVerticalDragUpdate: (d) {
            if (d.delta.dy > 4) _focus.unfocus();
          },
          child: child,
        );
        final conversation = Column(
          children: [
            Expanded(child: away(_messages(context))),
            if (empty)
              away(
                Padding(
                  padding: const EdgeInsets.fromLTRB(AP.s4, 0, AP.s4, AP.s2),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    // With very large text, or on a short phone, the suggestions sit in one row that slides, to leave room.
                    child: MediaQuery.textScalerOf(context).scale(10) >= 16 || MediaQuery.sizeOf(context).height < 640
                        ? SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(spacing: AP.s2, children: [for (final s in _suggestions(l)) ActionChip(
                            label: Text(s),
                            backgroundColor: AP.surf,
                            side: BorderSide.none,
                            shape: const StadiumBorder(),
                            labelStyle: const TextStyle(fontSize: 13.5),
                            onPressed: () => _send(s),
                          )]),
                          )
                        : Wrap(
                            spacing: AP.s2,
                            runSpacing: AP.s2,
                            children: [for (final s in _suggestions(l)) ActionChip(
                            label: Text(s),
                            backgroundColor: AP.surf,
                            side: BorderSide.none,
                            shape: const StadiumBorder(),
                            labelStyle: const TextStyle(fontSize: 13.5),
                            onPressed: () => _send(s),
                          )],
                          ),
                  ),
                ),
              ),
            away(
              Padding(
                padding: const EdgeInsets.fromLTRB(AP.s4, 0, AP.s4, AP.s2),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ActionChip(
                    label: Text(scopeName, overflow: TextOverflow.ellipsis),
                    backgroundColor: AP.tint,
                    side: BorderSide.none,
                    shape: const StadiumBorder(),
                    labelStyle: TextStyle(
                      color: AP.link,
                      fontWeight: FontWeight.w500,
                      fontSize: 13.5,
                    ),
                    onPressed: () => _chooseScope(companies),
                  ),
                ),
              ),
            ),
            _composer(context, ready: !loaded.isLoading || _chosen),
          ],
        );
        return ApPage(
          title: l.navVi,
          showSearch: false,
          actions: [
            IconButton(
              tooltip: l.viNewChat,
              icon: const Icon(TI.newChat),
              onPressed: () => _start(_chat.scope, _chat.companyId),
            ),
            if (!wide)
              IconButton(
                tooltip: l.viHistory,
                icon: const Icon(TI.history),
                onPressed: () => showApSheet<void>(
                  context,
                  title: l.viHistory,
                  builder: (c) => _History(
                    companies: companies,
                    onOpen: (row) {
                      Navigator.pop(c);
                      _openPast(row);
                    },
                    onDeleted: _closeDeleted,
                  ),
                ),
              ),
          ],
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 272,
                      decoration: BoxDecoration(
                        border: BorderDirectional(
                          end: BorderSide(color: AP.line),
                        ),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(AP.s3),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ApSectionTitle(l.viHistory),
                            _History(
                              companies: companies,
                              onOpen: _openPast,
                              onDeleted: _closeDeleted,
                              selected: _chat.conversationId,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(child: conversation),
                  ],
                )
              : conversation,
        );
      },
    );
  }

  List<String> _suggestions(AppLocalizations l) => switch (_chat.scope) {
    ViScope.company => [l.viSuggestDue, l.viSuggestExpiry, l.viSuggestDocs],
    ViScope.all => [l.viSuggestVisa, l.viSuggestMonth],
    ViScope.general => [l.viSuggestRenew, l.viSuggestVat],
  };

  Widget _messages(BuildContext context) {
    final l = context.l10n;
    final failure = _chat.failure;
    if (_chat.messages.isEmpty && failure == null && !_chat.busy) {
      final note = switch (_chat.scope) {
        ViScope.company => l.viCompanyNote,
        ViScope.all => l.viAllNote,
        ViScope.general => l.viGeneralNote,
      };
      return Center(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(AP.s4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AP.amber,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x59F5A30F),
                      blurRadius: 24,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(TI.starFilled, color: AP.onAmber, size: 28),
              ),
              const SizedBox(height: AP.s2),
              HandText(l.handVi),
              Text(
                l.viGreeting,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -.8,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: AP.s1),
              Text(
                note,
                textAlign: TextAlign.center,
                style: TextStyle(color: AP.t2),
              ),
            ],
          ),
        ),
      );
    }
    final items = <Widget>[
      for (final m in _chat.messages)
        _Bubble(
          m,
          companyId: _chat.companyId,
          conversationId: _chat.conversationId,
        ),
      if (_chat.choices.isNotEmpty)
        Wrap(
          spacing: AP.s2,
          runSpacing: AP.s2,
          children: [
            for (final choice in _chat.choices)
              ActionChip(
                label: Text(choice['name'] as String? ?? ''),
                onPressed: () {
                  final question = _chat.messages.lastWhere((m) => m.mine).text;
                  _start(ViScope.company, choice['id'] as String);
                  _send(question);
                },
              ),
          ],
        ),
      if (_chat.busy)
        if (_chat.liveSteps.isNotEmpty)
          Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_chat.workingAgent case final agent?) ...[
                  Row(
                    children: [
                      ViAgentFace(agent, size: 28),
                      const SizedBox(width: AP.s2),
                      Text(agent.fullName, style: TextStyle(color: agent.colour, fontSize: 13, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: AP.s2),
                ],
                ViStepsCard(_chat.liveSteps, working: true),
              ],
            ),
          )
        else if (_chat.workingAgent case final agent?)
          _AgentWorking(agent)
        else
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.viThinking,
                style: TextStyle(color: AP.t2, fontSize: 13),
              ),
              if (!MediaQuery.disableAnimationsOf(context))
                Padding(
                  padding: EdgeInsets.only(top: AP.s1),
                  child: SizedBox(
                    width: 120,
                    child: LinearProgressIndicator(
                      minHeight: 2,
                      color: AP.mid,
                      backgroundColor: AP.tint,
                    ),
                  ),
                ),
            ],
          ),
        ),
      if (failure != null)
        Container(
          padding: const EdgeInsets.all(AP.s3),
          decoration: BoxDecoration(
            color: AP.warnBg,
            borderRadius: BorderRadius.circular(AP.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // At the plan's limit only the AI stops, so say that and what still works.
              if (failure is ApiException && failure.aiUsedUp) ...[
                Text(
                  l.aiOnlyUsedUp,
                  style: TextStyle(color: AP.t1, fontSize: 14, height: 1.4),
                ),
                const SizedBox(height: AP.s1),
                Text(
                  _reason(l, failure),
                  style: TextStyle(color: AP.t2, fontSize: 13, height: 1.4),
                ),
              ] else
                Text(
                  '${l.viNotSent} ${_reason(l, failure)}',
                  style: TextStyle(color: AP.warn, fontSize: 13),
                ),
              Wrap(
                children: [
                  if (failure is ApiException && failure.needsUpgrade)
                    TextButton(
                      onPressed: () => showUpgrade(context),
                      child: Text(l.upgradePlan),
                    ),
                  if (_chat.canRetry)
                    TextButton(
                      onPressed: () async {
                        if (await aiAllowed(context, ref)) await _chat.retry();
                      },
                      child: Text(l.retry),
                    ),
                ],
              ),
            ],
          ),
        ),
    ];
    // Reversed, so the newest message stays in view.
    return SelectionArea(
      child: ListView.builder(
        reverse: true,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(AP.s4),
        itemCount: items.length,
        itemBuilder: (_, i) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.only(top: AP.s3),
                child: items[items.length - 1 - i],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The server's own sentence when it gave one.
  String _reason(AppLocalizations l, Object error) {
    final said = error is ApiException ? error.code : null;
    return said != null && said.contains(' ')
        ? said
        : describeError(l, error).$1;
  }

  Widget _composer(BuildContext context, {required bool ready}) {
    final l = context.l10n;
    // Offered only when voice is switched on for this person.
    final canDictate =
        ref.watch(remoteProvider('/dictate')).value?['show'] == true;
    final canSend = ready && !_chat.busy && !_chat.attaching && !_dict.busy;
    final camera = ref.read(licencePickerProvider);
    final canAttach = ready && _chat.canAttach && _chat.scope != ViScope.all;
    // One look for the whole box: a roomy text area on top, the buttons in a row underneath (owner, 2026-12-15).
    // Light box (owner, 2026-12-15): white with a fine edge and soft shadow.
    final icon = AP.t2;
    // On a short screen (a phone held sideways) everything stays on one line.
    final screen = MediaQuery.sizeOf(context);
    final bigText = MediaQuery.textScalerOf(context).scale(10) > 15;
    final short = screen.height < 480 || (bigText && screen.height < 720);
    final Widget field = CallbackShortcuts(
      // Enter sends from a keyboard; Shift+Enter starts a new line.
      bindings: {const SingleActivator(LogicalKeyboardKey.enter): _send},
      child: TextField(
        key: _fieldKey,
        controller: _words,
        readOnly: _dict.busy,
        focusNode: _focus,
        minLines: 1,
        maxLines: 8,
        maxLength: viMaxLetters,
        textInputAction: TextInputAction.newline,
        style: TextStyle(color: AP.t1, fontSize: 16, height: 1.4),
        cursorColor: AP.amber,
        decoration: InputDecoration(
          hintText: l.viComposerHint,
          hintMaxLines: 1,
          counterText: '',
          filled: false,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AP.s1,
            vertical: 14,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          hintStyle: TextStyle(color: AP.t3, fontSize: 16),
        ),
      ),
    );
    final open = _open;
    _wasOpen = open;
    final attachTools = <Widget>[
      if (_chat.scope != ViScope.all)
        // A small menu right above the paperclip, never a panel at the bottom of the screen.
        MenuAnchor(
          alignmentOffset: const Offset(0, 6),
          style: MenuStyle(
            backgroundColor: WidgetStatePropertyAll(AP.card),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: AP.tint2),
              ),
            ),
            elevation: const WidgetStatePropertyAll(3),
            shadowColor: const WidgetStatePropertyAll(Color(0x22000000)),
            surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(vertical: AP.s2),
            ),
          ),
          menuChildren: [
            _menuItem(
              TI.upload,
              l.viAttachUploadFile,
              () => _attachFrom(ref.read(viFilePickerProvider)),
            ),
            if (camera.hasCamera)
              _menuItem(
                TI.camera,
                l.viAttachTakePhoto,
                () => _attachFrom(camera.camera),
              ),
            _menuItem(
              TI.image,
              l.viAttachUploadPhoto,
              () => _attachFrom(ref.read(viPhotoPickerProvider)),
            ),
            if (_chat.companyId != null)
              _menuItem(TI.documents, l.viAttachFromDocs, _attachSaved),
          ],
          builder: (context, menu, _) => IconButton(
            tooltip: l.viAttachMenu,
            color: icon,
            icon: const Icon(TI.attach),
            onPressed: canAttach
                ? () => menu.isOpen ? menu.close() : menu.open()
                : null,
          ),
        ),
    ];
    final micTools = <Widget>[
      if (canDictate)
        IconButton(
          tooltip: _dict.phase == DictationPhase.recording
              ? l.dictStop
              : l.dictOpen,
          icon: Icon(
            _dict.phase == DictationPhase.recording ? TI.close : TI.microphone,
          ),
          color: _dict.phase == DictationPhase.recording ? AP.amber : icon,
          onPressed:
              ready &&
                  _dict.phase != DictationPhase.requesting &&
                  _dict.phase != DictationPhase.transcribing
              ? _dict.toggle
              : null,
        ),
    ];
    final sendTools = <Widget>[
      IconButton.filled(
        tooltip: l.viSend,
        style: IconButton.styleFrom(
          backgroundColor: AP.amber,
          foregroundColor: AP.onAmber,
          disabledBackgroundColor: AP.dark ? const Color(0xFF3D3420) : const Color(0xFFF6E7C8),
          disabledForegroundColor: AP.dark ? const Color(0xFF8A7A55) : const Color(0xFFB8A27A),
          fixedSize: const Size(44, 44),
        ),
        icon: const Icon(TI.send),
        onPressed: canSend ? _send : null,
      ),
    ];
    final tools = [...attachTools, ...micTools, const Spacer(), ...sendTools];
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 792),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AP.s3, AP.s1, AP.s3, AP.s2),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOut,
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: EdgeInsetsDirectional.fromSTEB(
                  open ? AP.s3 : AP.s1,
                  open ? AP.s2 : 2,
                  open ? AP.s2 : AP.s1,
                  open ? AP.s2 : 2,
                ),
                decoration: BoxDecoration(
                  color: AP.card,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: AP.tint2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1A0F172A),
                      blurRadius: 24,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                // The whole white card is one writing area: a tap anywhere on it (not on a button) starts typing.
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: _focus.requestFocus,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Attached files sit inside the box as small cards.
                      if (_chat.files.isNotEmpty || _chat.attaching)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: AP.s1,
                            bottom: AP.s1,
                          ),
                          child: Wrap(
                            spacing: AP.s2,
                            runSpacing: AP.s2,
                            children: [
                              for (final f in _chat.files)
                                _FileCard(
                                  name: f.name,
                                  onRemove: () => _chat.remove(f.id),
                                  removeLabel: l.viRemoveFile,
                                ),
                              if (_chat.attaching) const _FileCard(name: null),
                            ],
                          ),
                        ),
                      DictationStrip(_dict),
                      if (_dict.error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            _dict.error!,
                            style: TextStyle(
                              fontSize: 12,
                              color: AP.warn,
                            ),
                          ),
                        ),
                      if (_dict.status != null && !_dict.busy)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            _dict.status!,
                            style: TextStyle(fontSize: 12, color: AP.t3),
                          ),
                        ),
                      if (short)
                        Row(
                          children: [
                            ...tools.take(tools.length - 2),
                            Expanded(child: field),
                            ...tools
                                .skip(tools.length - 2)
                                .where((w) => w is! Spacer),
                          ],
                        )
                      else if (!open)
                        // Thin: plus, the words, mic.
                        Row(
                          children: [
                            ...attachTools,
                            Expanded(child: field),
                            ...micTools,
                          ],
                        )
                      else ...[
                        // Open: the words on top; plus on the left, mic and send on the right.
                        field,
                        Row(
                          children: [
                            ...attachTools,
                            const Spacer(),
                            ...micTools,
                            ...sendTools,
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _menuItem(IconData glyph, String label, VoidCallback onTap) =>
      MenuItemButton(
        leadingIcon: Icon(glyph, size: 20, color: AP.t1),
        onPressed: onTap,
        style: const ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size(240, 48)),
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: AP.s4),
          ),
        ),
        child: Text(label, style: TextStyle(fontSize: 15, color: AP.t1)),
      );
}

/// A file in the chat box: icon, name and a remove button; without a name it is the one still uploading.
class _FileCard extends StatelessWidget {
  const _FileCard({required this.name, this.onRemove, this.removeLabel});
  final String? name;
  final VoidCallback? onRemove;
  final String? removeLabel;

  @override
  Widget build(BuildContext context) {
    final image =
        name != null &&
        RegExp(
          r'\.(jpe?g|png|webp|heic|heif)$',
          caseSensitive: false,
        ).hasMatch(name!);
    return Container(
      constraints: const BoxConstraints(maxWidth: 240),
      padding: const EdgeInsetsDirectional.fromSTEB(AP.s2, AP.s2, AP.s1, AP.s2),
      decoration: BoxDecoration(
        color: AP.surf2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AP.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AP.tint,
              borderRadius: BorderRadius.circular(8),
            ),
            child: name == null
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AP.mid,
                    ),
                  )
                : Icon(
                    image ? TI.image : TI.documents,
                    size: 18,
                    color: AP.link,
                  ),
          ),
          const SizedBox(width: AP.s2),
          Flexible(
            child: Text(
              name ?? '…',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AP.t1, fontSize: 13),
            ),
          ),
          if (onRemove != null)
            IconButton(
              tooltip: removeLabel,
              visualDensity: VisualDensity.compact,
              iconSize: 16,
              color: AP.t2,
              icon: const Icon(TI.close),
              onPressed: onRemove,
            ),
        ],
      ),
    );
  }
}

class _Bubble extends ConsumerWidget {
  const _Bubble(this.message, {this.companyId, this.conversationId});
  final ViMessage message;
  final String? companyId;
  final String? conversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (message.mine) {
      return Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Container(
          margin: const EdgeInsetsDirectional.only(start: AP.s8),
          padding: const EdgeInsets.symmetric(
            horizontal: AP.s4,
            vertical: AP.s3,
          ),
          decoration: BoxDecoration(
            color: AP.ink,
            borderRadius: BorderRadiusDirectional.only(
              topStart: Radius.circular(22),
              topEnd: Radius.circular(22),
              bottomStart: Radius.circular(22),
              bottomEnd: Radius.circular(6),
            ),
          ),
          child: Text(
            message.text,
            textDirection: viDirection(message.text),
            style: const TextStyle(
              height: 1.4,
              fontSize: 15,
              color: Color(0xFFF7F7F5),
            ),
          ),
        ),
      );
    }
    final body = TextStyle(color: AP.t1, fontSize: 15, height: 1.45);
    final head = body.copyWith(fontSize: 15, fontWeight: FontWeight.w700);
    // Same as the website: "Label: AED 1.00 · Label: AED 2.00" lines become figure tiles.
    final split = splitFigures(message.text);
    final bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: AP.s4, vertical: AP.s3),
      decoration: BoxDecoration(
        color: AP.surf,
        borderRadius: BorderRadiusDirectional.only(
          topStart: Radius.circular(6),
          topEnd: Radius.circular(22),
          bottomStart: Radius.circular(22),
          bottomEnd: Radius.circular(22),
        ),
      ),
      child: Directionality(
        textDirection: viDirection(message.text),
        child: _Labelled(
          label: message.team ? context.l10n.viTeam : null,
          agent: message.agent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // What Vi did for this answer; only a count from a server that does not say.
              if (message.stepList.isNotEmpty) ...[
                ViStepsDone(message.stepList),
                const SizedBox(height: AP.s2),
              ] else if (message.steps > 0) ...[
                Row(
                  children: [
                    Icon(TI.checkCircle, size: 15, color: AP.t3),
                    const SizedBox(width: AP.s2),
                    Flexible(
                      child: Text(
                        context.l10n.viWorkedSteps(message.steps),
                        style: TextStyle(color: AP.t3, fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AP.s2),
              ],
              if (split.figures.isNotEmpty) ...[
                ViFigures(split.figures),
                const SizedBox(height: AP.s3),
              ],
              _AnswerBody(
                text: split.rest,
                onOpen: (href) => openViLink(context, ref, href, companyId: companyId),
                markdown: (data) => MarkdownBody(
                  data: data,
                  onTapLink: (_, href, _) => openViLink(context, ref, href, companyId: companyId),
                  // Pictures in an answer are never fetched.
                  imageBuilder: (_, _, alt) => Text(alt ?? '', style: body),
                  styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                      .copyWith(
                        p: body,
                        h1: head,
                        h2: head,
                        h3: head,
                        h4: head,
                        strong: const TextStyle(fontWeight: FontWeight.w700),
                        a: TextStyle(
                          color: AP.link,
                          decoration: TextDecoration.underline,
                          decorationColor: AP.mid,
                          fontWeight: FontWeight.w600,
                        ),
                        listBullet: body,
                        tableHead: body.copyWith(fontWeight: FontWeight.w700),
                        tableBody: body,
                        tableBorder: TableBorder.all(color: AP.midSoft),
                        tableColumnWidth: const IntrinsicColumnWidth(),
                        blockquote: body,
                        blockquoteDecoration: BoxDecoration(
                          color: AP.mid3,
                          borderRadius: BorderRadius.circular(AP.rSm),
                        ),
                        code: body.copyWith(backgroundColor: AP.mid3),
                        codeblockDecoration: BoxDecoration(
                          color: AP.mid3,
                          borderRadius: BorderRadius.circular(AP.rSm),
                        ),
                        horizontalRuleDecoration: const BoxDecoration(
                          border: Border(top: BorderSide(color: AP.midSoft)),
                        ),
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    // Google Play's rule for AI apps: every Vi answer can be reported from the app (a support ticket).
    final report = message.team
        ? null
        : Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: AP.t3,
                padding: const EdgeInsets.symmetric(horizontal: AP.s2),
                textStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 12.5,
                  decoration: TextDecoration.underline,
                ),
              ),
              onPressed: () => showViReport(
                context,
                ref,
                answer: message.text,
                companyId: companyId,
              ),
              child: Text(context.l10n.viReport),
            ),
          );
    if (message.cards.isEmpty || companyId == null) {
      return report == null
          ? bubble
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [bubble, report],
            );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        bubble,
        ?report,
        for (final card in message.cards)
          ViApproveCard(
            key: ValueKey('${card['token']}'),
            card: card,
            companyId: companyId!,
            conversationId: conversationId,
          ),
      ],
    );
  }
}

/// A small name above a reply that is not from Vi.
class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child, this.agent});
  final String? label;
  final ViAgent? agent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (agent case final a?) {
      // Same small label as before, with the teammate's round photo and name.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ViAgentFace(a, size: 20),
              const SizedBox(width: AP.s2),
              Flexible(
                child: Text(
                  a.fullName,
                  style: TextStyle(color: a.colour, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: AP.s1),
          child,
        ],
      );
    }
    return label == null
        ? child
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label!,
                style: TextStyle(color: AP.t3, fontSize: 12, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AP.s1),
              child,
            ],
          );
  }
}

/// The dark line shown while a teammate works: round photo, name and what they are doing.
class _AgentWorking extends StatelessWidget {
  const _AgentWorking(this.agent);
  final ViAgent agent;

  @override
  Widget build(BuildContext context) {
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    return Semantics(
      liveRegion: true,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 14, 4),
          decoration: BoxDecoration(color: AP.ink, borderRadius: BorderRadius.circular(999)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ViAgentFace(agent, size: 26),
              const SizedBox(width: AP.s2),
              Flexible(
                child: Text(
                  '${agent.fullName} · ${agent.working(arabic)}…',
                  style: const TextStyle(color: Color(0xFFF7F7F5), fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Past chats from this account, on the app and the website.
class _History extends ConsumerWidget {
  const _History({
    required this.companies,
    required this.onOpen,
    required this.onDeleted,
    this.selected,
  });
  final List<Company> companies;
  final ValueChanged<Json> onOpen;

  /// A chat was deleted (its id), so an open copy of it can be closed.
  final ValueChanged<String> onDeleted;
  final String? selected;

  /// Deletes one past chat, after asking. Same rows the website lists, so it goes from both.
  Future<void> _delete(BuildContext context, WidgetRef ref, Json row) async {
    final l = context.l10n;
    final yes = await confirmFirst(
      context,
      title: l.viDeleteChat,
      body: l.viDeleteChatBody,
      action: l.delete,
      danger: true,
      icon: TI.trash,
    );
    if (!yes || !context.mounted) return;
    final id = row['id'] as String? ?? '';
    final kind = row['kind'] as String? ?? 'general';
    final done = await attempt(
      context,
      () => ref
          .read(workspaceProvider)
          .delete(
            '/chats?kind=${Uri.encodeQueryComponent(kind)}&id=${Uri.encodeQueryComponent(id)}',
          ),
    );
    if (!done) return;
    ref.invalidate(remoteProvider('/chats'));
    onDeleted(id);
    if (context.mounted) toast(context, l.viChatDeleted);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final quiet = TextStyle(color: AP.t2, fontSize: 13);
    return ref
        .watch(remoteProvider('/chats'))
        .when(
          skipLoadingOnReload: true,
          loading: () => Text(l.loading, style: quiet),
          error: (e, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(describeError(l, e).$1, style: quiet),
              TextButton(
                onPressed: () => ref.invalidate(remoteProvider('/chats')),
                child: Text(l.retry),
              ),
            ],
          ),
          data: (data) {
            final rows = rowsOf(data['chats']);
            if (rows.isEmpty) return Text(l.viNoChats, style: quiet);
            // Chats from the last week first, then the rest, each in a card as on the board.
            final cutoff = DateTime.now().subtract(const Duration(days: 7));
            bool recent(Json r) =>
                (DateTime.tryParse('${r['updatedAt']}') ?? DateTime(2000))
                    .isAfter(cutoff);
            Widget tile(Json row) => ListTile(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: AP.s2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AP.rSm),
              ),
              selected: row['id'] == selected,
              selectedTileColor: AP.tint,
              leading: Icon(TI.chat, size: 19, color: AP.link),
              title: Text(
                row['title'] as String? ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                switch (row['kind']) {
                  'company' =>
                    companies
                            .where((c) => c.id == row['companyId'])
                            .firstOrNull
                            ?.name ??
                        '',
                  'all' => l.viAllCompanies,
                  _ => l.viGeneral,
                },
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => onOpen(row),
              onLongPress: () => _delete(context, ref, row),
              trailing: IconButton(
                tooltip: l.viDeleteChat,
                visualDensity: VisualDensity.compact,
                icon: Icon(TI.trash, size: 18, color: AP.t3),
                onPressed: () => _delete(context, ref, row),
              ),
            );
            Widget group(String title, List<Json> part) => part.isEmpty
                ? const SizedBox.shrink()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ApSectionTitle(title),
                      CardList([for (final row in part) tile(row)]),
                    ],
                  );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                group(l.thisWeek, rows.where(recent).toList()),
                group(l.earlier, rows.where((r) => !recent(r)).toList()),
              ],
            );
          },
        );
  }
}

/// "Report this answer": a reason and an optional note, sent to the AskVi team as a support ticket.
Future<void> showViReport(
  BuildContext context,
  WidgetRef ref, {
  required String answer,
  String? companyId,
}) async {
  final l = context.l10n;
  var reason = 'wrong';
  final note = TextEditingController();
  var busy = false;
  final sent = await showApSheet<bool>(
    context,
    title: l.viReport,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, update) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RadioGroup<String>(
            groupValue: reason,
            onChanged: (v) => update(() => reason = v ?? reason),
            child: Column(
              children: [
                for (final (key, label) in [
                  ('wrong', l.viReportWrong),
                  ('offensive', l.viReportOffensive),
                  ('other', l.viReportOther),
                ])
                  RadioListTile<String>(
                    value: key,
                    title: Text(label),
                    contentPadding: EdgeInsets.zero,
                  ),
              ],
            ),
          ),
          TextField(
            controller: note,
            maxLines: 3,
            maxLength: 1000,
            decoration: InputDecoration(
              hintText: l.viReportNote,
              counterText: '',
            ),
          ),
          const SizedBox(height: AP.s3),
          ApButton(
            l.viReportSend,
            loading: busy,
            onPressed: () async {
              update(() => busy = true);
              final ok = await attempt(
                sheet,
                () => ref.read(workspaceProvider).post('/chats/report', {
                  'companyId': ?companyId,
                  'reason': reason,
                  'note': note.text,
                  'answer': answer,
                }),
              );
              if (!sheet.mounted) return;
              update(() => busy = false);
              if (ok) Navigator.of(sheet).pop(true);
            },
          ),
        ],
      ),
    ),
  );
  note.dispose();
  if (sent == true && context.mounted) toast(context, l.viReportThanks);
}

/// An answer: prose as markdown, and the tables in it as cards or compact
/// tables chosen from what the table holds (see vi_table.dart).
class _AnswerBody extends StatelessWidget {
  const _AnswerBody({
    required this.text,
    required this.markdown,
    required this.onOpen,
  });
  final String text;
  final Widget Function(String data) markdown;
  final void Function(String href) onOpen;

  @override
  Widget build(BuildContext context) {
    final blocks = splitViBlocks(text);
    if (blocks.every((b) => b.table == null)) return markdown(text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final b in blocks)
          if (b.table case final table?)
            ViTableView(data: table, onOpen: onOpen)
          else
            markdown(b.text!),
      ],
    );
  }
}
