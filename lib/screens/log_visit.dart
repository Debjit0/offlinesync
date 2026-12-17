import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

class LogVisit extends StatefulWidget {
  final Future<void> Function(String, String, String, String?) save;
  const LogVisit(this.save, {super.key});
  @override
  State<LogVisit> createState() => _LogVisitState();
}

class _LogVisitState extends State<LogVisit> {
  final form = GlobalKey<FormState>();
  String shop = '', note = '', outcome = '';
  bool saving = false;
  XFile? photo;
  Future<void> choosePhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
      maxWidth: 1600,
    );
    if (picked != null && mounted) setState(() => photo = picked);
  }

  Future<void> submit() async {
    if (saving || !form.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      String? savedPhoto;
      if (photo != null) {
        final directory = await getApplicationDocumentsDirectory();
        final target = path.join(
          directory.path,
          'visit_photos',
          '${DateTime.now().microsecondsSinceEpoch}.jpg',
        );
        await Directory(path.dirname(target)).create(recursive: true);
        await photo!.saveTo(target);
        savedPhoto = target;
      }
      await widget.save(shop.trim(), outcome, note.trim(), savedPhoto);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save on this device. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !saving,
    child: Scaffold(
      appBar: AppBar(title: const Text('Log a visit')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: form,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  TextFormField(
                    enabled: !saving,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Shop name',
                      hintText: "Enter the shop’s name",
                    ),
                    onChanged: (s) => shop = s,
                    validator: (s) => s == null || s.trim().isEmpty
                        ? 'Enter a shop name'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Outcome'),
                    items: [
                      for (final value in [
                        'Order placed',
                        'No order',
                        'Shop closed',
                      ])
                        DropdownMenuItem(value: value, child: Text(value)),
                    ],
                    onChanged: saving ? null : (s) => outcome = s!,
                    validator: (s) => s == null ? 'Choose an outcome' : null,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    enabled: !saving,
                    decoration: const InputDecoration(
                      labelText: 'Note (optional)',
                      alignLabelWithHint: true,
                      hintText: "Anything to remember for next time?",
                    ),
                    maxLines: 3,
                    onChanged: (s) => note = s,
                  ),
                  const SizedBox(height: 18),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: saving ? null : choosePhoto,
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: Text(
                        photo == null ? 'Add shop photo' : 'Retake shop photo',
                      ),
                    ),
                  ),
                  if (photo != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(photo!.path),
                          height: 180,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                    ),
                    onPressed: saving ? null : submit,

                    child: Text(saving ? 'Saving…' : 'Save visit'),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'You can save this visit offline.',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
