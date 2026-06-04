// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';

final Set<String> _registeredGoogleMapViews = <String>{};

Widget buildGoogleMapsEmbed({
  required String viewType,
  required String embedUrl,
}) {
  if (_registeredGoogleMapViews.add(viewType)) {
    ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      return html.IFrameElement()
        ..src = embedUrl
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.pointerEvents = 'none'
        ..setAttribute('loading', 'lazy')
        ..setAttribute('allowfullscreen', 'true')
        ..setAttribute('referrerpolicy', 'no-referrer-when-downgrade');
    });
  }

  return HtmlElementView(
    key: ValueKey(viewType),
    viewType: viewType,
  );
}
