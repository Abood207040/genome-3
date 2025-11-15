import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:genome/src/upload/desies_detection_screen.dart';
import 'package:provider/provider.dart';
import 'package:genome/src/theme_provider.dart';
import 'package:genome/src/utils/language_provider.dart';  // Importing LanguageProvider
import 'package:genome/src/base_layout.dart';
import 'firebase_options.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
// 📱 Screens
import 'package:genome/screens/home_screen.dart';
import 'package:genome/src/auth/secure_account_screen.dart';
import 'package:genome/src/auth/verified_success_screen.dart';
import 'src/onboarding/onboarding_screen.dart';
import 'src/auth/auth_screen.dart';
import 'src/upload/upload_screen.dart';
import 'src/chat/chat_screen.dart';
import 'package:translator/translator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🧠 Load environment variables (for Gemini API)
  await dotenv.load(fileName: ".env");

  // 🔥 Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    ChangeNotifierProvider(
      create: (_) => LanguageProvider(), // Wrap LanguageProvider here
      child: ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: const GenoraApp(),
      ),
    ),
  );
}

class TranslatorService {
  final GoogleTranslator _translator = GoogleTranslator();

  Future<String> translateText(String text, String toLang) async {
    if (text.trim().isEmpty) return text;
    try {
      final translation = await _translator.translate(text, to: toLang);
      return translation.text;
    } catch (e) {
      return text; // fallback if there's an error
    }
  }
}

final translatorService = TranslatorService();

/// 🧩 Widget: AutoTranslateText for any static text
class AutoTranslateText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  const AutoTranslateText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, langProvider, child) {
        final langCode = langProvider.locale.languageCode;
        return FutureBuilder<String>(
          future: translatorService.translateText(text, langCode),
          builder: (context, snapshot) {
            return Text(
              snapshot.data ?? text,
              style: style,
              textAlign: textAlign,
            );
          },
        );
      },
    );
  }
}

/// 🧩 Widget: AutoTranslateTextField for input fields
class AutoTranslateTextField extends StatelessWidget {
  final String hintText;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType? keyboardType;

  const AutoTranslateTextField({
    super.key,
    required this.hintText,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, langProvider, child) {
        final langCode = langProvider.locale.languageCode;
        return FutureBuilder<String>(
          future: translatorService.translateText(hintText, langCode),
          builder: (context, snapshot) {
            return TextFormField(
              controller: controller,
              obscureText: obscureText,
              keyboardType: keyboardType,
              decoration: InputDecoration(
                hintText: snapshot.data ?? hintText,
                border: const OutlineInputBorder(),
              ),
            );
          },
        );
      },
    );
  }
}

class GenoraApp extends StatelessWidget {
  const GenoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);

    return MaterialApp(
      title: 'Genora',
      debugShowCheckedModeBanner: false,

      theme: themeProvider.lightTheme,
      darkTheme: themeProvider.darkTheme,
      themeMode: themeProvider.currentTheme,

      locale: languageProvider.locale, // Set the language dynamically
      supportedLocales: const [
        Locale('en', ''),
        Locale('ar', ''),
      ],
      localizationsDelegates:  [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],

      initialRoute: '/',
      routes: {
        '/': (context) => const BaseLayout(child: OnboardingScreen()),
        '/auth': (context) => const BaseLayout(child: AuthScreen()),
        '/secure': (context) => const BaseLayout(child: SecureAccountScreen()),
        '/verified': (context) => const BaseLayout(child: VerifiedSuccessScreen()),
        '/home': (context) => const BaseLayout(child: HomeScreen(), showThemeButton: false),
        '/upload': (context) => const BaseLayout(child: UploadScreen()),
        '/chat': (context) => const BaseLayout(child: ChatScreen()),
        '/Disease': (context) => const BaseLayout(child: DiseaseDetectionScreen()), // Add Disease Detection Route
      },
    );
  }
}
