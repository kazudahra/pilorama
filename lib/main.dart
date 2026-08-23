import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'providers/app_data_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/language_provider.dart';
import 'providers/unit_display_provider.dart';
import 'providers/cube_calc_mode_provider.dart';
import 'providers/dimension_unit_provider.dart';
import 'providers/subscription_provider.dart';
import 'services/notification_service.dart';
import 'services/auth_service.dart';
import 'models/device_status.dart';
import 'theme/app_theme.dart';
import 'localization/app_text.dart';
import 'screens/home_screen.dart';
import 'screens/daily_work_screen.dart';
import 'screens/payment_screen.dart';
import 'screens/teraklar_screen.dart';
import 'screens/registration_screen.dart';
import 'screens/blocked_screen.dart';
import 'services/update_service.dart';
import 'widgets/update_dialog.dart';
import 'widgets/trial_warning_dialog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  runApp(const ParketApp());
}

class ParketApp extends StatelessWidget {
  const ParketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => UnitDisplayProvider()),
        ChangeNotifierProvider(create: (_) => CubeCalcModeProvider()),
        ChangeNotifierProvider(create: (_) => DimensionUnitProvider()),
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
        ChangeNotifierProvider(create: (_) => AppDataProvider()..loadAll()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          final isDark = themeProvider.isDark;

          return MaterialApp(
            title: 'Piloramma Boshqaruvi',
            debugShowCheckedModeBanner: false,

            // -------------------------------------------------------------
            // SHADCN / MODERN MINIMALIST GLOBAL THEME
            // -------------------------------------------------------------
            theme: AppTheme.light.copyWith(
              scaffoldBackgroundColor: const Color(0xFFF8FAFC),
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF2563EB),
                primary: const Color(0xFF2563EB),
                secondary: const Color(0xFFF97316),
                surface: Colors.white,
              ),
              textTheme: GoogleFonts.plusJakartaSansTextTheme(
                AppTheme.light.textTheme,
              ),
              navigationBarTheme: NavigationBarThemeData(
                backgroundColor: Colors.white,
                indicatorColor: const Color(0xFF2563EB).withOpacity(0.12),
                iconTheme: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return const IconThemeData(
                        color: Color(0xFF2563EB), size: 24);
                  }
                  return const IconThemeData(
                      color: Color(0xFF64748B), size: 24);
                }),
                labelTextStyle: WidgetStateProperty.resolveWith((states) {
                  final isSelected = states.contains(WidgetState.selected);
                  return GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? const Color(0xFF2563EB)
                        : const Color(0xFF64748B),
                  );
                }),
              ),
            ),

            darkTheme: AppTheme.dark.copyWith(
              scaffoldBackgroundColor: const Color(0xFF0F172A),
              colorScheme: ColorScheme.fromSeed(
                brightness: Brightness.dark,
                seedColor: const Color(0xFF3B82F6),
                primary: const Color(0xFF3B82F6),
                secondary: const Color(0xFFFB923C),
                surface: const Color(0xFF1E293B),
              ),
              textTheme: GoogleFonts.plusJakartaSansTextTheme(
                AppTheme.dark.textTheme,
              ),
              navigationBarTheme: NavigationBarThemeData(
                backgroundColor: const Color(0xFF1E293B),
                indicatorColor: const Color(0xFF3B82F6).withOpacity(0.2),
                iconTheme: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return const IconThemeData(
                        color: Color(0xFF60A5FA), size: 24);
                  }
                  return const IconThemeData(
                      color: Color(0xFF94A3B8), size: 24);
                }),
                labelTextStyle: WidgetStateProperty.resolveWith((states) {
                  final isSelected = states.contains(WidgetState.selected);
                  return GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? const Color(0xFF60A5FA)
                        : const Color(0xFF94A3B8),
                  );
                }),
              ),
            ),

            themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
            home: const AppGate(),
          );
        },
      ),
    );
  }
}

/// Ilova ochilganda: avval ro'yxatdan o'tilganmi tekshiradi - o'tilmagan
/// bo'lsa ism/telefon so'raydi. Ro'yxatdan o'tgan bo'lsa serverdan sinov
/// muddati va bloklanganlikni tekshiradi (internet yo'q bo'lsa keshdagi
/// oxirgi bilingan holatdan foydalanadi). Bloklangan yoki sinov muddati
/// tugagan bo'lsa BlockedScreen ko'rsatadi, aks holda ilovaga kiritadi.
class AppGate extends StatefulWidget {
  const AppGate({super.key});

