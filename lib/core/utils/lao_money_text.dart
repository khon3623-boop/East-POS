class LaoMoneyText {
  static const _digits = <String>[
    'ສູນ',
    'ໜຶ່ງ',
    'ສອງ',
    'ສາມ',
    'ສີ່',
    'ຫ້າ',
    'ຫົກ',
    'ເຈັດ',
    'ແປດ',
    'ເກົ້າ',
  ];

  static String toLaoKipWords(num amount) {
    final value = amount.round();
    if (value <= 0) return 'ສູນ ກີບ';
    return '${_toWords(value)} ກີບ';
  }

  static String _toWords(int value) {
    if (value == 0) return _digits[0];

    final parts = <String>[];
    var n = value;
    var millionGroup = 0;

    while (n > 0) {
      final group = n % 1000000;
      if (group > 0) {
        final groupText = _underMillion(group);
        final millionSuffix = List.filled(millionGroup, 'ລ້ານ').join();
        parts.insert(0, '$groupText$millionSuffix');
      }
      n ~/= 1000000;
      millionGroup++;
    }

    return parts.join();
  }

  static String _underMillion(int value) {
    final hundredThousands = value ~/ 100000;
    final tenThousands = (value ~/ 10000) % 10;
    final thousands = (value ~/ 1000) % 10;
    final hundreds = (value ~/ 100) % 10;
    final tens = (value ~/ 10) % 10;
    final ones = value % 10;

    final parts = <String>[];

    if (hundredThousands > 0) parts.add('${_digits[hundredThousands]}ແສນ');
    if (tenThousands > 0) parts.add('${_digits[tenThousands]}ໝື່ນ');
    if (thousands > 0) parts.add('${_digits[thousands]}ພັນ');
    if (hundreds > 0) parts.add('${_digits[hundreds]}ຮ້ອຍ');

    if (tens > 0) {
      if (tens == 1) {
        parts.add('ສິບ');
      } else if (tens == 2) {
        parts.add('ຊາວ');
      } else {
        parts.add('${_digits[tens]}ສິບ');
      }
    }

    if (ones > 0) {
      if (tens > 0 && ones == 1) {
        parts.add('ເອັດ');
      } else {
        parts.add(_digits[ones]);
      }
    }

    return parts.join();
  }
}
