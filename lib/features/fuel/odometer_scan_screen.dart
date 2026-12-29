import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/odometer_box.dart';
import '../../data/providers.dart';
import '../../theme.dart';
import '../../widgets/bento.dart';
import '../../widgets/form_group.dart';
import '../../widgets/units_scope.dart';
import 'dashboard_reader.dart';
import 'odometer_check.dart';
import 'odometer_guess.dart';
import 'photo_source.dart';

/// Takes or picks a dashboard photo and gives the reading the user confirmed,
/// in the units the app shows, or null when they backed out. [date], [was] and
/// the id are the record's, to check the number against the others. Without a
/// [vehicleId] the caller keeps the [box] itself.
Future<int?> scanOdometer(
  BuildContext context,
  WidgetRef ref, {
  required int? vehicleId,
  required DateTime date,
  int? was,
  int? fuelId,
  int? visitId,
  int? tyreId,
  Rect? box,
  ValueChanged<Rect>? onBox,
}) async {
  final db = ref.read(databaseProvider);
  final pick = ref.read(photoPickerProvider);
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  FocusManager.instance.primaryFocus?.unfocus();

  final camera = await askPhotoSource(context, heading: const _BeforePhoto());
  if (camera == null) return null;
  final String? path;
  try {
    path = await pick(camera: camera);
  } on PlatformException {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            camera ? "Couldn't open the camera." : "Couldn't open your photos.",
          ),
        ),
      );
    return null;
  }
  if (path == null) return null;

  try {
    PastReadings past = (readings: const [], car: null);
    if (vehicleId != null) {
      final car = await db.vehicleById(vehicleId);
      box = readOdometerBox(car?.odometerBox);
      past = await pastReadings(
        db,
        vehicleId,
        was: was,
        fuelId: fuelId,
        visitId: visitId,
        tyreId: tyreId,
      );
    }
    if (!navigator.mounted) return null;
    return await navigator.push<int>(
      MaterialPageRoute(
        builder: (_) => OdometerScanScreen(
          path: path!,
          box: box,
          date: date,
          past: past,
          onBox: (box) async {
            if (vehicleId != null) await db.saveOdometerBox(vehicleId, box);
            onBox?.call(box);
          },
        ),
      ),
    );
  } finally {
    await deletePhotoCopy(path);
  }
}

class _BeforePhoto extends StatelessWidget {
  const _BeforePhoto();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Scan the odometer', style: text.titleMedium),
        const SizedBox(height: 4),
        Text(
          'On a digital display, show ODO and not TRIP. '
          'The photo is read on this phone and not kept.',
          style: text.bodySmall,
        ),
      ],
    );
  }
}

/// The dashboard photo with a box around the odometer, and the number read
/// there beside a close-up of it. Gives the number once the user accepts it.
class OdometerScanScreen extends StatefulWidget {
  const OdometerScanScreen({
    super.key,
    required this.path,
    required this.box,
    required this.date,
    required this.past,
    required this.onBox,
  });

  final String path;

  /// Where the odometer was last time, in fractions of the photo.
  final Rect? box;
  final DateTime date;
  final PastReadings past;

  /// Keeps the box for the next scan.
  final Future<void> Function(Rect box) onBox;

  @override
  State<OdometerScanScreen> createState() => _OdometerScanScreenState();
}

class _OdometerScanScreenState extends State<OdometerScanScreen> {
  final _number = TextEditingController();

  /// Smaller than the camera's, but sharp enough for the close-up.
  late final _file = ResizeImage(
    FileImage(File(widget.path)),
    width: 2400,
    height: 2400,
    policy: ResizeImagePolicy.fit,
  );
  ImageStream? _stream;
  late final _listener = ImageStreamListener(
    (info, _) => setState(() {
      _info?.dispose();
      _info = info;
    }),
    onError: (_, _) => setState(() => _failed = true),
  );
  ImageInfo? _info;

  /// Null until the photo has been read.
  List<DashboardText>? _found;
  bool _failed = false;

  late Rect? _box = widget.box;

  /// The number put in the field by a scan; anything else there was typed.
  String? _scanned;
  List<OdometerGuess> _inBox = const [];
  bool _using = false;

  @override
  void initState() {
    super.initState();
    _read();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stream ??= _file.resolve(createLocalImageConfiguration(context))
      ..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _info?.dispose();
    unawaited(_file.evict());
    _number.dispose();
    super.dispose();
  }

