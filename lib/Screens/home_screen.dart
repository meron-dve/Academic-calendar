import 'package:flutter/material.dart';

import '../models/child.dart';
import '../theme/app_theme.dart';
import 'calendar_screen.dart';
import 'month_calendar_screen.dart';

// The Home screen: it holds the bottom bar (Home and Calendar). It keeps two things for all tabs:
//   - which tab is open
//   - which child is selected
class HomeScreen extends StatefulWidget {
  final List<Child> children;
  const HomeScreen({super.key, required this.children});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0; // 0 Home, 1 Calendar
  int childIndex = 0;

  Child get child => widget.children[childIndex];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps every tab alive, so switching tabs loses nothing
      body: IndexedStack(
        index: tab,
        children: [
          CalendarScreen(
            children: widget.children,
            childIndex: childIndex,
            onChildChanged: (i) => setState(() => childIndex = i),
            onOpenMonth: () => setState(() => tab = 1),
          ),
          MonthCalendarScreen(
            // a new key rebuilds the month page when the child changes
            key: ValueKey(childIndex),
            child: child,
            onBack: () => setState(() => tab = 0),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        indicatorColor: AppColors.greenLight,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            label: 'Calendar',
          ),
        ],
      ),
    );
  }
}
