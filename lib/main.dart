import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

void main() {
  runApp(const MyApp());
}

final AppState appState = AppState();

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.login,
  refreshListenable: appState,
  redirect: (BuildContext context, GoRouterState state) {
    final bool isLoggingIn = state.matchedLocation == AppRoutes.login;

    if (!appState.isAuthenticated && !isLoggingIn) {
      return AppRoutes.login;
    }

    if (appState.isAuthenticated && isLoggingIn) {
      return AppRoutes.dashboard;
    }

    return null;
  },
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.login,
      builder: (BuildContext context, GoRouterState state) =>
          const LoginScreen(),
    ),
    ShellRoute(
      builder: (BuildContext context, GoRouterState state, Widget child) {
        return HomeShellScaffold(
          currentLocation: state.matchedLocation,
          child: child,
        );
      },
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (BuildContext context, GoRouterState state) =>
              const DashboardScreen(),
        ),
        GoRoute(
          path: AppRoutes.courses,
          builder: (BuildContext context, GoRouterState state) =>
              const CoursesScreen(),
        ),
        GoRoute(
          path: AppRoutes.profile,
          builder: (BuildContext context, GoRouterState state) =>
              const ProfileScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '${AppRoutes.courseDetail}/:id',
      builder: (BuildContext context, GoRouterState state) {
        final String id = state.pathParameters['id'] ?? '';
        return CourseDetailScreen(courseId: id);
      },
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (BuildContext context, GoRouterState state) =>
          const SettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.help,
      builder: (BuildContext context, GoRouterState state) =>
          const HelpScreen(),
    ),
  ],
);

class AppRoutes {
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String courses = '/courses';
  static const String profile = '/profile';
  static const String courseDetail = '/course';
  static const String settings = '/settings';
  static const String help = '/help';
}

class AppState extends ChangeNotifier {
  bool _isAuthenticated = false;

  bool get isAuthenticated => _isAuthenticated;

  void login() {
    _isAuthenticated = true;
    notifyListeners();
  }

  void logout() {
    _isAuthenticated = false;
    notifyListeners();
  }
}

class Course {
  const Course({
    required this.code,
    required this.title,
    required this.instructor,
    required this.credits,
    required this.description,
  });

  final String code;
  final String title;
  final String instructor;
  final int credits;
  final String description;
}

const List<Course> kCourses = <Course>[
  Course(
    code: 'CS101',
    title: 'Introduction to Programming',
    instructor: 'Dr. Amina Hassan',
    credits: 3,
    description:
        'Learn programming fundamentals using problem-solving and Dart basics.',
  ),
  Course(
    code: 'MTH220',
    title: 'Discrete Mathematics',
    instructor: 'Prof. Omar Ali',
    credits: 3,
    description:
        'Logic, sets, relations, and combinatorics for computer science students.',
  ),
  Course(
    code: 'PHY115',
    title: 'General Physics I',
    instructor: 'Dr. Salma Nasser',
    credits: 4,
    description:
        'Core mechanics concepts with lab practice and weekly quizzes.',
  ),
];

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'University App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      routerConfig: appRouter,
    );
  }
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login Screen')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text(
                'University App Login',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              const TextField(decoration: InputDecoration(labelText: 'Email')),
              const SizedBox(height: 16),
              const TextField(
                obscureText: true,
                decoration: InputDecoration(labelText: 'Password'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    appState.login();
                    context.go(AppRoutes.dashboard);
                  },
                  child: const Text('Login'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeShellScaffold extends StatelessWidget {
  const HomeShellScaffold({
    super.key,
    required this.currentLocation,
    required this.child,
  });

  final String currentLocation;
  final Widget child;

  static const List<String> _routeByIndex = <String>[
    AppRoutes.dashboard,
    AppRoutes.courses,
    AppRoutes.profile,
  ];

  int _locationToIndex() {
    if (currentLocation.startsWith(AppRoutes.courses)) {
      return 1;
    }
    if (currentLocation.startsWith(AppRoutes.profile)) {
      return 2;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final int selectedIndex = _locationToIndex();
    final List<String> titles = <String>[
      'Dashboard Screen',
      'Courses Screen',
      'Profile Screen',
    ];

    return Scaffold(
      appBar: AppBar(title: Text(titles[selectedIndex])),
      drawer: selectedIndex == 0 ? const AppDrawer() : null,
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (int index) {
          if (index == selectedIndex) {
            return;
          }
          context.go(_routeByIndex[index]);
        },
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Courses'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: <Widget>[
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.indigo),
            child: Text(
              'Student Menu',
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              context.pop();
              context.push(AppRoutes.settings);
            },
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help'),
            onTap: () {
              context.pop();
              context.push(AppRoutes.help);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () {
              appState.logout();
              context.go(AppRoutes.login);
            },
          ),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const <Widget>[
        Card(
          child: ListTile(
            leading: Icon(Icons.school),
            title: Text('Welcome back, Student'),
            subtitle: Text('Your semester overview is ready.'),
          ),
        ),
        Card(
          child: ListTile(
            leading: Icon(Icons.assignment),
            title: Text('Assignments Due'),
            subtitle: Text('2 due this week'),
          ),
        ),
        Card(
          child: ListTile(
            leading: Icon(Icons.calendar_today),
            title: Text('Upcoming Event'),
            subtitle: Text('Career fair on Friday, 10:00 AM'),
          ),
        ),
      ],
    );
  }
}

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: kCourses.length,
      itemBuilder: (BuildContext context, int index) {
        final Course course = kCourses[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            leading: CircleAvatar(child: Text(course.code.substring(0, 2))),
            title: Text('${course.code} - ${course.title}'),
            subtitle: Text('Instructor: ${course.instructor}'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              context.push('${AppRoutes.courseDetail}/${course.code}');
            },
          ),
        );
      },
    );
  }
}

class CourseDetailScreen extends StatelessWidget {
  const CourseDetailScreen({super.key, required this.courseId});

  final String courseId;

  Course? _findCourseById(String id) {
    for (final Course course in kCourses) {
      if (course.code == id) {
        return course;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final Course? course = _findCourseById(courseId);

    if (course == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Course Detail Screen')),
        body: const Center(child: Text('No course selected.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Course Detail Screen')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '${course.code} - ${course.title}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('Instructor: ${course.instructor}'),
            Text('Credits: ${course.credits}'),
            const SizedBox(height: 16),
            const Text(
              'Description',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(course.description),
          ],
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const <Widget>[
            CircleAvatar(radius: 40, child: Icon(Icons.person, size: 42)),
            SizedBox(height: 12),
            Text('Sara Mohamed', style: TextStyle(fontSize: 20)),
            SizedBox(height: 6),
            Text('ID: 20240015'),
            Text('Faculty of Computer Science'),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notificationsEnabled = true;
  bool darkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings Screen')),
      body: ListView(
        children: <Widget>[
          SwitchListTile(
            title: const Text('Enable Notifications'),
            value: notificationsEnabled,
            onChanged: (bool value) {
              setState(() {
                notificationsEnabled = value;
              });
            },
          ),
          SwitchListTile(
            title: const Text('Dark Mode (Demo Toggle)'),
            value: darkMode,
            onChanged: (bool value) {
              setState(() {
                darkMode = value;
              });
            },
          ),
        ],
      ),
    );
  }
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Need support?\n\n'
          '1. Contact your advisor\n'
          '2. Visit student affairs office\n'
          '3. Email: support@university.edu',
        ),
      ),
    );
  }
}
