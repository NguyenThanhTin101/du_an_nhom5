class CategoryModel {
  final String maDanhMuc;
  final String tenDanhMuc;
  final String hinhAnh;
  final String icon;
  final bool dangHoatDong;

  CategoryModel({
    required this.maDanhMuc,
    required this.tenDanhMuc,
    this.hinhAnh = '',
    this.icon = '🍽️',
    this.dangHoatDong = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'maDanhMuc': maDanhMuc,
      'tenDanhMuc': tenDanhMuc,
      'hinhAnh': hinhAnh,
      'icon': icon,
      'dangHoatDong': dangHoatDong,
    };
  }

  factory CategoryModel.fromMap(Map<dynamic, dynamic> data) {
    return CategoryModel(
      maDanhMuc: data['maDanhMuc']?.toString() ?? '',
      tenDanhMuc: data['tenDanhMuc']?.toString() ?? '',
      hinhAnh: data['hinhAnh']?.toString() ?? '',
      icon: data['icon']?.toString() ?? '🍽️',
      dangHoatDong: data['dangHoatDong'] as bool? ?? true,
    );
  }
}
