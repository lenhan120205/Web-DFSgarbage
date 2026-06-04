import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';

Widget buildGoogleMapsEmbed({
  required String viewType,
  required String embedUrl,
}) {
  final isSupportedPlatform =
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  if (!isSupportedPlatform) {
    return const Center(
      child: Text('Google Maps embed is available on web, Android, and iOS.'),
    );
  }

  return _GoogleMapsWebView(
    key: ValueKey(viewType),
    embedUrl: embedUrl,
  );
}

class _GoogleMapsWebView extends StatefulWidget {
  final String embedUrl;

  const _GoogleMapsWebView({
    super.key,
    required this.embedUrl,
  });

  @override
  State<_GoogleMapsWebView> createState() => _GoogleMapsWebViewState();
}

class _GoogleMapsWebViewState extends State<_GoogleMapsWebView> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(const Color(0x00000000))
          ..loadRequest(Uri.parse(widget.embedUrl));
  }

  @override
  void didUpdateWidget(covariant _GoogleMapsWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.embedUrl != widget.embedUrl) {
      _controller.loadRequest(Uri.parse(widget.embedUrl));
    }
  }

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(controller: _controller);
  }
}
