import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config/backend_config.dart';
import 'screens/dashboard_screen.dart';
import 'services/api_service.dart';
import 'services/avatar_service.dart';
import 'services/language_service.dart';
import 'services/device_service.dart';
import 'services/tutorial_controller.dart';
import 'widgets/tutorial_overlay.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BackendConfig.instance.init();
  await LanguageService.instance.init();
  await AvatarService.instance.init();
  runApp(const BrandHrmsApp());
}

class BrandHrmsApp extends StatelessWidget {
  const BrandHrmsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: LanguageService.instance,
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: TutorialController.navigatorKey,
          title: 'BrandHRMS',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0F9D8A),
              primary: const Color(0xFF0F9D8A),
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: const Color(0xFFF8FAFC),
            materialTapTargetSize: MaterialTapTargetSize.padded,
            visualDensity: VisualDensity.adaptivePlatformDensity,
            appBarTheme: const AppBarTheme(
              centerTitle: false,
              elevation: 0,
              scrolledUnderElevation: 0,
            ),
            navigationBarTheme: NavigationBarThemeData(
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                return const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  overflow: TextOverflow.ellipsis,
                );
              }),
            ),
          ),
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);
            // Safe sp clamping for Android accessibility text scaling
            final clampedScaler = mediaQuery.textScaler.clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: 1.15,
            );
            return MediaQuery(
              data: mediaQuery.copyWith(textScaler: clampedScaler),
              child: Stack(
                children: [
                  child!,
                  const TutorialOverlay(),
                ],
              ),
            );
          },
          home: const AuthGateScreen(),
        );
      },
    );
  }
}

