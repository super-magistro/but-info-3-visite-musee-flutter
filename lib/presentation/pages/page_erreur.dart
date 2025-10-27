import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/widgets/organismes/menu_bas.dart';

class PageErreur extends StatelessWidget {
  const PageErreur({
    required this.title,
    required this.message,
    required this.indexOngletActif,
    super.key,
  });

  final String title;
  final String message;

  final int indexOngletActif;

  @override
  Widget build(final BuildContext context) => Scaffold(
        body: SafeArea(
          child: Stack(
            children: <Widget>[
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const SizedBox(
                      height: 20,
                    ),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
              MenuBas(
                indexOngletActif: indexOngletActif,
              ),
            ],
          ),
        ),
      );
}
