import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(FitspotsApp());
}

class FitspotsApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fitspots',
      theme: ThemeData(primarySwatch: Colors.blue, fontFamily: 'monospace'),
      home: AuthGate(),
      routes: {
        '/signin': (context) => SignInScreen(),
        '/discover': (context) => DiscoverScreen(),
        '/notifications': (context) => NotificationsScreen(),
        '/instructor': (context) => InstructorScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/sessionDetail') {
          final session = settings.arguments as Session;
          return MaterialPageRoute(
            builder: (_) => SessionDetailScreen(session: session),
          );
        }
        if (settings.name == '/enroll') {
          final session = settings.arguments as Session;
          return MaterialPageRoute(
            builder: (_) => EnrollScreen(session: session),
          );
        }
        return null;
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData) {
          return MainNavigation();
        }
        return SignInScreen();
      },
    );
  }
}

class MainNavigation extends StatefulWidget {
  @override
  _MainNavigationState createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> _widgetOptions = <Widget>[
      HomeScreen(),
      DiscoverScreen(),
      NotificationsScreen(),
      InstructorScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Fitspots'),
        elevation: 2,
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(
                FirebaseAuth.instance.currentUser?.email ?? 'User',
              ),
              accountEmail: Text('Fitness enthusiast'),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.blue.shade700,
                child: Text(
                  (FirebaseAuth.instance.currentUser?.email ?? 'U')[0]
                      .toUpperCase(),
                  style: TextStyle(fontSize: 24, color: Colors.white),
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.home),
              title: Text('Home'),
              onTap: () {
                setState(() => _selectedIndex = 0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.explore),
              title: Text('Discover Classes'),
              onTap: () {
                setState(() => _selectedIndex = 1);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.notifications),
              title: Text('Notifications'),
              onTap: () {
                setState(() => _selectedIndex = 2);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.school),
              title: Text('Teach Classes'),
              onTap: () {
                setState(() => _selectedIndex = 3);
                Navigator.pop(context);
              },
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to settings
              },
            ),
            ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('About Fitspots'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AboutFitspotsScreen()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.help_outline),
              title: Text('Help & Support'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to help
              },
            ),
            Spacer(),
            Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: Icon(Icons.logout),
                  label: Text('Sign Out'),
                  onPressed: () async {
                    Navigator.pop(context);
                    await FirebaseAuth.instance.signOut();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade400,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      body: _widgetOptions[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Discover'),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: 'Instructor',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}

// Models
class Instructor {
  final String id;
  final String name;
  final String specialty;
  final double rating;
  final int reviews;

  Instructor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.reviews,
  });
}

enum SessionStatus { scheduled, live, ended, canceled }

class Session {
  final String id;
  final String instructorId;
  final String instructorName;
  final String title;
  final String type;
  final DateTime time;
  final int duration; // in minutes
  final String location;
  final double latitude;
  final double longitude;
  final int capacity;
  final int enrolled;
  final double price;
  final String difficulty; // Beginner, Intermediate, Advanced
  final SessionStatus status;

  Session({
    required this.id,
    required this.instructorId,
    required this.instructorName,
    required this.title,
    required this.type,
    required this.time,
    required this.duration,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.capacity,
    this.enrolled = 0,
    this.price = 0.0,
    this.difficulty = 'Intermediate',
    this.status = SessionStatus.scheduled,
  });
}

class SessionStore {
  static final ValueNotifier<List<Session>> sessions = ValueNotifier(
    <Session>[],
  );
  static bool _seeded = false;

  static void ensureSeeded() {
    if (_seeded) return;
    _seeded = true;
    sessions.value = _seedExampleSessions();
  }

  static void addSession(Session session) {
    sessions.value = [...sessions.value, session];
  }

  static void updateSession(Session updated) {
    sessions.value = [
      for (final s in sessions.value)
        if (s.id == updated.id) updated else s,
    ];
  }

