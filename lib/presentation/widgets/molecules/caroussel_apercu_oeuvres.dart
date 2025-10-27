import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';

import '../atomes/image_stockage.dart';

class CarousselApercuOeuvres extends StatelessWidget {
  const CarousselApercuOeuvres({
    required this.images,
    Key? key,
  }) : super(key: key);

  final List<String> images;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 50.sp,
          child: ListView.builder(
            key: const Key('LISTE_OEUVRES'),
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.all(AppEspacements.tresPetit),
            itemCount: images.length,
            itemBuilder: (BuildContext context, int index) {
              return Padding(
                padding: EdgeInsets.only(
                  right: 3.w,
                ),
                child: Container(
                  height: 50.sp,
                  width: 50.sp,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    image: DecorationImage(
                      image: ImageStockage(
                        images[index],
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
