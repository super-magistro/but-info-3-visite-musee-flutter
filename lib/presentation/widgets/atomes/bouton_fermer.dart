import 'package:flutter/material.dart';

class BoutonFermer extends StatelessWidget {
  const BoutonFermer({
    super.key,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () {
          Navigator.of(context).pop();
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(.5),
            shape: BoxShape.circle,
          ),
          child: const Padding(
            padding: EdgeInsets.all(5),
            child: Icon(Icons.close),
          ),
        ),
      );
}
