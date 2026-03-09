import 'package:flutter/material.dart';
import 'package:squreinfotech_test/core/utils/AppColors.dart';
import 'package:squreinfotech_test/core/utils/AppStrings.dart';
import 'package:squreinfotech_test/model/PeopleModel.dart';

class CharacterDetailModal extends StatefulWidget {
  final Result character;

  const CharacterDetailModal({super.key, required this.character});

  static Future<void> show(BuildContext context, Result character) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) => CharacterDetailModal(character: character),
    );
  }

  @override
  State<CharacterDetailModal> createState() => _CharacterDetailModalState();
}

class _CharacterDetailModalState extends State<CharacterDetailModal>
    with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;
  late final AnimationController _glowController;
  late final Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fadeAnim =
        CurvedAnimation(parent: _entryController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _entryController, curve: Curves.easeOutCubic));

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.3, end: 1.0).animate(
        CurvedAnimation(parent: _glowController, curve: Curves.easeInOut));

    _entryController.forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ch = widget.character;
    final screenHeight = MediaQuery.of(context).size.height;

    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: Container(
          constraints: BoxConstraints(maxHeight: screenHeight * 0.85),
          decoration: const BoxDecoration(
            color: AppColor.bgModal,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 24,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHandle(),
              _buildHeader(ch),
              const Divider(color: AppColor.dividerColor, height: 1),
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  child: Column(
                    children: [
                      _buildInfoGrid(ch),
                      const SizedBox(height: 20),
                      _buildAdditionalSection(ch),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHandle() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColor.dividerColor,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  Widget _buildHeader(Result ch) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _glowAnim,
            builder: (_, __) => Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColor.primaryColor, AppColor.primaryDark],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColor.primaryColor
                        .withValues(alpha: 0.3 * _glowAnim.value),
                    blurRadius: 12 * _glowAnim.value,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  ch.avatarInitial,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColor.textOnPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ch.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColor.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppColor.primaryColor.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    ch.gender.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColor.primaryColor,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoGrid(Result ch) {
    final filmLabel =
        '${ch.filmCount} ${ch.filmCount == 1 ? AppStrings.labelFilm : AppStrings.labelFilms}';

    final items = [
      _InfoItem(
        icon: Icons.height_rounded,
        label: AppStrings.labelHeight,
        value: ch.heightInMeters,
        color: AppColor.infoColor,
      ),
      _InfoItem(
        icon: Icons.monitor_weight_outlined,
        label: AppStrings.labelMass,
        value: ch.massInKg,
        color: AppColor.primaryColor,
      ),
      _InfoItem(
        icon: Icons.cake_outlined,
        label: AppStrings.labelBirthYear,
        value: ch.birthYear,
        color: AppColor.warningColor,
      ),
      _InfoItem(
        icon: Icons.calendar_today_outlined,
        label: AppStrings.labelDateAdded,
        value: ch.formattedCreatedDate,
        color: AppColor.successColor,
      ),
      _InfoItem(
        icon: Icons.movie_outlined,
        label: AppStrings.labelFilms,
        value: filmLabel,
        color: AppColor.accentColor,
      ),
      _InfoItem(
        icon: Icons.wc_outlined,
        label: AppStrings.labelGender,
        value: ch.gender == AppStrings.genderNa
            ? AppStrings.genderDisplayNa
            : _capitalize(ch.gender),
        color: AppColor.primaryDark,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.2,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) {
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 280 + i * 70),
          curve: Curves.easeOutBack,
          builder: (_, val, child) => Transform.scale(
            scale: val,
            child: Opacity(opacity: val.clamp(0.0, 1.0), child: child),
          ),
          child: _buildInfoCard(items[i]),
        );
      },
    );
  }

  Widget _buildInfoCard(_InfoItem item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColor.bgCardLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: item.color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(item.icon, color: item.color, size: 17),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColor.textSecondary,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.value,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColor.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalSection(Result ch) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.bgCardLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            AppStrings.additionalInfo,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: AppColor.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          _buildAdditionalRow(
              Icons.palette_outlined, AppStrings.labelHairColor, ch.hairColor),
          _buildAdditionalRow(
              Icons.face_outlined, AppStrings.labelSkinColor, ch.skinColor),
          _buildAdditionalRow(
              Icons.remove_red_eye_outlined, AppStrings.labelEyeColor, ch.eyeColor),
          if (ch.starships.isNotEmpty)
            _buildAdditionalRow(Icons.rocket_launch_outlined,
                AppStrings.labelStarships, '${ch.starships.length}'),
          if (ch.vehicles.isNotEmpty)
            _buildAdditionalRow(Icons.directions_car_outlined,
                AppStrings.labelVehicles, '${ch.vehicles.length}'),
        ],
      ),
    );
  }

  Widget _buildAdditionalRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColor.textSecondary),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              color: AppColor.textSecondary,
              fontSize: 13,
            ),
          ),
          const Spacer(),
          Text(
            _capitalize(value),
            style: const TextStyle(
              color: AppColor.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}

class _InfoItem {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
}
