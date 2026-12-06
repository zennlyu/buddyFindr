import 'package:followcat/base_widget/f_appbar.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebPage extends StatefulWidget {
  final String? initialUrl;
  final String? title;
  const WebPage({this.initialUrl, this.title, Key? key}) : super(key: key);

  @override
  State<WebPage> createState() => _WebPageState();
}

class _WebPageState extends State<WebPage> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.initialUrl ?? 'http://www.followcat.us'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: FAppBar(title: widget.title ?? '用户协议及隐私政策'),
      body: WebViewWidget(controller: _controller),
    );
  }
}
