import 'package:material_ui/material_ui.dart';

import 'arcade_page.dart';
import 'reflex_page.dart';
import 'runner_page.dart';

class MiniGamesPage extends StatelessWidget {
  const MiniGamesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mini-Games')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _GameCard(
            title: 'Toy Dash',
            description: 'Jump over toy obstacles and build your distance score.',
            icon: Icons.directions_run,
            page: const RunnerPage(),
          ),
          _GameCard(
            title: 'Color Catch',
            description: 'Match the requested color before the 20-second timer ends.',
            icon: Icons.palette,
            page: const ArcadePage(),
          ),
          _GameCard(
            title: 'Pip Reflex',
            description: 'Tap each short-lived target as quickly as possible.',
            icon: Icons.touch_app,
            page: const ReflexPage(),
          ),
        ],
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.page,
  });

  final String title;
  final String description;
  final IconData icon;
  final Widget page;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          radius: 26,
          child: Icon(icon),
        ),
        title: Text(title),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => page,
            ),
          );
        },
      ),
    );
  }
}