  @override
  State<AppGate> createState() => _AppGateState();
}

enum _GateState { loading, needsRegistration, blocked, trialExpired, ready }

class _AppGateState extends State<AppGate> {
  _GateState _state = _GateState.loading;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final registered = await AuthService.isRegistered();
    if (!registered) {
      setState(() => _state = _GateState.needsRegistration);
      return;
    }

    // avval keshdagi holatdan tez ko'rsatamiz, keyin fonda serverdan
    // yangilaymiz (internet sekin bo'lsa ham foydalanuvchi kutib qolmaydi)
    final cached = await AuthService.getCachedStatus();
    if (cached != null) {
      _applyStatus(cached, showWarningIfNeeded: false);
    }

    final fresh = await AuthService.checkStatus();
    if (fresh != null) {
      _applyStatus(fresh, showWarningIfNeeded: true);
    } else if (cached == null) {
      // na kesh, na internet - baribir ilovaga kiritamiz, keyingi safar
      // qayta tekshiriladi
      setState(() => _state = _GateState.ready);
    }
  }

  void _applyStatus(DeviceStatus status, {required bool showWarningIfNeeded}) {
    if (!mounted) return;
    if (status.blocked) {
      setState(() => _state = _GateState.blocked);
      return;
    }
    if (status.isTrialExpired) {
      setState(() => _state = _GateState.trialExpired);
      return;
    }
    setState(() => _state = _GateState.ready);

    NotificationService.instance.scheduleTrialWarning(
      status.trialEnd,
      AppText.raw(AppLanguage.uz, 'trialEndingSoonTitle'),
      AppText.raw(AppLanguage.uz, 'trialEndingSoonBodyPrefix'),
    );

    if (showWarningIfNeeded && status.daysLeft <= 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showTrialWarningDialog(context, status.daysLeft);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (_state) {
      case _GateState.loading:
        return const ModernLoadingScreen();
      case _GateState.needsRegistration:
        return RegistrationScreen(
          onRegistered: (status) =>
              _applyStatus(status, showWarningIfNeeded: false),
        );
      case _GateState.blocked:
        return BlockedScreen(
          trialExpired: false,
          onUnblocked: (status) =>
              _applyStatus(status, showWarningIfNeeded: false),
        );
      case _GateState.trialExpired:
        return BlockedScreen(
          trialExpired: true,
          onUnblocked: (status) =>
              _applyStatus(status, showWarningIfNeeded: false),
        );
      case _GateState.ready:
        return const RootScreen();
    }
  }
}

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _index = 0;

  final _screens = const [
    HomeScreen(),
    DailyWorkScreen(),
    PaymentScreen(),
    TeraklarScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Ilova ochilganda fonda (background) yangilanish borligini tekshiradi.
    // Internet yo'q yoki server javob bermasa - jim o'tkazib yuboradi,
    // foydalanuvchini hech qachon bloklamaydi.
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkUpdate());
  }

  Future<void> _checkUpdate() async {
    final info = await UpdateService.checkForUpdate();
    if (info != null && mounted) {
      showUpdateDialog(context, info);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();

    if (!appData.hasLoadedOnce) {
      return const ModernLoadingScreen();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),

      // -------------------------------------------------------------
      // SHADCN STYLE CONTAINERIZED NAVIGATION BAR
      // -------------------------------------------------------------
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          border: Border(
            top: BorderSide(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.04),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          elevation: 0,
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: AppText.t(context, 'navHome'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.work_outline_rounded),
              selectedIcon: const Icon(Icons.work_rounded),
              label: AppText.t(context, 'navDailyWork'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.groups_outlined),
              selectedIcon: const Icon(Icons.groups_rounded),
              label: AppText.t(context, 'navWorkers'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.forest_outlined),
              selectedIcon: const Icon(Icons.forest_rounded),
              label: AppText.t(context, 'navTeraklar'),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// MODERN MINIMALIST LOADING SCREEN (SHADCN DESIGN)
// -----------------------------------------------------------------------------
class ModernLoadingScreen extends StatelessWidget {
  const ModernLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.3 : 0.04),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: isDark
                      ? const Color(0xFF60A5FA)
                      : const Color(0xFF2563EB),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                "Yuklanmoqda...",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
