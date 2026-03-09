import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:squreinfotech_test/core/utils/AppColors.dart';
import 'package:squreinfotech_test/core/utils/AppStrings.dart';
import 'package:squreinfotech_test/model/PeopleModel.dart';
import 'package:squreinfotech_test/screen/DashBoard/widgets/CharacterDetailModal.dart';

class CharacterCard extends StatefulWidget {
  final Result character;
  final int index;

  const CharacterCard({
    super.key,
    required this.character,
    required this.index,
  });

  @override
  State<CharacterCard> createState() => _CharacterCardState();
}

class _CharacterCardState extends State<CharacterCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;
  late final Animation<double> _scaleAnim;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    setState(() => _pressed = true);
    _pressController.forward();
    HapticFeedback.lightImpact();
  }

  void _onTapUp(TapUpDetails _) {
    _pressController.reverse();
    setState(() => _pressed = false);
    CharacterDetailModal.show(context, widget.character);
  }

  void _onTapCancel() {
    _pressController.reverse();
    setState(() => _pressed = false);
  }

  List<Color> _avatarGradient(String name) {
    final int code = name.codeUnits.fold(0, (a, b) => a + b);
    const palettes = [
      [Color(0xFF00897B), Color(0xFF26A69A)],
      [Color(0xFF039BE5), Color(0xFF4FC3F7)],
      [Color(0xFF43A047), Color(0xFF81C784)],
      [Color(0xFF8E24AA), Color(0xFFCE93D8)],
      [Color(0xFFFB8C00), Color(0xFFFFCC80)],
      [Color(0xFFE53935), Color(0xFFEF9A9A)],
    ];
    return palettes[code % palettes.length];
  }

  String _genderIcon(String gender) {
    switch (gender.toLowerCase()) {
      case AppStrings.genderMale:
        return AppStrings.genderIconMale;
      case AppStrings.genderFemale:
        return AppStrings.genderIconFemale;
      default:
        return AppStrings.genderIconOther;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ch = widget.character;
    final gradient = _avatarGradient(ch.name);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 250 + (widget.index % 10) * 55),
      curve: Curves.easeOutCubic,
      builder: (_, val, child) => Transform.translate(
        offset: Offset(0, 20 * (1 - val)),
        child: Opacity(opacity: val, child: child),
      ),
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: ScaleTransition(
          scale: _scaleAnim,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AppColor.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _pressed
                    ? AppColor.primaryColor.withValues(alpha: 0.5)
                    : AppColor.dividerColor,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: _pressed
                      ? AppColor.primaryColor.withValues(alpha: 0.12)
                      : Colors.black.withValues(alpha: 0.06),
                  blurRadius: _pressed ? 16 : 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: gradient,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        ch.avatarInitial,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                ch.name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              _genderIcon(ch.gender),
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppColor.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            _tag(Icons.height_rounded, ch.heightInMeters,
                                AppColor.infoColor),
                            _tag(Icons.movie_outlined,
                                '${ch.filmCount} ${AppStrings.labelFilms}',
                                AppColor.primaryColor),
                            _tag(Icons.cake_outlined, ch.birthYear,
                                AppColor.warningColor),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: _pressed
                        ? AppColor.primaryColor
                        : AppColor.textSecondary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tag(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
