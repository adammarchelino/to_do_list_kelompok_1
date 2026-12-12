String formatTanggal(DateTime tanggal) {
  const bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
}
