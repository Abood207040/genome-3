import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:genome/src/utils/language_provider.dart';
import 'package:provider/provider.dart';
import 'package:genome/src/theme_provider.dart';
import 'package:genome/src/theme/app_background.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName ?? "User";
    final email = user?.email ?? "";
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppBackground(
      child: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            languageProvider.locale.languageCode == 'en'
                                ? "Welcome 👋"
                                : "أهلاً بك 👋",
                            style: TextStyle(
                              fontSize: 18,
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                          ),
                          Text(
                            displayName,
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF1E2046),
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        tooltip: languageProvider.locale.languageCode == 'en'
                            ? "Logout"
                            : "تسجيل الخروج",
                        icon: Icon(
                          Icons.logout_rounded,
                          color: isDark
                              ? Colors.white70
                              : const Color(0xFF1E2046),
                          size: 28,
                        ),
                        onPressed: () async {
                          await FirebaseAuth.instance.signOut();
                          if (context.mounted) {
                            Navigator.pushReplacementNamed(context, '/auth');
                          }
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),

                        // 🧬 Feature Card 1 — Upload DNA
                        _buildFeatureCard(
                          context,
                          title: languageProvider.locale.languageCode == 'en'
                              ? "Want to know more about your genes?"
                              : "هل تريد معرفة المزيد عن جيناتك؟",
                          subtitle: languageProvider.locale.languageCode == 'en'
                              ? "Upload your files to explore your genes."
                              : "قم بتحميل ملفاتك لاستكشاف جيناتك.",
                          gradientColors: const [
                            Color(0xFF1E2046),
                            Color(0xFF4A64FE),
                          ],
                          buttonText: languageProvider.locale.languageCode == 'en'
                              ? "Start"
                              : "ابدأ",
                          image: "assets/images/illustration2.png",
                          onTap: () {
                            Navigator.pushNamed(context, '/upload');
                          },
                        ),

                        const SizedBox(height: 20),

                        // 🤖 Feature Card 2 — Chatbot
                        _buildFeatureCard(
                          context,
                          title: languageProvider.locale.languageCode == 'en'
                              ? "I’m your genomic guide."
                              : "أنا مرشدك الجيني.",
                          subtitle: languageProvider.locale.languageCode == 'en'
                              ? "Let’s explore your DNA together."
                              : "لنستكشف حمضك النووي معًا.",
                          gradientColors: const [
                            Color(0xFFE84118),
                            Color(0xFF6C1AA1),
                          ],
                          buttonText: languageProvider.locale.languageCode == 'en'
                              ? "Chat"
                              : "الدردشة",
                          image: "assets/images/chat_ico.png",
                          onTap: () {
                            Navigator.pushNamed(context, '/chat');
                          },
                        ),

                        // 💬 Feature Card 3 — Nameless
                        _buildFeatureCard(
                          context,
                          title: languageProvider.locale.languageCode == 'en'
                              ? "disease Detection Feature"
                              : "ميزة بدون اسم",
                          subtitle: languageProvider.locale.languageCode == 'en'
                              ? "Explore this nameless feature"
                              : "استكشف هذه الميزة بدون اسم",
                          gradientColors: const [
                            Color(0xFF4B8F8C),
                            Color(0xFF47A9B6),
                          ],
                          buttonText: languageProvider.locale.languageCode == 'en'
                              ? "Explore"
                              : "استكشاف",
                          image: "assets/images/illustration3.png",
                          onTap: () {
                            Navigator.pushNamed(context, '/Disease'); // Navigate to Nameless Screen
                          },
                        ),

                        const SizedBox(height: 40),

                        // 💬 Email Display
                        if (email.isNotEmpty)
                          Center(
                            child: Text(
                              languageProvider.locale.languageCode == 'en'
                                  ? "Logged in as: $email"
                                  : "مسجل الدخول كـ: $email",
                              style: TextStyle(
                                fontSize: 13,
                                color: isDark ? Colors.white60 : Colors.black45,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // 🌙 Language Switch Button
            Positioned(
              bottom: 20,
              left: 20,
              child: FloatingActionButton(
                backgroundColor: theme.colorScheme.primary,
                onPressed: () {
                  languageProvider.toggleLanguage();
                },
                child: Icon(
                  languageProvider.locale.languageCode == 'en'
                      ? Icons.language
                      : Icons.translate,
                  color: Colors.white,
                ),
              ),
            ),

            // 🌙 Theme Toggle Button
            Positioned(
              bottom: 20,
              right: 20,
              child: FloatingActionButton(
                backgroundColor: theme.colorScheme.primary,
                onPressed: () => themeProvider.toggleTheme(),
                child: Icon(
                  themeProvider.isDarkMode
                      ? Icons.wb_sunny_rounded
                      : Icons.nightlight_round,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🧩 Feature Card Builder
  Widget _buildFeatureCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<Color> gradientColors,
    required String buttonText,
    required String image,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          height: 160,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Image.asset(image, fit: BoxFit.contain, height: 110),
                ),
              ),
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                      const Spacer(),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withOpacity(0.25),
                                Colors.white.withOpacity(0.05),
                              ],
                            ),
                          ),
                          child: Text(
                            buttonText,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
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
      ),
    );
  }
}
