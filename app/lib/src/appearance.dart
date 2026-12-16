import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum RadarThemeId { violet, ocean, rose, sunset }

/// A theme is a set of semantic tokens shared by Flutter and the map renderer.
@immutable
class RadarPalette extends ThemeExtension<RadarPalette> {
  const RadarPalette(this.id);
  final RadarThemeId id;
  String get label => switch (id) {
    RadarThemeId.violet => 'Vijolična',
    RadarThemeId.ocean => 'Ocean',
    RadarThemeId.rose => 'Rožnata',
    RadarThemeId.sunset => 'Sončni zahod',
  };
  Color get accent => switch (id) {
    RadarThemeId.violet => const Color(0xFFA878FF),
    RadarThemeId.ocean => const Color(0xFF53D9E7),
    RadarThemeId.rose => const Color(0xFFFF82BC),
    RadarThemeId.sunset => const Color(0xFFFFB972),
  };
  Color get background =>
      Color.alphaBlend(accent.withValues(alpha: .025), const Color(0xFF080B14));
  Color get surface =>
      Color.alphaBlend(accent.withValues(alpha: .06), const Color(0xFF111623));
  Color get raised =>
      Color.alphaBlend(accent.withValues(alpha: .12), const Color(0xFF151B2A));
  Color get line =>
      Color.alphaBlend(accent.withValues(alpha: .20), const Color(0xFF252A39));
  Color get muted =>
      Color.alphaBlend(accent.withValues(alpha: .12), const Color(0xFFA7ACBD));
  Color get glow => Color.alphaBlend(accent.withValues(alpha: .16), background);
  String get mapGround => switch (id) {
    RadarThemeId.violet => '#24243f',
    RadarThemeId.ocean => '#173539',
    RadarThemeId.rose => '#38263b',
    RadarThemeId.sunset => '#39303b',
  };
  String get mapPark => switch (id) {
    RadarThemeId.violet => '#426253',
    RadarThemeId.ocean => '#347369',
    RadarThemeId.rose => '#586b57',
    RadarThemeId.sunset => '#65734b',
  };
  String get mapWater => switch (id) {
    RadarThemeId.violet => '#367e9b',
    RadarThemeId.ocean => '#267c9c',
    RadarThemeId.rose => '#5d72a9',
    RadarThemeId.sunset => '#687da4',
  };
  List<String> get buildingWalls => switch (id) {
    RadarThemeId.violet => [
      '#a390d7',
      '#6988b5',
      '#cb8fbd',
      '#699eaa',
      '#b69fbf',
      '#b89c7e',
    ],
    RadarThemeId.ocean => [
      '#6fb9c0',
      '#779bc6',
      '#9ac2ad',
      '#89a9cf',
      '#ceac91',
      '#91b5bd',
    ],
    RadarThemeId.rose => [
      '#cd91ba',
      '#a88dc5',
      '#d2a197',
      '#8ca8ba',
      '#bb8d9f',
      '#bdabd1',
    ],
    RadarThemeId.sunset => [
      '#dcaa82',
      '#bd8898',
      '#d7bd93',
      '#9c98bd',
      '#bda68b',
      '#a8b7a3',
    ],
  };
  List<String> get buildingRoofs => switch (id) {
    RadarThemeId.violet => [
      '#706499',
      '#456181',
      '#93658a',
      '#467581',
      '#82748e',
      '#806e65',
    ],
    RadarThemeId.ocean => [
      '#4b8c94',
      '#536c91',
      '#699680',
      '#58768e',
      '#99735f',
      '#62868f',
    ],
    RadarThemeId.rose => [
      '#965d8e',
      '#755e93',
      '#a07576',
      '#5e7b90',
      '#875c79',
      '#8e7ba0',
    ],
    RadarThemeId.sunset => [
      '#a67a60',
      '#88596e',
      '#a18c69',
      '#6c6388',
      '#8d7964',
      '#778569',
    ],
  };
  @override
  RadarPalette copyWith({RadarThemeId? id}) => RadarPalette(id ?? this.id);
  @override
  RadarPalette lerp(covariant RadarPalette? other, double t) =>
      t < .5 || other == null ? this : other;
}

