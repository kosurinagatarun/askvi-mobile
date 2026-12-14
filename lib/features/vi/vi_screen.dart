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
import 'vi_chat.dart';
import 'vi_cards.dart';
import 'vi_links.dart';
import 'voice.dart';

/// The kinds of file a chat message accepts.
final viFilePickerProvider = Provider<Future<PickedDocument?> Function()>(
  (ref) => () async {
    final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['pdf', 'docx', 'jpg', 'jpeg', 'png']);
    return f == null ? null : PickedDocument(f.name, await f.readAsBytes());
  },
);

/// A message reads in its own language's direction, whatever the app is set to.
TextDirection viDirection(String text) {
  final first = RegExp(r'[A-Za-z\u0590-\u08FF\uFB1D-\uFEFC]').firstMatch(text)?.group(0);
  return first != null && first.codeUnitAt(0) >= 0x590 ? TextDirection.rtl : TextDirection.ltr;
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
const _longestRecording = Duration(seconds: 60);

enum _Voice { idle, recording, hearing }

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

  /// Until the person asks or chooses something, the chat follows the company on screen.
  bool _chosen = false;

  /// False while another tab is on screen.
  bool _showing = true;
  Timer? _team;
  _Voice _voice = _Voice.idle;
  Timer? _limit;
  String _voiceSession = newViId();

  @override
  void initState() {
    super.initState();
    _team = Timer.periodic(viTeamCheck, (_) {
      final away = WidgetsBinding.instance.lifecycleState;
      if (_showing && (away == null || away == AppLifecycleState.resumed)) _chat.checkTeam();
    });
  }

  @override
  void dispose() {
    _team?.cancel();
    _limit?.cancel();
    _chat.dispose();
    _words.dispose();
    super.dispose();
  }

  void _start(ViScope scope, [String? company]) {
    _chosen = true;
    _words.clear();
    _voiceSession = newViId();
    _chat.start(scope, company: company);
  }

  /// First tap records, second tap turns it into text to check before sending.
  Future<void> _speak(Recorder recorder, Object? problem) async {
    final l = context.l10n;
    if (_voice == _Voice.hearing) return;
    if (_voice == _Voice.idle) {
      if (problem is String) return toast(context, problem);
      var started = false;
      try {
        started = await recorder.start();
      } catch (_) {
        started = false;
      }
      if (!mounted) return;
      if (!started) return toast(context, l.viNoMicrophone);
      _limit = Timer(_longestRecording, () => _speak(recorder, null));
      return setState(() => _voice = _Voice.recording);
    }
    _limit?.cancel();
    setState(() => _voice = _Voice.hearing);
    await attempt(context, () async {
      final audio = await recorder.stop();
      final heard = audio == null ? '' : await ref.read(workspaceProvider).hear(audio, _voiceSession);
      if (!mounted) return;
      if (heard.isEmpty) return toast(context, l.viNotHeard);
      final typed = _words.text.trim();
      var text = typed.isEmpty ? heard : '$typed $heard';
      if (text.length > viMaxLetters) text = text.substring(0, viMaxLetters);
      _words.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
    });
    if (mounted) setState(() => _voice = _Voice.idle);
  }

  Future<void> _send([String? suggestion]) async {
    final text = suggestion ?? _words.text;
    if (text.trim().isEmpty || _chat.busy || _chat.attaching) return;
    _chosen = true;
    if (suggestion == null) _words.clear();
    await _chat.send(text);
  }

  Future<void> _attach() async {
    final l = context.l10n;
    final camera = ref.read(licencePickerProvider);
    var pick = ref.read(viFilePickerProvider);
    if (camera.hasCamera) {
      final chosen = await showApSheet<Future<PickedDocument?> Function()>(
      window: true,
        context,
        title: l.viAttachFile,
        builder: (c) => SheetMenu(
          [
            ApRow(title: l.viAttachPhoto, icon: TI.camera, onTap: () => Navigator.pop(c, camera.camera)),
            ApRow(title: l.viAttachFile, icon: TI.upload, onTap: () => Navigator.pop(c, pick)),
          ],
        ),
      );
      if (chosen == null) return;
      pick = chosen;
    }
    final document = await pick();
    if (document == null || !mounted) return;
    if (document.bytes.length > scanMaxBytes) return toast(context, l.scanTooLarge);
    _chosen = true;
    await attempt(context, () => _chat.attach(document));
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

        return SheetMenu(
          [
            for (final company in companies)
              ApRow(title: company.name, subtitle: l.viCompanyNote, icon: TI.company, onTap: () => pick(ViScope.company, company.id)),
            if (companies.length > 1)
              ApRow(title: l.viAllCompanies, subtitle: l.viAllNote, icon: TI.overview, onTap: () => pick(ViScope.all)),
            ApRow(title: l.viGeneral, subtitle: l.viGeneralNote, icon: TI.star, onTap: () => pick(ViScope.general)),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final loaded = ref.watch(companiesProvider);
    final companies = loaded.value ?? const <Company>[];
    final current = ref.watch(currentCompanyProvider);
    final wide = MediaQuery.sizeOf(context).width >= _historyBeside;
    _showing = TickerMode.of(context);
    if (ref.watch(viAskProvider) != null && !loaded.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final text = mounted ? ref.read(viAskProvider) : null;
        if (text == null) return;
        ref.read(viAskProvider.notifier).taken();
        final company = ref.read(currentCompanyProvider);
        _start(company == null ? ViScope.general : ViScope.company, company?.id);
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
          ViScope.company => companies.where((c) => c.id == _chat.companyId).firstOrNull?.name ?? '',
          ViScope.all => l.viAllCompanies,
          ViScope.general => l.viGeneral,
        };
        final empty = _chat.messages.isEmpty && _chat.failure == null && !_chat.busy;
        final conversation = Column(
          children: [
            Expanded(child: _messages(context)),
            if (empty)
              Padding(
                padding: const EdgeInsets.fromLTRB(AP.s4, 0, AP.s4, AP.s2),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Wrap(
                    spacing: AP.s2,
                    runSpacing: AP.s2,
                    children: [
                      for (final s in _suggestions(l))
                        ActionChip(
                          label: Text(s),
                          backgroundColor: AP.surf,
                          side: BorderSide.none,
                          shape: const StadiumBorder(),
                          labelStyle: const TextStyle(fontSize: 13.5),
                          onPressed: () => _send(s),
                        ),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AP.s4, 0, AP.s4, AP.s2),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: ActionChip(
                  label: Text(scopeName, overflow: TextOverflow.ellipsis),
                  backgroundColor: AP.tint,
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  labelStyle: const TextStyle(color: AP.mid, fontWeight: FontWeight.w500, fontSize: 13.5),
                  onPressed: () => _chooseScope(companies),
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
            IconButton(tooltip: l.viNewChat, icon: const Icon(TI.newChat), onPressed: () => _start(_chat.scope, _chat.companyId)),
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
                      decoration: const BoxDecoration(
                        border: BorderDirectional(end: BorderSide(color: AP.line)),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(AP.s3),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ApSectionTitle(l.viHistory),
                            _History(companies: companies, onOpen: _openPast, selected: _chat.conversationId),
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
                  boxShadow: const [BoxShadow(color: Color(0x59F5A30F), blurRadius: 24, offset: Offset(0, 10))],
                ),
                child: const Icon(TI.starFilled, color: AP.onAmber, size: 28),
              ),
              const SizedBox(height: AP.s2),
              HandText(l.handVi),
              Text(
                l.viGreeting,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w300, letterSpacing: -.8, height: 1.1),
              ),
              const SizedBox(height: AP.s1),
              Text(
                note,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AP.t2),
              ),
            ],
          ),
        ),
      );
    }
    final items = <Widget>[
      for (final m in _chat.messages) _Bubble(m, companyId: _chat.companyId, conversationId: _chat.conversationId),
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
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.viThinking, style: const TextStyle(color: AP.t2, fontSize: 13)),
              if (!MediaQuery.disableAnimationsOf(context))
                const Padding(
                  padding: EdgeInsets.only(top: AP.s1),
                  child: SizedBox(
                    width: 120,
                    child: LinearProgressIndicator(minHeight: 2, color: AP.mid, backgroundColor: AP.tint),
                  ),
                ),
            ],
          ),
        ),
      if (failure != null)
        Container(
          padding: const EdgeInsets.all(AP.s3),
          decoration: BoxDecoration(color: AP.warnBg, borderRadius: BorderRadius.circular(AP.r)),
          child: Row(
            children: [
              Expanded(
                child: Text('${l.viNotSent} ${_reason(l, failure)}', style: const TextStyle(color: AP.warn, fontSize: 13)),
              ),
              if (_chat.canRetry) TextButton(onPressed: _chat.retry, child: Text(l.retry)),
            ],
          ),
        ),
    ];
    // Reversed, so the newest message stays in view.
    return SelectionArea(
      child: ListView.builder(
        reverse: true,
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
    return said != null && said.contains(' ') ? said : describeError(l, error).$1;
  }

  Widget _composer(BuildContext context, {required bool ready}) {
    final l = context.l10n;
    // Offered only when voice is switched on for this person.
    final voice = ref.watch(remoteProvider('/voice')).value;
    final recorder = voice?['show'] == true ? ref.watch(recorderProvider) : null;
    final canSend = ready && !_chat.busy && !_chat.attaching;
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 792),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AP.s4, AP.s1, AP.s4, AP.s3),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_chat.attaching) Text(l.loading, style: const TextStyle(color: AP.t2, fontSize: 12)),
                if (_voice != _Voice.idle)
                  Semantics(
                    liveRegion: true,
                    child: Text(_voice == _Voice.recording ? l.viListening : l.viHearing, style: const TextStyle(color: AP.t2, fontSize: 12)),
                  ),
                if (_chat.files.isNotEmpty)
                  Wrap(
                    spacing: AP.s2,
                    children: [
                      for (final f in _chat.files)
                        InputChip(
                          label: Text(f.name, overflow: TextOverflow.ellipsis),
                          deleteIcon: const Icon(TI.close, size: 16),
                          deleteButtonTooltipMessage: l.viRemoveFile,
                          onDeleted: () => _chat.remove(f.id),
                        ),
                    ],
                  ),
                Container(
                  padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 6, 6),
                  decoration: BoxDecoration(color: AP.ink, borderRadius: BorderRadius.circular(30)),
                  child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (_chat.scope != ViScope.all)
                      IconButton(
                        tooltip: l.viAttachFile,
                        color: const Color(0xFF8C8C88),
                        icon: const Icon(TI.attach),
                        onPressed: ready && _chat.canAttach ? _attach : null,
                      ),
                    Expanded(
                      child: CallbackShortcuts(
                        // Enter sends from a keyboard; Shift+Enter starts a new line.
                        bindings: {const SingleActivator(LogicalKeyboardKey.enter): _send},
                        child: TextField(
                          controller: _words,
                          minLines: 1,
                          maxLines: 4,
                          maxLength: viMaxLetters,
                          textInputAction: TextInputAction.newline,
                          style: const TextStyle(color: Color(0xFFF7F7F5), fontSize: 15),
                          cursorColor: AP.amber,
                          decoration: InputDecoration(
                            hintText: l.viComposerHint,
                            hintMaxLines: 1,
                            counterText: '',
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            hintStyle: const TextStyle(color: AP.onInk2, fontSize: 15),
                          ),
                        ),
                      ),
                    ),
                    if (recorder != null)
                      IconButton(
                        tooltip: _voice == _Voice.recording ? l.viStopSpeaking : l.viSpeak,
                        icon: Icon(_voice == _Voice.recording ? TI.stop : TI.microphone),
                        color: _voice == _Voice.recording ? AP.amber : const Color(0xFF8C8C88),
                        onPressed: ready && _voice != _Voice.hearing ? () => _speak(recorder, voice?['problem']) : null,
                      ),
                    const SizedBox(width: AP.s2),
                    IconButton.filled(
                      tooltip: l.viSend,
                      style: IconButton.styleFrom(backgroundColor: AP.amber, foregroundColor: AP.ink, disabledBackgroundColor: const Color(0xFF4A3A1A), fixedSize: const Size(46, 46)),
                      icon: const Icon(TI.send),
                      onPressed: canSend ? _send : null,
                    ),
                  ],
                ),
                ),
              ],
            ),
          ),
        ),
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
          padding: const EdgeInsets.symmetric(horizontal: AP.s4, vertical: AP.s3),
          decoration: const BoxDecoration(color: AP.ink, borderRadius: BorderRadiusDirectional.only(topStart: Radius.circular(22), topEnd: Radius.circular(22), bottomStart: Radius.circular(22), bottomEnd: Radius.circular(6))),
          child: Text(message.text, textDirection: viDirection(message.text), style: const TextStyle(height: 1.4, fontSize: 15, color: Color(0xFFF7F7F5))),
        ),
      );
    }
    const body = TextStyle(color: AP.t1, fontSize: 15, height: 1.45);
    final head = body.copyWith(fontSize: 15, fontWeight: FontWeight.w700);
    // Same as the website: "Label: AED 1.00 · Label: AED 2.00" lines become figure tiles.
    final split = splitFigures(message.text);
    final bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: AP.s4, vertical: AP.s3),
      decoration: const BoxDecoration(color: AP.surf, borderRadius: BorderRadiusDirectional.only(topStart: Radius.circular(6), topEnd: Radius.circular(22), bottomStart: Radius.circular(22), bottomEnd: Radius.circular(22))),
      child: Directionality(
        textDirection: viDirection(message.text),
        child: _Labelled(
          label: message.team ? context.l10n.viTeam : null,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (split.figures.isNotEmpty) ...[ViFigures(split.figures), const SizedBox(height: AP.s3)],
          MarkdownBody(
          data: split.rest,
          onTapLink: (_, href, _) => openViLink(context, ref, href),
          // Pictures in an answer are never fetched.
          imageBuilder: (_, _, alt) => Text(alt ?? '', style: body),
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
            p: body,
            h1: head,
            h2: head,
            h3: head,
            h4: head,
            strong: const TextStyle(fontWeight: FontWeight.w700),
            a: const TextStyle(
              color: AP.mid,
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
            blockquoteDecoration: BoxDecoration(color: AP.mid3, borderRadius: BorderRadius.circular(AP.rSm)),
            code: body.copyWith(backgroundColor: AP.mid3),
            codeblockDecoration: BoxDecoration(color: AP.mid3, borderRadius: BorderRadius.circular(AP.rSm)),
            horizontalRuleDecoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AP.midSoft)),
            ),
          ),
        ),
          ]),
        ),
      ),
    );
    if (message.cards.isEmpty || companyId == null) return bubble;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      bubble,
      for (final card in message.cards) ViApproveCard(card: card, companyId: companyId!, conversationId: conversationId),
    ]);
  }
}

