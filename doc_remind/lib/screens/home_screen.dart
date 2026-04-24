import 'package:flutter/material.dart';
import 'package:get/get.dart'; // 👈 Important
import 'package:doc_remind/screens/dashboard_screen.dart';
import 'package:doc_remind/screens/calendar_screen.dart';
import 'package:doc_remind/screens/prescription_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    CalendarScreen(),
    PrescriptionScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],

      // 🤖 Chatbot Floating Button
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.toNamed('/chat');
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.chat),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        iconSize: 24,
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_today),
            label: 'Calendar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.image_outlined),
            activeIcon: Icon(Icons.image),
            label: 'Prescriptions',
          ),
        ],
      ),
    );
  }
}