import 'package:celeb_ride/components/bottom_nav.dart';
import 'package:celeb_ride/pages/home_page.dart';
import 'package:celeb_ride/pages/meet&ride_page.dart';
import 'package:celeb_ride/pages/profile_page.dart';
import 'package:celeb_ride/pages/reserve_page.dart';
import 'package:flutter/material.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _HomePageState();
}

class _HomePageState extends State<MainLayout> {
  final searchController = TextEditingController();
  final reservesearchController = TextEditingController();
  int _selectedIndex = 0;

  // ✅ Declare the optional notifier
  final ValueNotifier<String?> profilePicNotifier = ValueNotifier<String?>(
    null,
  );

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      TaxiPage(
        searchController: searchController,
        onTabChange: _onItemTapped,
        profilePicNotifier: profilePicNotifier,
      ),
      ReservePage(reservesearchController: reservesearchController),
      const MeetRidepage(),

      ProfilePage(profilePicNotifier: profilePicNotifier),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: MyBottomNav(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
