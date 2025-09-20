import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:code_civic_app/screens/article_list_screen.dart'; // Assurez-vous d'avoir le bon chemin

class TitreListScreen extends StatelessWidget {
  final Database db;
  final String livre;

  const TitreListScreen({super.key, required this.db, required this.livre});

  Future<List<Map<String, dynamic>>> getTitresAvecArticles() async {
    return await db.rawQuery(
      '''
      SELECT titre, MIN(REPLACE(REPLACE(REPLACE(numero, '-', ''), ' ', ''), '.', '')) AS min_numero, MAX(REPLACE(REPLACE(REPLACE(numero, '-', ''), ' ', ''), '.', '')) AS max_numero
      FROM articles
      WHERE livre = ?
      GROUP BY titre
      ORDER BY min_numero
    ''',
      [livre],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(livre),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.text_fields), onPressed: () {}),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: getTitresAvecArticles(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final titres = snapshot.data!;
          return ListView.separated(
            itemCount: titres.length,
            itemBuilder: (context, index) {
              final titre = titres[index];
              final titreName = titre['titre'] as String;
              final minNumero =
                  int.tryParse(titre['min_numero']?.toString() ?? '0') ?? 0;
              final maxNumero =
                  int.tryParse(titre['max_numero']?.toString() ?? '0') ?? 0;
              final articlesRange = (minNumero > 0 && maxNumero > 0)
                  ? "Articles $minNumero à $maxNumero"
                  : "Articles non spécifiés";

              return Card(
                color: Theme.of(
                  context,
                ).cardColor, // Utilise la couleur du thème pour le fond
                elevation: 0,
                margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                child: ListTile(
                  title: Text(
                    titreName,
                    style: const TextStyle(
                      fontStyle: FontStyle.italic,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    articlesRange,
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    color: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.color, // Utilise la couleur du texte du thème
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ArticleListScreen(db: db, titre: titreName),
                      ),
                    );
                  },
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
