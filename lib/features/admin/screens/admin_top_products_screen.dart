import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../providers/dashboard_provider.dart';

class AdminTopProductsScreen extends StatefulWidget {
  const AdminTopProductsScreen({super.key});
  @override
  State<AdminTopProductsScreen> createState() => _AdminTopProductsScreenState();
}

class _AdminTopProductsScreenState extends State<AdminTopProductsScreen> {
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<DashboardProvider>().loadTopProducts(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.background,
      appBar: AppBar(title: const Text('Produk Terlaris')),
      body: Consumer<DashboardProvider>(
        builder: (_, dash, __) {
          if (dash.isLoadingTopProducts) return const LoadingIndicator();
          if (dash.topProducts.isEmpty) {
            return const Center(child: Text('Tidak ada data'));
          }

          final products = dash.topProducts;
          final barColors = [
            AppColors.primary,
            const Color(0xFF8B5CF6),
            AppColors.info,
            AppColors.secondary,
            AppColors.success,
            AppColors.warning,
            const Color(0xFFEC4899),
            const Color(0xFFF97316),
          ];
          final maxY = products
              .map((p) => p.totalSold.toDouble())
              .reduce((a, b) => a > b ? a : b);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Bar Chart ──────────────────────────────────────────
                const Text(
                  'Bar Chart Penjualan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Berdasarkan pesanan selesai (delivered)',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 20, 16, 8),
                  decoration: BoxDecoration(
                    color:
                        isDark ? AppColors.cardDark : AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: isDark
                        ? []
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ],
                  ),
                  child: SizedBox(
                    height: 220,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: maxY * 1.35,
                        barTouchData: BarTouchData(
                          touchCallback: (event, response) {
                            setState(() {
                              _touchedIndex = (response?.spot != null)
                                  ? response!.spot!.touchedBarGroupIndex
                                  : -1;
                            });
                          },
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipItem:
                                (group, groupIndex, rod, rodIndex) {
                              final p = products[group.x];
                              return BarTooltipItem(
                                '${p.name}\n',
                                const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold),
                                children: [
                                  TextSpan(
                                    text: '${p.totalSold} terjual',
                                    style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.normal),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 36,
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (idx < 0 || idx >= products.length) {
                                  return const SizedBox();
                                }
                                final name = products[idx].name;
                                final short = name.length > 7
                                    ? '${name.substring(0, 7)}…'
                                    : name;
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    short,
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: isDark
                                          ? AppColors.textSecondaryDark
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              getTitlesWidget: (value, meta) => Text(
                                '${value.toInt()}',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                          topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                        ),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: isDark
                                ? AppColors.dividerDark
                                : AppColors.divider,
                            strokeWidth: 0.5,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups:
                            products.asMap().entries.map((entry) {
                          final i = entry.key;
                          final p = entry.value;
                          final isTouched = i == _touchedIndex;
                          final color = barColors[i % barColors.length];
                          return BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: p.totalSold.toDouble(),
                                gradient: LinearGradient(
                                  colors: [
                                    color.withValues(alpha: 0.65),
                                    color
                                  ],
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                                width: isTouched ? 22 : 18,
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(8)),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // ── Ranked List ────────────────────────────────────────
                const Text(
                  'Peringkat Produk',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final p = products[i];
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    final rankColors = [
                      const Color(0xFFFFD700),
                      const Color(0xFFC0C0C0),
                      const Color(0xFFCD7F32),
                    ];
                    final isTopThree = i < 3;
                    final badgeColor = isTopThree
                        ? rankColors[i]
                        : barColors[i % barColors.length];

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.cardDark
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: isTopThree
                            ? Border.all(
                                color: rankColors[i].withValues(alpha: 0.35),
                                width: 1.5)
                            : null,
                        boxShadow: isDark
                            ? []
                            : [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                )
                              ],
                      ),
                      child: Row(
                        children: [
                          // Badge rank
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: isTopThree
                                ? Text(
                                    ['🥇', '🥈', '🥉'][i],
                                    style: const TextStyle(fontSize: 20),
                                  )
                                : Text(
                                    '#${i + 1}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: badgeColor,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 12),
                          // Nama & revenue
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: isDark
                                        ? AppColors.textPrimaryDark
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                if (p.totalRevenue != null &&
                                    p.totalRevenue! > 0)
                                  Text(
                                    CurrencyFormatter.format(p.totalRevenue),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark
                                          ? AppColors.textSecondaryDark
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          // Sold count
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.shopping_cart_rounded,
                                    size: 12, color: badgeColor),
                                const SizedBox(width: 4),
                                Text(
                                  '${p.totalSold}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: badgeColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}
