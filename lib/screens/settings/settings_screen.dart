import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/billing/purchase_service.dart';
import '../../core/common/app_state.dart';
import '../paywall/paywall_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final purchase = context.watch<PurchaseService>();
    final theme    = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
      ),
      body: ListView(
        children: [
          if (!purchase.isPro) ...[
            _SectionHeader('PasswordForge Pro'),
            ListTile(
              leading: Icon(LucideIcons.crown, color: theme.colorScheme.primary),
              title: const Text('Unlock Pro'),
              subtitle: const Text('Unlimited PDF operations — protect & unlock'),
              trailing: const Icon(LucideIcons.chevronRight),
              onTap: () => PaywallScreen.show(context),
            ),
            ListTile(
              leading: Icon(LucideIcons.refreshCw, color: theme.colorScheme.onSurfaceVariant),
              title: const Text('Restore Purchases'),
              onTap: () => _restore(context, purchase),
            ),
            const Divider(),
          ],
          _SectionHeader('Appearance'),
          ListTile(
            leading: const Icon(LucideIcons.sun),
            title: const Text('Theme'),
            trailing: DropdownButton<ThemeMode>(
              value: appState.themeMode,
              underline: const SizedBox(),
              items: const [
                DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                DropdownMenuItem(value: ThemeMode.light,  child: Text('Light')),
                DropdownMenuItem(value: ThemeMode.dark,   child: Text('Dark')),
              ],
              onChanged: (m) => m != null ? appState.setThemeMode(m) : null,
            ),
          ),
          const Divider(),
          _SectionHeader('More from Forgeline'),
          _ForgeApp(icon: LucideIcons.scanLine,  name: 'ScanForge',      desc: 'PDF Scanner & OCR',              package: 'com.forgelinelabs.scanforge'),
          _ForgeApp(icon: LucideIcons.fileText,  name: 'PDFForge',       desc: 'PDF Reader & Editor',            package: 'com.forgelinelabs.pdfforge'),
          _ForgeApp(icon: LucideIcons.penLine,   name: 'SignForge',      desc: 'Document Signing',               package: 'com.forgelinelabs.signforge'),
          _ForgeApp(icon: LucideIcons.layers,    name: 'MergeForge',     desc: 'Merge & Split PDFs',             package: 'com.forgelinelabs.mergeforge'),
          _ForgeApp(icon: LucideIcons.minimize2, name: 'CompressForge',  desc: 'PDF & Image Compressor',         package: 'com.forgelinelabs.compressforge'),
          _ForgeApp(icon: LucideIcons.fileSymlink,name:'ConvertForge',   desc: 'PDF to Image & Text Converter',  package: 'com.forgelinelabs.convertforge'),
          const Divider(),
          _SectionHeader('Support'),
          ListTile(
            leading: const Icon(LucideIcons.star),
            title: const Text('Rate PasswordForge'),
            onTap: () => _rateApp(),
          ),
          ListTile(
            leading: const Icon(LucideIcons.shieldCheck),
            title: const Text('Privacy Policy'),
            onTap: () => _openUrl(context,
                'https://bruuhviiper-dev.github.io/privacidade-passwordforge.html'),
          ),
          ListTile(
            leading: const Icon(LucideIcons.fileText),
            title: const Text('Terms of Service'),
            onTap: () => _openUrl(context,
                'https://bruuhviiper-dev.github.io/termos-passwordforge.html'),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Future<void> _rateApp() async {
    final review = InAppReview.instance;
    if (await review.isAvailable()) {
      await review.requestReview();
    } else {
      await review.openStoreListing(appStoreId: 'com.forgelinelabs.passwordforge');
    }
  }

  Future<void> _openUrl(BuildContext context, String url) async {
    if (!await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the page')),
        );
      }
    }
  }

  Future<void> _restore(BuildContext context, PurchaseService purchase) async {
    try {
      await purchase.restore();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Purchases restored')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nothing to restore')),
        );
      }
    }
  }
}

class _ForgeApp extends StatelessWidget {
  const _ForgeApp({required this.icon, required this.name,
      required this.desc, required this.package});
  final IconData icon;
  final String name, desc, package;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(name),
      subtitle: Text(desc),
      trailing: const Icon(LucideIcons.chevronRight, size: 18),
      onTap: () => launchUrl(
        Uri.parse('https://play.google.com/store/apps/details?id=$package'),
        mode: LaunchMode.externalApplication,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(title,
          style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: Theme.of(context).colorScheme.primary)),
    );
  }
}
