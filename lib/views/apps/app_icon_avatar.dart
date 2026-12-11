import 'dart:convert';
import 'dart:typed_data';

import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppIconAvatar extends StatelessWidget {
  static final Map<String, Uint8List> _decodedCache = {};

  final String name;
  final String? localIcon;
  final String? fallbackSvg;
  final double size;

  const AppIconAvatar({
    super.key,
    required this.name,
    this.localIcon,
    this.fallbackSvg,
    this.size = 40,
  });

  static Uint8List? _decodeDataUri(String? uri) {
    if (uri == null || uri.isEmpty) {
      return null;
    }
    final cached = _decodedCache[uri];
    if (cached != null) {
      return cached;
    }
    final comma = uri.indexOf(',');
    if (comma < 0) {
      return null;
    }
    try {
      final bytes = base64Decode(uri.substring(comma + 1));
      if (_decodedCache.length > 160) {
        _decodedCache.clear();
      }
      _decodedCache[uri] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  static String _initials(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return 'A';
    }
    final parts = trimmed.split(RegExp(r'[\s._-]+'));
    if (parts.length >= 2 &&
        parts[0].isNotEmpty &&
        parts[1].isNotEmpty &&
        parts[0].codeUnitAt(0) < 128 &&
        parts[1].codeUnitAt(0) < 128) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return trimmed.substring(0, 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.26);
    final localBytes = _decodeDataUri(localIcon);
    if (localBytes != null) {
      return ClipRSuperellipse(
        borderRadius: radius,
        child: Image.memory(
          localBytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
          gaplessPlayback: true,
        ),
      );
    }
    final svgBytes = _decodeDataUri(fallbackSvg);
    if (svgBytes != null) {
      return ClipRSuperellipse(
        borderRadius: radius,
        child: SvgPicture.memory(
          svgBytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }
    final colorScheme = context.colorScheme;
    final palette = [
      (colorScheme.primaryContainer, colorScheme.onPrimaryContainer),
      (colorScheme.secondaryContainer, colorScheme.onSecondaryContainer),
      (colorScheme.tertiaryContainer, colorScheme.onTertiaryContainer),
      (colorScheme.successContainer, colorScheme.onSuccessContainer),
    ];
    final hash = name.toLowerCase().codeUnits.fold<int>(0, (a, b) => a + b);
    final pair = palette[hash % palette.length];
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: pair.$1,
        shape: RoundedSuperellipseBorder(borderRadius: radius),
      ),
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Text(
            _initials(name),
            style: AppTextStyle.subheadline
                .of(context, emphasized: true)
                .copyWith(color: pair.$2, fontSize: size * 0.36),
          ),
        ),
      ),
    );
  }
}
