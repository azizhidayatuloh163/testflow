import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/constants/app_theme.dart';
import 'core/network/api_config.dart';
import 'core/network/dio_client.dart';
import 'core/routes/app_router.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/catalog/presentation/bloc/catalog_bloc.dart';
import 'features/competition/presentation/bloc/competition_bloc.dart';
import 'features/progress/presentation/bloc/progress_bloc.dart';
import 'features/progress/presentation/bloc/progress_event.dart';
import 'features/tryout/data/datasources/tryout_local_ds.dart';
import 'features/tryout/presentation/bloc/tryout_bloc.dart';
import 'firebase_options.dart';
import 'injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await ApiConfig.init();
  final resolvedBaseUrl = await ApiConfig.resolveBaseUrl();
  await initDependencies();
  final dioClient = sl<DioClient>();
  CompetitionScoreStore.configure(
    apiBaseUrl: resolvedBaseUrl,
    tokenProvider: () => dioClient.getAuthToken(),
  );
  runApp(const TestFlowApp());
}

class TestFlowApp extends StatelessWidget {
  const TestFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<AuthBloc>()..add(LoadCurrentUserEvent())),
        BlocProvider(create: (_) => sl<CatalogBloc>()..add(LoadCatalogEvent())),
        BlocProvider(
          create: (_) => sl<TryoutBloc>()..add(LoadTryoutPackagesEvent()),
        ),
        BlocProvider(
          create: (_) => sl<ProgressBloc>()..add(const ProgressStarted()),
        ),
        BlocProvider(
          create: (_) => sl<CompetitionBloc>()..add(LoadCompetitionEvent()),
        ),
      ],
      child: MaterialApp.router(
        title: 'TestFlow',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        routerConfig: AppRouter.router,
      ),
    );
  }
}