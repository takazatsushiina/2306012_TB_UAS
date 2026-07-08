import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/top_product_model.dart';

class TopProductsChart extends StatelessWidget {
  final List<TopProductModel> products;
  const TopProductsChart({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const Center(child: Text('Tidak ada data'));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = [AppColors.primary, AppColors.secondary, AppColors.shipped, AppColors.success, AppColors.warning];

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: products.map((p) => p.totalSold.toDouble()).reduce((a, b) => a > b ? a : b) * 1.3,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final product = products[group.x.toInt()];
                return BarTooltipItem('${product.name}\n${product.totalSold} terjual', const TextStyle(color: Colors.white, fontSize: 12));
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= products.length) return const SizedBox();
                final name = products[idx].name;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(name.length > 8 ? '${name.substring(0, 8)}...' : name, style: TextStyle(fontSize: 10, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary)),
                );
              },
            )),
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30, getTitlesWidget: (value, meta) => Text('${value.toInt()}', style: TextStyle(fontSize: 10, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary)))),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(color: isDark ? AppColors.dividerDark : AppColors.divider, strokeWidth: 0.5),
          ),
          borderData: FlBorderData(show: false),
          barGroups: products.asMap().entries.map((entry) {
            return BarChartGroupData(
              x: entry.key,
              barRods: [
                BarChartRodData(
                  toY: entry.value.totalSold.toDouble(),
                  color: colors[entry.key % colors.length],
                  width: 24,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