  static List<Session> _seedExampleSessions() {
    return [
      Session(
        id: 'sess_001',
        instructorId: 'inst_001',
        instructorName: 'Sarah Chen',
        title: 'Sunrise HIIT Blast',
        type: 'HIIT',
        time: DateTime.now().add(Duration(minutes: 15)),
        duration: 45,
        location: 'Central Park (Open Field)',
        latitude: 40.7829,
        longitude: -73.9654,
        capacity: 20,
        enrolled: 12,
        price: 15.0,
        difficulty: 'Intermediate',
        status: SessionStatus.scheduled,
      ),
      Session(
        id: 'sess_002',
        instructorId: 'inst_002',
        instructorName: 'Marcus Thompson',
        title: 'Power Bootcamp',
        type: 'Bootcamp',
        time: DateTime.now().add(Duration(hours: 1)),
        duration: 60,
        location: 'Riverside Park',
        latitude: 40.7614,
        longitude: -73.9776,
        capacity: 25,
        enrolled: 18,
        price: 20.0,
        difficulty: 'Advanced',
        status: SessionStatus.scheduled,
      ),
      Session(
        id: 'sess_003',
        instructorId: 'inst_003',
        instructorName: 'Emma Rodriguez',
        title: 'Flow & Restore',
        type: 'Yoga',
        time: DateTime.now().add(Duration(hours: 2)),
        duration: 60,
        location: 'Washington Square Park',
        latitude: 40.7314,
        longitude: -73.9923,
        capacity: 15,
        enrolled: 8,
        price: 12.0,
        difficulty: 'Beginner',
        status: SessionStatus.scheduled,
      ),
      Session(
        id: 'sess_004',
        instructorId: 'inst_004',
        instructorName: 'Alex Kim',
        title: 'CrossFit Circuit',
        type: 'CrossFit',
        time: DateTime.now().add(Duration(hours: 2, minutes: 30)),
        duration: 45,
        location: 'Hudson River Greenway',
        latitude: 40.7489,
        longitude: -73.9680,
        capacity: 12,
        enrolled: 10,
        price: 25.0,
        difficulty: 'Advanced',
        status: SessionStatus.scheduled,
      ),
      Session(
        id: 'sess_005',
        instructorId: 'inst_005',
        instructorName: 'Jordan Blake',
        title: 'Core & Control',
        type: 'Pilates',
        time: DateTime.now().add(Duration(hours: 3)),
        duration: 50,
        location: 'Madison Square Park',
        latitude: 40.7454,
        longitude: -73.9896,
        capacity: 10,
        enrolled: 6,
        price: 18.0,
        difficulty: 'Intermediate',
        status: SessionStatus.scheduled,
      ),
      Session(
        id: 'sess_006',
        instructorId: 'inst_001',
        instructorName: 'Sarah Chen',
        title: 'Lunch Break HIIT',
        type: 'HIIT',
        time: DateTime.now().add(Duration(hours: 4)),
        duration: 45,
        location: 'Battery Park',
        latitude: 40.7033,
        longitude: -74.0170,
        capacity: 20,
        enrolled: 5,
        price: 15.0,
        difficulty: 'Beginner',
        status: SessionStatus.scheduled,
      ),
      Session(
        id: 'sess_007',
        instructorId: 'inst_003',
        instructorName: 'Emma Rodriguez',
        title: 'Evening Yoga Flow',
        type: 'Yoga',
        time: DateTime.now().add(Duration(hours: 5)),
        duration: 75,
        location: 'Tompkins Square Park',
        latitude: 40.7756,
        longitude: -73.9804,
        capacity: 20,
        enrolled: 14,
        price: 12.0,
        difficulty: 'Intermediate',
        status: SessionStatus.scheduled,
      ),
      Session(
        id: 'sess_008',
        instructorId: 'inst_002',
        instructorName: 'Marcus Thompson',
        title: 'Strength Foundations',
        type: 'Strength Training',
        time: DateTime.now().add(Duration(hours: 6)),
        duration: 60,
        capacity: 18,
        enrolled: 15,
        price: 20.0,
        difficulty: 'Intermediate',
        location: 'Astoria Park',
        latitude: 40.7614,
        longitude: -73.9362,
        status: SessionStatus.scheduled,
      ),
    ];
  }
}

