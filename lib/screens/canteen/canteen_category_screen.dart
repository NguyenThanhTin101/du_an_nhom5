import 'package:flutter/material.dart';
import '../../models/category_model.dart';
import '../../services/database_service.dart';
import '../../utils/app_colors.dart';

class CanteenCategoryScreen extends StatefulWidget {
  const CanteenCategoryScreen({super.key});
  @override
  State<CanteenCategoryScreen> createState() => _CanteenCategoryScreenState();
}

class _CanteenCategoryScreenState extends State<CanteenCategoryScreen> {
  final _db = DatabaseService();
  List<CategoryModel> list = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      final data = await _db.layDanhSachDanhMuc();
      if (!mounted) return;
      setState(() {
        list = data;
        loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> form({CategoryModel? item}) async {
    final maCtrl = TextEditingController(text: item?.maDanhMuc ?? '');
    final tenCtrl = TextEditingController(text: item?.tenDanhMuc ?? '');
    final iconCtrl = TextEditingController(text: item?.icon ?? '🍽️');
    bool active = item?.dangHoatDong ?? true;
    final isEdit = item != null;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(isEdit ? 'Sửa danh mục' : 'Thêm danh mục'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: maCtrl,
                  enabled: !isEdit,
                  decoration: const InputDecoration(labelText: 'Mã danh mục'),
                ),
                TextField(controller: tenCtrl, decoration: const InputDecoration(labelText: 'Tên danh mục')),
                TextField(controller: iconCtrl, decoration: const InputDecoration(labelText: 'Icon (emoji)')),
                SwitchListTile(
                  title: const Text('Đang hoạt động'),
                  value: active,
                  onChanged: (v) => setS(() => active = v),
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
    final dm = CategoryModel(
      maDanhMuc: maCtrl.text.trim(),
      tenDanhMuc: tenCtrl.text.trim(),
      icon: iconCtrl.text.trim().isEmpty ? '🍽️' : iconCtrl.text.trim(),
      dangHoatDong: active,
    );
    if (dm.maDanhMuc.isEmpty || dm.tenDanhMuc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nhập đủ mã và tên'), backgroundColor: Colors.red));
      return;
    }
    try {
      if (isEdit) {
        await _db.capNhatDanhMuc(dm);
      } else {
        await _db.themDanhMuc(dm);
      }
      if (!mounted) return;
      await load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red));
    }
  }

  Future<void> remove(CategoryModel dm) async {
    final count = await _db.demMonTheoDanhMuc(dm.maDanhMuc);
    if (!mounted) return;
    if (count > 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Còn $count món thuộc danh mục này, không thể xóa'), backgroundColor: Colors.red),
      );
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xóa danh mục?'),
        content: Text('Xóa "${dm.tenDanhMuc}"?'),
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
    if (!mounted || ok != true) return;
    await _db.xoaDanhMuc(dm.maDanhMuc);
    if (!mounted) return;
    await load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý danh mục')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => form(),
        backgroundColor: AppColors.mauChuDao,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: load,
              child: list.isEmpty
                  ? ListView(children: const [
                      SizedBox(height: 120),
                      Center(child: Text('Chưa có danh mục', style: TextStyle(color: Colors.grey))),
                    ])
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final dm = list[i];
                        return Card(
                          child: ListTile(
                            leading: Text(dm.icon, style: const TextStyle(fontSize: 28)),
                            title: Text(dm.tenDanhMuc, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${dm.maDanhMuc} · ${dm.dangHoatDong ? 'Đang hoạt động' : 'Tắt'}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(onPressed: () => form(item: dm), icon: const Icon(Icons.edit)),
                                IconButton(onPressed: () => remove(dm), icon: const Icon(Icons.delete, color: Colors.red)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
