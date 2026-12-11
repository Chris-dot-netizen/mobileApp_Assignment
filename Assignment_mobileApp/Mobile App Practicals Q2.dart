import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const CourseDashboardApp());
}

class CourseDashboardApp extends StatelessWidget {
  const CourseDashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Course Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
      ),
      home: const RootScreen(),
    );
  }
}

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _currentIndex = 0;

  final _pages = const [
    HomeTab(),
    CoursesTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(['Home', 'Courses', 'Profile'][_currentIndex]),
        centerTitle: true,
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Courses'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

// ================== HOME TAB ==================
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  // Animated Action Button (grows when tapped)
  bool _grown = false;

  // Dropdown category
  final _categories = const ['Science', 'Arts', 'Technology', 'Business', 'Humanities'];
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  const Text(
                    'Use the tabs below to navigate: Home, Courses, Profile.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Animated action button (Enroll)
          Center(
            child: GestureDetector(
              onTap: () => setState(() => _grown = !_grown),
              child: AnimatedScale(
                scale: _grown ? 1.2 : 1.0,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeInOut,
                child: FilledButton.icon(
                  onPressed: () => setState(() => _grown = !_grown),
                  icon: const Icon(Icons.how_to_reg),
                  label: const Text('Enroll in a Course'),
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Course Selection Dropdown
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Select Course Category',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category),
                    ),
                    items: _categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedCategory = v),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Selected: ${_selectedCategory ?? '—'}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ================== COURSES TAB ==================
class CoursesTab extends StatelessWidget {
  const CoursesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final courses = <Course>[
      Course('Mobile App Development', 'Mr. Emmanuel Botchway', Icons.phone_android),
      Course('Data Structures', 'Dr. Samuel O. Frimpong', Icons.hub),
      Course('Database Systems', 'Dr. Micheal Opoku', Icons.storage),
      Course('Operating Systems', 'Mr.Stephen Afrifa', Icons.memory),
      Course('Computer Networks', 'Mr. Jacob Mensah', Icons.router),
    ];

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: courses.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final c = courses[i];
        return ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          leading: CircleAvatar(child: Icon(c.icon)),
          title: Text(c.name),
          subtitle: Text('Instructor: ${c.instructor}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Selected: ${c.name}')),
            );
          },
        );
      },
    );
  }
}

class Course {
  final String name;
  final String instructor;
  final IconData icon;
  Course(this.name, this.instructor, this.icon);
}

// ================== PROFILE TAB ==================
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  Future<void> _confirmExit(BuildContext context) async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to exit the app?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (shouldExit == true) {
      // Exit confirmation action:
      // On Android: SystemNavigator.pop(); On others, a fallback.
      try {
        SystemNavigator.pop();
      } catch (_) {
        // Fallback for platforms where SystemNavigator.pop is unsupported.
        exit(0);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 42,
              child: Icon(Icons.person, size: 36),
            ),
            const SizedBox(height: 12),
            Text('Student Profile', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              onPressed: () => _confirmExit(context),
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}
