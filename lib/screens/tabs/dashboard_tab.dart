import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/activities_provider.dart';
import 'package:ekolia/l10n/app_localizations.dart';

class DashboardTab extends ConsumerWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authProvider);
    final user = state.user;
    final activities = ref.watch(activitiesProvider);
    final s = AppLocalizations.of(context);

    final displayName = user == null
        ? (s?.appTitle ?? 'Ekolia')
        : (user.isGuest ? (s?.guest ?? 'Invitado') : (user.firstName.isNotEmpty ? user.firstName : user.email));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting banner
          Card(
            color: Colors.green[50],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.green[200],
                    child: Text(displayName.isNotEmpty ? displayName.substring(0, 1) : 'U'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s?.helloUser(displayName) ?? '¡Hola $displayName!',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text('Tu huella de carbono bajó un 10% esta semana.',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const Icon(Icons.emoji_events, color: Colors.green),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Total carbon card
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.eco, color: Colors.green),
                            const SizedBox(width: 8),
                            Text('Huella de Carbono Total', style: Theme.of(context).textTheme.titleSmall),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: Column(
                            children: [
                              Text(activities.totalCO2.toStringAsFixed(2), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                              const Text('kg CO₂'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Alimentación'),
                        SizedBox(height: 8),
                        Text('Energía'),
                        SizedBox(height: 8),
                        Text('Reciclaje'),
                        SizedBox(height: 8),
                        Text('Transporte'),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Impact categories list
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.category, color: Colors.green),
                      const SizedBox(width: 8),
                      Text('Categorías de Impacto', style: Theme.of(context).textTheme.titleSmall),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(value: 0.0),
                  const SizedBox(height: 8),
                  const LinearProgressIndicator(value: 0.0),
                  const SizedBox(height: 8),
                  const LinearProgressIndicator(value: 0.0),
                  const SizedBox(height: 8),
                  const LinearProgressIndicator(value: 0.0),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Eco tip
          Card(
            color: Colors.green[50],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb, color: Colors.green),
                  const SizedBox(width: 12),
                  Expanded(child: Text('Consejo Ecológico del Día: Recicla y reduce el uso de plásticos')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Metrics row
          Row(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: const [
                        Icon(Icons.cloud, color: Colors.green),
                        SizedBox(height: 8),
                        Text('Emisiones totales este mes'),
                        SizedBox(height: 8),
                        Text('0.00 kg', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: const [
                        Icon(Icons.arrow_downward, color: Colors.green),
                        SizedBox(height: 8),
                        Text('Reducción vs mes anterior'),
                        SizedBox(height: 8),
                        Text('-12.00%', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Daily average
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: const [
                  Icon(Icons.calendar_today, color: Colors.green),
                  SizedBox(height: 8),
                  Text('Promedio diario de huella'),
                  SizedBox(height: 8),
                  Text('0.00 kg', style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // CTA
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700]),
              onPressed: () => _showRegisterActivityDialog(context, ref),
              icon: const Icon(Icons.add_circle_outline),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Registrar nueva actividad'),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showRegisterActivityDialog(BuildContext context, WidgetRef ref) {
    final formKey = GlobalKey<FormState>();
    final categories = ['Transporte', 'Energía', 'Reciclaje', 'Alimentación', 'Otro'];
    String selected = categories[0];
    final descCtrl = TextEditingController();
    final co2Ctrl = TextEditingController(text: '0.0');

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.add_circle_outline, color: Colors.green),
              const SizedBox(width: 8),
              const Text('Registrar nueva actividad'),
            ],
          ),
          content: Form(
            key: formKey,
            child: StatefulBuilder(builder: (context, setState) {
              return SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: selected,
                      items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (v) => setState(() => selected = v ?? categories[0]),
                      decoration: const InputDecoration(labelText: 'Tipo de actividad'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Descripción breve', hintText: 'Describe la actividad...'),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Requerido';
                        final words = v.trim().split(RegExp(r"\s+"));
                        if (words.length > 50) return 'Máximo 50 palabras';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: co2Ctrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'CO2 Equivalente (kg)', hintText: '0.0'),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Requerido';
                        final parsed = double.tryParse(v.replaceAll(',', '.'));
                        if (parsed == null) return 'Número inválido';
                        if (parsed < 0 || parsed > 10) return 'Valor entre 0 y 10';
                        return null;
                      },
                    ),
                  ],
                ),
              );
            }),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700]),
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  final parsed = double.tryParse(co2Ctrl.text.replaceAll(',', '.')) ?? 0.0;
                  final activity = Activity(category: selected, description: descCtrl.text.trim(), co2: parsed);
                  ref.read(activitiesProvider.notifier).add(activity);
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Actividad guardada')));
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }
}
