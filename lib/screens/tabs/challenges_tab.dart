import 'package:flutter/material.dart';
import '../../models/challenge.dart';
import '../challenges/challenge_detail.dart';
import 'package:ekolia/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/challenges_provider.dart';

class ChallengesTab extends ConsumerStatefulWidget {
  final int initialFilter;
  const ChallengesTab({super.key, this.initialFilter = 0});

  @override
  ConsumerState<ChallengesTab> createState() => _ChallengesTabState();
}

class _ChallengesTabState extends ConsumerState<ChallengesTab> {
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
    _Challenge(
      id: 'transporte_verde',
      title: 'Transporte Verde',
      description:
          'Usa bicicleta, camina o usa transporte público en lugar de coche privado durante toda la semana.',
      frequency: 'Semanal',
      tags: ['Disponible', 'Semanal'],
      points: 120,
    ),
    _Challenge(
      id: 'cero_plastico',
      title: 'Día Cero Plástico',
      description:
          'Evita usar productos de un solo uso de plástico durante todo el día. Lleva tu propia bolsa y botella reutilizable.',
      frequency: 'Diario',
      tags: ['Disponible', 'Diario'],
      points: 60,
    ),
    _Challenge(
      id: 'ahorro_energia',
      title: 'Maestro del Ahorro Energético',
      description:
          'Apaga todos los aparatos electrónicos cuando no los uses y desconecta cargadores. Mantén esto durante 7 días.',
      frequency: 'Semanal',
      tags: ['Disponible', 'Semanal'],
      points: 90,
    ),
    _Challenge(
      id: 'compostaje',
      title: 'Inicia tu Compostaje',
      description:
          'Separa tus residuos orgánicos para compostaje. Si no tienes compostera, investiga cómo iniciar una.',
      frequency: 'Mensual',
      tags: ['Disponible', 'Mensual'],
      points: 200,
    ),
    _Challenge(
      id: 'compra_local',
      title: 'Compra Local',
      description:
          'Adquiere tus alimentos en mercados locales o directamente de productores durante esta semana.',
      frequency: 'Semanal',
      tags: ['Disponible', 'Semanal'],
      points: 80,
    ),
    _Challenge(
      id: 'reparar_antes_desechar',
      title: 'Repara Antes de Desechar',
      description:
          'Identifica un objeto roto en casa y repáralo en lugar de tirarlo. Extiende la vida útil de tus cosas.',
      frequency: 'Mensual',
      tags: ['Disponible', 'Mensual'],
      points: 150,
    ),
    _Challenge(
      id: 'lectura_sostenible',
      title: 'Lectura Sostenible',
      description:
          'Lee un artículo o libro sobre sostenibilidad y medio ambiente. ¡Comparte lo aprendido!',
      frequency: 'Semanal',
      tags: ['Disponible', 'Semanal'],
      points: 70,
    ),
    _Challenge(
      id: 'caminata_naturaleza',
      title: 'Caminata en la Naturaleza',
      description:
          'Sal a caminar por un parque o zona natural durante al menos 30 minutos. Reconecta con la naturaleza.',
      frequency: 'Diario',
      tags: ['Disponible', 'Diario'],
      points: 40,
      isMine: true,
    ),
    _Challenge(
      id: 'reforestacion',
      title: 'Planta un Árbol',
      description:
          'Participa en una actividad de reforestación o planta un árbol en tu comunidad o jardín.',
      frequency: 'Mensual',
      tags: ['Disponible', 'Mensual'],
      points: 250,
    ),
    _Challenge(
      id: 'voluntariado_ambiental',
      title: 'Voluntariado Ambiental',
      description:
          'Dedica un día a participar en una actividad de limpieza de playas, parques o ríos.',
      frequency: 'Mensual',
      tags: ['Disponible', 'Mensual'],
      points: 180,
    ),
    _Challenge(
      id: 'reduccion_carne',
      title: 'Semana Sin Carne',
      description:
          'Elimina la carne de tu dieta durante 7 días consecutivos. Descubre nuevas recetas vegetarianas.',
      frequency: 'Mensual',
      tags: ['Disponible', 'Mensual'],
      points: 220,
    ),
    _Challenge(
      id: 'modo_eco_dispositivos',
      title: 'Modo ECO en Dispositivos',
      description:
          'Activa el modo de ahorro de energía en todos tus dispositivos electrónicos durante todo el mes.',
      frequency: 'Mensual',
      tags: ['Disponible', 'Mensual'],
      points: 130,
    ),
    _Challenge(
      id: 'reutiliza_agua',
      title: 'Reutilización del Agua',
      description:
          'Recolecta agua de lluvia o reutiliza agua de lavar verduras para regar plantas durante la semana.',
      frequency: 'Semanal',
      tags: ['Disponible', 'Semanal'],
      points: 95,
    ),
    _Challenge(
      id: 'productos_eco',
      title: 'Elige Productos Ecológicos',
      description:
          'Compra al menos 3 productos con certificación ecológica o de comercio justo esta semana.',
      frequency: 'Semanal',
      tags: ['Disponible', 'Semanal'],
      points: 85,
    ),
    _Challenge(
      id: 'minimalismo_digital',
      title: 'Minimalismo Digital',
      description:
          'Elimina apps que no usas, desuscríbete de newsletters innecesarios y limpia tu almacenamiento en la nube.',
      frequency: 'Mensual',
      tags: ['Disponible', 'Mensual'],
      points: 110,
      isMine: true,
    ),
    _Challenge(
      id: 'recicla_electronica',
      title: 'Recicla Electrónicos',
      description:
          'Lleva dispositivos electrónicos viejos o rotos a un centro de reciclaje especializado.',
      frequency: 'Mensual',
      tags: ['Disponible', 'Mensual'],
      points: 160,
    ),
    _Challenge(
      id: 'trabajo_remoto',
      title: 'Día de Trabajo Remoto',
      description:
          'Si es posible, trabaja desde casa para reducir emisiones de transporte durante toda la semana.',
      frequency: 'Semanal',
      tags: ['Disponible', 'Semanal'],
      points: 100,
    ),
  ];

  @override
  void initState(){
    super.initState();
    _selectedFilter = widget.initialFilter;
  }

  List<_Challenge> get _filtered {
    if (_selectedFilter == 0) return _challenges;
    final key = _selectedFilter == 1 ? 'Semanal' 
        : _selectedFilter == 2 ? 'Diario' 
        : _selectedFilter == 3 ? 'Mensual'
        : null;
    if (key == null) return _challenges.where((c) => c.isMine).toList();
    return _challenges.where((c) => c.frequency == key).toList();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final challengesState = ref.watch(challengesProvider);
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
        ..._filtered.map((c) => _buildChallengeCard(context, c, challengesState)).expand((w) => [w, const SizedBox(height: 12)]),
      ],
    );
  }

  Widget _buildFilterRow(BuildContext context) {
    final labels = ['Todos', 'Semanales', 'Diarios', 'Mensuales', 'Mis retos'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(labels.length, (i) {
          final selected = _selectedFilter == i;
          return Padding(
            padding: EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _selectedFilter = i),
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 16),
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
          );
        }),
      ),
    );
  }

  Widget _buildChallengeCard(BuildContext context, _Challenge c, ChallengesState state) {
    final progress = state.items.firstWhere(
      (p) => p.challenge.id == c.id,
      orElse: () => ChallengeProgress(challenge: c),
    );
    final status = progress.status;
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
                        color: status == ChallengeStatus.completed
                            ? Colors.grey[700]
                            : (status == ChallengeStatus.enrolled ? Colors.orange[700] : Colors.green[700]),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status == ChallengeStatus.completed
                            ? 'Completado'
                            : status == ChallengeStatus.enrolled
                                ? 'En progreso'
                                : '+${c.points} puntos',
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
                      child: Text(
                        status == ChallengeStatus.completed
                            ? 'Ver' : 'Ver detalles'
                      ),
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
