import 'package:material_ui/material_ui.dart';
import 'package:pechugon/screens/list_categoria.dart';
import 'package:pechugon/widgets/category_widget.dart';

class CategorySlider extends StatelessWidget {
  final Future<List<dynamic>> Function() getCategory; // Función para obtener categorías

  const CategorySlider({super.key, required this.getCategory});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 124,
      child: FutureBuilder<List<dynamic>>(
        future: getCategory(),
        builder: (context, category) {
          if (category.hasData) {
            if (category.data!.isEmpty) {
              return const Center(child: Text("0 Categoria a mostrar"));
            }
            return ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: category.data?.length,
              itemBuilder: (context, i) {
                final cat = category.data![i];
                final catId = cat['id'].toString();
                final catName = (cat['name'] ?? cat['description'] ?? '').toString();

                return SizedBox(
                  width: 82.0,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => ListCategoria(category.data![i]['id'].toString())));
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround, // Distribuye el espacio entre los elementos
                      children: <Widget>[
                        CategoryCard(
                          imagePath: category.data![i]['image']['src'],
                          label: category.data![i]['description'],
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => ListCategoria(catId, nombreCat: catName)));
                          },
                        ),

                        // Puedes añadir más CategoryCard aquí
                      ],
                    ),
                  ),
                );
              },
            );
          } else if (category.hasError) {
            return Center(child: Text(category.error.toString()));
          } else {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }
        },
      ),
    );
  }
}
