import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/challenge.dart';
import '../../screens/tabs/challenges_tab.dart';
import '../../providers/auth_provider.dart';
import '../../providers/local_storage_provider.dart';

class ChallengeDetail extends ConsumerWidget {
  final Challenge challenge;
  const ChallengeDetail({super.key, required this.challenge});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // theme reference available if needed
    return Scaffold(
      appBar: AppBar(title: const Text('Volver a retos')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(challenge.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(challenge.description),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(child: _infoBox('Puntos', '${challenge.points}')),
                const SizedBox(width: 8),
                Expanded(child: _infoBox('Duración', challenge.frequency)),
                const SizedBox(width: 8),
                Expanded(child: _infoBox('Tipo', challenge.frequency)),
              ],
            ),
            const SizedBox(height: 18),

            Text('Pasos para completar', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(8)),
              child: Column(
                children: const [
                  ListTile(leading: Icon(Icons.check_circle, color: Colors.green), title: Text('Planifica tus rutas en bicicleta')),
                  ListTile(leading: Icon(Icons.check_circle, color: Colors.green), title: Text('Usa la bici para ir al trabajo o hacer recados')),
                  ListTile(leading: Icon(Icons.check_circle, color: Colors.green), title: Text('Registra cada viaje en la app')),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Card(
              color: Colors.lightBlue[50],
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: const [Icon(Icons.verified, color: Colors.blue), SizedBox(width: 8), Expanded(child: Text('Logro a desbloquear: Chef Consciente'))]),
              ),
            ),
            const SizedBox(height: 18),

            Row(children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700]),
                  onPressed: () async {
                    // enroll
                    final auth = ref.read(authProvider);
                    final user = auth.user;
                    if (user == null || user.isGuest) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Debes registrarte para inscribirte en retos')));
                      return;
                    }
                    // Guardado local y cola de sincronización diferida
                    final local = ref.read(localStorageServiceProvider);
                    // ignore: avoid_print
                    print('ChallengeDetail.enroll (local): uid=${user.id} challengeId=${challenge.id}');
                    await local.saveChallengeEnroll(user.id, challenge.id, {
                      'title': challenge.title,
                      'points': challenge.points,
                      'frequency': challenge.frequency,
                      'status': 'enrolled',
                    });
                    await local.incrementPendingPoints(user.id, challenge.points);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Inscrito en el reto (local). Se sincronizará al salir.')));
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChallengesTab(initialFilter: 3)));
                  },
                  child: const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Inscribirme en este reto')),
                ),
              ),
            ]),
            const SizedBox(height: 8),
            Center(child: TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cerrar'))),
          ],
        ),
      ),
    );
  }

  Widget _infoBox(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.green[50]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: Colors.grey)), const SizedBox(height: 6), Text(value, style: const TextStyle(fontWeight: FontWeight.bold))]),
    );
  }
}
