import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/profile_service.dart';
import '../models/truck_profile.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: const Text('HeavyNav AI'),
        elevation: 0,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: const Text('Driver'),
              accountEmail: const Text('driver@heavynav.ai'),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Text('D', style: TextStyle(fontSize: 24.0, color: Colors.blue)),
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile'),
              onTap: () => Navigator.pushNamed(context, '/profile'),
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Trip History'),
              onTap: () => Navigator.pushNamed(context, '/trip_history'),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Fleet Dashboard'),
              onTap: () => Navigator.pushNamed(context, '/fleet_dashboard'),
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () => Navigator.pushNamed(context, '/settings'),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Google Maps Style Search Bar
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/search'),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.menu, color: Colors.grey[600]),
                        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                        constraints: const BoxConstraints(),
                        padding: EdgeInsets.zero,
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Search here',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      const CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.blue,
                        child: Text('D', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildWelcomeCard(context),
            const SizedBox(height: 16),
            _buildTruckProfileSummary(context),
            const SizedBox(height: 24),
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildActionCard(
                  context,
                  title: 'Start Navigation',
                  icon: Icons.navigation,
                  color: Colors.blue,
                  onTap: () => Navigator.pushNamed(context, '/route_planning'),
                ),
                _buildActionCard(
                  context,
                  title: 'Truck Profile',
                  icon: Icons.local_shipping,
                  color: Colors.orange,
                  onTap: () => Navigator.pushNamed(context, '/profile'),
                ),
                _buildActionCard(
                  context,
                  title: 'Trip History',
                  icon: Icons.history,
                  color: Colors.green,
                  onTap: () => Navigator.pushNamed(context, '/trip_history'),
                ),
                _buildActionCard(
                  context,
                  title: 'Settings',
                  icon: Icons.settings,
                  color: Colors.grey,
                  onTap: () => Navigator.pushNamed(context, '/settings'),
                ),
                _buildActionCard(
                  context,
                  title: 'Fleet Dashboard',
                  icon: Icons.dashboard,
                  color: Colors.purple,
                  onTap: () => Navigator.pushNamed(context, '/fleet_dashboard'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context) {
    return Card(
      elevation: 4,
      color: Theme.of(context).primaryColor,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Welcome Back, Driver',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Ready for your next trip? Check your truck profile before starting.',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 24, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildTruckProfileSummary(BuildContext context) {
    return Consumer<ProfileService>(
      builder: (context, profileService, child) {
        final profile = profileService.currentProfile;
        if (profile == null) {
          return Card(
             color: Colors.orange.shade50,
             child: ListTile(
               leading: const Icon(Icons.warning_amber, color: Colors.orange),
               title: const Text('No Truck Profile Set'),
               subtitle: const Text('Tap to configure dimensions'),
               trailing: const Icon(Icons.arrow_forward_ios, size: 16),
               onTap: () => Navigator.pushNamed(context, '/profile'),
             ),
          );
        }
        return Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Current Capabilities', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      onPressed: () => Navigator.pushNamed(context, '/profile'),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildDimensionItem(Icons.height, '${profile.height}m', 'Height'),
                    _buildDimensionItem(Icons.monitor_weight, '${(profile.weight / 1000).toStringAsFixed(1)}t', 'Weight'),
                    _buildDimensionItem(Icons.straighten, '${profile.width}m', 'Width'),
                    _buildDimensionItem(Icons.local_shipping, '${profile.length}m', 'Length'),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDimensionItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.blue),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
