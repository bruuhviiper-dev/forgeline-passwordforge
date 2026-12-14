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

class ProtectScreen extends StatefulWidget {
  const ProtectScreen({super.key});

  @override
  State<ProtectScreen> createState() => _ProtectScreenState();
}

class _ProtectScreenState extends State<ProtectScreen> {
  PlatformFile? _file;
  final _pwController  = TextEditingController();
  final _pw2Controller = TextEditingController();
  bool _obscure1 = true;
  bool _obscure2 = true;
  bool _loading  = false;

  @override
  void dispose() {
    _pwController.dispose();
    _pw2Controller.dispose();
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

  Future<void> _protect() async {
    final appState = context.read<AppState>();
    final isPro    = context.read<PurchaseService>().isPro;

    if (!isPro && !appState.canOperate) {
      context.push('/paywall');
      return;
    }

    final pw = _pwController.text.trim();
    if (_file == null || pw.isEmpty) return;
    if (pw != _pw2Controller.text.trim()) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Passwords do not match')));
      return;
    }

    setState(() => _loading = true);

    try {
      final bytes = _file!.bytes!;
      final doc   = PdfDocument(inputBytes: bytes);

      doc.security.userPassword  = pw;
      doc.security.ownerPassword = pw;
      doc.security.algorithm     = PdfEncryptionAlgorithm.aesx256Bit;

      final outBytes = await doc.save();
      doc.dispose();

      final dir      = await getApplicationDocumentsDirectory();
      final outName  = 'protected_${_file!.name}';
      final outPath  = p.join(dir.path, outName);
      await File(outPath).writeAsBytes(outBytes);

      final job = PasswordJob(
        id:         const Uuid().v4(),
        type:       JobType.protect,
        fileName:   _file!.name,
        outputPath: outPath,
        createdAt:  DateTime.now(),
      );
      if (!mounted) return;
      await context.read<JobProvider>().addJob(job);
      await appState.incrementOperations();
      if (!mounted) return;
      context.pushReplacement('/result', extra: job);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Protect PDF')),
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
                          Text('Tap to select a PDF',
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
              obscureText: _obscure1,
              decoration: InputDecoration(
                labelText: 'Password',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(LucideIcons.lock),
                suffixIcon: IconButton(
                  icon: Icon(_obscure1 ? LucideIcons.eye : LucideIcons.eyeOff),
                  onPressed: () => setState(() => _obscure1 = !_obscure1),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _pw2Controller,
              obscureText: _obscure2,
              decoration: InputDecoration(
                labelText: 'Confirm password',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(LucideIcons.lockKeyhole),
                suffixIcon: IconButton(
                  icon: Icon(_obscure2 ? LucideIcons.eye : LucideIcons.eyeOff),
                  onPressed: () => setState(() => _obscure2 = !_obscure2),
                ),
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: (_file == null || _pwController.text.isEmpty || _loading)
                  ? null
                  : _protect,
              icon: _loading
                  ? const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(LucideIcons.shieldCheck),
              label: Text(_loading ? 'Protecting…' : 'Protect PDF'),
            ),
          ],
        ),
      ),
    );
  }
}
