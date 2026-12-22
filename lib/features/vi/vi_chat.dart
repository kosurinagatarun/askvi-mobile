import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../core/api_client.dart';
import '../company/intake.dart';
import '../workspace/workspace.dart';
import 'vi_agents.dart';
import 'vi_steps.dart';

/// What a chat is about. "company" reads that company's records, "all" answers
/// across every company, "general" uses no company records.
enum ViScope { company, all, general }

class ViMessage {
  const ViMessage(this.text, {required this.mine, this.team = false, this.cards = const [], this.steps = 0, this.stepList = const [], this.agent});

  /// What those steps were, when the server says.
  final List<ViStep> stepList;
  final String text;
  final bool mine;

  /// How many steps (tools) Vi worked through for this answer; 0 when not known.
  final int steps;

  /// Changes Vi prepared, each waiting for Approve (same cards as the website).
  final List<Map<String, dynamic>> cards;

  /// Written by a person at AskVi, not by Vi.
  final bool team;

  /// The AI teammate whose topic the question was (name + photo only); null = plain Vi.
  final ViAgent? agent;
}

/// The most files one message can carry (the server's rule).
const viMaxFiles = 3;
const viMaxLetters = 2000;

String newViId([Random? random]) {
  final r = random ?? Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
}

class _Job {
  _Job(this.text, this.files);
  final String text;
  final List<String> files;
  String turnId = newViId();
  String? conversationId;
}

/// One open chat. Anything still on its way when the chat changes is dropped,
/// so a reply can never land in a different chat.
class ViChat extends ChangeNotifier {
  ViChat(this._workspace, {this.onSaved});
  final Workspace _workspace;

  /// Called when the list of past chats may have changed.
  final VoidCallback? onSaved;

  ViScope scope = ViScope.general;
  String? companyId;
  String? conversationId;
  final messages = <ViMessage>[];
  final files = <({String id, String name})>[];
  List<Json> choices = const [];
  bool busy = false;
  bool attaching = false;

  /// The steps of the answer being worked on right now.
  List<ViStep> liveSteps = const [];

  /// Why the last message, or opening a past chat, did not work.
  Object? failure;
  _Job? _unsent;
  Json? _unopened;
  String? _routing;
  int _chat = 0;
  int _teamAfter = 0;
  bool _checking = false;
  bool _gone = false;

  /// Who is working on the question being asked now.
  ViAgent? get workingAgent => busy ? pickViAgent(_unsent?.text ?? '') : null;

  bool get canRetry => !busy && (_unsent != null || _unopened != null);
  bool get canAttach => scope != ViScope.all && files.length < viMaxFiles && !attaching;

  void _changed() {
    if (!_gone) notifyListeners();
  }

  void _clear() {
    _chat++;
    for (final f in files) {
      _drop(f.id);
    }
    files.clear();
    messages.clear();
    conversationId = null;
    choices = const [];
    busy = false;
    liveSteps = const [];
    attaching = false;
    failure = null;
    _unsent = null;
    _unopened = null;
    _routing = null;
    _teamAfter = 0;
    _checking = false;
  }

  void start(ViScope next, {String? company}) {
    _clear();
    scope = next;
    companyId = next == ViScope.company ? company : null;
    _changed();
  }

  /// Opens a past chat from the history list.
  Future<void> open(Json row) async {
    final kind = switch (row['kind']) {
      'company' => ViScope.company,
      'all' => ViScope.all,
      _ => ViScope.general,
    };
    _clear();
    scope = kind;
    companyId = row['companyId'] as String?;
    final chat = _chat;
    busy = true;
    _changed();
    final id = row['id'] as String;
    try {
      final data = await _workspace.get(
        kind == ViScope.company
            ? '/conversations?companyId=$companyId&conversationId=$id'
            : '/chats/saved?kind=${kind.name}&id=${Uri.encodeQueryComponent(id)}',
      );
      if (chat != _chat) return;
      conversationId = id;
      // Approve cards that are still waiting come back under the answer that brought them, as when it was sent.
      messages.addAll([
        for (final (i, m) in rowsOf(data['messages']).indexed)
          ViMessage(
            m['text'] as String? ?? '',
            mine: m['role'] == 'user',
            cards: m['role'] == 'user' ? const [] : rowsOf(m['cards']),
            // A saved reply gets the teammate of the question just above it.
            agent: m['role'] == 'user' || i == 0 ? null : pickViAgent(rowsOf(data['messages'])[i - 1]['text'] as String? ?? ''),
          ),
      ]);
    } catch (e) {
      if (chat != _chat) return;
      failure = e;
      _unopened = row;
    }
    busy = false;
    _changed();
  }

  /// Picks up what the AskVi team wrote, when they have taken over a general chat.
  Future<void> checkTeam() async {
    final id = conversationId;
    if (scope != ViScope.general || id == null || busy || _checking) return;
    final chat = _chat;
    _checking = true;
    try {
      final data = await _workspace.get('/chats/general/team?id=${Uri.encodeQueryComponent(id)}&after=$_teamAfter');
      if (chat != _chat) return;
      for (final m in rowsOf(data['messages'])) {
        final number = (m['id'] as num?)?.toInt() ?? 0;
        if (number <= _teamAfter) continue;
        _teamAfter = number;
        messages.add(ViMessage(m['body'] as String? ?? '', mine: false, team: true));
        _changed();
      }
    } catch (_) {
      // Tried again at the next check.
    } finally {
      if (chat == _chat) _checking = false;
    }
  }

