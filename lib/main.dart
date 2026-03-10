import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visite_musee/domain/repository/actualite_repository.dart';
import 'package:visite_musee/domain/repository/notation_repository.dart';
import 'package:visite_musee/domain/repository/oeuvre_repository.dart';
import 'package:visite_musee/domain/repository/parcours_repository.dart';
import 'package:visite_musee/domain/repository/publication_repository.dart';
import 'package:visite_musee/presentation/cubit/actualite/actualite_cubit.dart';
import 'package:visite_musee/presentation/cubit/app/app_cubit.dart';
import 'package:visite_musee/presentation/cubit/audioAnecdote/audio_anecdote_cubit.dart';
import 'package:visite_musee/presentation/cubit/indice/indice_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcoursScenarise/parcoursScenarise_cubit.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/cubit/scanMusee/scan_cubit.dart';
import 'package:visite_musee/presentation/styles/variables.dart';
import 'package:visite_musee/routes/app_router.dart';
import 'package:visite_musee/utils/connectivity_interface.dart';
import 'package:visite_musee/utils/connectivity_plus_manager.dart';
import 'package:visite_musee/utils/custom_navigation_observer.dart';
import 'package:visite_musee/utils/file_system.dart';
import 'package:visite_musee/utils/file_system_interface.dart';
import 'package:visite_musee/utils/local_storage_interface.dart';
import 'package:visite_musee/utils/preload_data_service.dart';
import 'package:visite_musee/utils/shared_preference_manager.dart';
import 'domain/repository/parcoursScenarises_repository.dart';

final GetIt getIt = GetIt.instance;

Future<void> setUpRepositoryCubit() async {
  getIt
    ..registerSingleton<ParcoursRepository>(ParcoursRepository())
    ..registerSingleton<NotationRepository>(NotationRepository())
    ..registerSingleton<PublicationRepository>(PublicationRepository())
    ..registerSingleton<OeuvreRepository>(OeuvreRepository())
    ..registerSingleton<PublicationCubit>(
      PublicationCubit(
        getIt<PublicationRepository>(),
        null,
      ),
    )
    ..registerSingleton<LocalStorageInterface>(
      SharedPreferenceManager(
        prefs: await SharedPreferences.getInstance(),
      ),
    )
    ..registerSingleton<FileSystemInterface>(
      FileSystem(),
    )
    ..registerSingleton<ScanCubit>(
      ScanCubit(oeuvre: null, repository: getIt<OeuvreRepository>()),
    )
    ..registerSingleton<ConnectivityInterface>(ConnectivityPlusManager());
}

Future<void> main() async {
  await dotenv.load(fileName: ".env.sae");
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: <SystemUiOverlay>[],
  );

  final Directory baseDir = await getApplicationDocumentsDirectory();
  path = baseDir.path;
  final preloadService = PreloadDataService(
      assetPath: 'assets/data/parcoursfusion.json');
      //assetPath: 'assets/data/${dotenv.env["SLUG_MUSEE"]}.json');
  await preloadService.preloadDataWithApiCall();

  await setUpRepositoryCubit();

  runApp(VisiteMuseeApp());
}

class VisiteMuseeApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // On crée le ScenariseCubit en premier car le ParcoursCubit en a besoin
    final scenariseCubit = ParcoursScenariseCubit();

    return MultiBlocProvider(
      providers: [
        BlocProvider<AppCubit>(create: (_) => AppCubit()),
        BlocProvider<ParcoursScenariseCubit>.value(value: scenariseCubit),
        BlocProvider<ParcoursCubit>(
          create: (_) => ParcoursCubit(
            parcoursRepository: ParcoursRepository(),
            parcoursScenarisesRepository: ParcoursScenarisesRepository(),
            parcoursScenariseCubit: scenariseCubit, // Injection réussie
          ),
        ),
        BlocProvider<IndiceCubit>(create: (_) => IndiceCubit()),
        BlocProvider<ActualiteCubit>(create: (_) => ActualiteCubit(ActualiteRepository())),
        BlocProvider<AudioAnecdoteCubit>(create: (_) => AudioAnecdoteCubit()),
      ],
      child: VisiteMusee(),
    );
  }
}

class VisiteMusee extends StatelessWidget {
  VisiteMusee({super.key});

  final AppRouter _appRouter = AppRouter();

  @override
  Widget build(final BuildContext context) => ResponsiveSizer(
    builder: (final BuildContext context, final Orientation orientation,
        final ScreenType screenType) =>
        MaterialApp(
          onGenerateRoute: _appRouter.onGenerate,
          initialRoute: '/page_lancement',
          debugShowCheckedModeBanner: false,
          darkTheme: ThemeData.dark(),
          navigatorObservers: <NavigatorObserver>[CustomNavigatorObserver()],
          themeMode: ThemeMode.dark,
          builder: (final BuildContext context, final Widget? child) =>
              MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.noScaling),
                child: child!,
              ),
        ),
  );
}
