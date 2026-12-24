import 'package:html/parser.dart'; // Added import for HTML parsing
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pechugon/screens/blog_detail.dart';
import 'package:pechugon/services/blog_service.dart';
import 'package:pechugon/widgets/app_bar.dart';
import 'package:pechugon/widgets/app_drawer.dart';

class BlogScreen extends StatefulWidget {
  const BlogScreen({super.key});

  @override
  BlogScreenState createState() => BlogScreenState();
}

class BlogScreenState extends State<BlogScreen> {
  //  FORMATEAR FECHA

  String formatDate(String dateString) {
    DateTime date = DateTime.parse(dateString);
    return DateFormat('dd MMM yyyy').format(date);
  }

  // Limpiar texto HTML
  String removeHtmlTags(String htmlString) {
    final document = parse(htmlString);
    return document.body?.text ?? "";
  }

  late Future<List<dynamic>> futurePosts;

  @override
  void initState() {
    super.initState();
    futurePosts = fetchBlogPosts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 245, 216, 41),
      appBar: const NewAppBar(),
      drawer: const NewDrawer(),
      body: Container(
        padding: EdgeInsets.fromLTRB(10, 2, 10, 20),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          color: Color.fromARGB(255, 255, 255, 255),
        ),
        child: FutureBuilder<List<dynamic>>(
          future: futurePosts,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text("Error al cargar noticias"));
            } else {
              return ListView.builder(
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  var post = snapshot.data![index];
                  return ListTile(
                    leading:
                        post['_embedded']?['wp:featuredmedia'] != null
                            ? ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(
                                post['_embedded']['wp:featuredmedia'][0]['source_url'],
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                            )
                            : Icon(Icons.image),
                    title: Text(
                      post['title']['rendered'],
                      style: TextStyle(
                        overflow: TextOverflow.ellipsis,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          removeHtmlTags(post['excerpt']['rendered']),
                          style: TextStyle(
                            overflow: TextOverflow.ellipsis,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          formatDate(post['date']),
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BlogDetailScreen(post: post),
                        ),
                      );
                    },
                  );
                },
              );
            }
          },
        ),
      ),
    );
  }
}
