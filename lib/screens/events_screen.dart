import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../utils/clevertap_webview_bridge.dart'; // Import the bridge

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  late final WebViewController _webViewController;
  final String _webViewUrl = "https://shim-byte.github.io/ct-webview-tester"; // Replace with your actual URL

  // *** This is the name your JavaScript in the WebView will use ***
  // For example, if your web page uses `window.CleverTap.pushEvent(...)`,
  // set this to "CleverTap".
  final String _targetJavaScriptInterfaceName = "CleverTap"; // Or "your_variable_name_here"

  late CleverTapWebViewBridge _cleverTapBridge;
  double _progress = 0;
  bool _pageLoaded = false;

  @override
  void initState() {
    super.initState();
    

    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000)) // Optional: transparent background
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (mounted) {
              setState(() {
                _progress = progress / 100;
              });
            }
          },
          onPageStarted: (String url) {
            if (mounted) {
              setState(() {
                _progress = 0;
                _pageLoaded = false;
              });
            }
            debugPrint('EventsScreen: Page started loading: $url');
          },
          onPageFinished: (String url) {
            if (mounted) {
              setState(() {
                _progress = 1.0;
                _pageLoaded = true;
              });
              // Inject the bridge now that the page is loaded
              _cleverTapBridge.injectBridge();
            }
            debugPrint('EventsScreen: Page finished loading: $url');
          },
          onWebResourceError: (WebResourceError error) {
            // Log or display a user-friendly error
            debugPrint('''
EventsScreen: Page resource error:
  code: ${error.errorCode}
  description: ${error.description}
  errorType: ${error.errorType}
  isForMainFrame: ${error.isForMainFrame}
            ''');
          },
          onNavigationRequest: (NavigationRequest request) {
            // Implement navigation restrictions if needed for security
            // For example, only allow navigation to your trusted domains:
            // if (!request.url.startsWith('https://your-trusted-domain.com')) {
            //   debugPrint('EventsScreen: Blocking navigation to ${request.url}');
            //   return NavigationDecision.prevent;
            // }
            debugPrint('EventsScreen: Allowing navigation to ${request.url}');
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(_webViewUrl));

    // Initialize the CleverTap WebView Bridge
    _cleverTapBridge = CleverTapWebViewBridge(
      webViewController: _webViewController,
      javascriptInterfaceName: _targetJavaScriptInterfaceName,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Events WebView'),
        bottom: (_progress < 1.0 && _progress > 0.0) // Show only during loading
            ? PreferredSize(
                preferredSize: const Size.fromHeight(4.0),
                child: LinearProgressIndicator(
                  value: _progress,
                  backgroundColor: Theme.of(context).colorScheme.surface.withOpacity(0.5),
                  valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary),
                ),
              )
            : null,
      ),
      body: WebViewWidget(controller: _webViewController),
      // floatingActionButton: FloatingActionButton( // For testing injection if needed
      //   onPressed: () {
      //     if (_pageLoaded) {
      //       _cleverTapBridge.injectBridge();
      //       ScaffoldMessenger.of(context).showSnackBar(
      //         const SnackBar(content: Text('Re-injected CleverTap Bridge')),
      //       );
      //     } else {
      //       ScaffoldMessenger.of(context).showSnackBar(
      //         const SnackBar(content: Text('Page not loaded yet')),
      //       );
      //     }
      //   },
      //   tooltip: 'Re-inject Bridge',
      //   child: const Icon(Icons.refresh),
      // ),
    );
  }
}