// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/screens/main_shell.dart - tabs: Home, Store, Trilogies, Nostalgia, Library, Reservations.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/auth_cubit.dart';
import '../theme.dart';
import '../widgets/sound_toggle.dart';
import 'advisor_screen.dart';
import 'favorites_screen.dart';
import 'hero_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'nostalgia_screen.dart';
import 'series_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  void _go(int i) => setState(() => _tab = i);

  @override
  Widget build(BuildContext context) {
    final email = context.watch<AuthCubit>().state.email ?? '';
    return Scaffold(
      appBar: AppBar(
        title: const Text('El-Masry Store'),
        actions: [
          const SoundToggle(),
          IconButton(
            tooltip: 'Favorites',
            icon: const Icon(Icons.favorite_border),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => Scaffold(
                  appBar: AppBar(title: const Text('Favorites')),
                  body: const FavoritesScreen(),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Logout ($email)',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthCubit>().logout(),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          HeroScreen(onBookGames: () => _go(1)),
          const HomeScreen(),
          const SeriesScreen(),
          const NostalgiaScreen(),
          LibraryScreen(onBrowse: () => _go(1)),
          ReservationsScreen(onBrowse: () => _go(1)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.gold,
        foregroundColor: Colors.black,
        tooltip: 'AI game advisor',
        onPressed: () =>
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const AdvisorScreen())),
        child: const Icon(Icons.smart_toy),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _go,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.sports_esports),
            label: 'Store',
          ),
          NavigationDestination(
            icon: Icon(Icons.collections_bookmark),
            label: 'Trilogies',
          ),
          NavigationDestination(icon: Icon(Icons.history), label: 'Nostalgia'),
          NavigationDestination(
            icon: Icon(Icons.video_library),
            label: 'Library',
          ),
          NavigationDestination(icon: Icon(Icons.bookmark), label: 'Reserved'),
        ],
      ),
    );
  }
}
