import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food_model.dart';
import '../providers/cart_provider.dart';
import '../utils/app_colors.dart';
import '../utils/format_currency.dart';

class FoodCard extends StatelessWidget {
  final FoodModel monAn;
  final VoidCallback? onTap;

  const FoodCard({super.key, required this.monAn, this.onTap});

  @override
  Widget build(BuildContext context) {
    final hetHang = monAn.soLuongCon <= 0 || !monAn.dangBan;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.mauVien),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Container(
                  width: double.infinity,
                  color: const Color(0xFFE3F2FD),
                  child: monAn.hinhAnh.isNotEmpty
                      ? Image.network(
                          monAn.hinhAnh,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.restaurant, size: 40, color: AppColors.mauChuDao),
                        )
                      : const Icon(Icons.restaurant, size: 40, color: AppColors.mauChuDao),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    monAn.tenMon,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Còn ${monAn.soLuongCon}',
                    style: TextStyle(
                      fontSize: 11,
                      color: hetHang ? Colors.red : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          FormatCurrency.dinhDangTien(monAn.gia),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.mauGiaTien,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: hetHang
                              ? null
                              : () {
                                  final err = context
                                      .read<CartProvider>()
                                      .themMonAn(monAn);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        err ?? 'Đã thêm ${monAn.tenMon}',
                                      ),
                                      duration: const Duration(seconds: 1),
                                      backgroundColor:
                                          err == null ? Colors.green : Colors.red,
                                    ),
                                  );
                                },
                          icon: const Icon(Icons.add_shopping_cart, size: 18),
                          style: IconButton.styleFrom(
                            backgroundColor:
                                hetHang ? Colors.grey : AppColors.mauChuDao,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
