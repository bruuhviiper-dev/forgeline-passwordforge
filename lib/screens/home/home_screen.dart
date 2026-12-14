import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../data/models/password_job.dart';
import '../../data/providers/job_provider.dart';
import '../../core/billing/purchase_service.dart';
import '../../core/common/app_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final jobs = context.watch<JobProvider>().jobs;
    final isPro = context.watch<PurchaseService>().isPro;
    final appState = context.watch<AppState>();
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PasswordForge'),
        actions: [
          if (!isPro)
            TextButton.icon(
              onPressed: () => context.push('/paywall'),
              icon: const Icon(LucideIcons.crown, size: 16),
              label: const Text('Pro'),
            ),
        ],
      ),
      body: Column(
        children: [
          if (!isPro)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.zap, color: cs.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${appState.operationsLeft} free operations remaining today',
                      style: TextStyle(color: cs.onPrimaryContainer),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: jobs.isEmpty
                ? _EmptyState(cs: cs)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: jobs.length,
                    itemBuilder: (ctx, i) => _JobTile(job: jobs[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final ColorScheme cs;
  const _EmptyState({required this.cs});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.fileKey, size: 64, color: cs.outlineVariant),
          const SizedBox(height: 16),
          Text('No operations yet',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: cs.secondary)),
          const SizedBox(height: 8),
          Text('Tap "Protect PDF" or the unlock button below',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: cs.outlineVariant)),
        ],
      ),
    );
  }
}

class _JobTile extends StatelessWidget {
  final PasswordJob job;
  const _JobTile({required this.job});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isProtect = job.type == JobType.protect;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isProtect ? cs.primaryContainer : cs.secondaryContainer,
          child: Icon(
            isProtect ? LucideIcons.lock : LucideIcons.lockOpen,
            size: 20,
            color: isProtect ? cs.primary : cs.secondary,
          ),
        ),
        title: Text(job.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(isProtect ? 'Protected' : 'Unlocked',
            style: TextStyle(color: cs.secondary, fontSize: 12)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(LucideIcons.share2, size: 18),
              onPressed: () {},
            ),
            IconButton(
              icon: Icon(LucideIcons.trash2, size: 18, color: cs.error),
              onPressed: () =>
                  context.read<JobProvider>().deleteJob(job.id),
            ),
          ],
        ),
      ),
    );
  }
}