extension RadarAppearance on BuildContext {
  RadarPalette get palette =>
      Theme.of(this).extension<RadarPalette>() ??
      const RadarPalette(RadarThemeId.violet);
}

ThemeData buildRadarTheme(RadarPalette palette) => ThemeData(
  brightness: Brightness.dark,
  useMaterial3: true,
  fontFamily: 'SpaceGrotesk',
  extensions: [palette],
  scaffoldBackgroundColor: palette.background,
  colorScheme: ColorScheme.dark(
    primary: palette.accent,
    secondary: palette.accent,
    surface: palette.surface,
    onSurface: Color(0xFFF4F2FF),
    onSurfaceVariant: palette.muted,
    error: Color(0xFFFF93AD),
  ),
  bottomSheetTheme: BottomSheetThemeData(backgroundColor: palette.surface),
  textTheme: TextTheme(
    bodyMedium: TextStyle(fontSize: 14, height: 1.5),
    bodyLarge: TextStyle(fontSize: 16, height: 1.5),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: palette.surface,
    hintStyle: TextStyle(color: palette.muted),
    contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 18),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: palette.line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: palette.line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: palette.accent, width: 1.5),
    ),
    errorMaxLines: 3,
  ),
);

class AppearanceStore extends ChangeNotifier {
  AppearanceStore([this._preferences]) {
    final saved = _preferences?.getString('appearance.theme');
    _selected =
        RadarThemeId.values.where((id) => id.name == saved).firstOrNull ??
        RadarThemeId.violet;
  }
  final SharedPreferences? _preferences;
  late RadarThemeId _selected;
  RadarThemeId get selected => _selected;
  RadarPalette get palette => RadarPalette(_selected);

  Future<void> select(RadarThemeId id) async {
    if (id == _selected) return;
    if (_preferences != null &&
        !await _preferences.setString('appearance.theme', id.name)) {
      throw StateError('Teme ni mogoče shraniti. Poskusi znova.');
    }
    _selected = id;
    notifyListeners();
  }
}

class AppearanceScope extends InheritedNotifier<AppearanceStore> {
  const AppearanceScope({
    super.key,
    required AppearanceStore store,
    required super.child,
  }) : super(notifier: store);
  static AppearanceStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppearanceScope>()!.notifier!;
}

class ThemePickerButton extends StatelessWidget {
  const ThemePickerButton({super.key});
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Spremeni temo',
    key: const Key('theme-picker'),
    onPressed: () => showThemePicker(context),
    icon: Icon(Icons.palette_outlined, color: context.palette.accent),
  );
}

void showThemePicker(BuildContext context) {
  final store = AppearanceScope.of(context);
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => ListenableBuilder(
      listenable: store,
      builder: (context, _) => Theme(
        data: buildRadarTheme(store.palette),
        child: Material(
          color: store.palette.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 2, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 18),
                    const Text(
                      'Tvoj svet. Tvoja barva.',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Izberi vzdušje aplikacije in zemljevida.'),
                    const SizedBox(height: 20),
                    for (final id in RadarThemeId.values)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: ListTile(
                          key: Key('theme-${id.name}'),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          selected: store.selected == id,
                          selectedTileColor: RadarPalette(id).accent
                              .withValues(alpha: .1),
                          leading: CircleAvatar(
                            radius: 14,
                            backgroundColor: RadarPalette(id).accent,
                          ),
                          title: Text(RadarPalette(id).label),
                          trailing: store.selected == id
                              ? Icon(
                                  Icons.check_circle_rounded,
                                  color: RadarPalette(id).accent,
                                )
                              : null,
                          onTap: () async {
                            try {
                              await store.select(id);
                            } on Object {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Teme ni mogoče shraniti. Poskusi znova.',
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      ),
                    const SizedBox(height: 10),
                    const Text(
                      'Barva tvojega karakterja ostane enaka.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