  Future<void> _read() async {
    List<DashboardText>? found;
    try {
      found = await readDashboard(widget.path);
    } on PlatformException {
      // Said on the screen; the number can still be typed.
    } on MissingPluginException {
      // Not made for this phone's system yet.
    }
    if (!mounted) return;
    setState(() {
      _found = found ?? const [];
      if (found == null) _failed = true;
      // The user may have been quicker.
      _guess(replace: _number.text.isEmpty);
    });
  }

  int? get _last {
    final km = lastKm(widget.past, widget.date);
    return km == null ? null : unitsOf(context).fromKm(km);
  }

  /// Looks for numbers in the box and, to [replace] what the field has, puts
  /// the likeliest there. One typed by hand stays if the box has none.
  void _guess({bool replace = true}) {
    final found = _found;
    final box = _box;
    if (found == null || box == null) return;
    _inBox = guessOdometer(found, box: box, last: _last);
    if (!replace) return;
    if (_inBox.isNotEmpty) {
      _fill(_inBox.first.figure);
    } else if (_number.text == _scanned) {
      _number.clear();
      _scanned = null;
    }
  }

  void _fill(int figure) => _number.text = _scanned = '$figure';

  /// Likely numbers to tap, while the box has none.
  List<OdometerGuess> get _likely {
    final found = _found;
    if (found == null || (_box != null && _inBox.isNotEmpty)) return const [];
    return guessOdometer(found, last: _last).take(4).toList();
  }

  void _pick(OdometerGuess guess, Size photo) {
    // A little room around the digits, the same on all sides.
    final room = guess.place.height * 0.5 * photo.height;
    final place = guess.place;
    setState(() {
      _box = Rect.fromLTRB(
        place.left - room / photo.width,
        place.top - room / photo.height,
        place.right + room / photo.width,
        place.bottom + room / photo.height,
      ).intersect(const Rect.fromLTRB(0, 0, 1, 1));
      _guess();
      _fill(guess.figure);
    });
  }

  Future<void> _use() async {
    final figure = int.tryParse(_number.text);
    if (figure == null) return;
    setState(() => _using = true);
    final box = _box;
    if (box != null) await widget.onBox(box);
    if (mounted) Navigator.of(context).pop(figure);
  }

