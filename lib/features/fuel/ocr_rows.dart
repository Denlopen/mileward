/// Rebuilds a receipt's printed rows from OCR line positions. Pure Dart.
///
/// Text recognition returns a receipt's label column ("Volume (L)") and
/// value column ("24.39") as separate blocks, so their text arrives on
/// different lines. Grouping lines whose vertical centres line up, then
/// reading each group left to right, puts each label next to its value
/// again.
library;

/// One recognised line of text and its box in image pixels.
typedef OcrLine = ({String text, double left, double top, double bottom});

String joinRows(List<OcrLine> lines) {
  final sorted = [...lines]
    ..sort((a, b) => (a.top + a.bottom).compareTo(b.top + b.bottom));
  final rows = <List<OcrLine>>[];
  for (final line in sorted) {
    final centre = (line.top + line.bottom) / 2;
    final height = line.bottom - line.top;
    final row = rows.isEmpty ? null : rows.last;
    if (row != null) {
      final rowCentre =
          row.map((l) => (l.top + l.bottom) / 2).reduce((a, b) => a + b) /
          row.length;
      final rowHeight =
          row.map((l) => l.bottom - l.top).reduce((a, b) => a + b) / row.length;
      // Same printed row when the centres are within about half a line,
      // which also tolerates a slightly tilted photo.
      if ((centre - rowCentre).abs() <= 0.6 * ((height + rowHeight) / 2)) {
        row.add(line);
        continue;
      }
    }
    rows.add([line]);
  }
  return [
    for (final row in rows)
      (row..sort((a, b) => a.left.compareTo(b.left)))
          .map((l) => l.text)
          .join('   '),
  ].join('\n');
}
