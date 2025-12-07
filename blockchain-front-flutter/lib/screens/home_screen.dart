import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'dashboard_screen.dart';
import 'colis_screen.dart';
import 'transferts_screen.dart';
import 'evenements_screen.dart';
import 'audit_screen.dart';
import 'users_screen.dart';
import 'organisations_screen.dart';
import 'medicaments_screen.dart';
import 'lots_screen.dart';
import '../widgets/error_boundary.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const ErrorBoundary(child: DashboardScreen(), screenName: 'Dashboard'),
    const ErrorBoundary(child: ColisScreen(), screenName: 'Colis'),
    const ErrorBoundary(child: TransfertsScreen(), screenName: 'Transferts'),
    const ErrorBoundary(child: EvenementsScreen(), screenName: 'Événements'),
    const ErrorBoundary(child: AuditScreen(), screenName: 'Audit'),
  ];

  final List<Widget> _adminScreens = [
    const ErrorBoundary(child: UsersScreen(), screenName: 'Utilisateurs'),
    const ErrorBoundary(
        child: OrganisationsScreen(), screenName: 'Organisations'),
    const ErrorBoundary(child: MedicamentsScreen(), screenName: 'Médicaments'),
    const ErrorBoundary(child: LotsScreen(), screenName: 'Lots'),
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isAdmin = authProvider.user?.role == 'ADMIN';

    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 250,
            color: Colors.white,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TraceMed',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Blockchain Traçabilité',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
                      _buildMenuItem(
                        icon: Icons.dashboard,
                        title: 'Dashboard',
                        index: 0,
                      ),
                      _buildMenuItem(
                        icon: Icons.inventory_2,
                        title: 'Colis',
                        index: 1,
                      ),
                      _buildMenuItem(
                        icon: Icons.local_shipping,
                        title: 'Transferts',
                        index: 2,
                      ),
                      _buildMenuItem(
                        icon: Icons.timeline,
                        title: 'Événements',
                        index: 3,
                      ),
                      _buildMenuItem(
                        icon: Icons.verified,
                        title: 'Audit',
                        index: 4,
                      ),
                      if (isAdmin) ...[
                        const Divider(height: 32),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'ADMINISTRATION',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildMenuItem(
                          icon: Icons.people,
                          title: 'Utilisateurs',
                          index: 5,
                        ),
                        _buildMenuItem(
                          icon: Icons.business,
                          title: 'Organisations',
                          index: 6,
                        ),
                        _buildMenuItem(
                          icon: Icons.medication,
                          title: 'Médicaments',
                          index: 7,
                        ),
                        _buildMenuItem(
                          icon: Icons.inventory,
                          title: 'Lots',
                          index: 8,
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.blue.shade100,
                            child: Text(
                              authProvider.user?.username
                                      .substring(0, 1)
                                      .toUpperCase() ??
                                  'U',
                              style: const TextStyle(color: Colors.blue),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  authProvider.user?.nomComplet ??
                                      authProvider.user?.username ??
                                      'Utilisateur',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  authProvider.user?.role ?? '',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            authProvider.logout();
                          },
                          icon: const Icon(Icons.logout, size: 18),
                          label: const Text('Déconnexion'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Main content
          Expanded(
            child: _selectedIndex < 5
                ? _screens[_selectedIndex]
                : (isAdmin &&
                        _selectedIndex >= 5 &&
                        _selectedIndex - 5 < _adminScreens.length)
                    ? _adminScreens[_selectedIndex - 5]
                    : const Center(
                        child: Text('Page non disponible'),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required int index,
  }) {
    final isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade50 : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? Colors.blue.shade600 : Colors.grey.shade600,
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? Colors.blue.shade600 : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
