import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/models/password_job.dart';

class ResultScreen extends StatelessWidget {
  final PasswordJob job;
  const ResultScreen({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    final cs      = Theme.of(context).colorScheme;
    final isProtect = job.type == JobType.protect;

    return Scaffold(
      appBar: AppBar(title: Text(isProtect ? 'PDF Protected' : 'PDF Unlocked')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 32),
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(
                  isProtect ? LucideIcons.shieldCheck : LucideIcons.lockOpen,
                  size: 48,
                  color: cs.primary,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isProtect ? 'Protection applied!' : 'PDF unlocked!',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              job.fileName,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: cs.secondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            FilledButton.icon(
              onPressed: () {
                final file = XFile(job.outputPath);
                Share.shareXFiles([file]);
              },
              icon: const Icon(LucideIcons.share2),
              label: const Text('Share PDF'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.go('/'),
              icon: const Icon(LucideIcons.arrowLeft),
              label: const Text('Back to History'),
            ),
          ],
        ),
      ),
    );
  }
}
