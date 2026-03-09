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

import 'domain/repository/indice_repository.dart';
import 'domain/repository/parcoursScenarises_repository.dart';

final GetIt getIt = GetIt.instance;

Future<void> setUpRepositoryCubit() async {
  getIt
    //afac
    ..registerSingleton<ParcoursRepository>(ParcoursRepository())
    ..registerSingleton<IndiceRepository>(IndiceRepository())
    ..registerSingleton<NotationRepository>(NotationRepository())
    //fin afac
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

  // necessarily loads data from assets to internal app files (important for map, for example)
  final Directory baseDir = await getApplicationDocumentsDirectory();
  path = baseDir.path;
  final preloadService = PreloadDataService(
      assetPath: 'assets/data/parcoursfusion.json');
  await preloadService.preloadDataWithApiCall();

  await setUpRepositoryCubit();

  runApp(
    MultiBlocProvider(
      providers: <SingleChildWidget>[
        BlocProvider<AppCubit>(
          create: (final BuildContext context) => AppCubit(),
        ),
        BlocProvider<ParcoursCubit>(
          create: (final BuildContext context) => ParcoursCubit(
            parcoursRepository: ParcoursRepository(),
            parcoursScenarisesRepository: ParcoursScenarisesRepository(),
          ),
        ),
        // pas sure de ce que je fais
        BlocProvider<IndiceCubit>(
          create: (final BuildContext context) => IndiceCubit(),
        ),
        BlocProvider<ActualiteCubit>(
          create: (final BuildContext context) => ActualiteCubit(
            ActualiteRepository(),
          ),
        ),
        BlocProvider<AudioAnecdoteCubit>(
          create: (final BuildContext context) => AudioAnecdoteCubit(),
        ),
        BlocProvider<ParcoursScenariseCubit>(
          create: (final BuildContext context) => ParcoursScenariseCubit(),
        ),
      ],
      child: VisiteMusee(),
    ),
  );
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
