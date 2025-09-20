import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:code_civic_app/screens/titre_list_screen.dart';

class LivreListScreen extends StatelessWidget {
  final Database db;
  const LivreListScreen({super.key, required this.db});

  Future<List<Map<String, dynamic>>> getLivresAvecArticles() async {
    return await db.rawQuery('''
      SELECT livre, MIN(REPLACE(REPLACE(REPLACE(numero, '-', ''), ' ', ''), '.', '')) AS min_numero, MAX(REPLACE(REPLACE(REPLACE(numero, '-', ''), ' ', ''), '.', '')) AS max_numero
      FROM articles
      GROUP BY livre
      ORDER BY min_numero
    ''');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: getLivresAvecArticles(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final livres = snapshot.data!;
        return ListView.separated(
          itemCount: livres.length,
          itemBuilder: (context, index) {
            final livre = livres[index];
            final livreName = livre['livre'] as String;
            final minNumero =
                int.tryParse(livre['min_numero']?.toString() ?? '0') ?? 0;
            final maxNumero =
                int.tryParse(livre['max_numero']?.toString() ?? '0') ?? 0;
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
                  livreName,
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
                      builder: (_) => TitreListScreen(db: db, livre: livreName),
                    ),
                  );
                },
              ),
            );
          },
          separatorBuilder: (context, index) => const Divider(height: 1),
        );
      },
    );
  }
}
