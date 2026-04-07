import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/core/app_constants.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/providers/product_provider.dart';
import 'package:sellappp/providers/sale_provider.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final moneyFmt = NumberFormat('#,###', 'en_US');
    String moneyDisplay(num amount) {
      return '${AppConstants.currency} ${moneyFmt.format(amount)}';
    }

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: Consumer2<SaleProvider, ProductProvider>(
        builder: (_, saleProvider, productProvider, __) {
          final sales = saleProvider.sales;
          final weeklyRevenue = saleProvider.weeklyRevenue;
          final monthlyRevenue = saleProvider.monthlyRevenue;
          final topProducts = saleProvider.topSellingProducts;
          final totalProfit = saleProvider.totalProfit;

          final totalProducts = productProvider.products.length;
          final lowStockCount =
              productProvider.products.where((p) => p.stock <= 5).length;
          final totalSales = sales.length;
          final allTimeRevenue = sales.fold(0.0, (s, x) => s + x.totalAmount);
          final avgTicket = totalSales == 0 ? 0.0 : allTimeRevenue / totalSales;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'ວັນນີ້',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      emoji: '💰',
                      label: 'ລາຍຮັບ',
                      value: moneyDisplay(saleProvider.todayRevenue),
                      color: AppTheme.success,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      emoji: '🧾',
                      label: 'ໃບບິນ',
                      value: '${saleProvider.todaySalesCount} ໃບ',
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'ສະຫຼຸບທັງໝົດ',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      emoji: '💵',
                      label: 'ລາຍຮັບລວມ',
                      value: moneyDisplay(allTimeRevenue),
                      color: AppTheme.accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      emoji: '📈',
                      label: 'ກຳໄລລວມ',
                      value: moneyDisplay(totalProfit),
                      color: AppTheme.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      emoji: '🎯',
                      label: 'ບິນສະເລ່ຍ',
                      value: moneyDisplay(avgTicket),
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      emoji: '📋',
                      label: 'ການຂາຍລວມ',
                      value: '$totalSales ຄັ້ງ',
                      color: AppTheme.warning,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      emoji: '📦',
                      label: 'ສິນຄ້າ',
                      value: '$totalProducts ລາຍການ',
                      color: AppTheme.warning,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      emoji: '⚠️',
                      label: 'stock ຕ່ຳ',
                      value: '$lowStockCount ລາຍການ',
                      color: AppTheme.danger,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'ລາຍຮັບ 7 ວັນ',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const SizedBox(height: 12),
              _RevenueBarChart(
                data: weeklyRevenue,
                formatter: moneyFmt,
              ),
              const SizedBox(height: 24),
              Text(
                'ລາຍຮັບຕາມເດືອນ (6 ເດືອນຫຼ້າສຸດ)',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const SizedBox(height: 12),
              _RevenueLineChart(
                data: monthlyRevenue,
                formatter: moneyFmt,
              ),
              const SizedBox(height: 24),
              Text(
                'ສິນຄ້າຂາຍດີ',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: topProducts.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(18),
                        child: Text(
                          'ຍັງບໍ່ມີຂໍ້ມູນ',
                          style: GoogleFonts.poppins(color: AppTheme.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        itemCount: topProducts.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        separatorBuilder: (_, __) =>
                            Divider(color: AppTheme.divider, height: 1),
                        itemBuilder: (_, index) {
                          final p = topProducts[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppTheme.primary.withOpacity(0.15),
                              child: Text(
                                '${index + 1}',
                                style: GoogleFonts.poppins(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            title: Text(
                              p.productName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              'ຂາຍ ${p.quantity} ຊິ້ນ',
                              style: GoogleFonts.poppins(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            trailing: Text(
                              moneyDisplay(p.revenue),
                              style: GoogleFonts.poppins(
                                color: AppTheme.success,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

class _RevenueBarChart extends StatelessWidget {
  final Map<String, double> data;
  final NumberFormat formatter;

  const _RevenueBarChart({
    required this.data,
    required this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    final values = data.values.toList();
    final maxRevenue = values.isEmpty ? 1.0 : values.reduce((a, b) => a > b ? a : b);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.divider),
      ),
      child: values.every((v) => v == 0)
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'ຍັງບໍ່ມີຂໍ້ມູນ',
                  style: GoogleFonts.poppins(color: AppTheme.textSecondary),
                ),
              ),
            )
          : SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  maxY: maxRevenue * 1.2,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => AppTheme.bgCard2,
                      getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                        '${AppConstants.currency} ${formatter.format(rod.toY.round())}',
                        GoogleFonts.poppins(
                          color: AppTheme.accent,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, _) {
                          final keys = data.keys.toList();
                          if (value.toInt() < keys.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                keys[value.toInt()],
                                style: GoogleFonts.poppins(
                                  fontSize: 9,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    getDrawingHorizontalLine: (_) =>
                        FlLine(color: AppTheme.divider, strokeWidth: 1),
                    drawVerticalLine: false,
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: data.entries
                      .toList()
                      .asMap()
                      .entries
                      .map(
                        (e) => BarChartGroupData(
                          x: e.key,
                          barRods: [
                            BarChartRodData(
                              toY: e.value.value,
                              width: 20,
                              borderRadius: BorderRadius.circular(6),
                              gradient: LinearGradient(
                                colors: [AppTheme.primary, AppTheme.accent],
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                              ),
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
    );
  }
}

class _RevenueLineChart extends StatelessWidget {
  final Map<String, double> data;
  final NumberFormat formatter;

  const _RevenueLineChart({
    required this.data,
    required this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList();
    final maxRevenue = entries.isEmpty
        ? 1.0
        : entries.map((e) => e.value).reduce((a, b) => a > b ? a : b);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.divider),
      ),
      child: entries.every((e) => e.value == 0)
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'ຍັງບໍ່ມີຂໍ້ມູນ',
                  style: GoogleFonts.poppins(color: AppTheme.textSecondary),
                ),
              ),
            )
          : SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: (entries.length - 1).toDouble(),
                  minY: 0,
                  maxY: maxRevenue * 1.25,
                  gridData: FlGridData(
                    show: true,
                    getDrawingHorizontalLine: (_) =>
                        FlLine(color: AppTheme.divider, strokeWidth: 1),
                    drawVerticalLine: false,
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= entries.length) {
                            return const SizedBox();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              entries[index].key,
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => AppTheme.bgCard2,
                      getTooltipItems: (spots) => spots
                          .map(
                            (spot) => LineTooltipItem(
                              '${AppConstants.currency} ${formatter.format(spot.y.round())}',
                              GoogleFonts.poppins(
                                color: AppTheme.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: entries
                          .asMap()
                          .entries
                          .map((e) => FlSpot(e.key.toDouble(), e.value.value))
                          .toList(),
                      isCurved: true,
                      barWidth: 3,
                      color: AppTheme.primary,
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.primary.withOpacity(0.15),
                      ),
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                          radius: 3,
                          color: AppTheme.accent,
                          strokeWidth: 1.5,
                          strokeColor: AppTheme.bgDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.emoji,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 24)),
              const Spacer(),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
