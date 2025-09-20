// lib/screens/tous_les_titres_screen.dart

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:code_civic_app/screens/article_list_screen.dart';

class TousLesTitresScreen extends StatelessWidget {
  final Database db;
  const TousLesTitresScreen({super.key, required this.db});

  Future<List<Map<String, dynamic>>> getContenuParLivreEtTitre() async {
    return await db.rawQuery('''
      SELECT livre, titre, chapitre, section, paragraphe
      FROM articles
      GROUP BY livre, titre, chapitre, section, paragraphe
      ORDER BY livre_id, id
    ''');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tous les titres')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: getContenuParLivreEtTitre(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final contenu = snapshot.data!;

          final Map<String, Map<String, List<Map<String, dynamic>>>>
          livresGroupes = {};

          for (var row in contenu) {
            final livreName = row['livre'] as String? ?? '';
            final titreName = row['titre'] as String? ?? '';

            if (livreName.isNotEmpty && titreName.isNotEmpty) {
              if (!livresGroupes.containsKey(livreName)) {
                livresGroupes[livreName] = {};
              }
              if (!livresGroupes[livreName]!.containsKey(titreName)) {
                livresGroupes[livreName]![titreName] = [];
              }
              livresGroupes[livreName]![titreName]!.add(row);
            }
          }

          final livres = livresGroupes.keys.toList();

          return ListView.builder(
            itemCount: livres.length,
            itemBuilder: (context, index) {
              final livreName = livres[index];
              final titres = livresGroupes[livreName]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    child: Text(
                      livreName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: titres.keys.length,
                    itemBuilder: (context, titreIndex) {
                      final titreName = titres.keys.elementAt(titreIndex);
                      final chapitres = titres[titreName]!;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 4.0,
                            ),
                            child: Text(
                              titreName,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: chapitres.length,
                            itemBuilder: (context, chapterIndex) {
                              final chapitre = chapitres[chapterIndex];
                              String chapitreText = '';
                              if (chapitre['chapitre'] != null &&
                                  chapitre['chapitre'] != '') {
                                chapitreText += '\n${chapitre['chapitre']}';
                              }
                              if (chapitre['section'] != null &&
                                  chapitre['section'] != '') {
                                chapitreText += '\n${chapitre['section']}';
                              }
                              if (chapitre['paragraphe'] != null &&
                                  chapitre['paragraphe'] != '') {
                                chapitreText += '\n${chapitre['paragraphe']}';
                              }

                              return Card(
                                color: Theme.of(context).cardColor,
                                elevation: 0,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 0,
                                  vertical: 0,
                                ),
                                child: ListTile(
                                  title: Text(chapitreText),
                                  trailing: Icon(
                                    Icons.arrow_forward_ios,
                                    color: Theme.of(
                                      context,
                                    ).textTheme.bodyLarge?.color,
                                  ),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ArticleListScreen(
                                          db: db,
                                          titre: titreName,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                  const Divider(height: 1),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
