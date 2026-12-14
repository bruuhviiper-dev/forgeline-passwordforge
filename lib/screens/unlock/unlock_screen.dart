import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:uuid/uuid.dart';
import '../../core/billing/purchase_service.dart';
import '../../core/common/app_state.dart';
import '../../data/models/password_job.dart';
import '../../data/providers/job_provider.dart';

class UnlockScreen extends StatefulWidget {
  const UnlockScreen({super.key});

  @override
  State<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends State<UnlockScreen> {
  PlatformFile? _file;
  final _pwController = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _pwController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );
    if (res != null) setState(() => _file = res.files.first);
  }

  Future<void> _unlock() async {
    final appState = context.read<AppState>();
    final isPro    = context.read<PurchaseService>().isPro;

    if (!isPro && !appState.canOperate) {
      context.push('/paywall');
      return;
    }

    final pw = _pwController.text.trim();
    if (_file == null || pw.isEmpty) return;

    setState(() => _loading = true);

    try {
      final bytes = _file!.bytes!;
      final doc   = PdfDocument(inputBytes: bytes, password: pw);

      doc.security.userPassword  = '';
      doc.security.ownerPassword = '';

      final outBytes = await doc.save();
      doc.dispose();

      final dir     = await getApplicationDocumentsDirectory();
      final outName = 'unlocked_${_file!.name}';
      final outPath = p.join(dir.path, outName);
      await File(outPath).writeAsBytes(outBytes);

      final job = PasswordJob(
        id:         const Uuid().v4(),
        type:       JobType.unlock,
        fileName:   _file!.name,
        outputPath: outPath,
        createdAt:  DateTime.now(),
      );
      if (!mounted) return;
      await context.read<JobProvider>().addJob(job);
      await appState.incrementOperations();
      if (!mounted) return;
      context.pushReplacement('/result', extra: job);
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not unlock: check your password ($e)')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Unlock PDF')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              onTap: _pickFile,
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                  border: Border.all(
                      color: _file != null ? cs.primary : cs.outlineVariant,
                      width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _file == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.upload, color: cs.outlineVariant),
                          const SizedBox(height: 8),
                          Text('Tap to select a protected PDF',
                              style: TextStyle(color: cs.secondary)),
                        ],
                      )
                    : Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(LucideIcons.fileText, color: cs.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(_file!.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w500)),
                            ),
                            IconButton(
                              icon: const Icon(LucideIcons.x, size: 18),
                              onPressed: () => setState(() => _file = null),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _pwController,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'PDF Password',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(LucideIcons.keyRound),
                suffixIcon: IconButton(
                  icon: Icon(_obscure ? LucideIcons.eye : LucideIcons.eyeOff),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: (_file == null || _pwController.text.isEmpty || _loading)
                  ? null
                  : _unlock,
              icon: _loading
                  ? const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(LucideIcons.lockOpen),
              label: Text(_loading ? 'Unlocking…' : 'Unlock PDF'),
            ),
          ],
        ),
      ),
    );
  }
}
