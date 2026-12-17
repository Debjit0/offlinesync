import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models/visit.dart';

class VisitCard extends StatelessWidget {
  final Visit visit;
  final bool active;
  const VisitCard(this.visit, this.active, {super.key});
  @override
  Widget build(BuildContext context) {
    final status = visit.synced
        ? 'Synced'
        : active
        ? 'Syncing'
        : visit.attempts > 0
        ? 'Retry scheduled'
        : 'Pending';
    final color = visit.synced
        ? const Color(0xff006653)
        : const Color(0xff925000);
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    visit.shop,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(TimeOfDay.fromDateTime(visit.time).format(context)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              visit.outcome,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (visit.note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(visit.note),
              ),
            if (visit.photoPath != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    File(visit.photoPath!),
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Text('Photo unavailable'),
                  ),
                ),
              ),
            const Divider(height: 24),
            Row(
              children: [
                Icon(
                  visit.synced ? Icons.cloud_done_outlined : Icons.sync,
                  size: 18,
                  color: color,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    status,
                    style: TextStyle(color: color, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
