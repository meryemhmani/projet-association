import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../Menu/Menu.dart';
import '../services/AuthService.dart';

class AccessibleLoginPage extends StatefulWidget {
  const AccessibleLoginPage({super.key});

  @override
  State<AccessibleLoginPage> createState() => _AccessibleLoginPageState();
}

class _AccessibleLoginPageState extends State<AccessibleLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  final authService = AuthService(FlutterSecureStorage());

  late stt.SpeechToText _speech;
  bool _isListeningUsername = false;
  bool _isListeningPassword = false;
  bool _speechEnabled = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initSpeech();
  }

  void _initSpeech() async {
    _speechEnabled = await _speech.initialize(
      onStatus: (status) {
        debugPrint('Status: $status');
        if (status == 'notListening' || status == 'done') {
          setState(() {
            _isListeningUsername = false;
            _isListeningPassword = false;
          });
        }
      },
      onError: (error) => debugPrint('Error: $error'),
    );
    setState(() {});
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _listen(
    TextEditingController controller,
    bool isUsername,
  ) async {
    if (!_speechEnabled) return;

    if (_isListeningUsername || _isListeningPassword) {
      _speech.stop();
      setState(() {
        _isListeningUsername = false;
        _isListeningPassword = false;
      });
      return;
    }

    final locales = await _speech.locales();
    String selectedLocale = "fr_FR";
    if (locales.any((l) => l.localeId.startsWith("ar"))) {
      selectedLocale = "ar_SA";
    } else if (locales.any((l) => l.localeId.startsWith("en"))) {
      selectedLocale = "en_US";
    }

    setState(() {
      if (isUsername) {
        _isListeningUsername = true;
      } else {
        _isListeningPassword = true;
      }
    });

    _speech.listen(
      localeId: selectedLocale,
      onResult: (val) {
        setState(() {
          controller.text = val.recognizedWords;
        });
      },
    );
  }

  Future<void> _signIn() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final username = _usernameController.text.trim();
      final password = _passwordController.text.trim();

      try {
        final loginResult = await authService.login(username, password);

        if (loginResult['success'] == true) {
          final userResult = await authService.fetchUser(
            loginResult['access'],
            username,
          );

          if (userResult['success'] == true) {
            if (!mounted) return;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const MenuPage()),
            );
          } else {
            setState(() => _errorMessage = userResult['message']);
          }
        } else {
          setState(() => _errorMessage = loginResult['message']);
        }
      } catch (e) {
        setState(() => _errorMessage = "Erreur de connexion: $e");
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(seconds: 5),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00AEEF), Color(0xFF0077C8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const SizedBox(height: 60),
                Center(
                  child: Image.asset(
                    'images/logo.png',
                    width: 180,
                    height: 180,
                    semanticLabel: 'Logo EDURADIO',
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Connexion à EDURADIO',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 32),
                Form(
                  key: _formKey,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _usernameController,
                          decoration: InputDecoration(
                            labelText: "Nom d'utilisateur",
                            prefixIcon: const Icon(
                              Icons.person,
                              semanticLabel: 'Icône utilisateur',
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isListeningUsername
                                    ? Icons.mic_off
                                    : Icons.mic,
                                color: _isListeningUsername ? Colors.red : null,
                              ),
                              onPressed: () =>
                                  _listen(_usernameController, true),
                              tooltip: _isListeningUsername
                                  ? "Arrêter l'écoute"
                                  : "Parler le nom d'utilisateur",
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: const OutlineInputBorder(),
                          ),
                          autofillHints: const [AutofillHints.username],
                          validator: (value) => value == null || value.isEmpty
                              ? "Veuillez entrer votre nom d'utilisateur"
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Mot de passe',
                            prefixIcon: const Icon(
                              Icons.lock,
                              semanticLabel: 'Icône mot de passe',
                            ),
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  tooltip: _obscurePassword
                                      ? "Afficher le mot de passe"
                                      : "Cacher le mot de passe",
                                ),
                                IconButton(
                                  icon: Icon(
                                    _isListeningPassword
                                        ? Icons.mic_off
                                        : Icons.mic,
                                    color: _isListeningPassword
                                        ? Colors.red
                                        : null,
                                  ),
                                  onPressed: () =>
                                      _listen(_passwordController, false),
                                  tooltip: _isListeningPassword
                                      ? "Arrêter l'écoute"
                                      : "Parler le mot de passe",
                                ),
                              ],
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: const OutlineInputBorder(),
                          ),
                          autofillHints: const [AutofillHints.password],
                          validator: (value) =>
                              value == null || value.length < 6
                              ? 'Mot de passe invalide'
                              : null,
                        ),
                        const SizedBox(height: 24),
                        if (_errorMessage != null)
                          Text(
                            _errorMessage!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        const SizedBox(height: 16),
                        _isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : ElevatedButton(
                                onPressed: _signIn,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.blue,
                                ),
                                child: const Text(
                                  'CONNEXION',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