  String get _hint {
    if (_failed) return "Couldn't read this photo. Type the number below.";
    if (_box == null) {
      return _likely.isEmpty
          ? 'Drag a box around the odometer.'
          : 'Tap the odometer, or drag a box around it.';
    }
    if (_found != null && _inBox.isEmpty) {
      return 'No number found in the box. Move it, or type the number.';
    }
    return 'Wrong spot? Move the box or drag a new one.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = MilewardColors.of(context);
    final units = unitsOf(context);
    final photo = _info?.image;
    final box = _box;
    final reading = _found == null;

    final raw = _number.text;
    final wrong = units.checkOdometer(raw);
    final km = wrong == null ? units.readKm(raw) : null;
    final doubt = km == null
        ? null
        : odometerDoubt(
            km,
            widget.date,
            widget.past.readings,
            car: widget.past.car,
            units: units,
          );
    final others = [
      for (final g in _inBox)
        // Not the marks on the dial that a large box takes in.
        if ('${g.figure}' != raw &&
            '${g.figure}'.length >= '${_inBox.first.figure}'.length - 1)
          g.figure,
    ].take(2);

    return GlassScaffold(
      title: 'Scan the odometer',
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          32 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (photo != null)
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    // The number and the button stay in view under it.
                    maxHeight: MediaQuery.sizeOf(context).height * 0.46,
                  ),
                  child: AspectRatio(
                    aspectRatio: photo.width / photo.height,
                    child: _BoxedPhoto(
                      photo: photo,
                      box: box,
                      likely: _likely,
                      onMoved: (box) => setState(() => _box = box),
                      onPlaced: () => setState(_guess),
                      onPicked: (g) => _pick(
                        g,
                        Size(photo.width.toDouble(), photo.height.toDouble()),
                      ),
                    ),
                  ),
                ),
              )
            else if (!_failed)
              const SizedBox(
                height: 240,
                child: Center(child: CircularProgressIndicator()),
              ),
            const SizedBox(height: 12),
            // Under the photo, which must stay put while a finger is on it.
            Semantics(
              liveRegion: true,
              child: Text(
                _hint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.secondaryLabel,
                ),
              ),
            ),
            const SizedBox(height: 16),
            GlassPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (photo != null && box != null)
                    SizedBox(
                      height: 84,
                      child: CustomPaint(
                        key: const Key('odometer-close-up'),
                        painter: _CloseUp(photo, box),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _number,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: theme.textTheme.headlineMedium,
                          // Keeps the close-up and the button in view.
                          scrollPadding: const EdgeInsets.symmetric(
                            vertical: 120,
                          ),
                          decoration:
                              fieldDeco(
                                'Odometer',
                                suffix: units.distanceUnit,
                              ).copyWith(
                                filled: false,
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                errorText: wrong,
                              ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 4),
                        if (reading)
                          Row(
                            children: [
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Reading the photo…',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          )
                        else if (doubt != null)
                          Semantics(
                            liveRegion: true,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.error_outline_rounded,
                                  size: 18,
                                  color: colors.caution,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    doubt,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (raw.isNotEmpty && raw == _scanned)
                          Text(
                            'Check every digit against the photo.',
                            style: theme.textTheme.bodySmall,
                          ),
                        if (others.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Wrap(
                              spacing: 8,
                              children: [
                                for (final figure in others)
                                  ActionChip(
                                    label: Text('Use $figure instead'),
                                    onPressed: () =>
                                        setState(() => _fill(figure)),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SaveButton(
              label: 'Use this reading',
              saving: _using,
              onPressed: raw.isEmpty || wrong != null ? null : _use,
            ),
          ],
        ),
      ),
    );
  }
}

/// What a finger on the photo is doing.
enum _Drag { move, corner, draw }

/// The photo with everything but [box] dimmed. The box moves and resizes under
/// the finger; a drag elsewhere draws a new one, a tap picks a [likely] number.
class _BoxedPhoto extends StatefulWidget {
  const _BoxedPhoto({
    required this.photo,
    required this.box,
    required this.likely,
    required this.onMoved,
    required this.onPlaced,
    required this.onPicked,
  });

  final ui.Image photo;
  final Rect? box;
  final List<OdometerGuess> likely;
  final ValueChanged<Rect?> onMoved;

  /// The finger was lifted after moving the box.
  final VoidCallback onPlaced;
  final ValueChanged<OdometerGuess> onPicked;

  @override
  State<_BoxedPhoto> createState() => _BoxedPhotoState();
}

class _BoxedPhotoState extends State<_BoxedPhoto> {
  /// How near a corner counts as on it.
  static const _reach = 28.0;

  /// Less than this is a tap.
  static const _still = 10.0;

  int? _finger;
  _Drag _drag = _Drag.draw;
  Offset _from = Offset.zero;
  bool _moved = false;

  /// Where the finger has the box. The widget's own is a frame behind.
  Rect _to = Rect.zero;

  /// The box as the finger came down, and the corner across from the one held.
  Rect? _before;
  Offset _anchor = Offset.zero;

  Size get _size => context.size!;

  Rect _shown(Rect r) => Rect.fromLTRB(
    r.left * _size.width,
    r.top * _size.height,
    r.right * _size.width,
    r.bottom * _size.height,
  );

  Rect _kept(Rect r) => Rect.fromLTRB(
    r.left / _size.width,
    r.top / _size.height,
    r.right / _size.width,
    r.bottom / _size.height,
  );

  void _down(PointerDownEvent e) {
    if (_finger != null) return;
    _finger = e.pointer;
    _from = e.localPosition;
    _moved = false;
    _before = widget.box;
    _drag = _Drag.draw;
    _anchor = _from;
    if (_before == null) return;

    final box = _shown(_before!);
    if (!box.inflate(_reach).contains(_from)) return;
    // The middle always moves it, or a small box would be all corners.
    final across = (_from.dx - box.left) / math.max(box.width, 1);
    final left = across < 0.5;
    final top = _from.dy < box.center.dy;
    final corner = Offset(
      left ? box.left : box.right,
      top ? box.top : box.bottom,
    );
    if ((across < 0.25 || across > 0.75) &&
        (_from - corner).distance <= _reach) {
      _drag = _Drag.corner;
      _anchor = Offset(left ? box.right : box.left, top ? box.bottom : box.top);
      _grip = corner - _from;
    } else {
      _drag = _Drag.move;
    }
  }

  /// From the finger to the corner it holds.
  Offset _grip = Offset.zero;

  void _move(PointerMoveEvent e) {
    if (e.pointer != _finger) return;
    final by = e.localPosition - _from;
    if (!_moved && by.distance < _still) return;
    _moved = true;
    Offset inside(Offset p) =>
        Offset(p.dx.clamp(0, _size.width), p.dy.clamp(0, _size.height));
    final Rect to;
    switch (_drag) {
      case _Drag.move:
        final box = _shown(_before!);
        to = box.shift(
          Offset(
            by.dx.clamp(-box.left, _size.width - box.right),
            by.dy.clamp(-box.top, _size.height - box.bottom),
          ),
        );
      case _Drag.corner:
        to = Rect.fromPoints(_anchor, inside(e.localPosition + _grip));
      case _Drag.draw:
        to = Rect.fromPoints(_anchor, inside(e.localPosition));
    }
    _to = to;
    widget.onMoved(_kept(to));
  }

  void _up(PointerUpEvent e) {
    if (e.pointer != _finger) return;
    _finger = null;
    if (!_moved) return _tap(e.localPosition);
    // Too thin to hold a number: a slip, not a box.
    if (_to.shortestSide < 6) widget.onMoved(_before);
    widget.onPlaced();
  }

  void _cancel(PointerCancelEvent e) {
    if (e.pointer != _finger) return;
    _finger = null;
    if (_moved) widget.onMoved(_before);
  }

  void _tap(Offset at) {
    OdometerGuess? nearest;
    var best = double.infinity;
    for (final g in widget.likely) {
      final place = _shown(g.place);
      final far = (place.center - at).distance;
      if (place.inflate(16).contains(at) && far < best) {
        nearest = g;
        best = far;
      }
    }
    if (nearest != null) widget.onPicked(nearest);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Dashboard photo',
    image: true,
    child: ClipRSuperellipse(
      borderRadius: const BorderRadius.all(Radius.circular(kCardRadius)),
      // Takes every touch at once, so the page doesn't scroll instead.
      child: RawGestureDetector(
        gestures: {
          EagerGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                EagerGestureRecognizer.new,
                (_) {},
              ),
        },
        child: Listener(
          key: const Key('odometer-photo'),
          behavior: HitTestBehavior.opaque,
          onPointerDown: _down,
          onPointerMove: _move,
          onPointerUp: _up,
          onPointerCancel: _cancel,
          child: CustomPaint(
            foregroundPainter: _BoxPainter(widget.box, [
              for (final g in widget.likely) g.place,
            ], Theme.of(context).colorScheme.primary),
            child: RawImage(image: widget.photo, fit: BoxFit.fill),
          ),
        ),
      ),
    ),
  );
}

class _BoxPainter extends CustomPainter {
  const _BoxPainter(this.box, this.likely, this.accent);
  final Rect? box;
  final List<Rect> likely;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    RRect shown(Rect r, double room) => RRect.fromRectAndRadius(
      Rect.fromLTRB(
        r.left * size.width,
        r.top * size.height,
        r.right * size.width,
        r.bottom * size.height,
      ).inflate(room),
      const Radius.circular(5),
    );
    // White on a dark edge shows on any dashboard.
    void outline(RRect r, double width, Color color) {
      canvas.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width + 2
          ..color = const Color(0x80000000),
      );
      canvas.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = color,
      );
    }

    final box = this.box;
    if (box != null) {
      final hole = shown(box, 0);
      canvas.drawDRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.zero),
        hole,
        Paint()..color = const Color(0x80000000),
      );
      outline(hole, 2, Colors.white);
      for (final corner in [
        hole.outerRect.topLeft,
        hole.outerRect.topRight,
        hole.outerRect.bottomLeft,
        hole.outerRect.bottomRight,
      ]) {
        canvas.drawCircle(corner, 6, Paint()..color = Colors.white);
        canvas.drawCircle(corner, 4, Paint()..color = accent);
      }
    }
    for (final place in likely) {
      outline(shown(place, 4), 2, Colors.white);
    }
  }

  @override
  bool shouldRepaint(_BoxPainter old) =>
      old.box != box || old.likely != likely || old.accent != accent;
}

/// The part of the photo in [box], as large as fits, with what is around it
/// filling the rest.
class _CloseUp extends CustomPainter {
  const _CloseUp(this.photo, this.box);
  final ui.Image photo;
  final Rect box;

  @override
  void paint(Canvas canvas, Size size) {
    final part = Rect.fromLTRB(
      box.left * photo.width,
      box.top * photo.height,
      box.right * photo.width,
      box.bottom * photo.height,
    );
    if (part.isEmpty) return;
    final scale = math.min(size.width / part.width, size.height / part.height);
    canvas
      ..clipRect(Offset.zero & size)
      ..drawColor(Colors.black, BlendMode.src)
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-part.center.dx, -part.center.dy)
      ..drawImage(
        photo,
        Offset.zero,
        Paint()..filterQuality = FilterQuality.medium,
      );
  }

  @override
  bool shouldRepaint(_CloseUp old) => old.photo != photo || old.box != box;
}
