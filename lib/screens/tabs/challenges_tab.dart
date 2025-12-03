import 'package:flutter/material.dart';
import '../../models/challenge.dart';
import '../challenges/challenge_detail.dart';
import 'package:ekolia/l10n/app_localizations.dart';

class ChallengesTab extends StatefulWidget {
  final int initialFilter;
  const ChallengesTab({super.key, this.initialFilter = 0});

  @override
  State<ChallengesTab> createState() => _ChallengesTabState();
}

class _ChallengesTabState extends State<ChallengesTab> {
  late int _selectedFilter;

  final List<_Challenge> _challenges = [
    _Challenge(
      id: 'duchas_cortas',
      title: 'Duchas cortas y eficientes',
      description:
          'Limita tus duchas a 5 minutos o menos para ahorrar agua y energía. ¡Cada gota cuenta!',
      frequency: 'Diario',
      tags: ['Disponible', 'Diario'],
      points: 50,
    ),
    _Challenge(
      id: 'desconexion_nocturna',
      title: 'Desconexión Digital Nocturna',
      description:
          'Evita el uso de pantallas al menos una hora antes de dormir durante 7 días. ¡Mejora tu sueño!',
      frequency: 'Semanal',
      tags: ['Disponible', 'Semanal'],
      points: 100,
    ),
    _Challenge(
      id: 'plato_sostenible',
      title: 'Un Plato Sostenible al Día',
      description:
          'Prepara o elige una comida principal completamente vegetariana o vegana. ¡Contribuye al planeta!',
      frequency: 'Diario',
      tags: ['Disponible', 'Diario'],
      points: 75,
      isMine: true,
    ),
  ];

  @override
  void initState(){
    super.initState();
    _selectedFilter = widget.initialFilter;
  }

  List<_Challenge> get _filtered {
    if (_selectedFilter == 0) return _challenges;
    final key = _selectedFilter == 1 ? 'Semanal' : _selectedFilter == 2 ? 'Diario' : null;
    if (key == null) return _challenges.where((c) => c.isMine).toList();
    return _challenges.where((c) => c.frequency == key).toList();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
                  BoxShadow(
                    color: const Color.fromRGBO(0, 0, 0, 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s?.challenges ?? 'Retos Ecológicos',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Participa en retos sostenibles y gana puntos mientras cuidas el planeta',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
              ),
              const SizedBox(height: 12),
              _buildFilterRow(context),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ..._filtered.map((c) => _buildChallengeCard(context, c)).expand((w) => [w, const SizedBox(height: 12)]),
      ],
    );
  }

  Widget _buildFilterRow(BuildContext context) {
    final labels = ['Todos', 'Semanales', 'Diarios', 'Mis retos'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(labels.length, (i) {
        final selected = _selectedFilter == i;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
            child: GestureDetector(
              onTap: () => setState(() => _selectedFilter = i),
              child: Container(
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  labels[i],
                  style: TextStyle(
                    color: selected ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildChallengeCard(BuildContext context, _Challenge c) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color.fromRGBO(56, 142, 60, 0.06)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color.fromRGBO(56, 142, 60, 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.eco, color: Colors.green, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        c.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.green[700],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '+${c.points} puntos',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  c.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final tag in c.tags)
                      Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color.fromRGBO(158, 158, 158, 0.18)),
                          ),
                          child: Text(
                            tag,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChallengeDetail(challenge: c)));
                      },
                      child: const Text('Ver detalles'),
                    ),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Local convenience wrapper used by the tab to track a "mine" flag
class _Challenge extends Challenge {
  final bool isMine;
  _Challenge({required super.id, required super.title, required super.description, required super.frequency, super.tags, required super.points, this.isMine = false});
}
