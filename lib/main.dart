import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'core/config/supabase_config.dart';
import 'core/services/notification_service.dart';
import 'features/auth/screens/barber_registration/barber_registration_screen.dart';
import 'features/auth/screens/barber_management/barber_management_screen.dart';
import 'features/auth/screens/barber_login/barber_login_screen.dart';

import 'features/auth/screens/account_verification/account_verification_screen.dart';
import 'features/auth/screens/client_registration/client_registration_screen.dart';
import 'features/client/screens/choice/client_choice_screen.dart';
import 'features/client/screens/home/client_home_screen.dart';
import 'core/providers/barber_shop_provider.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/dashboard_provider.dart';
import 'package:google_fonts/google_fonts.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة Supabase
  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );

  // تهيئة Firebase للتنبيهات الخارجية (مع معالجة الخطأ إذا لم تكتمل الإعدادات اليدوية)
  try {
    if (kIsWeb) {
      // إعدادات الويب تتطلب FirebaseOptions يدوية. يمكنك جلبها من لوحة تحكم فيربيز.
      // للهواتف (أندرويد/آيفون)، يتم التعرف عليها تلقائياً من الملفات التي أضفناها.
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyDp5F7H-H1enEQB3GozYHjQoUGXW9oaNS8", // مستخرج من ملفك
          appId: "1:773430018393:web:ضع_هنا_معرف_الويب", // يجب جلبه من فيربيز
          messagingSenderId: "773430018393", // مستخرج من ملفك
          projectId: "barber-booking-app-6e0f9", // مستخرج من ملفك
          storageBucket: "barber-booking-app-6e0f9.firebasestorage.app",
        ),
      );
    } else {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      await NotificationService.initialize();
    }
  } catch (e) {
    print(
      'Firebase initialization failed: $e. Make sure google-services.json is added for Android or FirebaseOptions for Web.',
    );
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BarberShopProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Barber Booking',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF28728A),
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.cairoTextTheme(ThemeData.light().textTheme),
        fontFamily: GoogleFonts.cairo().fontFamily,
        fontFamilyFallback: [
          GoogleFonts.notoSansArabic().fontFamily!,
          'sans-serif',
        ],
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF28728A),
          brightness: Brightness.dark,
        ),
        textTheme: GoogleFonts.cairoTextTheme(ThemeData.dark().textTheme),
        fontFamily: GoogleFonts.cairo().fontFamily,
        fontFamilyFallback: [
          GoogleFonts.notoSansArabic().fontFamily!,
          'sans-serif',
        ],
        useMaterial3: true,
      ),
      themeMode: ThemeMode.light,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar', 'MA'), // Arabic - Morocco
        Locale('fr', 'MA'), // French - Morocco
        Locale('en', 'US'), // English - US
      ],
      locale: const Locale('ar', 'MA'),
      routes: {
        '/': (context) => const LoginSelectionScreen(),

        '/barber_management': (context) => const BarberManagementScreen(),
        '/barber_login': (context) => const BarberLoginScreen(),
        '/barber_registration': (context) => const BarberRegistrationScreen(),
        '/account_verification': (context) => const AccountVerificationScreen(),
        '/client_home': (context) => const ClientHomeScreen(),
      },
    );
  }
}

class LoginSelectionScreen extends StatefulWidget {
  const LoginSelectionScreen({super.key});

  @override
  State<LoginSelectionScreen> createState() => _LoginSelectionScreenState();
}

class _LoginSelectionScreenState extends State<LoginSelectionScreen> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _Header(onThemeToggle: _toggleTheme),
          const Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: _MainContent(),
            ),
          ),
          const _Footer(),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onThemeToggle;

  const _Header({required this.onThemeToggle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(
                  Icons.content_cut,
                  color: Theme.of(context).colorScheme.primary,
                  size: 32,
                ),
                const SizedBox(width: 8),
                const Text(
                  'barber booking',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onThemeToggle,
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.wb_sunny_outlined
                  : Icons.nightlight_round,
            ),
          ),
        ],
      ),
    );
  }
}

class _MainContent extends StatelessWidget {
  const _MainContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        const Text(
          'مرحباً بك',
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'اختر نوع حسابك للمتابعة',
          style: TextStyle(color: Theme.of(context).colorScheme.secondary),
        ),
        const SizedBox(height: 32),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _AccountCard(
                title: 'عميل',
                description:
                    'احجز موعدك مع أفضل الحلاقين في منطقتك، وادفع بسهولة واحصل على تجربة حلاقة مميزة.',
                icon: Icons.person,
                imageAsset: 'images/client_background.jpg',
                isBarber: false,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ClientChoiceScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _AccountCard(
                title: 'حلاق / محل',
                description:
                    'أدر جدول مواعيدك، وقم بأتمتة حجوزات العملاء، ونمِّ عملك الاحترافي في الحلاقة.',
                icon: Icons.storefront,
                imageAsset: 'images/barber_background.jpg',
                isBarber: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BarberRegistrationScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccountCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final String? imageUrl;
  final String? imageAsset;
  final bool isBarber;
  final VoidCallback? onTap;

  const _AccountCard({
    required this.title,
    required this.description,
    required this.icon,
    this.imageUrl,
    this.imageAsset,
    required this.isBarber,
    this.onTap,
  }) : assert(
         imageUrl != null || imageAsset != null,
         'Either imageUrl or imageAsset must be provided',
       );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? Theme.of(context).colorScheme.surfaceContainerHighest
        : Colors.grey.shade200;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                height: 128,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
                child: Stack(
                  children: [
                    if (imageAsset != null)
                      Positioned.fill(
                        child: Image.asset(imageAsset!, fit: BoxFit.cover),
                      ),
                    if (imageUrl != null)
                      Positioned.fill(
                        child: Opacity(
                          opacity: 0.4,
                          child: imageUrl!.startsWith('images/')
                              ? Image.asset(imageUrl!, fit: BoxFit.cover)
                              : Image.network(imageUrl!, fit: BoxFit.cover),
                        ),
                      ),
                  ],
                ),
              ),
              Positioned(
                bottom: 16,
                right: 16,
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(icon, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  description,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.secondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          // Navigate to barber login screen
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const BarberLoginScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('تسجيل الدخول'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          if (isBarber) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const BarberRegistrationScreen(),
                              ),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ClientRegistrationScreen(),
                              ),
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'إنشاء حساب',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        children: [
          Text(
            'منظومة حجز احترافية',
            style: TextStyle(
              color: Theme.of(context).colorScheme.secondary,
              fontSize: 12,
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(onPressed: () {}, child: const Text('الشروط')),
              TextButton(onPressed: () {}, child: const Text('الخصوصية')),
              TextButton(onPressed: () {}, child: const Text('الدعم')),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 4,
            width: 128,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
