/// Formatea un [DateTime] como: d/m/aaaa hh:mm
String formatDateTime(DateTime dateTime) {
  return '${dateTime.day}/${dateTime.month}/${dateTime.year} '
      '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
}