import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'feed_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const FeedScreen(),
    const Center(child: Text("Search")),
    const Center(child: Text("Add Post")),
    const Center(child: Text("Reels")),
    const Center(child: Text("Profile")),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.black,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        iconSize: 28,
        items: [
          BottomNavigationBarItem(
            icon: Icon(_currentIndex == 0 ? CupertinoIcons.house_fill : CupertinoIcons.house),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(
                _currentIndex == 1 ? CupertinoIcons.search : CupertinoIcons.search),
            label: "Search",
          ),
          BottomNavigationBarItem(
            icon: Icon(
                _currentIndex == 2 ? CupertinoIcons.plus_app_fill : CupertinoIcons.plus_app),
            label: "Add",
          ),
          BottomNavigationBarItem(
            icon: Icon(
                _currentIndex == 3 ? Icons.movie : Icons.movie_outlined), // Material Reels icon is closer
            label: "Reels",
          ),
          BottomNavigationBarItem(
            icon: Icon(_currentIndex == 4
                ? CupertinoIcons.person_circle_fill
                : CupertinoIcons.person_circle),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
