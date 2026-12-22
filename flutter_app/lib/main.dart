import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'auth_backdrop.dart';
import 'landing.dart';
import 'studio.dart';

void main() => runApp(const AutoShortsApp());

class AutoShortsApp extends StatefulWidget {
  const AutoShortsApp({super.key});
  @override
  State<AutoShortsApp> createState() => _AutoShortsAppState();
}

class _AutoShortsAppState extends State<AutoShortsApp> {
  final api = StudioApi();
  bool signedIn = false;
  bool showLogin = false;
  bool dark = false;
  Map<String, dynamic> user = {};

  void toggleTheme() => setState(() => dark = !dark);

  void signedInWith(Map<String, dynamic> data) {
    api.token = data['access_token'] as String;
    setState(() {
      user = Map<String, dynamic>.from(data['user'] as Map);
      signedIn = true;
    });
  }

  void signOut() {
    api.token = null;
    setState(() {
      signedIn = false;
      showLogin = false;
      user = {};
    });
  }

  @override
  void dispose() {
    api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AutoShorts Engine',
      debugShowCheckedModeBanner: false,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xfff6f6fb),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff7c3aed))
            .copyWith(primary: const Color(0xff6d28d9), surface: Colors.white),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xfff0f0f7),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xff6d28d9),
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff9675ff),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: signedIn
          ? StudioHome(
              api: api,
              user: user,
              onSignOut: signOut,
              onToggleTheme: toggleTheme,
            )
          : showLogin
          ? LoginPage(
              api: api,
              onSignedIn: signedInWith,
              onBack: () => setState(() => showLogin = false),
            )
          : WelcomePage(
              onStart: () => setState(() => showLogin = true),
              dark: dark,
              onToggleTheme: toggleTheme,
            ),
    );
  }
}

class LoginPage extends StatefulWidget {
  final StudioApi api;
  final ValueChanged<Map<String, dynamic>> onSignedIn;
  final VoidCallback onBack;
  const LoginPage({
    super.key,
    required this.api,
    required this.onSignedIn,
    required this.onBack,
  });
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  bool register = false;
  bool busy = false;
  bool hidden = true;
  String? error;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final data = await widget.api.request(
        'POST',
        register ? '/auth/register' : '/auth/login',
        {
          if (register) 'name': name.text.trim(),
          'email': email.text.trim(),
          'password': password.text,
        },
      );
      if (mounted) widget.onSignedIn(Map<String, dynamic>.from(data as Map));
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: BackButton(onPressed: widget.onBack),
      title: Text(register ? 'Create account' : 'Login'),
    ),
    body: Stack(
      children: [
        const Positioned.fill(child: AuthBackdrop()),
        SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 468),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Theme.of(context).dividerColor),
                    boxShadow: const [
                      BoxShadow(color: Color(0x227c3aed), blurRadius: 32),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.movie_creation,
                            color: Color(0xff7c3aed),
                            size: 32,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'AutoShorts',
                            style: TextStyle(
                              color: Color(0xff7c3aed),
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Form(
                        key: form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              register
                                  ? 'Create your studio account'
                                  : 'Welcome back',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 24),
                            if (register) ...[
                              TextFormField(
                                controller: name,
                                decoration: const InputDecoration(
                                  labelText: 'Name',
                                ),
                                validator: (v) => (v?.trim().length ?? 0) < 2
                                    ? 'Enter at least 2 characters'
                                    : null,
                              ),
                              const SizedBox(height: 16),
                            ],
                            TextFormField(
                              controller: email,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                              ),
                              validator: (v) => !(v ?? '').contains('@')
                                  ? 'Enter a valid email'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: password,
                              obscureText: hidden,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                suffixIcon: IconButton(
                                  onPressed: () =>
                                      setState(() => hidden = !hidden),
                                  icon: Icon(
                                    hidden
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                ),
                              ),
                              validator: (v) =>
                                  (v ?? '').isEmpty ||
                                      (register && v!.length < 8)
                                  ? 'Enter your password'
                                  : null,
                            ),
                            if (error != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                error!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ],
                            const SizedBox(height: 24),
                            FilledButton(
                              onPressed: busy ? null : submit,
                              child: busy
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(register ? 'Create account' : 'Login'),
                            ),
                            TextButton(
                              onPressed: busy
                                  ? null
                                  : () => setState(() {
                                      register = !register;
                                      error = null;
                                    }),
                              child: Text(
                                register
                                    ? 'Already have an account? Login'
                                    : 'New here? Create account',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
