import 'package:material_ui/material_ui.dart';
import 'package:pechugon/model/salon_data.dart';
import 'package:pechugon/utils/colors.dart';
import 'package:url_launcher/url_launcher.dart';

class SalonesScreen extends StatelessWidget {
  const SalonesScreen({super.key});

  // Función LLAMADA
  Future<void> llamarTelefono(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    await launchUrl(launchUri);
  }

  // Abrir una Web
  void abrirWeb(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw "No se pudo abrir la página web";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.yellow,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppColors.yellow,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text("Salones de Ventas"),
      ),
      body: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          color: Color.fromARGB(255, 255, 255, 255),
        ),
        child: ListView.builder(
          itemCount: salones.length,
          itemBuilder: (context, index) {
            final salon = salones[index];
            return Card(
              elevation: 0,
              child: ListTile(
                leading: GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return Dialog(
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: InteractiveViewer(
                                  maxScale: 5.0,
                                  child: Image.network(
                                    salon.fotoUrl,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white, // Fondo azul
                                    shape: BoxShape.circle, // Forma circular
                                  ),
                                  child: IconButton(
                                    icon: Icon(
                                      Icons.close,
                                      size: 30,
                                      color: Colors.black,
                                    ),
                                    onPressed:
                                        () => Navigator.of(context).pop(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      salon.fotoUrl,
                      width: 90,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                title: Text(
                  salon.nombre,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(salon.direccion, style: TextStyle(fontSize: 12)),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            margin: const EdgeInsets.fromLTRB(0, 0, 10, 0),
                            width: 40,
                            height: 40,
                            padding: EdgeInsets.all(0),
                            decoration: BoxDecoration(
                              color: AppColors.yellow,
                              borderRadius: BorderRadius.all(
                                Radius.circular(24),
                              ),
                            ),
                            child: IconButton(
                              onPressed: () => llamarTelefono(salon.telefono),
                              icon: Icon(Icons.phone),
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.fromLTRB(0, 0, 10, 0),
                            width: 40,
                            height: 40,
                            padding: EdgeInsets.all(0),
                            decoration: BoxDecoration(
                              color: AppColors.red,
                              borderRadius: BorderRadius.all(
                                Radius.circular(24),
                              ),
                            ),
                            child: IconButton(
                              onPressed:
                                  () => launchUrl(Uri.parse(salon.mapaUrl)),
                              icon: Icon(Icons.place, color: Colors.white),
                            ),
                          ),
                          Container(
                            width: 40,
                            height: 40,
                            padding: EdgeInsets.all(0),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.all(
                                Radius.circular(24),
                              ),
                            ),
                            child: IconButton(
                              onPressed: () => abrirWeb(salon.calificacion),
                              icon: Icon(Icons.check, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
