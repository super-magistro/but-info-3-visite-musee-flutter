import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/textes/textes_messages_oeuvre.dart';

class TextesMessagesParcours {
  static String messageFinParcours = 'Terminer le parcours';

  static String messageHorsParcours = "Cette œuvre n'est pas dans ton parcours, mais tu peux quand même voir ses infos si tu veux !";

  static String messageHorsParcoursOui = "Voir l'œuvre";

  static String messageHorsParcoursNon = 'Retour au parcours';

  static String obtenirMessageFinParcours() => messageFinParcours;

  static String obtenirMessageHorsParcours() => messageHorsParcours;

  static String obtenirMessageHorsParcoursOui() => messageHorsParcoursOui;

  static String obtenirMessageHorsParcoursNon() => messageHorsParcoursNon;

  static String obtenirMessagesFinOeuvre(
    final ParcoursState parcoursState,
  {required final bool estDansParcours,}
  ) =>
      parcoursState is ParcoursInitial
          ? TextesMessagesOeuvre.obtenirMessageAutreOeuvre()
          : estDansParcours
              ? 'Continuons le parcours'
              : 'Revenir au parcours';
}
