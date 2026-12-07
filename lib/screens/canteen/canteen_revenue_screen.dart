import 'package:flutter/material.dart';
import '../../models/order_model.dart';
import '../../services/database_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/format_currency.dart';

class CanteenRevenueScreen extends StatefulWidget {
  const CanteenRevenueScreen({super.key});
  @override
  State<CanteenRevenueScreen> createState() => _CanteenRevenueScreenState();
}

class _CanteenRevenueScreenState extends State<CanteenRevenueScreen> {
  final _db = DatabaseService();
  List<OrderModel> orders = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      final list = await _db.layDanhSachDonHang();
      if (!mounted) return;
      setState(() {
        orders = list;
        loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  /// Chỉ tính đơn đã thanh toán hoặc đã hoàn thành
  List<OrderModel> get paidOrders => orders
      .where((o) =>
          o.trangThaiThanhToan == 'DaThanhToan' || o.trangThai == 'DaHoanThanh')
      .toList();

  double get totalRevenue => paidOrders.fold(0.0, (s, o) => s + o.tongTien);

  int get completedCount =>
      orders.where((o) => o.trangThai == 'DaHoanThanh').length;

  Map<String, double> revenueByDay() {
    final map = <String, double>{};
    for (final o in paidOrders) {
      // ngayDat: dd/MM/yyyy HH:mm
      final day = o.ngayDat.split(' ').first;
      map[day] = (map[day] ?? 0) + o.tongTien;
    }
    return map;
  }

  Map<String, double> revenueByMonth() {
    final map = <String, double>{};
    for (final o in paidOrders) {
      final parts = o.ngayDat.split(' ').first.split('/');
      if (parts.length >= 3) {
        final key = '${parts[1]}/${parts[2]}';
        map[key] = (map[key] ?? 0) + o.tongTien;
      }
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final byDay = revenueByDay();
    final byMonth = revenueByMonth();
    final maxDay = byDay.values.isEmpty ? 1.0 : byDay.values.reduce((a, b) => a > b ? a : b);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê doanh thu'),
        actions: [IconButton(onPressed: load, icon: const Icon(Icons.refresh))],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(child: _kpi('Doanh thu', FormatCurrency.dinhDangTien(totalRevenue), Colors.purple)),
                      const SizedBox(width: 10),
                      Expanded(child: _kpi('Tổng đơn', '${orders.length}', Colors.blue)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _kpi('Hoàn thành', '$completedCount', Colors.green)),
                      const SizedBox(width: 10),
                      Expanded(child: _kpi('Đơn tính DT', '${paidOrders.length}', Colors.teal)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text('Doanh thu theo ngày', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  if (byDay.isEmpty)
                    const Text('Chưa có dữ liệu', style: TextStyle(color: Colors.grey))
                  else
                    ...byDay.entries.map((e) {
                      final ratio = (e.value / maxDay).clamp(0.05, 1.0);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(e.key),
                                Text(FormatCurrency.dinhDangTien(e.value),
                                    style: const TextStyle(fontWeight: FontWeight.w600)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 10,
                                backgroundColor: Colors.grey.shade200,
                                color: AppColors.mauChuDao,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  const SizedBox(height: 20),
                  const Text('Doanh thu theo tháng', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  if (byMonth.isEmpty)
                    const Text('Chưa có dữ liệu', style: TextStyle(color: Colors.grey))
                  else
                    ...byMonth.entries.map((e) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('Tháng ${e.key}'),
                          trailing: Text(FormatCurrency.dinhDangTien(e.value),
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                        )),
                  const SizedBox(height: 12),
                  const Text(
                    '* Doanh thu chỉ tính đơn đã thanh toán hoặc đã hoàn thành.',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _kpi(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 15),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
