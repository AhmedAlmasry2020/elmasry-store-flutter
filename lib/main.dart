// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/main.dart - app entry point.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'bloc/auth_cubit.dart';
import 'bloc/favorites_cubit.dart';
import 'bloc/games_bloc.dart';
import 'bloc/reservations_cubit.dart';
import 'screens/intro_screen.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'services/games_api.dart';
import 'firebase_options.dart';
import 'services/local_store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final store = LocalStore();
  await store.init();
  runApp(ElMasryStoreApp(store: store));
}

class ElMasryStoreApp extends StatefulWidget {
  final LocalStore store;

  const ElMasryStoreApp({super.key, required this.store});

  @override
  State<ElMasryStoreApp> createState() => _ElMasryStoreAppState();
}

class _ElMasryStoreAppState extends State<ElMasryStoreApp> {
  bool _entered = false;

  LocalStore get store => widget.store;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => GamesApi(),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AuthCubit()),
          BlocProvider(
            create: (context) =>
                GamesBloc(context.read<GamesApi>())..add(GamesRequested()),
          ),
          BlocProvider(create: (_) => FavoritesCubit(store)),
          BlocProvider(create: (_) => ReservationsCubit(store)),
          BlocProvider(create: (_) => LibraryCubit(store)),
        ],
        child: MaterialApp(
          title: 'El-Masry Store',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          home: !_entered
              ? IntroScreen(onEnter: () => setState(() => _entered = true))
              : BlocConsumer<AuthCubit, AuthState>(
                  listener: (context, state) {
                    context.read<FavoritesCubit>().loadFor(
                      state.email ?? 'guest',
                    );
                    context.read<ReservationsCubit>().loadFor(
                      state.email ?? 'guest',
                    );
                    context.read<LibraryCubit>().loadFor(
                      state.email ?? 'guest',
                    );
                  },
                  builder: (context, state) => state.email == null
                      ? const LoginScreen()
                      : const MainShell(),
                ),
        ),
      ),
    );
  }
}
