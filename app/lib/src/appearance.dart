import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum RadarThemeId { violet, sunset, viceCity, monochrome, ocean, rose }

/// Shared, deliberately restrained material palettes. Character identity is separate.
@immutable
class RadarPalette extends ThemeExtension<RadarPalette> {
  const RadarPalette(this.id);
  final RadarThemeId id;
  String get label => switch (id) {
    RadarThemeId.violet => 'Glass Purple',
    RadarThemeId.sunset => 'Sunset',
    RadarThemeId.viceCity => 'Vice City',
    RadarThemeId.monochrome => 'Monochrome',
    RadarThemeId.ocean => 'Ocean',
    RadarThemeId.rose => 'Rožnata',
  };
  Color get accent => switch (id) {
    RadarThemeId.violet => const Color(0xFFB39BE8),
    RadarThemeId.sunset => const Color(0xFFFFB08E),
    RadarThemeId.viceCity => const Color(0xFF79DAD2),
    RadarThemeId.monochrome => const Color(0xFFCAD0D8),
    RadarThemeId.ocean => const Color(0xFF53D9E7),
    RadarThemeId.rose => const Color(0xFFFF82BC),
  };
  Color get background => id == RadarThemeId.monochrome
      ? const Color(0xFF0D0F12)
      : Color.alphaBlend(
          accent.withValues(alpha: .025),
          const Color(0xFF080B14),
        );
  Color get surface => id == RadarThemeId.monochrome
      ? const Color(0xFF191C21)
      : Color.alphaBlend(
          accent.withValues(alpha: .06),
          const Color(0xFF111623),
        );
  Color get raised => id == RadarThemeId.monochrome
      ? const Color(0xFF24282E)
      : Color.alphaBlend(
          accent.withValues(alpha: .12),
          const Color(0xFF151B2A),
        );
  Color get line => id == RadarThemeId.monochrome
      ? const Color(0xFF3B4149)
      : Color.alphaBlend(
          accent.withValues(alpha: .20),
          const Color(0xFF252A39),
        );
  Color get muted => id == RadarThemeId.monochrome
      ? const Color(0xFFA8AEB7)
      : Color.alphaBlend(
          accent.withValues(alpha: .12),
          const Color(0xFFA7ACBD),
        );
  Color get glow => Color.alphaBlend(accent.withValues(alpha: .16), background);
  String get mapGround => switch (id) {
    RadarThemeId.violet => '#24243f',
    RadarThemeId.sunset => '#252139',
    RadarThemeId.viceCity => '#22293f',
    RadarThemeId.monochrome => '#30343a',
    RadarThemeId.ocean => '#173539',
    RadarThemeId.rose => '#38263b',
  };
  String get mapPark => switch (id) {
    RadarThemeId.violet => '#43575b',
    RadarThemeId.sunset => '#555f59',
    RadarThemeId.viceCity => '#3f6863',
    RadarThemeId.monochrome => '#454b52',
    RadarThemeId.ocean => '#347369',
    RadarThemeId.rose => '#586b57',
  };
  String get mapWater => switch (id) {
    RadarThemeId.violet => '#455d83',
    RadarThemeId.sunset => '#414e78',
    RadarThemeId.viceCity => '#347b99',
    RadarThemeId.monochrome => '#59626c',
    RadarThemeId.ocean => '#267c9c',
    RadarThemeId.rose => '#5d72a9',
  };
  String get mapLight => switch (id) {
    RadarThemeId.violet => '#f1ecff',
    RadarThemeId.sunset => '#fff0e3',
    RadarThemeId.viceCity => '#e9ffff',
    RadarThemeId.monochrome => '#ffffff',
    _ => '#f4f3f5',
  };
  List<String> get buildingWalls => switch (id) {
    RadarThemeId.violet => [
      '#8e80b6',
      '#a496c6',
      '#827db3',
      '#b5a2c8',
      '#7794b8',
      '#99a6ca',
      '#c0a2bb',
      '#958ab5',
    ],
    RadarThemeId.sunset => [
      '#b46a88',
      '#d59091',
      '#d8a07f',
      '#bc7972',
      '#a47a9f',
      '#7e7fa8',
      '#deb38d',
      '#9c6f8c',
    ],
    RadarThemeId.viceCity => [
      '#72b8be',
      '#91c9ca',
      '#be84af',
      '#d49ebb',
      '#9298ce',
      '#c2b0d8',
      '#80a9c6',
      '#dfb8cb',
    ],
    RadarThemeId.monochrome => [
      '#9096a0',
      '#adb3bc',
      '#7e8792',
      '#bbc0c7',
      '#9da5ae',
      '#cbd0d5',
      '#86909c',
      '#a6acb5',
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
  };
  List<String> get buildingRoofs => buildingWalls
      .map((hex) {
        final material = HSLColor.fromColor(
          Color(int.parse('ff${hex.substring(1)}', radix: 16)),
        );
        final roof = material
            .withLightness((material.lightness - .12).clamp(.15, .8))
            .toColor();
        return '#${(roof.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
      })
      .toList(growable: false);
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
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .86,
    ),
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
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 7),
                            child: Wrap(
                              spacing: 3,
                              runSpacing: 3,
                              children: [
                                for (final hex in RadarPalette(
                                  id,
                                ).buildingWalls)
                                  Container(
                                    width: 14,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: Color(
                                        int.parse(
                                          'ff${hex.substring(1)}',
                                          radix: 16,
                                        ),
                                      ),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                              ],
                            ),
                          ),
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
