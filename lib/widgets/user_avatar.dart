import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Round profile picture. Shows (in this order): a just-picked photo,
/// the saved photo from its link, or the first letter of the name.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.localBytes,
    this.radius = 32,
  });

  final String name;
  final String? photoUrl;
  final Uint8List? localBytes;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final ImageProvider? image = localBytes != null
        ? MemoryImage(localBytes!)
        : (photoUrl != null ? NetworkImage(photoUrl!) : null);
    return CircleAvatar(
      radius: radius,
      backgroundImage: image,
      child: image == null
          ? Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),
              style: TextStyle(fontSize: radius * 0.8),
            )
          : null,
    );
  }
}
