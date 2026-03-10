import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/decoupe.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/domain/repository/decoupe_repository.dart';
import 'package:visite_musee/domain/viewmodels/infos_carte_parcours_viewmodel.dart';
import 'package:visite_musee/domain/viewmodels/parcours_interface.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/decoupeCubit/decoupe_cubit.dart';
import 'package:visite_musee/presentation/cubit/galerie/galerie_cubit.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/cubit/scanMusee/scan_cubit.dart';
import 'package:visite_musee/presentation/pages/camera_screen.dart';
import 'package:visite_musee/presentation/pages/page_accueil.dart';
import 'package:visite_musee/presentation/pages/page_credits.dart';
import 'package:visite_musee/presentation/pages/page_details_parcours.dart';
import 'package:visite_musee/presentation/pages/page_fin_parcours_conversation.dart';
import 'package:visite_musee/presentation/pages/page_galerie.dart';
import 'package:visite_musee/presentation/pages/page_lancement.dart';
import 'package:visite_musee/presentation/pages/page_liste_oeuvres.dart';
import 'package:visite_musee/presentation/pages/page_oeuvre_conversation.dart';
import 'package:visite_musee/presentation/pages/page_plan.dart';
import 'package:visite_musee/presentation/pages/page_quiz_conversation.dart';
import 'package:visite_musee/presentation/pages/page_quiz_final.dart';
import 'package:visite_musee/presentation/pages/pages_info_oeuvre/page_info_oeuvre_dans_parcours.dart';
import 'package:visite_musee/presentation/pages/pages_info_oeuvre/page_info_oeuvre_hors_parcours.dart';
import 'package:visite_musee/presentation/widgets/molecules/scanner.dart';

import '../utils/file_system.dart';
import '../utils/gallery_service.dart';

