import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/locale_cubit.dart';
import '../bloc/logout_cubit.dart';
import '../bloc/logout_state.dart';
import '../bloc/theme_cubit.dart';
import '../components/CircleAvatar.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text("Home Page")),
        drawer: const CustomNavigationDrawer(),
      ),
    );
  }
}

class CustomNavigationDrawer extends StatelessWidget {
  const CustomNavigationDrawer({super.key});

  final Color primaryPink = const Color(0xFFF8BBD0);

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;

    final bool isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final Color textColor = isDark ? Colors.grey.shade300 : Colors.grey.shade800;

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.75,
      backgroundColor: isDark ? const Color(0xFF1F1F1F) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 50),
            Row(
              children: [
                Circleavatar(onImageSelected: (File pickedImage) {  },),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Louna Awad",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  ],
                )
              ],
            ),
            Container(height: 10),
            const Divider(color: Colors.grey, thickness: 1),
            const SizedBox(height: 50),

            _buildDrawerItem(
              icon: Icons.language,
              label: isArabic ? "اللغة: العربية" : "Language: English",
              color: textColor,
              trailing: GestureDetector(
                onTap: () {
                  context.read<LocaleCubit>().toggleLanguage();
                },
                child: _buildToggleButton(isArabic, isDark),
              ),
            ),
            const SizedBox(height: 20),

            _buildDrawerItem(
              icon: Icons.contrast,
              label: isArabic
                  ? (isDark ? "المظهر: داكن" : "المظهر: فاتح")
                  : (isDark ? "Theme: Dark" : "Theme: Light"),
              color: textColor,
              trailing: Switch(
                value: isDark,
                onChanged: (val) {
                  context.read<ThemeCubit>().toggleTheme();
                },
                activeColor: primaryPink,
              ),
            ),
            const SizedBox(height: 20),

            _buildDrawerItem(
              icon: Icons.logout,
              label: isArabic ? "تسجيل الخروج" : "Logout",
              color: Colors.red.shade300,
              onTap: () {
                showDialog(
                  context: context,
                  builder: (dialogContext) {
                    return BlocConsumer<LogoutCubit, LogoutState>(
                      listener: (context, state) {
                        if (state is LogoutSuccess) {
                          Navigator.pushNamedAndRemoveUntil(context, 'login', (route) => false);
                        } else if (state is LogoutFailure) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
                          );
                        }
                      },
                      builder: (context, state) {
                        return AlertDialog(
                          title: Text(
                            isArabic ? "تحذير!!" : "WARNING!!",
                            style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                          ),
                          content: state is LogoutLoading
                              ? Row(
                            children: [
                              const CircularProgressIndicator(),
                              const SizedBox(width: 20),
                              Text(isArabic ? "جاري تسجيل الخروج..." : "Logging out..."),
                            ],
                          )
                              : Text(isArabic
                              ? "هل أنت متأكد أنك تريد تسجيل الخروج؟"
                              : "Are you sure you want to logout?"),
                          actions: [
                            if (state is! LogoutLoading) ...[
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(isArabic ? "إلغاء" : "Cancel"),
                              ),
                              TextButton(
                                onPressed: () {
                                  context.read<LogoutCubit>().logout();
                                },
                                child: Text(
                                  isArabic ? "خروج" : "Logout",
                                  style: const TextStyle(color: Colors.red),
                                ),
                              ),
                            ]
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),

            const Spacer(),

            Row(
              children: [
                CircleAvatar(radius: 4, backgroundColor: primaryPink),
                const SizedBox(width: 10),
                Text(
                  isArabic ? "هوم كي بريميوم" : "HOMEKEY PREMIUM",
                  style: const TextStyle(fontSize: 12, letterSpacing: 1.2, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String label,
    Widget? trailing,
    Color? color,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: color ?? Colors.grey[700]),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: color ?? Colors.grey[700]),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _buildToggleButton(bool isArabic, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C2C2C) : Colors.grey[200],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // جزء اللغة الإنجليزية EN
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: !isArabic
                  ? (isDark ? const Color(0xFF444444) : Colors.white)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              boxShadow: !isArabic && !isDark
                  ? [const BoxShadow(color: Colors.black12, blurRadius: 2)]
                  : null,
            ),
            child: Text(
              "EN",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: !isArabic ? (isDark ? Colors.white : Colors.black) : Colors.grey,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isArabic
                  ? (isDark ? const Color(0xFF444444) : Colors.white)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              boxShadow: isArabic && !isDark
                  ? [const BoxShadow(color: Colors.black12, blurRadius: 2)]
                  : null,
            ),
            child: Text(
              "AR",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isArabic ? (isDark ? Colors.white : Colors.black) : Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}