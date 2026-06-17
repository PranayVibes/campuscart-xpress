// lib/screens/admin/admin_dashboard.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/app_state.dart';
import '../../utils/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../models/models.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AdminStats>(
      stream: AppState().adminStatsStream,
      builder: (context, snap) {
        // Show loading only on very first load
        if (snap.connectionState == ConnectionState.waiting &&
            snap.data == null) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary));
        }

        final stats      = snap.data ?? const AdminStats();
        final products   = stats.products;
        final orders     = stats.orders;
        final users      = stats.users;
        final complaints = stats.complaints;

        final approved = products.where((p) => p.status == 'approved').length;
        final pending  = products.where((p) => p.status == 'pending').length;
        final revenue  = orders.fold<double>(0, (s, o) => s + o.amount);
        final openComp = complaints.where((c) => c.status == 'open').length;

        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Gradient header ────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                decoration: const BoxDecoration(
                  gradient: AppColors.gradHeader,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(14)),
                        child: const Text('⭐', style: TextStyle(fontSize: 24))),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Admin Dashboard',
                              style: AppText.heading(18, color: Colors.white)),
                            Text('CampusCart Xpress Control Panel',
                              style: AppText.body(12, color: Colors.white70)),
                          ],
                        ),
                      ),
                    ]),
                    const SizedBox(height: 20),

                    // ── 4 stat tiles (fixed Row instead of GridView) ──
                    Row(children: [
                      Expanded(child: _BannerStat('Users',    '${users.length}',    '👥')),
                      const SizedBox(width: 10),
                      Expanded(child: _BannerStat('Products', '${products.length}', '📦')),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(child: _BannerStat('Orders',  '${orders.length}',               '🛒')),
                      const SizedBox(width: 10),
                      Expanded(child: _BannerStat('Revenue', '₹${revenue.toStringAsFixed(0)}', '💰')),
                    ]),
                  ],
                ),
              ),

              // ── Quick stats ───────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: Row(children: [
                  Expanded(child: _MiniStat('Approved',   '$approved',  AppColors.success, '✅')),
                  const SizedBox(width: 10),
                  Expanded(child: _MiniStat('Pending',    '$pending',   AppColors.warning, '⏳')),
                  const SizedBox(width: 10),
                  Expanded(child: _MiniStat('Complaints', '$openComp',  AppColors.error,   '🚨')),
                ]),
              ),

              // ── Revenue chart ─────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                child: Text('Revenue Overview', style: AppText.semi(16)),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  height: 200,
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.divider)),
                  child: orders.isEmpty
                      ? Center(child: Text('No orders yet',
                          style: AppText.body(13)))
                      : _RevenueChart(orders: orders),
                ),
              ),

              // ── Category pie chart ────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                child: Text('Products by Category', style: AppText.semi(16)),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.divider)),
                  child: products.isEmpty
                      ? Center(child: Text('No products yet',
                          style: AppText.body(13)))
                      : _CategoryChart(products: products),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Revenue Line Chart ─────────────────────────────────────────
class _RevenueChart extends StatelessWidget {
  final List<OrderModel> orders;
  const _RevenueChart({required this.orders});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final Map<int, double> daily = {for (int i = 0; i < 7; i++) i: 0.0};

    for (final o in orders) {
      final diff = now.difference(o.date).inDays;
      if (diff >= 0 && diff < 7) {
        daily[6 - diff] = (daily[6 - diff] ?? 0) + o.amount;
      }
    }

    final spots = daily.entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList()
      ..sort((a, b) => a.x.compareTo(b.x));

    // Ensure we never pass an empty spots list to LineChart
    if (spots.isEmpty) {
      return Center(child: Text('No data', style: AppText.body(13)));
    }

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles:  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:   const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                const days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
                final idx = value.toInt();
                if (idx < 0 || idx > 6) return const SizedBox.shrink();
                final day = now.subtract(Duration(days: 6 - idx));
                final label = days[(day.weekday - 1) % 7];
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(label, style: AppText.body(9)),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: AppColors.primary,
            barWidth: 3,
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.25),
                  Colors.transparent,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                radius: 4,
                color: AppColors.primary,
                strokeWidth: 2,
                strokeColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Category Pie Chart ─────────────────────────────────────────
class _CategoryChart extends StatelessWidget {
  final List<ProductModel> products;
  const _CategoryChart({required this.products});

  static const _colors = [
    AppColors.primary,
    AppColors.primaryMid,
    AppColors.success,
    AppColors.warning,
    AppColors.primaryMid,
    AppColors.error,
    Color(0xFF0EA5E9),
    Color(0xFF10B981),
  ];

  @override
  Widget build(BuildContext context) {
    final Map<String, int> catCount = {};
    for (final p in products) {
      final cat = p.category.isNotEmpty ? p.category : 'Other';
      catCount[cat] = (catCount[cat] ?? 0) + 1;
    }
    if (catCount.isEmpty) {
      return Center(child: Text('No category data', style: AppText.body(13)));
    }

    final entries = catCount.entries.toList();
    final total   = products.length;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Fixed-size pie chart — never unbounded
        SizedBox(
          height: 160,
          width: 160,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 36,
              sections: List.generate(entries.length, (i) {
                final pct = (entries[i].value / total * 100);
                return PieChartSectionData(
                  value: entries[i].value.toDouble(),
                  title: '${pct.toStringAsFixed(0)}%',
                  radius: 50,
                  color: _colors[i % _colors.length],
                  titleStyle: GoogleFonts.poppins(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                );
              }),
            ),
          ),
        ),

        const SizedBox(width: 16),

        // Legend — Expanded so it uses remaining width
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(entries.length, (i) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Container(
                  width: 10, height: 10,
                  decoration: BoxDecoration(
                    color: _colors[i % _colors.length],
                    shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(entries[i].key,
                    style: AppText.body(12),
                    overflow: TextOverflow.ellipsis)),
                Text('${entries[i].value}', style: AppText.semi(12)),
              ]),
            )),
          ),
        ),
      ],
    );
  }
}

// ── Banner stat tile ───────────────────────────────────────────
class _BannerStat extends StatelessWidget {
  final String label, value, emoji;
  const _BannerStat(this.label, this.value, this.emoji);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.15),
      borderRadius: BorderRadius.circular(14)),
    child: Row(children: [
      Text(emoji, style: const TextStyle(fontSize: 22)),
      const SizedBox(width: 8),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value,
            style: AppText.heading(16, color: Colors.white),
            overflow: TextOverflow.ellipsis),
          Text(label, style: AppText.body(11, color: Colors.white70)),
        ]),
      ),
    ]),
  );
}

// ── Mini stat card ─────────────────────────────────────────────
class _MiniStat extends StatelessWidget {
  final String label, value, emoji;
  final Color color;
  const _MiniStat(this.label, this.value, this.color, this.emoji);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withOpacity(0.08),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withOpacity(0.2))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(emoji, style: const TextStyle(fontSize: 20)),
      const SizedBox(height: 4),
      Text(value,
        style: AppText.heading(18, color: color),
        overflow: TextOverflow.ellipsis),
      Text(label, style: AppText.body(11)),
    ]),
  );
}
