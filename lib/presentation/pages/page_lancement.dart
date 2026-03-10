import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Nécessaire pour SystemChrome
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/domain/repository/media_sync_service.dart';

class PageLancement extends StatefulWidget {
  const PageLancement({super.key});

  @override
  State<PageLancement> createState() => _PageLancementState();
}

class _PageLancementState extends State<PageLancement> {
  @override
  void initState() {
    super.initState();
    // On active le mode plein écran ici, de manière sécurisée
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Image de fond (ajuste le chemin selon ton projet)
          Image.asset(
            'assets/identite_musee/fond-demarrage.jpg',
            fit: BoxFit.cover,
          ),

          // 2. Logo en haut à droite
          Positioned(
            top: 6.h,
            right: 5.w,
            child: Container(
              padding: const EdgeInsets.all(8),
              child: Image.asset(
                'assets/identite_musee/musee-logo.png',
                width: 50.w,
              ),
            ),
          ),

          // 3. Texte central
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Découvrez",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                SizedBox(height: 1.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: Text(
                    "Muséum de La Rochelle",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 8.h,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                onTap: () async {

                  await MediaSyncService.synchroniserImages();
                  getIt<PublicationCubit>().publicationTrouvee();
                  if (context.mounted) {
                    Navigator.pushReplacementNamed(context, '/page_accueil');
                  }
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 1.8.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC50069), // Rose fuchsia
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "C'EST PARTI",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      const Icon(Icons.arrow_forward, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}