  Future<void> send(String words) async {
    var text = words.trim();
    if (busy || attaching || text.isEmpty) return;
    if (text.length > viMaxLetters) text = text.substring(0, viMaxLetters);
    final job = _Job(text, [for (final f in files) f.id])..conversationId = conversationId;
    files.clear();
    choices = const [];
    messages.add(ViMessage(text, mine: true));
    await _run(job);
  }

  Future<void> retry() async {
    if (busy) return;
    if (_unopened case final row?) return open(row);
    if (_unsent case final job?) await _run(job);
  }

  Future<void> _run(_Job job) async {
    final chat = _chat;
    busy = true;
    failure = null;
    _unsent = job;
    liveSteps = const [];
    _changed();
    final watch = scope == ViScope.company ? _watchSteps(job.turnId, chat) : null;
    try {
      final reply = await _ask(job);
      if (chat != _chat) return;
      messages.add(ViMessage(reply['answer'] as String? ?? '', mine: false, cards: rowsOf(reply['cards']), steps: (reply['steps'] as num?)?.toInt() ?? 0, stepList: ViStep.listFrom(reply['stepList']), agent: pickViAgent(job.text)));
      conversationId = reply['conversationId'] as String? ?? conversationId;
      choices = rowsOf(reply['choices']);
      _routing = reply['routingContextToken'] as String?;
      _unsent = null;
      onSaved?.call();
    } catch (e) {
      if (chat != _chat) return;
      failure = e;
      // With no reply at all the server may have finished, so the same id is
      // sent again and is answered once. After a clear failure it is a new try.
      if (e is! ApiException || (e.error != ApiError.offline && e.error != ApiError.rejected)) job.turnId = newViId();
    } finally {
      watch?.cancel();
    }
    busy = false;
    liveSteps = const [];
    _changed();
  }

  /// Asks for the steps while the answer is on its way. A server without them is asked once.
  Timer _watchSteps(String turnId, int chat) {
    var asking = false;
    return Timer.periodic(const Duration(milliseconds: 1200), (timer) async {
      if (asking) return;
      asking = true;
      try {
        final data = await _workspace.get('/conversations/turn?turnId=$turnId');
        if (chat != _chat || !timer.isActive) return;
        final next = ViStep.listFrom(data['steps']);
        if (next.isNotEmpty) {
          liveSteps = next;
          _changed();
        }
      } catch (_) {
        timer.cancel();
      } finally {
        asking = false;
      }
    });
  }

  Future<Json> _ask(_Job job) async {
    const wait = Duration(seconds: 100); // Vi can take a while
    switch (scope) {
      case ViScope.company:
        final id = job.conversationId ??= newViId();
        if (conversationId == null) {
          final title = job.text.length > 80 ? job.text.substring(0, 80) : job.text;
          await _workspace.post('/conversations', {'companyId': companyId, 'conversationId': id, 'title': title});
        }
        return _workspace.post('/conversations/turn', {
          'companyId': companyId,
          'conversationId': id,
          'turnId': job.turnId,
          'message': job.text,
          'attachmentIds': job.files,
        }, wait: wait);
      case ViScope.all:
        return _workspace.post('/chats/all', {'message': job.text, 'conversationId': conversationId}, wait: wait);
      case ViScope.general:
        return _workspace.post('/chats/general', {
          'message': job.text,
          'conversationId': conversationId,
          'routingContextToken': _routing,
          'attachmentIds': job.files,
        }, wait: wait);
    }
  }

  /// Uploads a file to go with the next message.
  Future<void> attach(PickedDocument document) async {
    if (!canAttach) return;
    final chat = _chat;
    attaching = true;
    _changed();
    try {
      final saved = await _workspace.attach(document, companyId: companyId);
      if (chat != _chat) {
        _drop(saved['id'] as String);
        return;
      }
      files.add((id: saved['id'] as String, name: saved['name'] as String? ?? document.name));
    } finally {
      if (chat == _chat) {
        attaching = false;
        _changed();
      }
    }
  }

  /// Attaches a document already saved in the company's AskVi documents.
  Future<void> attachSaved(String documentId, String name) async {
    if (!canAttach || companyId == null) return;
    final chat = _chat;
    attaching = true;
    _changed();
    try {
      final saved = await _workspace.post('/chats/attachments/document', {'companyId': companyId, 'documentId': documentId});
      if (chat != _chat) {
        _drop(saved['id'] as String);
        return;
      }
      files.add((id: saved['id'] as String, name: saved['name'] as String? ?? name));
    } finally {
      if (chat == _chat) {
        attaching = false;
        _changed();
      }
    }
  }

  void remove(String id) {
    files.removeWhere((f) => f.id == id);
    _drop(id);
    _changed();
  }

  /// A file that will not be sent is deleted. If that fails it only stays unused.
  void _drop(String id) => _workspace.delete('/chats/attachments/$id').ignore();

  @override
  void dispose() {
    _gone = true;
    super.dispose();
  }
}
