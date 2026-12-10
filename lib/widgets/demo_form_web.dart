import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

class DemoForm extends StatelessWidget {
  const DemoForm({super.key});

  @override
  Widget build(BuildContext context) => HtmlElementView.fromTagName(
    tagName: 'iframe',
    onElementCreated: (element) {
      final frame = element as web.HTMLIFrameElement;
      frame
        ..src = 'contact.html'
        ..title = 'Modulo di richiesta demo Autify'
        ..loading = 'lazy';
      frame.style
        ..border = '0'
        ..width = '100%'
        ..height = '100%';
    },
  );
}
