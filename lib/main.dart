import 'package:flutter/material.dart';
import 'package:ethiopian_languages/screens/RLSW/writing.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:after_layout/after_layout.dart';
import 'screens/login_page.dart';
import 'Splash/inital.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:ethiopian_languages/models/course_language.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox("LocalDB");

  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  final languageController = AppLanguageController()..load();
  runApp(
    ChangeNotifierProvider.value(
      value: languageController,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final language = context.watch<AppLanguageController>();
    // Custom app text is handled by AppLanguageController. Flutter framework
    // widgets use a supported framework locale to avoid missing delegates.
    const locale = Locale('en');
    final lightColorScheme = _brandScheme(Brightness.light);
    final darkColorScheme = _brandScheme(Brightness.dark);

    return MaterialApp(
      title: 'Ethiopian Languages',
      locale: locale,
      supportedLocales: const [Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: _brandTheme(lightColorScheme, language.speakingCode),
      darkTheme: _brandTheme(darkColorScheme, language.speakingCode),
      debugShowCheckedModeBanner: false,
      home: Splash(dync: lightColorScheme),
    );
  }
}

const _brandNavy = Color(0xFF082B70);
const _brandGreen = Color(0xFF078A43);
const _brandRed = Color(0xFFD82032);
const _brandGold = Color(0xFFFFC72C);

ColorScheme _brandScheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  return ColorScheme.fromSeed(
    seedColor: _brandNavy,
    brightness: brightness,
  ).copyWith(
    primary: isDark ? const Color(0xFF9DBBFF) : _brandNavy,
    onPrimary: isDark ? const Color(0xFF10264D) : Colors.white,
    primaryContainer:
        isDark ? const Color(0xFF18396E) : const Color(0xFFDDE8FF),
    onPrimaryContainer:
        isDark ? const Color(0xFFE1E9FF) : const Color(0xFF10264D),
    secondary: isDark ? const Color(0xFF78D99A) : _brandGreen,
    onSecondary: isDark ? const Color(0xFF07371D) : Colors.white,
    secondaryContainer:
        isDark ? const Color(0xFF174B2D) : const Color(0xFFDDF3E4),
    onSecondaryContainer:
        isDark ? const Color(0xFFC7F0D3) : const Color(0xFF103B24),
    tertiary: isDark ? const Color(0xFFFFD75E) : _brandGold,
    onTertiary: const Color(0xFF352700),
    tertiaryContainer:
        isDark ? const Color(0xFF594500) : const Color(0xFFFFF1C2),
    onTertiaryContainer:
        isDark ? const Color(0xFFFFE9A3) : const Color(0xFF302400),
    error: isDark ? const Color(0xFFFF8A83) : _brandRed,
    surface: isDark ? const Color(0xFF111827) : const Color(0xFFF8FAFD),
    onSurface: isDark ? const Color(0xFFE7EAF0) : const Color(0xFF182230),
    outline: isDark ? const Color(0xFF8792A2) : const Color(0xFF7C8795),
  );
}

ThemeData _brandTheme(ColorScheme colorScheme, String languageCode) =>
    ThemeData(
      fontFamily: languageCode == 'am' || languageCode == 'ti'
          ? 'NotoSansEthiopic'
          : 'Ubuntu',
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      useMaterial3: true,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontFamily: 'Ubuntu',
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.45),
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 1.5,
        shadowColor: colorScheme.shadow.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Ubuntu',
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 48),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Ubuntu',
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.5)),
          textStyle: const TextStyle(
            fontFamily: 'Ubuntu',
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      cardColor: colorScheme.surface,
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colorScheme.primary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outline.withValues(alpha: 0.18),
        space: 24,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: TextStyle(color: colorScheme.onInverseSurface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.secondary,
        linearTrackColor: colorScheme.secondaryContainer,
      ),
    );

class Splash extends StatefulWidget {
  late ColorScheme dync;
  Splash({required this.dync});

  @override
  SplashState createState() => new SplashState();
}

class SplashState extends State<Splash> with AfterLayoutMixin<Splash> {
  Future checkFirstSeen() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final onboardingComplete =
        prefs.getBool('language_setup_complete') ?? false;

    if (onboardingComplete) {
      Navigator.of(context).pushReplacement(new MaterialPageRoute(
          builder: (context) => LoginPage(
                dync: widget.dync,
                onBack: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => InitPage(dync: widget.dync),
                    ),
                  );
                },
              )));
    } else {
      Navigator.of(context).pushReplacement(new MaterialPageRoute(
          builder: (context) => InitPage(
                dync: widget.dync,
              )));
    }
  }

  @override
  void afterFirstLayout(BuildContext context) => checkFirstSeen();

  @override
  Widget build(BuildContext context) {
    return new Scaffold(
      backgroundColor: widget.dync.surface,
      body: Center(
        child: Image.asset(
          'assets/images/Vibrant Ethiopian Language Learning logo.png',
          width: MediaQuery.of(context).size.width * 0.78,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
