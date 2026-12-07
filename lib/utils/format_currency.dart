class FormatCurrency {
  static String dinhDangTien(dynamic giaTien) {
    double gia = 0;
    if (giaTien is num) {
      gia = giaTien.toDouble();
    } else {
      gia = double.tryParse(giaTien.toString()) ?? 0;
    }
    final so = gia.round().toString();
    String out = '';
    for (int i = 0; i < so.length; i++) {
      out += so[i];
      final con = so.length - i - 1;
      if (con > 0 && con % 3 == 0) out += '.';
    }
    return '$out đ';
  }
}