/// A small name above a reply that is not from Vi.
class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child});
  final String? label;
  final Widget child;

  @override
  Widget build(BuildContext context) => label == null
      ? child
      : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label!,
              style: const TextStyle(color: AP.t3, fontSize: 12, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AP.s1),
            child,
          ],
        );
}

/// Past chats from this account, on the app and the website.
class _History extends ConsumerWidget {
  const _History({required this.companies, required this.onOpen, this.selected});
  final List<Company> companies;
  final ValueChanged<Json> onOpen;
  final String? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    const quiet = TextStyle(color: AP.t2, fontSize: 13);
    return ref
        .watch(remoteProvider('/chats'))
        .when(
          skipLoadingOnReload: true,
          loading: () => Text(l.loading, style: quiet),
          error: (e, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(describeError(l, e).$1, style: quiet),
              TextButton(onPressed: () => ref.invalidate(remoteProvider('/chats')), child: Text(l.retry)),
            ],
          ),
          data: (data) {
            final rows = rowsOf(data['chats']);
            if (rows.isEmpty) return Text(l.viNoChats, style: quiet);
            // Chats from the last week first, then the rest, each in a card as on the board.
            final cutoff = DateTime.now().subtract(const Duration(days: 7));
            bool recent(Json r) => (DateTime.tryParse('${r['updatedAt']}') ?? DateTime(2000)).isAfter(cutoff);
            Widget tile(Json row) => ListTile(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: AP.s2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AP.rSm)),
              selected: row['id'] == selected,
              selectedTileColor: AP.tint,
              leading: const Icon(TI.chat, size: 19, color: AP.mid),
              title: Text(row['title'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                switch (row['kind']) {
                  'company' => companies.where((c) => c.id == row['companyId']).firstOrNull?.name ?? '',
                  'all' => l.viAllCompanies,
                  _ => l.viGeneral,
                },
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => onOpen(row),
            );
            Widget group(String title, List<Json> part) => part.isEmpty
                ? const SizedBox.shrink()
                : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    ApSectionTitle(title),
                    CardList([for (final row in part) tile(row)]),
                  ]);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [group(l.thisWeek, rows.where(recent).toList()), group(l.earlier, rows.where((r) => !recent(r)).toList())],
            );
          },
        );
  }
}