class AppRouter {
  Route<dynamic>? onGenerate(final RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case '/page_lancement':
        return PageRouteBuilder<Widget>(
          pageBuilder: (
            final BuildContext context,
            final Animation<double> animation,
            final Animation<double> secondaryAnimation,
          ) =>
              const PageLancement(),
          transitionDuration: Duration.zero,
        );
      case '/page_accueil':
        return PageRouteBuilder<Widget>(
          pageBuilder: (
            final BuildContext context,
            final Animation<double> animation,
            final Animation<double> secondaryAnimation,
          ) {
            getIt<PublicationCubit>().publicationTrouvee();
            return BlocProvider<PublicationCubit>.value(
              value: getIt<PublicationCubit>(),
              child: BlocBuilder<PublicationCubit, PublicationState>(
                builder:
                    (final BuildContext context, final PublicationState state) {
                  if (state is PublicationChargee) {
                    return PageAccueil(musee: state.musee);
                  }
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                },
              ),
            );
          },
          transitionDuration: Duration.zero,
        );
      case '/page_details_parcours':
        final PageDetailParcoursArguments argument =
            routeSettings.arguments! as PageDetailParcoursArguments;
        return PageRouteBuilder<Widget>(
          pageBuilder: (
            final BuildContext context,
            final Animation<double> animation,
            final Animation<double> secondaryAnimation,
          ) =>
              PageDetailsParcours(
            estParcoursDuMoment: argument.isParcoursDuMoment,
            infos: argument.infos,
            isParcoursScenarise: argument.isParcoursScenarise,
          ),
          transitionDuration: Duration.zero, // Set transition duration to zero
        );

      case '/page_oeuvre_conversation':
        final PageDetailParcoursArguments argument =
            routeSettings.arguments! as PageDetailParcoursArguments;
        return PageRouteBuilder<Widget>(
          pageBuilder: (
            final BuildContext context,
            final Animation<double> animation,
            final Animation<double> seccondaryAnimation,
          ) =>
              PageOeuvreConversation(
            infos: argument.infos,
            isParcoursScenarise: argument.isParcoursScenarise,
          ),
          transitionDuration: Duration.zero,
        );

      case '/page_info_oeuvre_dans_parcours':
        return PageRouteBuilder<Widget>(
          pageBuilder: (
            final BuildContext context,
            final Animation<double> animation,
            final Animation<double> secondaryAnimation,
          ) =>
              const PageInfoOeuvreDansParcours(),
          transitionDuration: Duration.zero,
        );

      case '/page_quiz_conversation':
        final PageQuizConversationArguments arguments =
            routeSettings.arguments! as PageQuizConversationArguments;
        return PageRouteBuilder<Widget>(
          pageBuilder: (final BuildContext context,
                  final Animation<double> animation,
                  final Animation<double> secondaryAnimation) =>
              PageQuizConversation(
            musee: arguments.musee,
          ),
          transitionDuration: Duration.zero,
        );
      case '/page_fin_parcours_conversation':
        final PageFinParcoursConversationArguments arguments =
            routeSettings.arguments! as PageFinParcoursConversationArguments;
        print("navigation - parcours suggéré : ${arguments.parcoursSuggere}");
        return PageRouteBuilder<Widget>(
          pageBuilder: (
            final BuildContext context,
            final Animation<double> animation,
            final Animation<double> secondaryAnimation,
          ) =>
              PageFinParcoursConversation(
            cadrePhotoRoute: arguments.parcours.cadrePhotoParcours,
            parcours: arguments.parcours,
            parcoursSuggere: arguments.parcoursSuggere,
            // Utilisation du paramètre dynamique provenant de l'énigme
            aGagne: arguments.aGagne,
          ),
          transitionDuration: Duration.zero,
        );
      case '/page_quiz_final':
        return PageRouteBuilder<Widget>(
          pageBuilder: (
            final BuildContext context,
            final Animation<double> animation,
            final Animation<double> secondaryAnimation,
          ) =>
              PageQuizFinal(
            musee: getIt<PublicationCubit>().musee!,
          ),
          transitionDuration: Duration.zero,
        );
      case '/page_info_oeuvre_hors_parcours':
        return PageRouteBuilder<Widget>(
          pageBuilder: (
            final BuildContext context,
            final Animation<double> animation,
            final Animation<double> secondaryAnimation,
          ) =>
              BlocProvider<ScanCubit>.value(
            value: getIt<ScanCubit>(),
            child: const PageInfoOeuvreHorsParcours(),
          ),
          transitionDuration: Duration.zero, // Set transition duration to zero
        );
      case '/scan':
        return PageRouteBuilder<Widget>(
          pageBuilder: (
            final BuildContext context,
            final Animation<double> animation,
            final Animation<double> secondaryAnimation,
          ) =>
              Scanner(),
          transitionDuration: Duration.zero,
        );
      case '/plan':
        return PageRouteBuilder<Widget>(
          pageBuilder: (
            final BuildContext context,
            final Animation<double> animation,
            final Animation<double> secondaryAnimation,
          ) =>
              BlocProvider<DecoupeCubit>(
            create: (final _) => DecoupeCubit(
              DecoupeRepository(),
              <Decoupe, List<Oeuvre>>{},
            ),
            child: const PagePlan(),
          ),
          transitionDuration: Duration.zero,
        );
      case '/galerie':
        return PageRouteBuilder<Widget>(
          pageBuilder: (
            final BuildContext context,
            final Animation<double> animation,
            final Animation<double> seccondaryAnimation,
          ) =>
              BlocProvider<GalerieCubit>(
            create: (final _) => GalerieCubit(
              galleryService: GalleryService(FileSystem()),
            )..chargerGalerie(),
            child: const PageGalerie(),
          ),
          transitionDuration: Duration.zero,
        );
      case '/credits':
        return PageRouteBuilder<Widget>(
          pageBuilder: (
            final BuildContext context,
            final Animation<double> animation,
            final Animation<double> seccondaryAnimation,
          ) =>
              PageCredits(
            musee: getIt<PublicationCubit>().musee!,
          ),
          transitionDuration: Duration.zero,
        );
      case '/page_liste_oeuvres':
        // final parcours = routeSettings.arguments as Parcours;
        return PageRouteBuilder<Widget>(
          pageBuilder: (
            final BuildContext context,
            final Animation<double> animation,
            final Animation<double> secondaryAnimation,
          ) =>
              PageListeOeuvres(
            musee: getIt<PublicationCubit>().musee!,
          ),
          transitionDuration: Duration.zero,
        );
      case '/camera':
        final CameraScreenArguments arguments =
            routeSettings.arguments! as CameraScreenArguments;
        return PageRouteBuilder<Widget>(
          pageBuilder: (
            final BuildContext context,
            final Animation<double> animation,
            final Animation<double> secondaryAnimation,
          ) =>
              CameraScreen(
            frameAssetPath: arguments.frameAssetPath,
            nomParcours: arguments.nomParcours,
            nomMusee: arguments.nomMusee,
          ),
          transitionDuration: Duration.zero,
        );
    }
    return null;
  }
}

//ignore_for_file: avoid_positional_boolean_parameters
class PageDetailParcoursArguments {
  PageDetailParcoursArguments(
    this.infos,
    this.isParcoursDuMoment,
    this.isParcoursScenarise,
  );

  final InfosCarteParcours infos;
  final bool isParcoursDuMoment;
  final bool isParcoursScenarise;
}

class PageFinParcoursConversationArguments {
  final ParcoursInterface parcours;
  final Parcours? parcoursSuggere;
  final bool aGagne;

  PageFinParcoursConversationArguments({
    required this.parcours,
    this.parcoursSuggere,
    required this.aGagne,
  });
}

class PageQuizConversationArguments {
  PageQuizConversationArguments(this.musee);

  final Musee musee;
}

class CameraScreenArguments {
  final String? frameAssetPath;
  final String nomParcours;
  final String nomMusee;

  CameraScreenArguments({
    this.frameAssetPath,
    required this.nomParcours,
    required this.nomMusee,
  });
}