extension SessionCopy on Session {
  Session copyWith({
    String? id,
    String? instructorId,
    String? instructorName,
    String? title,
    String? type,
    DateTime? time,
    int? duration,
    String? location,
    double? latitude,
    double? longitude,
    int? capacity,
    int? enrolled,
    double? price,
    String? difficulty,
    SessionStatus? status,
  }) {
    return Session(
      id: id ?? this.id,
      instructorId: instructorId ?? this.instructorId,
      instructorName: instructorName ?? this.instructorName,
      title: title ?? this.title,
      type: type ?? this.type,
      time: time ?? this.time,
      duration: duration ?? this.duration,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      capacity: capacity ?? this.capacity,
      enrolled: enrolled ?? this.enrolled,
      price: price ?? this.price,
      difficulty: difficulty ?? this.difficulty,
      status: status ?? this.status,
    );
  }
}

class EnrollmentStore {
  static final ValueNotifier<Set<String>> enrolledIds = ValueNotifier(
    <String>{},
  );

  static bool isEnrolled(String sessionId) =>
      enrolledIds.value.contains(sessionId);

  static void enroll(String sessionId) {
    enrolledIds.value = {...enrolledIds.value, sessionId};
  }

  static void cancel(String sessionId) {
    final updated = {...enrolledIds.value};
    updated.remove(sessionId);
    enrolledIds.value = updated;
  }
}

