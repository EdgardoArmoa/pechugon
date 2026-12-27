import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void showPromoBanner(BuildContext context, String imagen) {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      final size = MediaQuery.sizeOf(dialogContext);

      return Dialog(
        child: Stack(
          children: [
            Container(
              width: size.width * 0.8,
              height: size.height * 0.5,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), image: DecorationImage(image: NetworkImage(imagen), fit: BoxFit.cover)),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                width: 33,
                height: 33,
                decoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(26)), color: Color.fromARGB(255, 255, 255, 255)),
                child: IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () async {
                    final navigator = Navigator.of(dialogContext);
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('bannerShown', true);

                    if (!navigator.mounted) return;
                    navigator.pop();
                  },
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
