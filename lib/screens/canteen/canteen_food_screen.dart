import 'package:flutter/material.dart';
import '../../models/food_model.dart';
import '../../models/category_model.dart';
import '../../services/database_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/format_currency.dart';
import '../../utils/vietnamese_helper.dart';

class CanteenFoodScreen extends StatefulWidget {
  const CanteenFoodScreen({super.key});
  @override
  State<CanteenFoodScreen> createState() => _CanteenFoodScreenState();
}

class _CanteenFoodScreenState extends State<CanteenFoodScreen> {
  final _db = DatabaseService();
  final searchCtrl = TextEditingController();
  List<FoodModel> foods = [];
  List<CategoryModel> cats = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      final f = await _db.layDanhSachMonAn();
      final c = await _db.layDanhSachDanhMuc();
      if (!mounted) return;
      setState(() {
        foods = f;
        cats = c;
        loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  List<FoodModel> get filtered {
    final q = searchCtrl.text;
    if (q.trim().isEmpty) return foods;
    // Hỗ trợ gõ có dấu và không dấu (com / cơm)
    return foods.where((e) => matchSearch(e.tenMon, q) || matchSearch(e.moTa, q)).toList();
  }

  Future<void> form({FoodModel? item}) async {
    final isEdit = item != null;
    final maCtrl = TextEditingController(text: item?.maMon ?? '');
    final tenCtrl = TextEditingController(text: item?.tenMon ?? '');
    final moTaCtrl = TextEditingController(text: item?.moTa ?? '');
    final giaCtrl = TextEditingController(text: item?.gia.toString() ?? '');
    final anhCtrl = TextEditingController(text: item?.hinhAnh ?? '');
    final slCtrl = TextEditingController(text: item?.soLuongCon.toString() ?? '0');
    String maDm = item?.maDanhMuc ?? (cats.isNotEmpty ? cats.first.maDanhMuc : '');
    bool dangBan = item?.dangBan ?? true;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(isEdit ? 'Sửa món ăn' : 'Thêm món ăn'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: maCtrl, enabled: !isEdit, decoration: const InputDecoration(labelText: 'Mã món')),
                TextField(controller: tenCtrl, decoration: const InputDecoration(labelText: 'Tên món')),
                TextField(controller: moTaCtrl, decoration: const InputDecoration(labelText: 'Mô tả')),
                TextField(controller: giaCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Giá')),
                TextField(controller: anhCtrl, decoration: const InputDecoration(labelText: 'URL hình ảnh')),
                TextField(controller: slCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Số lượng tồn')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: maDm.isEmpty ? null : maDm,
                  items: cats
                      .map((c) => DropdownMenuItem(value: c.maDanhMuc, child: Text(c.tenDanhMuc)))
                      .toList(),
                  onChanged: (v) => setS(() => maDm = v ?? ''),
                  decoration: const InputDecoration(labelText: 'Danh mục'),
                ),
                SwitchListTile(
                  title: const Text('Đang bán'),
                  value: dangBan,
                  onChanged: (v) => setS(() => dangBan = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Lưu')),
          ],
        ),
      ),
    );
    if (!mounted || ok != true) return;

    final mon = FoodModel(
      maMon: maCtrl.text.trim(),
      tenMon: tenCtrl.text.trim(),
      moTa: moTaCtrl.text.trim(),
      gia: double.tryParse(giaCtrl.text.trim()) ?? 0,
      hinhAnh: anhCtrl.text.trim(),
      maDanhMuc: maDm,
      soLuongCon: int.tryParse(slCtrl.text.trim()) ?? 0,
      dangBan: dangBan,
    );
    if (mon.maMon.isEmpty || mon.tenMon.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nhập mã và tên món'), backgroundColor: Colors.red));
      return;
    }
    try {
      if (isEdit) {
        await _db.capNhatMonAn(mon);
      } else {
        await _db.themMonAn(mon);
      }
      if (!mounted) return;
      await load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red));
    }
  }

  Future<void> remove(FoodModel m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xóa món?'),
        content: Text('Xóa "${m.tenMon}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _db.xoaMonAn(m.maMon);
    load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý món ăn')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => form(),
        backgroundColor: AppColors.mauChuDao,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Tìm món...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: load,
                    child: filtered.isEmpty
                        ? ListView(children: const [
                            SizedBox(height: 100),
                            Center(child: Text('Chưa có món ăn', style: TextStyle(color: Colors.grey))),
                          ])
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            itemCount: filtered.length,
                            itemBuilder: (_, i) {
                              final m = filtered[i];
                              return Card(
                                child: ListTile(
                                  title: Text(m.tenMon, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text(
                                    '${FormatCurrency.dinhDangTien(m.gia)} · Tồn ${m.soLuongCon} · ${m.dangBan ? 'Đang bán' : 'Ngừng bán'}',
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(onPressed: () => form(item: m), icon: const Icon(Icons.edit)),
                                      IconButton(onPressed: () => remove(m), icon: const Icon(Icons.delete, color: Colors.red)),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}
