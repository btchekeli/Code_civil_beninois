import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

class TousLesArticlesScreen extends StatelessWidget {
  final Database db;
  const TousLesArticlesScreen({super.key, required this.db});

  Future<List<Map<String, dynamic>>> getArticles() async {
    return await db.rawQuery('SELECT numero, texte FROM articles ORDER BY id');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tous les articles')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: getArticles(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final articles = snapshot.data!;
          return ListView.builder(
            itemCount: articles.length,
            itemBuilder: (context, index) {
              final article = articles[index];
              return Card(
                color: Theme.of(context).cardColor,
                elevation: 0,
                margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                child: ListTile(
                  title: Text(
                    "${article['numero'] ?? ''} :",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    article['texte'] ?? "",
                    textAlign: TextAlign.justify,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
