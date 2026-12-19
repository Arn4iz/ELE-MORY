/// Atomic numbers in their periodic-table positions. Zero marks a gap.
class PeriodicTableLayout {
  const PeriodicTableLayout._();

  static const List<List<int>> _mainRows = [
    [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2],
    [3, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 6, 7, 8, 9, 10],
    [11, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 13, 14, 15, 16, 17, 18],
    [19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36],
    [37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54],
    [55, 56, 0, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86],
    [
      87,
      88,
      0,
      104,
      105,
      106,
      107,
      108,
      109,
      110,
      111,
      112,
      113,
      114,
      115,
      116,
      117,
      118,
    ],
  ];

  /// Returns null when [row] and [column] point to a table gap.
  static int? atomicNumberAt(int row, int column) {
    if (row < 0 || row > 8 || column < 0 || column > 17) return null;
    if (row < 7) {
      final number = _mainRows[row][column];
      return number == 0 ? null : number;
    }
    if (column < 2 || column > 16) return null;
    return row == 7 ? 57 + column - 2 : 89 + column - 2;
  }
}
