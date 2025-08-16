class FormatMoneyHelper {
  static String formatPrice(double price) {
    String str = int.parse(price.toStringAsFixed(0)).toString();
    StringBuffer buffer = StringBuffer();

    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write(' ');
      }
    }

    return buffer.toString().split('').reversed.join();
  }
}