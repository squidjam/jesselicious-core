import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../state/fit_state.dart';
import '../theme/app_colors.dart';

const kDefaultBanner = AssetImage('assets/img/banner_default.jpg');

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: fit, builder: (context, _) => _avatar(context));

  Widget _avatar(BuildContext context) {
    final gc = context.gc;
    final bytes = fit.profilePhoto;
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: gc.bgRaised, shape: BoxShape.circle),
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: gc.border),
      ),
      child: bytes == null
          ? DefaultProfileAvatar(size: size)
          : Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true),
    );
  }
}

class DefaultProfileAvatar extends StatelessWidget {
  const DefaultProfileAvatar({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) {
    final gc = context.gc;
    return SizedBox.square(
      dimension: size,
      child: ColoredBox(
        color: gc.tealSoft,
        child: SvgPicture.asset(
          'assets/img/profile_default.svg',
          width: size,
          height: size,
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(gc.teal, BlendMode.srcIn),
        ),
      ),
    );
  }
}
