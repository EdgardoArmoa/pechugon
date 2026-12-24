import 'package:material_ui/material_ui.dart';

class ProductDetailScreen extends StatelessWidget {
  final dynamic data; // Información del producto

  const ProductDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(data['name']), // Nombre del producto en la barra superior
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Imagen del producto
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  data['images']?.isNotEmpty == true
                      ? data['images'][0]['src']
                      : 'https://via.placeholder.com/300',
                  width: double.infinity,
                  height: 300,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 16),

              // Nombre del producto
              Text(
                data['name'],
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // Precio del producto
              Text(
                "₲${data['price']}",
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Descripción del producto
              Text(
                data['description'] ?? "Sin descripción disponible.",
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 32),

              // Botones interactivos
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      // Lógica para agregar al carrito
                    },
                    child: const Text("Agregar al carrito"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      // Lógica para comprar ahora
                    },
                    child: const Text("Comprar ahora"),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Productos relacionados (puedes agregar un FutureBuilder o API)
              const Text(
                "Productos relacionados",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 150, // Altura fija para el scroll horizontal
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 5, // Reemplaza con productos reales
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: Container(
                        width: 100,
                        height: 150,
                        color: Colors.grey[200], // Imagen de ejemplo
                        child: Center(child: Text("Producto ${index + 1}")),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
