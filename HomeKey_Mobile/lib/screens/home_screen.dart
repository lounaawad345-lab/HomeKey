import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project1/screens/favorite_screen.dart';
import '../bloc/fetch_bookings_cubit.dart';
import '../bloc/theme_cubit.dart';
import 'add_apartment_screen.dart';
import 'bookings_screen.dart';
import 'drawer.dart';
import 'home_content.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HomeContent(),
    const BookingsScreen(),
    const Favoritescreen(),
    const AddApartmentScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    final bool isArabic = Localizations.localeOf(context).languageCode == 'ar';
    const Color myPink = Color(0xFFF8BBD0);

    return Builder(
      builder: (homeContext) {
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          drawer: const CustomNavigationDrawer(),
          appBar: _selectedIndex == 3 || _selectedIndex == 2 || _selectedIndex == 1 ? null : AppBar(
            backgroundColor: isDark ? const Color(0xFF1F1F1F) : Colors.pink.shade50,
            elevation: 0,
            leading: Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu, color: Colors.black54),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              ),
            ),
            title: Text(
              isArabic ? "هوم كي" : "HOMEKEY",
              style: TextStyle(color: Colors.pink[300], fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_none, color: Colors.black54),
                onPressed: () {},
              ),
            ],
          ),

          body: IndexedStack(
            index: _selectedIndex,
            children: _pages,
          ),

          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              if (index == 1) {
                homeContext.read<FetchBookingsCubit>().getMyBookings();
              }
              setState(() {
                _selectedIndex = index;
              });
            },
            type: BottomNavigationBarType.fixed,
            selectedItemColor: myPink,
            unselectedItemColor: Colors.grey,
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.home_outlined),
                label: isArabic ? "الرئيسية" : "Home",
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.calendar_today_outlined),
                label: isArabic ? "الحجوزات" : "Bookings",
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.favorite_border),
                label: isArabic ? "المفضلة" : "Favorites",
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.add_box_outlined),
                label: isArabic ? "إضافة" : "Add",
              ),
            ],
          ),
        );
      },
    );
  }
}