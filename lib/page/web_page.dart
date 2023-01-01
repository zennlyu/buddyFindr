import 'package:followcat/base_widget/f_appbar.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebPage extends StatelessWidget {
  final String initialUrl;
  final String title;
  const WebPage({this.initialUrl, this.title, Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: FAppBar(title: title ?? '用户协议及隐私政策'),
      body: WebView(
        initialUrl: initialUrl ?? 'http://www.followcat.us',
      ),
    );
  }
}
