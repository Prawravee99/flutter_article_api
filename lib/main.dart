import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ArticlePage(),
    );
  }
}

class Article {
  final String title;
  final String summary;
  final String url;
  final DateTime? publishedAt;

  Article({
    required this.title,
    required this.summary,
    required this.url,
    required this.publishedAt,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      title: json['title'] ?? '',
      summary: json['summary'] ?? '',
      url: json['url'] ?? '',
      publishedAt: DateTime.tryParse(json['published_at'] ?? ''),
    );
  }
}

class ArticlePage extends StatefulWidget {
  const ArticlePage({super.key});

  @override
  State<ArticlePage> createState() => _ArticlePageState();
}

class _ArticlePageState extends State<ArticlePage> {

  late Future<List<Article>> _future;

  @override
  void initState() {
    super.initState();
    _future = fetchArticles();
  }

  Future<List<Article>> fetchArticles() async {
    final uri = Uri.parse(
        'https://api.spaceflightnewsapi.net/v4/articles/?limit=20');

    final res = await http.get(uri);

    if (res.statusCode != 200) {
      throw Exception("Failed to load articles");
    }

    final data = json.decode(res.body);
    final List results = data['results'];

    return results.map((e) => Article.fromJson(e)).toList();
  }

  String randomImageFromTitle(String title) {
    final seed = title.hashCode.abs().toString();
    return "https://picsum.photos/seed/$seed/800/450";
  }

  Future<void> _refresh() async {
    setState(() {
      _future = fetchArticles();
    });
    await _future;
  }

  String formatDate(DateTime? dt) {
    if (dt == null) return "";
    return "${dt.day}/${dt.month}/${dt.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Random Article News"),
        backgroundColor: Colors.blue,
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Article>>(
          future: _future,
          builder: (context, snapshot) {

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return ListView(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text("Error: ${snapshot.error}"),
                  )
                ],
              );
            }

            final articles = snapshot.data ?? [];

            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: articles.length,
              itemBuilder: (context, index) {
                final article = articles[index];

                return Card(
                  margin: const EdgeInsets.all(12),
                  elevation: 4,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.network(
                        randomImageFromTitle(article.title),
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),

                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          article.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          formatDate(article.publishedAt),
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          article.summary,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