class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({super.key});

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  late Future<bool> _autoLoginFuture;

  @override
  void initState() {
    super.initState();
    _autoLoginFuture = ApiService.tryAutoLogin();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _autoLoginFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: const Color(0xFF0F9D8A),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/brandhr_logo.png',
                    width: 90,
                    height: 90,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.fingerprint,
                      size: 80,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.data == true) {
          DashboardScreen.pickNewQuote();
          return const DashboardScreen();
        }

        return const LoginScreen();
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const String _prefRememberMe = 'remember_me';
  static const String _prefSavedIdentifier = 'saved_identifier';
  static const String _prefSavedPassword = 'saved_password';

  final employeeIdController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool isLoading = false;
  bool rememberMe = false;

  @override
  void initState() {
    super.initState();
    if (TutorialController.instance.isActive) {
      TutorialController.instance.onLoginFillCredentials = _fillTutorialCredentials;
    } else if (BackendConfig.instance.allowsPasswordRemember) {
      _loadSavedCredentials();
    }
  }

  Future<void> _onModeSelected(BackendMode nextMode) async {
    if (BackendConfig.instance.mode == nextMode || isLoading) return;
    await BackendConfig.instance.setMode(
      nextMode,
      onBeforeSwitch: () => ApiService.clearAllSessionState(),
    );
    if (!mounted) return;
    employeeIdController.clear();
    passwordController.clear();
    setState(() {
      rememberMe = false;
    });
    if (nextMode == BackendMode.standalone) {
      await _loadSavedCredentials();
    }
  }

  void _fillTutorialCredentials(String code, String password) {
    if (!mounted) return;
    setState(() {
      employeeIdController.text = code;
      passwordController.text = password;
      rememberMe = true;
    });
  }

  Future<void> _loadSavedCredentials() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isRemembered = prefs.getBool(_prefRememberMe) ?? false;
      if (isRemembered) {
        final savedIdentifier = prefs.getString(_prefSavedIdentifier) ?? '';
        final savedPassword = prefs.getString(_prefSavedPassword) ?? '';
        if (mounted) {
          setState(() {
            rememberMe = true;
            employeeIdController.text = savedIdentifier;
            passwordController.text = savedPassword;
          });
        }
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    if (TutorialController.instance.onLoginFillCredentials == _fillTutorialCredentials) {
      TutorialController.instance.onLoginFillCredentials = null;
    }
    employeeIdController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login({bool force = false}) async {
    final identifier = employeeIdController.text.trim();
    final password = passwordController.text.trim();

    if (identifier.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('enter_credentials_prompt'))),
      );
      return;
    }

    setState(() => isLoading = true);

    Map<String, dynamic> result;
    if (BackendConfig.instance.isBrandHrms) {
      result = await ApiService.login(identifier, password, force: false);
    } else {
      // One Device, One Login restriction is disabled:
      // send device metadata with force=true so server can auto-checkout if logging in from another phone
      final device = await DeviceService.getDeviceDetails();
      result = await ApiService.login(
        identifier,
        password,
        force: true,
        deviceId: device['device_id'],
        deviceModel: device['device_model'],
      );
    }

    if (!mounted) return;
    setState(() => isLoading = false);

    if (result['success'] == true) {
      if (BackendConfig.instance.allowsPasswordRemember) {
        try {
          final prefs = await SharedPreferences.getInstance();
          if (rememberMe) {
            await prefs.setBool(_prefRememberMe, true);
            await prefs.setString(_prefSavedIdentifier, identifier);
            await prefs.setString(_prefSavedPassword, password);
          } else {
            await prefs.remove(_prefRememberMe);
            await prefs.remove(_prefSavedIdentifier);
            await prefs.remove(_prefSavedPassword);
          }
        } catch (_) {}
      }

      if (!mounted) return;
      DashboardScreen.pickNewQuote();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DashboardScreen()),
      );
    } else {
      if (result['code'] == 'DEVICE_LOCKED_TO_ANOTHER_PHONE') {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: [
                Icon(Icons.lock_person_outlined, color: Colors.red.shade700, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    tr('device_locked_title'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            content: Text(
              tr('device_locked_msg'),
              style: const TextStyle(fontSize: 14, color: Color(0xFF475569), height: 1.45),
            ),
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F9D8A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  tr('ok'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
        );
        return;
      }
      if (result['code'] == 'DEVICE_ALREADY_LOGGED_IN') {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: [
                Icon(Icons.phonelink_lock, color: Colors.orange.shade800, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    tr('device_already_logged_in_title'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            content: Text(
              '${tr('device_already_logged_in_msg')}\n\n${tr('terminate_other_device_prompt')}',
              style: const TextStyle(fontSize: 14, color: Color(0xFF475569), height: 1.4),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  tr('cancel'),
                  style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F9D8A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  login(force: true);
                },
                child: Text(
                  tr('terminate_other_device'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
        );
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] != null
              ? tr(result['message'] as String)
              : tr('login_failed')),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 50),

              Center(
                child: Image.asset(
                  'assets/images/brandhr_logo.png',
                  height: 95,
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 40),

              Text(
                tr('welcome_to_brandhrms'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              Text(
                tr('employee_login'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),

              const SizedBox(height: 28),

              if (BackendConfig.instance.showLoginModeToggle &&
                  !TutorialController.instance.isActive) ...[
                _buildBackendModeToggle(),
                const SizedBox(height: 18),
              ],

              Container(
                key: TutorialController.instance.isActive
                    ? TutorialController.instance.loginFormKey
                    : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: employeeIdController,
                      decoration: InputDecoration(
                        labelText: tr('employee_id_or_email'),
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                    ),

                    const SizedBox(height: 20),

                    TextField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      decoration: InputDecoration(
                        labelText: tr('password'),
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              obscurePassword = !obscurePassword;
                            });
                          },
                          icon: Icon(
                            obscurePassword ? Icons.visibility_off : Icons.visibility,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (BackendConfig.instance.allowsPasswordRemember) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    SizedBox(
                      height: 24,
                      width: 24,
                      child: Checkbox(
                        value: rememberMe,
                        activeColor: Theme.of(context).colorScheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        onChanged: (val) {
                          setState(() {
                            rememberMe = val ?? false;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          rememberMe = !rememberMe;
                        });
                      },
                      child: Text(
                        tr('remember_me'),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF374151),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 24),

              SizedBox(
                key: TutorialController.instance.isActive
                    ? TutorialController.instance.loginButtonKey
                    : null,
                height: 52,
                child: FilledButton(
                  onPressed: isLoading ? null : login,
                  child: isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(tr('login'), style: const TextStyle(fontSize: 17)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackendModeToggle() {
    final isSandbox = BackendConfig.instance.isBrandHrms;
    const primary = Color(0xFF0F9D8A);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _onModeSelected(BackendMode.standalone),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                decoration: BoxDecoration(
                  color: !isSandbox ? primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  tr('mode_standalone'),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: !isSandbox ? Colors.white : const Color(0xFF334155),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: GestureDetector(
              onTap: () => _onModeSelected(BackendMode.brandhrms),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                decoration: BoxDecoration(
                  color: isSandbox ? primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  tr('mode_brandhrms_sandbox'),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSandbox ? Colors.white : const Color(0xFF334155),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
