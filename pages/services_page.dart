import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';

/// Represents a single service option available under Account Services.
class ServiceItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? route;

  const ServiceItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.route,
  });
}

/// Account Services page displaying all connection and account management options.
///
/// Features:
/// - SLT branded blue header with decorative arcs and safe area back button.
/// - Promotional / informative banner with custom modem & Wi-Fi graphics.
/// - 2-column responsive grid (4-column on wider screens/tablets) with 8 service cards.
/// - Direct navigation for wizard workflows (Reconnection, Relocation, Ownership, Vacation, Package).
/// - Polished bottom modal sheets for enquiry/office services (Termination, Refund, General Request).
class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  /// All 8 Account Services options
  static const List<ServiceItem> services = [
    ServiceItem(
      title: 'Reconnection',
      subtitle: 'Restore a disconnected service',
      icon: Icons.sync_rounded,
      route: AppRoutes.reconnection,
    ),
    ServiceItem(
      title: 'Relocation',
      subtitle: 'Move your connection to a new address',
      icon: Icons.location_on_outlined,
      route: AppRoutes.relocation,
    ),
    ServiceItem(
      title: 'Transfer Ownership',
      subtitle: 'Change the owner of this connection',
      icon: Icons.swap_horiz_rounded,
      route: AppRoutes.transferOwnership,
    ),
    ServiceItem(
      title: 'Package Migration',
      subtitle: 'Upgrade or change your package',
      icon: Icons.trending_up_rounded,
      route: AppRoutes.packageUpgrade,
    ),
    ServiceItem(
      title: 'Service Vacation',
      subtitle: 'Pause your service temporarily',
      icon: Icons.wb_sunny_outlined,
      route: AppRoutes.serviceVacation,
    ),
    ServiceItem(
      title: 'Termination',
      subtitle: 'Disconnect this service',
      icon: Icons.power_settings_new_rounded,
    ),
    ServiceItem(
      title: 'Refund Request',
      subtitle: 'Claim deposits or overpayments',
      icon: Icons.attach_money_rounded,
    ),
    ServiceItem(
      title: 'General Request',
      subtitle: 'Any other request or enquiry',
      icon: Icons.description_outlined,
    ),
  ];

  void _onServiceTap(BuildContext context, ServiceItem item) {
    if (item.route != null && GoRouter.maybeOf(context) != null) {
      context.push(item.route!);
    } else {
      _showServiceInfoSheet(context, item);
    }
  }

  /// Informational bottom sheet for services handled via customer care / branches.
  void _showServiceInfoSheet(BuildContext context, ServiceItem item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Color(0xFFDEF0FF),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(item.icon, color: const Color(0xFF005DAA), size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0A2540),
                          ),
                        ),
                        Text(
                          item.subtitle,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF5A6E85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(color: Color(0xFFE2E8F0)),
              const SizedBox(height: 14),
              const Text(
                'How to proceed with this request:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 10),
              _buildBulletItem(
                Icons.phone_in_talk_rounded,
                'Call our 24/7 Customer Care hotline at 1212.',
              ),
              const SizedBox(height: 8),
              _buildBulletItem(
                Icons.storefront_rounded,
                'Visit your nearest SLT Teleshop or Regional Office with your NIC.',
              ),
              const SizedBox(height: 8),
              _buildBulletItem(
                Icons.support_agent_rounded,
                'Alternatively, submit a ticket via Help & Support in the More menu.',
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF005DAA),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Understood',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _buildBulletItem(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: const Color(0xFF005DAA)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF334155),
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: Column(
        children: [
          // ── Top Header with Back Button and Brand Decoration ──
          _buildHeader(context),

          // ── Scrollable Body with Banner & 2-Column Grid ──
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 700 ? 4 : 2;

                return CustomScrollView(
                  slivers: [
                    // Banner Card
                    SliverToBoxAdapter(
                      child: _buildBanner(),
                    ),

                    // Grid of 8 Service Options
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 156,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final service = services[index];
                            return _buildServiceCard(context, service);
                          },
                          childCount: services.length,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Top branded navigation header
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF005DAA),
      child: ClipRect(
        child: Stack(
          children: [
            // Decorative curved arc ring in top right
            Positioned(
              right: -20,
              top: -45,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18),
                    width: 14,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 18,
              top: -20,
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                    width: 8,
                  ),
                ),
              ),
            ),

            // Header Content
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 16, 14),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                      onPressed: () {
                        if (GoRouter.maybeOf(context)?.canPop() ?? false) {
                          context.pop();
                        } else if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        } else {
                          context.go(AppRoutes.home);
                        }
                      },
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Account Services',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Branded banner highlighting connection services
  Widget _buildBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF004D99), Color(0xFF0064C8)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF004D99).withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Decorative diagonal stripes on right
            Positioned(
              right: 22,
              top: -10,
              child: Transform.rotate(
                angle: -0.65,
                child: Container(
                  width: 72,
                  height: 10,
                  decoration: BoxDecoration(
                    color: const Color(0xFF00B0FF),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),
            Positioned(
              right: -6,
              bottom: 4,
              child: Transform.rotate(
                angle: -0.65,
                child: Container(
                  width: 62,
                  height: 10,
                  decoration: BoxDecoration(
                    color: const Color(0xFF42B244),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),

            // Banner Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  const SizedBox(
                    width: 44,
                    height: 38,
                    child: CustomPaint(
                      painter: _RouterWifiPainter(),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                    width: 1.5,
                    height: 38,
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                  const Expanded(
                    child: Text(
                      'Manage your connection and account services in one place.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Individual card widget for each service
  Widget _buildServiceCard(BuildContext context, ServiceItem service) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _onServiceTap(context, service),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFDCE6F2),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Circular icon container
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: Color(0xFFDEF0FF),
                shape: BoxShape.circle,
              ),
              child: Icon(
                service.icon,
                color: const Color(0xFF005DAA),
                size: 22,
              ),
            ),
            const SizedBox(height: 12),

            // Title and arrow chevron
            Row(
              children: [
                Expanded(
                  child: Text(
                    service.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: Color(0xFF0A2540),
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF005DAA),
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 4),

            // Subtitle
            Expanded(
              child: Text(
                service.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF5A6E85),
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for the router with Wi-Fi signal & antenna icon.
class _RouterWifiPainter extends CustomPainter {
  const _RouterWifiPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final fill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // 1. Modem box at bottom
    final boxRect = Rect.fromLTWH(0, size.height - 11, 38, 11);
    final rrect = RRect.fromRectAndRadius(boxRect, const Radius.circular(3));
    canvas.drawRRect(rrect, stroke);

    // 3 indicator dots inside modem box
    final dotY = boxRect.center.dy;
    canvas.drawCircle(Offset(boxRect.left + 7, dotY), 1.2, fill);
    canvas.drawCircle(Offset(boxRect.left + 12.5, dotY), 1.2, fill);
    canvas.drawCircle(Offset(boxRect.left + 18, dotY), 1.2, fill);

    // 2. Antenna on the right standing vertically
    final antennaX = boxRect.right - 5;
    canvas.drawLine(
      Offset(antennaX, boxRect.top),
      Offset(antennaX, 4),
      stroke,
    );

    // 3. Wi-Fi wave arcs to the left of the antenna
    final arcCenter = Offset(16, boxRect.top + 2);

    // Outer arc
    canvas.drawArc(
      Rect.fromCircle(center: arcCenter, radius: 16),
      -2.45,
      1.7,
      false,
      stroke,
    );

    // Middle arc
    canvas.drawArc(
      Rect.fromCircle(center: arcCenter, radius: 10),
      -2.45,
      1.7,
      false,
      stroke,
    );

    // Center small arc
    canvas.drawArc(
      Rect.fromCircle(center: arcCenter, radius: 4.5),
      -2.45,
      1.7,
      false,
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
