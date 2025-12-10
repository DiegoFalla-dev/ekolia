import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/activities_provider.dart';
import '../../models/activity.dart';
import 'package:ekolia/l10n/app_localizations.dart';

class DashboardTab extends ConsumerWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authProvider);
    final user = state.user;
    final activitiesState = ref.watch(activitiesProvider);
    final s = AppLocalizations.of(context);

    final displayName = user == null
        ? (s?.appTitle ?? 'Ekolia')
        : user.displayName();

    // Calculate metrics
    final totalCO2 = activitiesState.totalCO2;
    final monthlyTotal = activitiesState.monthlyTotal;
    final dailyAvg = activitiesState.dailyAverage;
    final categoryCO2 = activitiesState.categoryCO2;
    
    // Mock reduction percentage (could be calculated from historical data)
    final reductionPercent = totalCO2 > 0 ? 10.0 : 0.0;

    if (activitiesState.isLoading && activitiesState.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(activitiesProvider.notifier).refresh(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting banner
            Card(
              color: Colors.green[50],
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.green[200],
                      child: Text(
                        displayName.isNotEmpty ? displayName.substring(0, 1) : 'U',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s?.helloUser(displayName) ?? '¡Hola $displayName!',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[900],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            totalCO2 > 0 
                              ? 'Tu huella de carbono bajó un ${reductionPercent.toStringAsFixed(0)}% esta semana.'
                              : 'Comienza a registrar tus actividades para ver tu impacto.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[700],
                            ),
                          ),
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
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                              Text(
                                'Huella de Carbono Total',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: SizedBox(
                              width: 160,
                              height: 160,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  _DonutChart(
                                    data: categoryCO2,
                                    total: totalCO2,
                                    size: const Size.square(160),
                                  ),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        totalCO2.toStringAsFixed(2),
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(context).textTheme.bodyLarge?.color,
                                        ),
                                      ),
                                      Text(
                                        'kg CO₂',
                                        style: TextStyle(
                                          color: Theme.of(context).textTheme.bodyMedium?.color,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Alimentación: ${categoryCO2['Alimentación']?.toStringAsFixed(1) ?? '0.0'}',
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodyMedium?.color,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Energía: ${categoryCO2['Energía']?.toStringAsFixed(1) ?? '0.0'}',
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodyMedium?.color,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Reciclaje: ${categoryCO2['Reciclaje']?.toStringAsFixed(1) ?? '0.0'}',
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodyMedium?.color,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Transporte: ${categoryCO2['Transporte']?.toStringAsFixed(1) ?? '0.0'}',
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodyMedium?.color,
                              fontSize: 13,
                            ),
                          ),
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
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.category, color: Colors.green),
                        const SizedBox(width: 8),
                        Text(
                          'Categorías de Impacto',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildCategoryBar(context, 'Alimentación', categoryCO2['Alimentación'] ?? 0.0, totalCO2),
                    const SizedBox(height: 8),
                    _buildCategoryBar(context, 'Energía', categoryCO2['Energía'] ?? 0.0, totalCO2),
                    const SizedBox(height: 8),
                    _buildCategoryBar(context, 'Reciclaje', categoryCO2['Reciclaje'] ?? 0.0, totalCO2),
                    const SizedBox(height: 8),
                    _buildCategoryBar(context, 'Transporte', categoryCO2['Transporte'] ?? 0.0, totalCO2),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Eco tip
            Card(
              color: Colors.green[50],
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb, color: Colors.green),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Consejo Ecológico del Día: Recicla y reduce el uso de plásticos',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[900],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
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
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Icon(Icons.cloud, color: Colors.green, size: 28),
                          const SizedBox(height: 8),
                          Text(
                            'Emisiones totales este mes',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${monthlyTotal.toStringAsFixed(2)} kg',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Icon(Icons.arrow_downward, color: Colors.green, size: 28),
                          const SizedBox(height: 8),
                          Text(
                            'Reducción vs mes anterior',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '-${reductionPercent.toStringAsFixed(1)}%',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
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
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Icon(Icons.calendar_today, color: Colors.green, size: 28),
                    const SizedBox(height: 8),
                    Text(
                      'Promedio diario de huella',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${dailyAvg.toStringAsFixed(2)} kg',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // CTA
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                ),
                onPressed: () => _showRegisterActivityDialog(context, ref),
                icon: const Icon(Icons.add_circle_outline, size: 24),
                label: const Text(
                  'Registrar nueva actividad',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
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
              onPressed: () async {
                if (formKey.currentState?.validate() ?? false) {
                  final parsed = double.tryParse(co2Ctrl.text.replaceAll(',', '.')) ?? 0.0;
                  final activity = Activity(category: selected, description: descCtrl.text.trim(), co2: parsed);
                  await ref.read(activitiesProvider.notifier).add(activity);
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

  Widget _buildCategoryBar(BuildContext context, String label, double value, double total) {
    final progress = total > 0 ? (value / total).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
            Text(
              '${value.toStringAsFixed(1)} kg',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey[300],
          valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  // Donut chart with stroke-only slices to show category percentages
  // relative to the total CO2.
  static const Map<String, Color> _categoryColors = {
    'Alimentación': Colors.green,
    'Energía': Colors.orange,
    'Reciclaje': Colors.blue,
    'Transporte': Colors.purple,
  };
}

class _DonutChart extends StatelessWidget {
  final Map<String, double> data;
  final double total;
  final Size size;

  const _DonutChart({required this.data, required this.total, required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: size,
      painter: _DonutPainter(data: data, total: total),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final Map<String, double> data;
  final double total;

  _DonutPainter({required this.data, required this.total});

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = 12.0;
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = (math.min(size.width, size.height) / 2) - strokeWidth;

    final basePaint = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    // Draw base ring
    canvas.drawCircle(center, radius, basePaint);

    if (total <= 0) return;

    final categoriesOrder = const ['Alimentación', 'Energía', 'Reciclaje', 'Transporte'];
    final paints = categoriesOrder.map((c) {
      return Paint()
        ..color = DashboardTab._categoryColors[c] ?? Colors.green
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
    }).toList();

    double startAngle = -math.pi / 2; // start at top
    for (var i = 0; i < categoriesOrder.length; i++) {
      final category = categoriesOrder[i];
      final value = data[category] ?? 0.0;
      if (value <= 0) continue;

      final sweepAngle = (value / total) * 2 * math.pi;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paints[i],
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
