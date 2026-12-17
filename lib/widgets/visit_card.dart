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
        ? const Color(0xff53695b)
        : const Color(0xff85551c);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text(
                            visit.shop,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          TimeOfDay.fromDateTime(visit.time).format(context),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(visit.outcome),
                    if (visit.note.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          visit.note,
                          style: const TextStyle(
                            color: Color(0xff60645d),
                            height: 1.45,
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          visit.synced
                              ? Icons.done
                              : active
                              ? Icons.sync
                              : Icons.schedule,
                          size: 15,
                          color: color,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            status,
                            style: TextStyle(fontSize: 13, color: color),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (visit.photoPath != null)
                Padding(
                  padding: const EdgeInsets.only(left: 14),
                  child: InkWell(
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (dialog) => Dialog(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Align(
                              alignment: Alignment.centerRight,
                              child: CloseButton(
                                onPressed: () => Navigator.pop(dialog),
                              ),
                            ),
                            Flexible(
                              child: InteractiveViewer(
                                child: Image.file(
                                  File(visit.photoPath!),
                                  errorBuilder: (_, _, _) =>
                                      const Text('Photo unavailable'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(visit.photoPath!),
                        semanticLabel: 'View photo of ${visit.shop}',
                        width: 66,
                        height: 78,
                        cacheWidth: 240,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.broken_image_outlined),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}
