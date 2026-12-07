import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/food_model.dart';
import '../../providers/cart_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/format_currency.dart';

class DetailScreen extends StatefulWidget {
  final FoodModel monAn;
  const DetailScreen({super.key, required this.monAn});
  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  int qty = 1;

  @override
  Widget build(BuildContext context) {
    final m = widget.monAn;
    final het = m.soLuongCon <= 0 || !m.dangBan;

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết món')),
      body: ListView(
        children: [
          Container(
            height: 220,
            color: const Color(0xFFE3F2FD),
            child: m.hinhAnh.isNotEmpty
                ? Image.network(m.hinhAnh, fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.restaurant, size: 80, color: AppColors.mauChuDao))
                : const Icon(Icons.restaurant, size: 80, color: AppColors.mauChuDao),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.tenMon, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(FormatCurrency.dinhDangTien(m.gia),
                    style: const TextStyle(fontSize: 20, color: AppColors.mauGiaTien, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Còn lại: ${m.soLuongCon} suất',
                    style: TextStyle(color: het ? Colors.red : Colors.grey)),
                const SizedBox(height: 16),
                const Text('Mô tả', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(m.moTa.isEmpty ? 'Không có mô tả' : m.moTa,
                    style: const TextStyle(color: Colors.black87, height: 1.4)),
                const SizedBox(height: 24),
                if (!het) ...[
                  const Text('Số lượng', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: qty > 1 ? () => setState(() => qty--) : null,
                        icon: const Icon(Icons.remove),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text('$qty', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                      IconButton.filledTonal(
                        onPressed: qty < m.soLuongCon ? () => setState(() => qty++) : null,
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: het
                  ? null
                  : () {
                      final err = context.read<CartProvider>().themMonAn(m, soLuong: qty);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(err ?? 'Đã thêm vào giỏ hàng'),
                        backgroundColor: err == null ? Colors.green : Colors.red,
                      ));
                      if (err == null) Navigator.pop(context);
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mauChuDao,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(het ? 'Hết hàng / Ngừng bán' : 'Thêm vào giỏ hàng'),
            ),
          ),
        ),
      ),
    );
  }
}
