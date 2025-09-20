// lib/screens/main_screen.dart

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:code_civic_app/screens/custom_drawer.dart';
import 'package:code_civic_app/screens/livre_list_screen.dart';
import 'package:code_civic_app/screens/tous_les_articles_screen.dart';
import 'package:code_civic_app/screens/tous_les_titres_screen.dart';
import 'package:code_civic_app/services/db_service.dart';

class MainScreen extends StatefulWidget {
  final Database db;
  final VoidCallback toggleTheme;
  final ValueChanged<double> changeFontSize;
  final double fontSize;

  const MainScreen({
    super.key,
    required this.db,
    required this.toggleTheme,
    required this.changeFontSize,
    required this.fontSize,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _currentTitle = 'Code civil des Béninois';
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearchScreen = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch(String query) async {
    if (query.isEmpty) {
      setState(() {
        _isSearchScreen = false;
        _searchResults = [];
      });
      return;
    }

    final results = await DbService.searchArticles(query);
    setState(() {
      _searchResults = results;
      _isSearchScreen = true;
      _currentTitle = 'Résultats de la recherche';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: _buildAppBar(context),
      drawer: CustomDrawer(
        onGeneralTap: () {
          Navigator.pop(context);
          setState(() {
            _currentTitle = 'Code civil des Béninois';
            _isSearchScreen = false;
            _searchResults = [];
          });
        },
        onFavorisTap: () {
          Navigator.pop(context);
          setState(() {
            _currentTitle = 'Favoris';
            _isSearchScreen = false;
            _searchResults = [];
          });
        },
        onTousLesTitresTap: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TousLesTitresScreen(db: widget.db),
            ),
          );
        },
        onTousLesArticlesTap: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TousLesArticlesScreen(db: widget.db),
            ),
          );
        },
        onModificationsTap: () {
          Navigator.pop(context);
          setState(() {
            _currentTitle = 'Les modifications';
            _isSearchScreen = false;
            _searchResults = [];
          });
        },
        onAProposTap: () {
          Navigator.pop(context);
          setState(() {
            _currentTitle = 'À propos du';
            _isSearchScreen = false;
            _searchResults = [];
          });
        },
      ),
      body: _isSearchScreen
          ? _buildSearchResults()
          : LivreListScreen(db: widget.db),
    );
  }

  Widget _buildSearchResults() {
    if (_searchResults.isEmpty) {
      return const Center(child: Text('Aucun résultat trouvé.'));
    }
    return ListView.builder(
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final article = _searchResults[index];
        final String text = article['texte'] ?? "";
        final String query = _searchController.text;

        final List<TextSpan> spans = _buildHighlightedText(text, query);

        return Card(
          color: Theme.of(context).cardColor,
          elevation: 0,
          margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
          child: ListTile(
            title: Text(
              "${article['numero'] ?? ''} :",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: widget.fontSize,
              ),
            ),
            subtitle: RichText(
              textAlign: TextAlign.justify,
              text: TextSpan(
                style: TextStyle(
                  fontSize: widget.fontSize,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
                children: spans,
              ),
            ),
            onTap: () {
              // Optionnel : naviguer vers l'article complet si désiré
            },
          ),
        );
      },
    );
  }

  List<TextSpan> _buildHighlightedText(String text, String query) {
    if (query.isEmpty) {
      return [TextSpan(text: text)];
    }

    final List<TextSpan> spans = [];
    final lowerCaseText = text.toLowerCase();
    final lowerCaseQuery = query.toLowerCase();

    int start = 0;
    int index = lowerCaseText.indexOf(lowerCaseQuery, start);

    while (index != -1) {
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }
      spans.add(
        TextSpan(
          text: text.substring(index, index + query.length),
          style: const TextStyle(
            backgroundColor: Colors.yellow,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      start = index + query.length;
      index = lowerCaseText.indexOf(lowerCaseQuery, start);
    }

    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start)));
    }

    return spans;
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: _isSearching
          ? TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Rechercher...',
                border: InputBorder.none,
              ),
              onSubmitted: (query) {
                _performSearch(query);
                setState(() {
                  _isSearching = false;
                });
              },
            )
          : Text(_currentTitle),
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () {
            setState(() {
              _isSearching = !_isSearching;
            });
            if (!_isSearching) {
              _performSearch(_searchController.text);
            }
          },
        ),
        PopupMenuButton<double>(
          icon: const Icon(Icons.text_fields),
          onSelected: (double size) {
            widget.changeFontSize(size);
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<double>>[
            const PopupMenuItem<double>(value: -2.0, child: Text('Petit')),
            const PopupMenuItem<double>(value: 0.0, child: Text('Normal')),
            const PopupMenuItem<double>(value: 2.0, child: Text('Grand')),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.invert_colors),
          onPressed: widget.toggleTheme,
        ),
      ],
    );
  }
}
