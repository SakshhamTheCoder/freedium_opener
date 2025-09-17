import 'package:flutter/material.dart';
import 'dart:async';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() => runApp(FreediumOpener());

class FreediumOpener extends StatefulWidget {
  const FreediumOpener({super.key});

  @override
  _FreediumOpenerState createState() => _FreediumOpenerState();
}

class _FreediumOpenerState extends State<FreediumOpener> {
  late StreamSubscription _intentSub;
  String? _sharedLink;

  @override
  void initState() {
    super.initState();

    _intentSub = ReceiveSharingIntent.instance.getMediaStream().listen(
      (List<SharedMediaFile> value) {
        if (value.isNotEmpty && value.first.type == SharedMediaType.text) {
          setState(() {
            _sharedLink = _convertToFreedium(value.first.path);
          });
        }
      },
      onError: (err) {
        print("getMediaStream error: $err");
      },
    );

    ReceiveSharingIntent.instance.getInitialMedia().then((List<SharedMediaFile> value) {
      if (value.isNotEmpty && value.first.type == SharedMediaType.text) {
        setState(() {
          _sharedLink = _convertToFreedium(value.first.path);
        });

        ReceiveSharingIntent.instance.reset();
      }
    });
  }

  @override
  void dispose() {
    _intentSub.cancel();
    super.dispose();
  }

  String? _convertToFreedium(String text) {
    int idx = text.lastIndexOf('https');
    if (idx == -1) return null;

    int endIdx = text.indexOf(RegExp(r'[\s"\"]'), idx);
    String url = (endIdx == -1) ? text.substring(idx) : text.substring(idx, endIdx);

    if (url.contains('medium.com')) {
      url = url.replaceFirst('medium.com', 'freedium.cfd');
      return url;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Freedium Opener",
      home: Scaffold(
        appBar: AppBar(title: const Text("Freedium Opener")),
        body: _sharedLink == null
            ? const Center(child: Text("Share a Medium link to open it here."))
            : WebViewWidget(
                controller: WebViewController()
                  ..setJavaScriptMode(JavaScriptMode.unrestricted)
                  ..loadRequest(Uri.parse(_sharedLink!)),
              ),
      ),
    );
  }
}
