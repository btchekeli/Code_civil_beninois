import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

class ArticleListScreen extends StatelessWidget {
  final Database db;
  final String titre;

  const ArticleListScreen({super.key, required this.db, required this.titre});

  Future<List<Map<String, dynamic>>> getArticles() async {
    return await db.rawQuery(
      'SELECT chapitre, numero, texte FROM articles WHERE titre = ? ORDER BY id',
      [titre],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titre),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.text_fields), onPressed: () {}),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: getArticles(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final articles = snapshot.data!;
          return ListView.separated(
            itemCount: articles.length,
            itemBuilder: (context, index) {
              final article = articles[index];
              return Card(
                color: Theme.of(context).cardColor,
                elevation: 0,
                margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                child: ListTile(
                  title: Text(
                    "${article['numero']} :",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    article['texte'] ?? "",
                    textAlign: TextAlign.justify,
                  ),
                ),
              );
            },
            separatorBuilder: (context, index) => const Divider(height: 1),
          );
        },
      ),
    );
  }
}
