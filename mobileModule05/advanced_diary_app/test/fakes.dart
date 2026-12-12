// Dobles de los servicios para los tests: sin Firebase, sin internet y sin proyecto en la nube.
// Las pantallas solo conocen las interfaces AuthService y DiaryRepository, por eso
// sustituirlas aquí es fácil.

import 'dart:async';

import 'package:advanced_diary_app/models/app_user.dart';
import 'package:advanced_diary_app/models/diary_entry.dart';
import 'package:advanced_diary_app/models/feeling.dart';
import 'package:advanced_diary_app/services/auth_service.dart';
import 'package:advanced_diary_app/services/diary_repository.dart';

const AppUser alice = AppUser(uid: 'u-alice', email: 'alice@example.com', displayName: 'Alice');
const AppUser noMail = AppUser(uid: 'u-gh', email: '', displayName: null);

class FakeAuthService implements AuthService {
  FakeAuthService({AppUser? signedIn}) : _user = signedIn;

  AppUser? _user;
  final StreamController<AppUser?> _changes = StreamController<AppUser?>.broadcast();

  // A quién «deja entrar» signIn.
  AppUser userToSignIn = alice;

  // Si se indica, signIn la lanzará (para probar los mensajes de error).
  AuthFailure? failure;

  // Si se indica, signIn espera a que termine (para probar «se está iniciando sesión»).
  Completer<void>? gate;

  final List<SignInProvider> signInCalls = [];
  int signOutCalls = 0;

  @override
  AppUser? get currentUser => _user;

  // Como en Firebase: enseguida el estado actual, luego cada cambio.
  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _user;
    yield* _changes.stream;
  }

  @override
  Future<AppUser> signIn(SignInProvider provider) async {
    signInCalls.add(provider);
    final Completer<void>? g = gate;
    if (g != null) await g.future;
    final AuthFailure? f = failure;
    if (f != null) throw f;
    _user = userToSignIn;
    _changes.add(_user);
    return userToSignIn;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    _user = null;
    _changes.add(null);
  }

  // «Firebase dejó entrar al usuario, pero el resultado de signIn se perdió»: llega solo el aviso
  // de authStateChanges (como en el teléfono con el fallo del plugin).
  void signInExternally(AppUser user) {
    _user = user;
    _changes.add(user);
  }

  // «El inicio de sesión desapareció solo» (token revocado, cierre desde otro dispositivo).
  void expireSession() {
    _user = null;
    _changes.add(null);
  }

  Future<void> dispose() => _changes.close();
}

class FakeDiaryRepository implements DiaryRepository {
  FakeDiaryRepository({List<DiaryEntry> entries = const [], this.owner = 'u-alice'}) {
    _entries.addAll(entries);
  }

  // De quién son las entradas del doble (los demás usuarios recibirán una lista vacía).
  final String owner;

  final List<DiaryEntry> _entries = [];
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _nextId = 1;

  // Si se indica, watchEntries emitirá este error en lugar de la lista.
  DiaryFailure? watchFailure;

  // true: la lista no se envía en absoluto (pantalla de «carga»).
  bool silent = false;

  // Si se indica, add/delete se aplican en local (la lista se actualizó), pero el Future
  // no termina hasta que se complete a mano: así se comporta Firestore sin red.
  Completer<void>? writeGate;

  // Si se indica, add/delete la lanzan (las reglas de la base no lo permitieron).
  DiaryFailure? writeFailure;

  final List<String> watchCalls = [];
  final List<EntryDraft> added = [];
  final List<String> deleted = [];

  List<DiaryEntry> get entries => List.unmodifiable(_entries);

  List<DiaryEntry> _sorted() {
    final List<DiaryEntry> copy = [..._entries];
    copy.sort((DiaryEntry a, DiaryEntry b) => b.date.compareTo(a.date)); // las nuevas arriba
    return copy;
  }

  @override
  Stream<List<DiaryEntry>> watchEntries(String userId) {
    watchCalls.add(userId);
    final DiaryFailure? failure = watchFailure;
    if (failure != null) return Stream<List<DiaryEntry>>.error(failure);

    return Stream<List<DiaryEntry>>.multi((MultiStreamController<List<DiaryEntry>> controller) {
      List<DiaryEntry> snapshot() => userId == owner ? _sorted() : <DiaryEntry>[];
      if (!silent) controller.add(snapshot());
      final StreamSubscription<void> sub = _changes.stream.listen((_) {
        if (!silent) controller.add(snapshot());
      });
      controller.onCancel = sub.cancel;
    });
  }

  @override
  Future<void> add(String userId, EntryDraft draft) async {
    final DiaryFailure? failure = writeFailure;
    if (failure != null) throw failure;
    added.add(draft);
    _entries.add(
      DiaryEntry(
        id: 'e${_nextId++}',
        email: draft.email,
        date: draft.date,
        title: draft.title,
        feeling: draft.feeling,
        content: draft.content,
      ),
    );
    _changes.add(null);
    final Completer<void>? gate = writeGate;
    if (gate != null) await gate.future;
  }

  @override
  Future<void> delete(String userId, String entryId) async {
    final DiaryFailure? failure = writeFailure;
    if (failure != null) throw failure;
    deleted.add(entryId);
    _entries.removeWhere((DiaryEntry e) => e.id == entryId);
    _changes.add(null);
    final Completer<void>? gate = writeGate;
    if (gate != null) await gate.future;
  }

  // Forzar el envío de la lista otra vez (tras cambiar el doble a mano).
  void notifyChanged() => _changes.add(null);

  Future<void> dispose() => _changes.close();
}

// Algunas entradas preparadas para los tests de la lista.
DiaryEntry sampleEntry(
  int n, {
  Feeling feeling = Feeling.satisfied,
  String? title,
  String? content,
  DateTime? date,
}) => DiaryEntry(
  id: 'seed$n',
  email: 'alice@example.com',
  date: date ?? DateTime(2026, 11, n),
  title: title ?? 'Day $n',
  feeling: feeling,
  content: content ?? 'Text of day $n.',
);
