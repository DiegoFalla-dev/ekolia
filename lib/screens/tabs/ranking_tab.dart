import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ekolia/l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';

class RankingTab extends ConsumerWidget {
  const RankingTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final authState = ref.watch(authProvider);
    final currentName = authState.user?.firstName.isNotEmpty == true
        ? authState.user!.firstName
        : (authState.user?.email ?? 'Invitado');

    // Mock data for now — later wire to Firestore
    final entries = [
      {'name': 'Diego Falla', 'score': 0},
      {'name': 'Elmer Falla', 'score': 0},
      {'name': 'Usuario 3', 'score': 0},
      {'name': 'Usuario 4', 'score': 0},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s?.ranking ?? 'Ranking Global',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            'Descubre quiénes están liderando la revolución ecológica',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
          ),
          const SizedBox(height: 16),

          // Podium / top cards
          Row(
            children: [
              Expanded(
                child: _smallPodiumCard(context, entries.length > 1 ? entries[1] : null, 2, currentName),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: _largePodiumCard(context, entries.isNotEmpty ? entries[0] : null, 1, currentName),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Table of rankings
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Row(
                  children: const [
                    Expanded(flex: 1, child: SizedBox()),
                    Expanded(flex: 8, child: Text('Usuario', style: TextStyle(fontWeight: FontWeight.w700))),
                    Expanded(flex: 3, child: Text('Nivel', style: TextStyle(fontWeight: FontWeight.w700))),
                  ],
                ),
                const SizedBox(height: 12),
                ...List.generate(entries.length, (i) {
                  final e = entries[i];
                  final isCurrent = (e['name'] as String) == currentName;
                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(flex: 1, child: Text('${i + 1}')),
                          Expanded(
                            flex: 8,
                            child: Row(
                              children: [
                                CircleAvatar(child: Text(_initials(e['name'] as String))),
                                const SizedBox(width: 8),
                                Text(e['name'] as String),
                                if (isCurrent)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 8.0),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.blue[100],
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text('Tú', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Expanded(flex: 3, child: Text('${e['score']} puntos')),
                        ],
                      ),
                      const Divider(height: 18),
                    ],
                  );
                })
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.split(' ');
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }

  Widget _smallPodiumCard(BuildContext context, Map<String, Object?>? data, int pos, String currentName) {
    if (data == null) return const SizedBox.shrink();
    final name = data['name'] as String;
    final score = data['score'] as int;
    final isCurrent = name == currentName;
    final borderColor = isCurrent ? const Color.fromRGBO(56, 142, 60, 0.18) : const Color.fromRGBO(56, 142, 60, 0.05);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Icon(Icons.emoji_events, color: Colors.grey[700]),
          const SizedBox(height: 8),
          CircleAvatar(child: Text(_initials(name))),
          const SizedBox(height: 8),
          Text(name, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text('$score puntos', style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _largePodiumCard(BuildContext context, Map<String, Object?>? data, int pos, String currentName) {
    if (data == null) return const SizedBox.shrink();
    final name = data['name'] as String;
    final score = data['score'] as int;
    final isCurrent = name == currentName;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 249, 230, 1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color.fromRGBO(255, 203, 64, 0.6)),
      ),
      child: Column(
        children: [
          Icon(Icons.emoji_events, color: Colors.amber[700], size: 30),
          const SizedBox(height: 8),
          CircleAvatar(radius: 28, child: Text(_initials(name))),
          const SizedBox(height: 8),
          Text(name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          if (isCurrent) const SizedBox(height: 6),
          if (isCurrent)
            Container(
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.blue[100], borderRadius: BorderRadius.circular(6)),
              child: const Text('Tú', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          const SizedBox(height: 6),
          Text('$score puntos', style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.orange)),
        ],
      ),
    );
  }
}
