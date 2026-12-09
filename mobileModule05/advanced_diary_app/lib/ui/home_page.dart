import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../models/app_user.dart';
import '../models/diary_entry.dart';
import '../services/diary_repository.dart';
import 'agenda_page.dart';
import 'diary_actions.dart';
import 'profile_page.dart';

// Carcasa del usuario que ha iniciado sesión: dos pestañas (perfil y agenda) bajo la
// barra inferior. Aquí, y solo aquí:
//   1. UNA sola suscripción a las entradas del usuario (las dos pestañas reciben la misma
//      lista; dos suscripciones serían lecturas dobles y podrían mostrar por un instante
//      datos distintos);
//   2. el guardián: si desaparece la sesión, volvemos al saludo;
//   3. los estados «carga» y «error» para las dos pestañas a la vez.
//
// El acceso solo para quien ha entrado se sostiene como en el módulo 04: el constructor exige un
// AppUser NO null, más la suscripción a authStateChanges, y la protección real de los datos
// son las firestore.rules.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.services, required this.user});

  final AppServices services;
  final AppUser user;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Stream<List<DiaryEntry>> _entries;
  StreamSubscription<AppUser?>? _authSubscription;
  int _tab = 0; // 0: perfil, 1: agenda

  late final DiaryActions _actions = DiaryActions(services: widget.services, user: widget.user);

  @override
  void initState() {
    super.initState();
    _subscribeToEntries();
    _authSubscription = widget.services.auth.authStateChanges().listen((AppUser? user) {
      if (user == null) _backToLogin();
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  // El flujo se crea una sola vez, y no en build (si no, la suscripción se recrearía
  // en cada redibujado). «Try again» llama a este mismo método.
  void _subscribeToEntries() {
    _entries = widget.services.diary.watchEntries(widget.user.uid);
  }

  void _backToLogin() {
    if (!mounted) return;
    // Hasta la primera página (el saludo); de paso se cierran las ventanas abiertas.
    Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
  }

  Future<void> _signOut() async {
    // La navegación la hará el guardián cuando llegue «ya no hay nadie».
    await widget.services.auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_tab == 0 ? 'My diary' : 'Diary agenda')),
      body: StreamBuilder<List<DiaryEntry>>(
        stream: _entries,
        builder: (BuildContext context, AsyncSnapshot<List<DiaryEntry>> snapshot) {
          if (snapshot.hasError) {
            final Object? error = snapshot.error;
            return _ErrorView(
              message: error is DiaryFailure ? error.message : 'Could not load the diary.',
              onRetry: () => setState(_subscribeToEntries),
            );
          }
          final List<DiaryEntry>? entries = snapshot.data;
          if (entries == null) {
            return const Center(child: CircularProgressIndicator());
          }
          // IndexedStack construye las dos pestañas a la vez y esconde la inactiva: así la agenda
          // no olvida el día y el mes elegidos mientras miras el perfil.
          return IndexedStack(
            index: _tab,
            sizing: StackFit.expand,
            children: [
              ProfilePage(
                user: widget.user,
                entries: entries,
                actions: _actions,
                onLogout: _signOut,
              ),
              AgendaPage(entries: entries, actions: _actions, now: widget.services.now),
            ],
          );
        },
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              onPressed: () => _actions.newEntry(context),
              icon: const Icon(Icons.add),
              label: const Text('New diary entry'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (int index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Agenda',
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
