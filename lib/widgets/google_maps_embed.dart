import 'package:flutter/widgets.dart';

import 'google_maps_embed_stub.dart'
    if (dart.library.io) 'google_maps_embed_io.dart'
    if (dart.library.html) 'google_maps_embed_web.dart';

class GoogleMapsEmbed extends StatelessWidget {
  final String viewType;
  final String embedUrl;

  const GoogleMapsEmbed({
    super.key,
    required this.viewType,
    required this.embedUrl,
  });

  @override
  Widget build(BuildContext context) {
    return buildGoogleMapsEmbed(
      viewType: viewType,
      embedUrl: embedUrl,
    );
  }
}
