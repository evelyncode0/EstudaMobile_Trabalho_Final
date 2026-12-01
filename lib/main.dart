import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'auth/service.dart';
import 'auth/view_model.dart';
import 'auth/page.dart';
import 'books/service.dart';
import 'books/repository.dart';
import 'books/view_model.dart';
import 'books/page.dart';
import 'tasks/service.dart';
import 'tasks/repository.dart';
import 'tasks/view_model.dart';
import 'tasks/page.dart';
import 'native/page.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  const emulator = bool.fromEnvironment('USE_EMULATORS');
  if (emulator) {
    await FirebaseAuth.instance.useAuthEmulator('10.0.2.2', 9099);
    FirebaseFirestore.instance.useFirestoreEmulator('10.0.2.2', 8080);
  }
  runApp(StudyApp(preferences: await SharedPreferences.getInstance()));
}

class StudyApp extends StatefulWidget {
  const StudyApp({super.key, required this.preferences});
  final SharedPreferences preferences;
  @override
  State<StudyApp> createState() => _StudyAppState();
}

class _StudyAppState extends State<StudyApp> {
  late final auth = AuthService(FirebaseAuth.instance);
  late final vm = AuthViewModel(auth);
  late final session = auth.session;
  @override
  void dispose() {
    vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
      title: 'Estuda+',
      theme: ThemeData(
          colorSchemeSeed: const Color(0xff315b85), useMaterial3: true),
      home: StreamBuilder<User?>(
          stream: session,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Scaffold(
                  body: Center(
                      child:
                          Text('Sessão indisponível. Reinicie o aplicativo.')));
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                  body: Center(child: CircularProgressIndicator()));
            }
            final user = snapshot.data;
            if (user == null) return LoginPage(model: vm);
            return Home(
                key: ValueKey(user.uid),
                uid: user.uid,
                preferences: widget.preferences,
                auth: auth);
          }));
}

class Home extends StatefulWidget {
  const Home(
      {super.key,
      required this.uid,
      required this.preferences,
      required this.auth});
  final String uid;
  final SharedPreferences preferences;
  final AuthService auth;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int index = 0;
  late final client = http.Client();
  late final books =
      BookViewModel(BookRepository(BookService(client), widget.preferences));
  late final tasks = TaskViewModel(
      TaskRepository(TaskService(FirebaseFirestore.instance, widget.uid)));
  @override
  void dispose() {
    books.dispose();
    tasks.dispose();
    client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Estuda+'), actions: [
        IconButton(
            tooltip: 'Sair',
            onPressed: () async {
              try {
                await widget.auth.logout();
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Falha ao sair.')));
                }
              }
            },
            icon: const Icon(Icons.logout))
      ]),
      body: IndexedStack(index: index, children: [
        TasksPage(model: tasks),
        BooksPage(model: books),
        const CameraPage()
      ]),
      bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => setState(() => index = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.checklist), label: 'Tarefas'),
            NavigationDestination(icon: Icon(Icons.book), label: 'Livros'),
            NavigationDestination(icon: Icon(Icons.camera_alt), label: 'Câmera')
          ]));
}
