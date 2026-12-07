import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/format_currency.dart';
import '../../routes/app_routes.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Giỏ hàng', style: TextStyle(fontWeight: FontWeight.bold))),
      body: Consumer<CartProvider>(
        builder: (context, cart, _) {
          if (cart.gioHangTrong) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
                  const SizedBox(height: 12),
                  const Text('Giỏ hàng đang trống', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.mauChuDao, foregroundColor: Colors.white),
                    child: const Text('Tiếp tục chọn món'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.danhSachGioHang.length,
                  itemBuilder: (_, i) {
                    final item = cart.danhSachGioHang[i];
                    final m = item.monAn;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE3F2FD),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.restaurant, color: AppColors.mauChuDao),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.tenMon, style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text(FormatCurrency.dinhDangTien(m.gia), style: const TextStyle(color: AppColors.mauGiaTien)),
                                Text('Tồn: ${m.soLuongCon}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed: () => cart.giamSoLuong(m.maMon),
                                      icon: const Icon(Icons.remove_circle_outline, size: 20),
                                    ),
                                    Text('${item.soLuong}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                    IconButton(
                                      onPressed: () {
                                        final err = cart.tangSoLuong(m.maMon);
                                        if (err != null) {
                                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err), backgroundColor: Colors.red));
                                        }
                                      },
                                      icon: const Icon(Icons.add_circle_outline, size: 20),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      onPressed: () => cart.xoaMonAn(m.maMon),
                                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    ),
                                  ],
                                ),
                                Text('Thành tiền: ${FormatCurrency.dinhDangTien(item.thanhTien)}',
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${cart.tongSoLuong} món', style: const TextStyle(color: Colors.grey)),
                        Text(FormatCurrency.dinhDangTien(cart.tongTien),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.mauGiaTien)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.svThanhToan),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.mauChuDao,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Tiến hành đặt hàng', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
