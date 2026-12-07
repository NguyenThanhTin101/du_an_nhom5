import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/food_model.dart';
import '../../models/category_model.dart';
import '../../services/database_service.dart';
import '../../providers/user_provider.dart';
import '../../providers/cart_provider.dart';
import '../../services/auth_service.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';
import '../../widgets/cart_badge.dart';
import '../../widgets/food_card.dart';
import '../../utils/vietnamese_helper.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DatabaseService();
  final _search = TextEditingController();
  List<FoodModel> foods = [];
  List<CategoryModel> cats = [];
  String? catFilter;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final m = await _db.layDanhSachMonAn();
      final c = await _db.layDanhSachDanhMuc();
      if (!mounted) return;
      setState(() {
        foods = m;
        cats = c.where((e) => e.dangHoatDong).toList();
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = '$e';
      });
    }
  }

  List<FoodModel> get filtered {
    final q = _search.text;
    return foods.where((f) {
      if (!f.dangBan) return false;
      if (catFilter != null && f.maDanhMuc != catFilter) return false;
      // Hỗ trợ gõ có dấu và không dấu (com / cơm)
      if (!matchSearch(f.tenMon, q) && !matchSearch(f.moTa, q)) return false;
      return true;
    }).toList();
  }

  Future<void> logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn chắc chắn muốn đăng xuất?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await AuthService().dangXuat();
    if (!mounted) return;
    context.read<UserProvider>().xoaNguoiDung();
    context.read<CartProvider>().xoaGioHang();
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.dangNhap, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<UserProvider>().hoTen;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFFE3F2FD),
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'S',
                          style: const TextStyle(color: AppColors.mauChuDao, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Xin chào, ${name.isEmpty ? 'Sinh viên' : name}!',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            const Text('Hôm nay bạn muốn ăn gì?', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                      ),
                      IconButton(onPressed: logout, icon: const Icon(Icons.logout, color: Colors.grey)),
                      const CartBadge(),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Tìm món ăn...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: AppColors.mauNen,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
                ],
              ),
            ),
            if (!loading && cats.isNotEmpty)
              Container(
                height: 50,
                color: Colors.white,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                      child: ChoiceChip(
                        label: const Text('Tất cả'),
                        selected: catFilter == null,
                        onSelected: (_) => setState(() => catFilter = null),
                        selectedColor: AppColors.mauChuDao.withValues(alpha: 0.15),
                      ),
                    ),
                    ...cats.map((c) => Padding(
                          padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                          child: ChoiceChip(
                            label: Text('${c.icon} ${c.tenDanhMuc}'),
                            selected: catFilter == c.maDanhMuc,
                            onSelected: (_) => setState(() => catFilter = c.maDanhMuc),
                            selectedColor: AppColors.mauChuDao.withValues(alpha: 0.15),
                          ),
                        )),
                  ],
                ),
              ),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : error != null
                      ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Text(error!),
                          ElevatedButton(onPressed: load, child: const Text('Thử lại')),
                        ]))
                      : filtered.isEmpty
                          ? const Center(child: Text('Không có món phù hợp', style: TextStyle(color: Colors.grey)))
                          : RefreshIndicator(
                              onRefresh: load,
                              child: GridView.builder(
                                padding: const EdgeInsets.all(12),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.72,
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                ),
                                itemCount: filtered.length,
                                itemBuilder: (_, i) {
                                  final f = filtered[i];
                                  return FoodCard(
                                    monAn: f,
                                    onTap: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => DetailScreen(monAn: f)),
                                      );
                                      load();
                                    },
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: AppColors.mauChuDao,
        type: BottomNavigationBarType.fixed,
        onTap: (i) {
          if (i == 1) Navigator.pushNamed(context, AppRoutes.svGioHang);
          if (i == 2) Navigator.pushNamed(context, AppRoutes.svLichSu);
          if (i == 3) Navigator.pushNamed(context, AppRoutes.svTaiKhoan);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart_outlined), label: 'Giỏ hàng'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), label: 'Đơn hàng'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Tài khoản'),
        ],
      ),
    );
  }
}
