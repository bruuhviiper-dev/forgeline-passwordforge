import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/billing/purchase_service.dart';
import '../../core/theme/app_colors.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        isDismissible: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => const PaywallScreen(),
      );

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  ProductDetails? _selected;
  bool _purchasing = false;
  bool _restoring  = false;

  static const _benefits = [
    (LucideIcons.infinity,  'Unlimited protect & unlock operations'),
    (LucideIcons.shieldCheck, 'AES-256 military-grade encryption'),
    (LucideIcons.cloudOff,  '100% offline · no account required'),
    (LucideIcons.shield,    'Zero data collection · fully private'),
    (LucideIcons.lockKeyhole, 'Batch operations coming soon'),
  ];

  @override
  Widget build(BuildContext context) {
    final service  = context.watch<PurchaseService>();
    final products = service.products;

    if (_selected == null && products.isNotEmpty) {
      _selected = _pickDefault(products);
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.92,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, controller) =>
          _buildSheet(context, controller, service, products),
    );
  }

  ProductDetails _pickDefault(List<ProductDetails> products) =>
      products.firstWhere(
        (p) => p.id.contains('annual') || p.id.contains('yearly'),
        orElse: () => products.first,
      );

  Widget _buildSheet(BuildContext context, ScrollController controller,
      PurchaseService service, List<ProductDetails> products) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 0),
          child: Row(
            children: [
              Container(
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(LucideIcons.x),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHero(theme),
                const SizedBox(height: 24),
                ...(_benefits.map((b) => _Benefit(icon: b.$1, label: b.$2))),
                const SizedBox(height: 28),
                if (products.isEmpty)
                  _OfflineBanner()
                else ...[
                  ...products.map((p) => _ProductCard(
                        product: p,
                        selected: _selected?.id == p.id,
                        onSelect: () => setState(() => _selected = p),
                      )),
                  const SizedBox(height: 20),
                  _buildCtaButton(context, service),
                  const SizedBox(height: 12),
                  _buildDisclosure(theme),
                ],
                const SizedBox(height: 16),
                _buildRestoreLink(context, service),
                const SizedBox(height: 8),
                _buildLegalLinks(theme),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHero(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.accentLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(LucideIcons.crown, color: AppColors.accent, size: 28),
        ),
        const SizedBox(height: 16),
        Text('PasswordForge Pro',
            style: GoogleFonts.inter(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(
          "You've used all 3 free operations today. Upgrade for unlimited access.",
          style: GoogleFonts.inter(fontSize: 15, color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildCtaButton(BuildContext context, PurchaseService service) {
    final product = _selected;
    final isTrial = product?.id.contains('annual') ?? false;
    final label = _purchasing
        ? 'Processing…'
        : isTrial
            ? 'Start 7-Day Free Trial'
            : 'Subscribe — ${product?.price ?? ''}';

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton(
        onPressed: product == null || _purchasing
            ? null
            : () => _purchase(service, product),
        child: _purchasing
            ? const SizedBox(
                width: 20, height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : Text(label,
                style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16)),
      ),
    );
  }

  Widget _buildDisclosure(ThemeData theme) {
    final product = _selected;
    if (product == null) return const SizedBox.shrink();
    final isTrial = product.id.contains('annual');
    return Text(
      isTrial
          ? '7-day free trial, then ${product.price}/year. Cancel anytime in Google Play.'
          : '${product.price}. Renews automatically. Cancel anytime in Google Play.',
      style: GoogleFonts.inter(fontSize: 11, color: theme.colorScheme.onSurfaceVariant),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildRestoreLink(BuildContext context, PurchaseService service) {
    return Center(
      child: TextButton(
        onPressed: _restoring ? null : () => _restore(context, service),
        child: _restoring
            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
            : const Text('Restore purchases'),
      ),
    );
  }

  Widget _buildLegalLinks(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton(
          onPressed: () => launchUrl(
            Uri.parse('https://bruuhviiper-dev.github.io/privacidade-passwordforge.html'),
            mode: LaunchMode.externalApplication,
          ),
          child: Text('Privacy Policy', style: GoogleFonts.inter(fontSize: 11)),
        ),
        Text('·', style: GoogleFonts.inter(fontSize: 11, color: theme.colorScheme.outlineVariant)),
        TextButton(
          onPressed: () => launchUrl(
            Uri.parse('https://bruuhviiper-dev.github.io/termos-passwordforge.html'),
            mode: LaunchMode.externalApplication,
          ),
          child: Text('Terms of Service', style: GoogleFonts.inter(fontSize: 11)),
        ),
      ],
    );
  }

  Future<void> _purchase(PurchaseService service, ProductDetails product) async {
    setState(() => _purchasing = true);
    try {
      await service.purchase(product);
      if (mounted && service.isPro) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Purchase failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _purchasing = false);
    }
  }

  Future<void> _restore(BuildContext context, PurchaseService service) async {
    setState(() => _restoring = true);
    await service.restore();
    if (!mounted) return;
    setState(() => _restoring = false);
    if (service.isPro) {
      Navigator.pop(this.context);
    } else {
      ScaffoldMessenger.of(this.context)
          .showSnackBar(const SnackBar(content: Text('No active subscription found.')));
    }
  }
}

class _Benefit extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Benefit({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: AppColors.accentLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: AppColors.accent),
          ),
          const SizedBox(width: 12),
          Text(label, style: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 14)),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductDetails product;
  final bool selected;
  final VoidCallback onSelect;
  const _ProductCard({required this.product, required this.selected, required this.onSelect});

  bool get _isAnnual   => product.id.contains('annual') || product.id.contains('yearly');
  bool get _isLifetime => product.id.contains('lifetime');

  String get _planLabel {
    if (_isLifetime) return 'Lifetime';
    if (_isAnnual)   return 'Annual';
    if (product.id.contains('monthly')) return 'Monthly';
    if (product.id.contains('weekly'))  return 'Weekly';
    return product.title;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onSelect,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.accent : theme.colorScheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
          color: selected
              ? AppColors.accentLight.withValues(alpha: 0.3)
              : theme.colorScheme.surface,
        ),
        child: Row(
          children: [
            Container(
              width: 20, height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.accent : theme.colorScheme.outlineVariant,
                  width: 2,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 10, height: 10,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.accent,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(_planLabel,
                          style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 15)),
                      if (_isAnnual) ...[
                        const SizedBox(width: 8),
                        _Badge(label: 'BEST VALUE', color: AppColors.accent),
                      ],
                      if (_isLifetime) ...[
                        const SizedBox(width: 8),
                        _Badge(label: 'ONE TIME', color: const Color(0xFF059669)),
                      ],
                    ],
                  ),
                  if (_isAnnual)
                    Text('7-day free trial included',
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.accent,
                            fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            Text(product.price,
                style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 15)),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
      child: Text(label,
          style: GoogleFonts.inter(
              color: Colors.white, fontSize: 9,
              fontWeight: FontWeight.w700, letterSpacing: 0.5)),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.wifiOff, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Connect to the internet to start your trial — all free features work offline.',
              style: GoogleFonts.inter(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
