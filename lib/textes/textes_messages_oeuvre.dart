class TextesMessagesOeuvre
{
  static String messageAutreOeuvre = 'Découvrir une autre œuvre';

  static String messageGuidageGrilleOeuvreInformations = "Dis m'en plus !";

  static String messageGuidageGrilleOeuvreLocalisation = 'Trouvons cette oeuvre !';

  static String messageGuidageGrilleOeuvreLocalisationParDefaut = 'Trouve cette oeuvre dans le musée';

  static String messageScanQRCode = "Une fois que tu l'as trouvée, scanne le QR Code _ pour avoir plus d'infos !";

  static String obtenirMessageAutreOeuvre() => messageAutreOeuvre;

  static String obtenirMessageDebutGuidageGrilleOeuvre(final String nomOeuvre) => "Tu cherches l'oeuvre **$nomOeuvre** \nJe peux te proposer des anecdotes sur cette oeuvre ou t'aider à la localiser dans le musée ?";

  static String obtenirMessageDebutGuidageGrilleOeuvreSansAnecdote(final String nomOeuvre) => "Tu cherches l'oeuvre **$nomOeuvre** \nJe peux t'aider à la localiser dans le musée ?";

  static String obtenirMessageGuidageGrilleOeuvreInformations() =>
      messageGuidageGrilleOeuvreInformations;

  static String obtenirMessageGuidageGrilleOeuvreLocalisation() =>
      messageGuidageGrilleOeuvreLocalisation;

  static String obtenirMessageGuidageGrilleOeuvreLocalisationParDefaut() =>
      messageGuidageGrilleOeuvreLocalisationParDefaut;

  static String obtenirMessageScanQRCode() =>
      messageScanQRCode;
}
