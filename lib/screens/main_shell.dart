// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/screens/main_shell.dart - bottom navigation (Home / Favorites) + logout.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/auth_cubit.dart';
import 'advisor_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'reservations_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final email = context.watch<AuthCubit>().state.email ?? '';
    return Scaffold(
      appBar: AppBar(
        title: const Text('El-Masry Store'),
        actions: [
          IconButton(
            tooltip: 'Logout ($email)',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthCubit>().logout(),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: const [
          HomeScreen(),
          FavoritesScreen(),
          ReservationsScreen(),
          AdvisorScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.sports_esports), label: 'Games'),
          NavigationDestination(
              icon: Icon(Icons.favorite), label: 'Favorites'),
          NavigationDestination(
              icon: Icon(Icons.bookmark), label: 'Reserved'),
          NavigationDestination(
              icon: Icon(Icons.smart_toy), label: 'Advisor'),
        ],
      ),
    );
  }
}
