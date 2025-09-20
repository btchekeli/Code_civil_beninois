import 'package:flutter/material.dart';

class CustomDrawer extends StatelessWidget {
  final VoidCallback onGeneralTap;
  final VoidCallback onFavorisTap;
  final VoidCallback onTousLesTitresTap;
  final VoidCallback onTousLesArticlesTap;
  final VoidCallback onModificationsTap;
  final VoidCallback onAProposTap;

  const CustomDrawer({
    super.key,
    required this.onGeneralTap,
    required this.onFavorisTap,
    required this.onTousLesTitresTap,
    required this.onTousLesArticlesTap,
    required this.onModificationsTap,
    required this.onAProposTap,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          // L'en-tête du Drawer avec l'icône et le titre
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Image.asset(
                    'assets/images/Coat_of_arms_of_Benin.png',
                    height: 80,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Code civil des Béninois',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                Text(
                  'ver. 14 septembre 2002',
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
              ],
            ),
          ),
          // Les options principales du menu
          _buildDrawerTile(context, Icons.home, 'Général', onGeneralTap),
          _buildDrawerTile(context, Icons.star, 'Favoris', onFavorisTap),
          _buildDrawerTile(
            context,
            Icons.list,
            'Tous les titres',
            onTousLesTitresTap,
          ),
          _buildDrawerTile(
            context,
            Icons.format_list_numbered,
            'Tous les articles',
            onTousLesArticlesTap,
          ),
          // Un séparateur pour la section suivante
          Divider(color: Theme.of(context).dividerColor),
          // Les options secondaires
          _buildDrawerTile(
            context,
            Icons.history,
            'Les modifications',
            onModificationsTap,
          ),
          _buildDrawerTile(
            context,
            Icons.info_outline,
            'À propos du',
            onAProposTap,
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerTile(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).textTheme.bodyLarge?.color),
      title: Text(
        title,
        style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
      ),
      onTap: onTap,
    );
  }
}
