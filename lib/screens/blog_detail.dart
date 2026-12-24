import 'package:google_fonts/google_fonts.dart';
import 'package:html/parser.dart';
import 'package:material_ui/material_ui.dart';

class BlogDetailScreen extends StatelessWidget {
  final Map<String, dynamic> post;

  String filterContent(String htmlString) {
    final document = parse(htmlString);
    final buffer = StringBuffer();

    document.body?.children.forEach((element) {
      if ([
        'p',
        'h1',
        'h2',
        'h3',
        'h4',
        'h5',
        'h6',
      ].contains(element.localName)) {
        buffer.writeln(element.text.trim()); // Elimina espacios innecesarios
      }
    });

    return buffer.toString();
  }

  String removeHtmlTags(String htmlString) {
    final document = parse(htmlString);
    return document.body?.text ?? "";
  }

  String cleanHtml(String htmlString) {
    return htmlString
        .replaceAll(
          RegExp(r'<style[^>]*>.*?</style>'),
          '',
        ) // Quita estilos internos
        .replaceAll(RegExp(r'class="[^"]*"'), '') // Quita clases CSS
        .replaceAll(
          RegExp(r'<[^>]*>|&[^;]+;'),
          '',
        ); // Quita etiquetas HTML y caracteres especiales
  }

  const BlogDetailScreen({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 245, 216, 41),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 245, 216, 41),
        surfaceTintColor: Colors.transparent,
        title: Text(post['title']['rendered']),
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          color: Color.fromARGB(255, 255, 255, 255),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 6),
              // Mostrar imagen destacada
              if (post['_embedded']?['wp:featuredmedia'] != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    post['_embedded']['wp:featuredmedia'][0]['source_url'],
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                  ),
                ),
              SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.all(6),
                child: Text(
                  post['title']['rendered'],
                  style: GoogleFonts.quicksand(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              // Mostrar contenido completo con HTML renderizado

              Text(
                htmlToPlainText(filterContent(post['excerpt']['rendered'])),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String htmlToPlainText(String htmlString) {
  final document = parse(htmlString);
  return (document.documentElement?.text ?? '').trim();
}