// Screens
class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Section
                Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade400, Colors.blue.shade700],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Discover fitness\nbeyond the gym',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Train differently. Anywhere. Anytime.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 32),

                // Learn About Fitspots
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AboutFitspotsScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade600,
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text('Learn About Fitspots'),
                  ),
                ),
                SizedBox(height: 32),

                // Upcoming Sessions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Next Available Sessions',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        final state = context
                            .findAncestorStateOfType<_MainNavigationState>();
                        state?.setState(() => state._selectedIndex = 1);
                      },
                      child: Text('View All'),
                    ),
                  ],
                ),
                SizedBox(height: 16),
              ],
            ),
          ),
        ),
        ValueListenableBuilder<List<Session>>(
          valueListenable: SessionStore.sessions,
          builder: (context, sessions, _) {
            final upcoming =
                sessions
                    .where(
                      (s) =>
                          s.status == SessionStatus.scheduled &&
                          s.time.isAfter(DateTime.now()),
                    )
                    .toList()
                  ..sort((a, b) => a.time.compareTo(b.time));

            final nextFive = upcoming.take(5).toList();

            if (nextFive.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No upcoming sessions available',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }

            return SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final session = nextFive[index];
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: _UpcomingSessionCard(session: session),
                );
              }, childCount: nextFive.length),
            );
          },
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              children: [
                // CTA
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Navigate to Discover tab
                      final state = context
                          .findAncestorStateOfType<_MainNavigationState>();
                      state?.setState(() => state._selectedIndex = 1);
                    },
                    icon: Icon(Icons.map),
                    label: Text('Start Exploring'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.blue.shade600,
                    ),
                  ),
                ),
                SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PillarCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _PillarCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandPillar extends StatelessWidget {
  final String title;
  final String description;

  const _BrandPillar(this.title, this.description);

  @override
  Widget build(BuildContext context) {
    return Container(
      width:
          (MediaQuery.of(context).size.width - 64) /
          2, // Half width minus padding and spacing
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.labelLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 6),
          Text(
            description,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _UpcomingSessionCard extends StatelessWidget {
  final Session session;

  const _UpcomingSessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final DateFormat formatter = DateFormat('EEE, MMM d • h:mm a');
    final spotsLeft = session.capacity - session.enrolled;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.pushNamed(context, '/sessionDetail', arguments: session);
        },
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      session.type,
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Spacer(),
                  Text(
                    '\$${session.price.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Text(
                session.title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.person, size: 16, color: Colors.grey),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      session.instructorName,
                      style: TextStyle(color: Colors.grey[700], fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.access_time, size: 16, color: Colors.grey),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${formatter.format(session.time)} • ${session.duration} min',
                      style: TextStyle(color: Colors.grey[700], fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.grey),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      session.location,
                      style: TextStyle(color: Colors.grey[700], fontSize: 14),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: spotsLeft <= 5
                          ? Colors.orange.shade100
                          : Colors.green.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '$spotsLeft spots left',
                      style: TextStyle(
                        color: spotsLeft <= 5
                            ? Colors.orange.shade700
                            : Colors.green.shade700,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Spacer(),
                  Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AboutFitspotsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('About Fitspots')),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero Section
                  Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade400, Colors.blue.shade700],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Discover fitness\nbeyond the gym',
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Explore movement. Meet people. Push boundaries.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 32),

                  // Core Pillars
                  Text(
                    'Why Fitspots',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  SizedBox(height: 16),
                  _PillarCard(
                    icon: Icons.flash_on,
                    title: 'New Training',
                    subtitle:
                        'Break routine. Try formats you\'d never search for.',
                    color: Colors.amber,
                  ),
                  SizedBox(height: 12),
                  _PillarCard(
                    icon: Icons.people,
                    title: 'New People',
                    subtitle: 'Low-friction social fitness. No gym commitment.',
                    color: Colors.pink,
                  ),
                  SizedBox(height: 12),
                  _PillarCard(
                    icon: Icons.trending_up,
                    title: 'New Abilities',
                    subtitle:
                        'Progressive exposure. Skill growth in real settings.',
                    color: Colors.green,
                  ),
                  SizedBox(height: 12),
                  _PillarCard(
                    icon: Icons.explore,
                    title: 'New Frontiers',
                    subtitle: 'Outdoors, pop-ups, unfamiliar places.',
                    color: Colors.orange,
                  ),
                  SizedBox(height: 32),

                  // Brand Pillars Section
                  Text(
                    'Our Promise',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _BrandPillar('Spontaneity', 'Real-time, low commitment'),
                      _BrandPillar(
                        'Accessibility',
                        'No contracts, no intimidation',
                      ),
                      _BrandPillar(
                        'Community',
                        'Human-scale, local, face-to-face',
                      ),
                      _BrandPillar('Exploration', 'Places, people, practices'),
                    ],
                  ),
                  SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SignInScreen extends StatefulWidget {
  @override
  _SignInScreenState createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isSignUp = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;
      if (email.isEmpty || password.isEmpty) {
        throw FirebaseAuthException(
          code: 'missing-fields',
          message: 'Email and password are required.',
        );
      }

      if (_isSignUp) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = e.message ?? 'Authentication failed. Please try again.';
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'Something went wrong. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Fitspots')),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _isSignUp ? 'Create your account' : 'Welcome back',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  _isSignUp
                      ? 'Start hosting or joining sessions today.'
                      : 'Sign in to discover live sessions nearby.',
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: 'Email'),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(labelText: 'Password'),
                ),
                SizedBox(height: 16),
                if (_errorMessage != null) ...[
                  Text(_errorMessage!, style: TextStyle(color: Colors.red)),
                  SizedBox(height: 12),
                ],
                ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isSignUp ? 'Create account' : 'Sign in'),
                ),
                TextButton(
                  onPressed: _isLoading
                      ? null
                      : () {
                          setState(() {
                            _isSignUp = !_isSignUp;
                          });
                        },
                  child: Text(
                    _isSignUp
                        ? 'Have an account? Sign in'
                        : 'New here? Create account',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DiscoverScreen extends StatefulWidget {
  @override
  _DiscoverScreenState createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  late GoogleMapController mapController;

  // Example Instructors
  final List<Instructor> instructors = [
    Instructor(
      id: 'inst_001',
      name: 'Sarah Chen',
      specialty: 'HIIT & Cardio',
      rating: 4.8,
      reviews: 127,
    ),
    Instructor(
      id: 'inst_002',
      name: 'Marcus Thompson',
      specialty: 'Strength & Bootcamp',
      rating: 4.9,
      reviews: 156,
    ),
    Instructor(
      id: 'inst_003',
      name: 'Emma Rodriguez',
      specialty: 'Yoga & Mobility',
      rating: 4.7,
      reviews: 98,
    ),
    Instructor(
      id: 'inst_004',
      name: 'Alex Kim',
      specialty: 'CrossFit',
      rating: 4.6,
      reviews: 84,
    ),
    Instructor(
      id: 'inst_005',
      name: 'Jordan Blake',
      specialty: 'Pilates & Core',
      rating: 4.8,
      reviews: 112,
    ),
  ];

  @override
  void initState() {
    super.initState();
    SessionStore.ensureSeeded();
  }

  Set<Marker> _buildMarkers(List<Session> sessions) {
    return {
      for (final session in sessions)
        Marker(
          markerId: MarkerId(session.id),
          position: LatLng(session.latitude, session.longitude),
          infoWindow: InfoWindow(
            title: '${session.title} • ${session.type}',
            snippet:
                '${session.location} • ${session.enrolled}/${session.capacity} spots',
          ),
          onTap: () {
            Navigator.pushNamed(context, '/sessionDetail', arguments: session);
          },
        ),
    };
  }

  bool _isVisible(Session session) {
    return session.status != SessionStatus.canceled &&
        session.status != SessionStatus.ended;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<Session>>(
      valueListenable: SessionStore.sessions,
      builder: (context, sessions, _) {
        final visibleSessions = sessions.where(_isVisible).toList();
        final markers = _buildMarkers(visibleSessions);
        return Scaffold(
          appBar: AppBar(
            title: Text('Discover Sessions'),
            actions: [
              IconButton(
                icon: Icon(Icons.filter_list),
                onPressed: () {
                  _showFilterDialog();
                },
              ),
            ],
          ),
          body: Column(
            children: <Widget>[
              Expanded(
                child: GoogleMap(
                  onMapCreated: (GoogleMapController controller) {
                    mapController = controller;
                  },
                  initialCameraPosition: CameraPosition(
                    target: LatLng(40.7580, -73.9855),
                    zoom: 12,
                  ),
                  markers: markers,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Filter Sessions'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text('Distance (km):'),
              Slider(value: 5, min: 1, max: 20, onChanged: (value) {}),
              SizedBox(height: 16),
              Text('Time (hours):'),
              Slider(value: 2, min: 0, max: 24, onChanged: (value) {}),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Apply'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}

class SessionDetailScreen extends StatelessWidget {
  final Session session;

  const SessionDetailScreen({super.key, required this.session});

  String _formatTime(DateTime time) =>
      DateFormat('EEE, MMM d • h:mm a').format(time);

  String _statusLabel(SessionStatus status) {
    switch (status) {
      case SessionStatus.live:
        return 'Live now';
      case SessionStatus.scheduled:
        return 'Scheduled';
      case SessionStatus.ended:
        return 'Ended';
      case SessionStatus.canceled:
        return 'Canceled';
    }
  }

  @override
  Widget build(BuildContext context) {
    final spotsLeft = session.capacity - session.enrolled;
    final isUnavailable =
        session.status == SessionStatus.canceled ||
        session.status == SessionStatus.ended;
    return Scaffold(
      appBar: AppBar(title: Text('Session Details')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              session.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: 4),
            Text(session.type),
            SizedBox(height: 8),
            Text('Instructor: ${session.instructorName}'),
            Text('Difficulty: ${session.difficulty}'),
            Text('Status: ${_statusLabel(session.status)}'),
            Text('Time: ${_formatTime(session.time)}'),
            Text('Duration: ${session.duration} min'),
            Text('Location: ${session.location}'),
            SizedBox(height: 8),
            Text('Capacity: ${session.enrolled}/${session.capacity}'),
            Text('Spots left: ${spotsLeft < 0 ? 0 : spotsLeft}'),
            SizedBox(height: 8),
            Text(
              'Price: ${session.price == 0 ? 'Free' : '\$${session.price.toStringAsFixed(2)}'}',
            ),
            Spacer(),
            ValueListenableBuilder<Set<String>>(
              valueListenable: EnrollmentStore.enrolledIds,
              builder: (context, enrolledIds, _) {
                final isEnrolled = enrolledIds.contains(session.id);
                final isFull = session.enrolled >= session.capacity;
                final isDisabled = isUnavailable || (isFull && !isEnrolled);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton(
                      onPressed: isDisabled
                          ? null
                          : () {
                              if (isEnrolled) {
                                EnrollmentStore.cancel(session.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Enrollment canceled.'),
                                  ),
                                );
                              } else {
                                Navigator.pushNamed(
                                  context,
                                  '/enroll',
                                  arguments: session,
                                );
                              }
                            },
                      child: Text(isEnrolled ? 'Cancel Enrollment' : 'Enroll'),
                    ),
                    if (isFull && !isEnrolled)
                      Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'Session is full',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    if (isUnavailable)
                      Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'Session is ${_statusLabel(session.status).toLowerCase()}',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class EnrollScreen extends StatelessWidget {
  final Session session;

  const EnrollScreen({super.key, required this.session});

  String _formatTime(DateTime time) =>
      DateFormat('EEE, MMM d • h:mm a').format(time);

  @override
  Widget build(BuildContext context) {
    final spotsLeft = session.capacity - session.enrolled;
    final isUnavailable =
        session.status == SessionStatus.canceled ||
        session.status == SessionStatus.ended;
    final isFull = session.enrolled >= session.capacity;
    final canConfirm = !isUnavailable && !isFull;
    return Scaffold(
      appBar: AppBar(title: Text('Confirm Enrollment')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              session.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: 4),
            Text(session.type),
            SizedBox(height: 8),
            Text('Instructor: ${session.instructorName}'),
            Text('Time: ${_formatTime(session.time)}'),
            Text('Location: ${session.location}'),
            Text('Spots left: ${spotsLeft < 0 ? 0 : spotsLeft}'),
            SizedBox(height: 12),
            Text(
              'Price: ${session.price == 0 ? 'Free' : '\$${session.price.toStringAsFixed(2)}'}',
            ),
            Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Back'),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: canConfirm
                        ? () {
                            EnrollmentStore.enroll(session.id);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Enrollment confirmed!')),
                            );
                          }
                        : null,
                    child: Text('Confirm'),
                  ),
                ),
              ],
            ),
            if (isUnavailable)
              Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  'This session is no longer available.',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            if (isFull)
              Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'This session is full.',
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text('Notifications')));
  }
}

class InstructorScreen extends StatefulWidget {
  @override
  State<InstructorScreen> createState() => _InstructorScreenState();
}

class _InstructorScreenState extends State<InstructorScreen> {
  final String _instructorId = 'inst_me';
  final String _instructorName = 'You';
  final DateFormat _dateFormat = DateFormat('EEE, MMM d • h:mm a');

  @override
  void initState() {
    super.initState();
    SessionStore.ensureSeeded();
  }

  void _openCreateSessionSheet() {
    final titleController = TextEditingController();
    final locationController = TextEditingController();
    final venueController = TextEditingController();
    final latController = TextEditingController();
    final lngController = TextEditingController();
    final priceController = TextEditingController(text: '0');
    final capacityController = TextEditingController(text: '20');
    final durationController = TextEditingController(text: '60');

    double startInHours = 1;
    bool startNow = false;
    String type = 'HIIT';
    String difficulty = 'Intermediate';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Create Session',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    SizedBox(height: 12),
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(labelText: 'Title'),
                    ),
                    SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: type,
                      items:
                          [
                                'HIIT',
                                'Yoga',
                                'Bootcamp',
                                'Strength',
                                'Mobility',
                                'Pilates',
                                'CrossFit',
                              ]
                              .map(
                                (t) =>
                                    DropdownMenuItem(value: t, child: Text(t)),
                              )
                              .toList(),
                      onChanged: (value) =>
                          setSheetState(() => type = value ?? type),
                      decoration: InputDecoration(labelText: 'Training Type'),
                    ),
                    SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: difficulty,
                      items: ['Beginner', 'Intermediate', 'Advanced']
                          .map(
                            (d) => DropdownMenuItem(value: d, child: Text(d)),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setSheetState(() => difficulty = value ?? difficulty),
                      decoration: InputDecoration(labelText: 'Difficulty'),
                    ),
                    SizedBox(height: 12),
                    TextField(
                      controller: durationController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Duration (minutes)',
                      ),
                    ),
                    SizedBox(height: 12),
                    TextField(
                      controller: capacityController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: 'Capacity'),
                    ),
                    SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: 'Price (USD)'),
                    ),
                    SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('Starting now'),
                      value: startNow,
                      onChanged: (value) =>
                          setSheetState(() => startNow = value),
                    ),
                    if (!startNow) ...[
                      Text('Start in ${startInHours.toInt()} hours'),
                      Slider(
                        value: startInHours,
                        min: 1,
                        max: 24,
                        divisions: 23,
                        label: '${startInHours.toInt()}h',
                        onChanged: (value) =>
                            setSheetState(() => startInHours = value),
                      ),
                    ],
                    SizedBox(height: 12),
                    TextField(
                      controller: locationController,
                      decoration: InputDecoration(
                        labelText: 'Outdoor location (e.g., Central Park)',
                      ),
                    ),
                    SizedBox(height: 12),
                    TextField(
                      controller: venueController,
                      decoration: InputDecoration(
                        labelText: 'Indoor venue (optional)',
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: latController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(labelText: 'Latitude'),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: lngController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(labelText: 'Longitude'),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        final title = titleController.text.trim().isEmpty
                            ? '$type Session'
                            : titleController.text.trim();
                        final locationText =
                            venueController.text.trim().isNotEmpty
                            ? venueController.text.trim()
                            : locationController.text.trim();
                        final capacity =
                            int.tryParse(capacityController.text) ?? 20;
                        final duration =
                            int.tryParse(durationController.text) ?? 60;
                        final price =
                            double.tryParse(priceController.text) ?? 0.0;
                        final latitude =
                            double.tryParse(latController.text) ?? 40.7580;
                        final longitude =
                            double.tryParse(lngController.text) ?? -73.9855;
                        final startTime = startNow
                            ? DateTime.now()
                            : DateTime.now().add(
                                Duration(hours: startInHours.toInt()),
                              );

                        final session = Session(
                          id: 'sess_${DateTime.now().millisecondsSinceEpoch}',
                          instructorId: _instructorId,
                          instructorName: _instructorName,
                          title: title,
                          type: type,
                          time: startTime,
                          duration: duration,
                          location: locationText.isEmpty
                              ? 'Custom Location'
                              : locationText,
                          latitude: latitude,
                          longitude: longitude,
                          capacity: capacity,
                          enrolled: 0,
                          price: price,
                          difficulty: difficulty,
                          status: startNow
                              ? SessionStatus.live
                              : SessionStatus.scheduled,
                        );

                        SessionStore.addSession(session);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Session created.')),
                        );
                      },
                      child: Text('Create Session'),
                    ),
                    SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateSessionSheet,
        child: Icon(Icons.add),
      ),
      body: ValueListenableBuilder<List<Session>>(
        valueListenable: SessionStore.sessions,
        builder: (context, sessions, _) {
          final mySessions = sessions
              .where((s) => s.instructorId == _instructorId)
              .toList();
          if (mySessions.isEmpty) {
            return Center(child: Text('No sessions yet. Tap + to create one.'));
          }
          return ListView.builder(
            itemCount: mySessions.length,
            itemBuilder: (context, index) {
              final session = mySessions[index];
              return Card(
                margin: EdgeInsets.all(12),
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: 4),
                      Text('${session.type} • ${session.difficulty}'),
                      Text('Time: ${_dateFormat.format(session.time)}'),
                      Text('Status: ${session.status.name}'),
                      Text('Capacity: ${session.enrolled}/${session.capacity}'),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          if (session.status == SessionStatus.scheduled)
                            TextButton(
                              onPressed: () {
                                SessionStore.updateSession(
                                  session.copyWith(status: SessionStatus.live),
                                );
                              },
                              child: Text('Go Live'),
                            ),
                          if (session.status == SessionStatus.live)
                            TextButton(
                              onPressed: () {
                                SessionStore.updateSession(
                                  session.copyWith(status: SessionStatus.ended),
                                );
                              },
                              child: Text('End Session'),
                            ),
                          if (session.status != SessionStatus.canceled &&
                              session.status != SessionStatus.ended)
                            TextButton(
                              onPressed: () {
                                SessionStore.updateSession(
                                  session.copyWith(
                                    status: SessionStatus.canceled,
                                  ),
                                );
                              },
                              child: Text(
                                'Cancel',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
