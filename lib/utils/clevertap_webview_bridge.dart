import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:clevertap_plugin/clevertap_plugin.dart';

/// Manages a JavaScript bridge for CleverTap that mirrors the native Android SDK's web interface.
///
/// This class injects a JavaScript object into the WebView that has the same method
/// signatures as the ones documented for the native Android CleverTap bridge. This allows
/// for consistent JavaScript code across both native Android and Flutter platforms.
class CleverTapWebViewBridge {
  final WebViewController _webViewController;
  final String _javascriptInterfaceName;
  final String _flutterChannelName;

  /// Creates a CleverTap WebView Bridge.
  ///
  /// Parameters:
  ///   [webViewController]: The `WebViewController` for the WebView.
  ///   [javascriptInterfaceName]: The name of the JavaScript object that will be
  ///     exposed in the WebView (e.g., "CleverTap", "ctBridge"). This is the
  ///     `your_variable_name_here` from the CleverTap documentation.
  ///     Defaults to "CleverTap".
  ///   [flutterChannelName]: The internal name for the JavascriptChannel.
  ///     Defaults to "CTFlutterInterface".
  CleverTapWebViewBridge({
    required WebViewController webViewController,
    String javascriptInterfaceName = 'CleverTap', // A more common name
    String flutterChannelName = 'CTFlutterInterface',
  })  : _webViewController = webViewController,
        _javascriptInterfaceName = javascriptInterfaceName,
        _flutterChannelName = flutterChannelName {
    _setupJavascriptChannel();
  }

  void _setupJavascriptChannel() {
    _webViewController.addJavaScriptChannel(
      _flutterChannelName,
      onMessageReceived: _handleJavaScriptMessage,
    );
  }

  /// Injects the JavaScript bridge object into the WebView.
  ///
  /// This method should be called after the web page has finished loading,
  /// typically in the `onPageFinished` callback of the `NavigationDelegate`.
  Future<void> injectBridge() async {
    // This script creates a JS object with methods that exactly match the native Android API.
    // Each method packages its arguments and a "method" name into a JSON object
    // and sends it over the single, secure Flutter channel.
    String script = """
      (function() {
        if (!window.$_flutterChannelName || typeof window.$_flutterChannelName.postMessage !== 'function') {
           if (typeof console !== 'undefined') console.error('Flutter channel "$_flutterChannelName" not found. Bridge init failed.');
          return;
        }

        window.$_javascriptInterfaceName = {
          // Each function forwards its arguments to the central Flutter channel
          pushEvent: function(eventName, eventProps) {
            window.$_flutterChannelName.postMessage(JSON.stringify({
              method: 'pushEvent',
              eventName: eventName,
              eventProps: eventProps // This is expected to be a string or undefined
            }));
          },
          pushChargedEvent: function(chargeDetails, items) {
            window.$_flutterChannelName.postMessage(JSON.stringify({
              method: 'pushChargedEvent',
              chargeDetails: chargeDetails, // Expected string
              items: items // Expected string
            }));
          },
          pushProfile: function(profileProps) {
            window.$_flutterChannelName.postMessage(JSON.stringify({
              method: 'pushProfile',
              profileProps: profileProps // Expected string
            }));
          },
          onUserLogin: function(profileProps) {
            window.$_flutterChannelName.postMessage(JSON.stringify({
              method: 'onUserLogin',
              profileProps: profileProps // Expected string
            }));
          },
          addMultiValueForKey: function(key, value) {
            window.$_flutterChannelName.postMessage(JSON.stringify({ method: 'addMultiValueForKey', key: key, value: value }));
          },
          addMultiValuesForKey: function(key, values) {
            window.$_flutterChannelName.postMessage(JSON.stringify({ method: 'addMultiValuesForKey', key: key, values: values }));
          },
          removeMultiValueForKey: function(key, value) {
            window.$_flutterChannelName.postMessage(JSON.stringify({ method: 'removeMultiValueForKey', key: key, value: value }));
          },
          removeMultiValuesForKey: function(key, values) {
            window.$_flutterChannelName.postMessage(JSON.stringify({ method: 'removeMultiValuesForKey', key: key, values: values }));
          },
          removeValueForKey: function(key) {
            window.$_flutterChannelName.postMessage(JSON.stringify({ method: 'removeValueForKey', key: key }));
          },
          setMultiValueForKey: function(key, values) {
            window.$_flutterChannelName.postMessage(JSON.stringify({ method: 'setMultiValueForKey', key: key, values: values }));
          },
          incrementValue: function(key, value) {
            window.$_flutterChannelName.postMessage(JSON.stringify({ method: 'incrementValue', key: key, value: value }));
          },
          decrementValue: function(key, value) {
            window.$_flutterChannelName.postMessage(JSON.stringify({ method: 'decrementValue', key: key, value: value }));
          }
        };

        if (typeof console !== 'undefined') console.log('CleverTap Flutter WebView Bridge "$_javascriptInterfaceName" initialized.');
      })();
    """;
    try {
      await _webViewController.runJavaScript(script);
    } catch (e, s) {
      debugPrint('CleverTapWebViewBridge: Error injecting bridge: $e\nStacktrace: $s');
    }
  }

  /// Handles incoming messages and routes them to the correct CleverTapPlugin method.
  void _handleJavaScriptMessage(JavaScriptMessage jsMessage) {
    if (kDebugMode) {
      debugPrint('CleverTapWebViewBridge: Received message: ${jsMessage.message}');
    }
    try {
      final Map<String, dynamic> decodedMessage = jsonDecode(jsMessage.message);
      final String? method = decodedMessage['method'] as String?;

      if (method == null) return;

      // Helper to safely parse a JSON string that might be nested inside the message.
      T? tryParseJson<T>(String? jsonString) {
        if (jsonString == null || jsonString.isEmpty) return null;
        try {
          return jsonDecode(jsonString) as T;
        } catch (e) {
          debugPrint('CleverTapWebViewBridge: Failed to parse JSON argument for $method: $e');
          return null;
        }
      }

      switch (method) {
        case 'pushEvent':
          final eventName = decodedMessage['eventName'] as String?;
          final eventPropsString = decodedMessage['eventProps'] as String?;
          final eventProps = tryParseJson<Map<String, dynamic>>(eventPropsString);
          if (eventName != null) {
            CleverTapPlugin.recordEvent(eventName, eventProps ?? {});
          }
          break;
        case 'pushChargedEvent':
          final chargeDetailsString = decodedMessage['chargeDetails'] as String?;
          final itemsString = decodedMessage['items'] as String?;
          final chargeDetails = tryParseJson<Map<String, dynamic>>(chargeDetailsString);
          final itemsList = tryParseJson<List<dynamic>>(itemsString);
          final items = itemsList?.map((item) => item as Map<String, dynamic>).toList();
          if (chargeDetails != null && items != null) {
            CleverTapPlugin.recordChargedEvent(chargeDetails, items);
          }
          break;
        case 'pushProfile':
          final profilePropsString = decodedMessage['profileProps'] as String?;
          final profileProps = tryParseJson<Map<String, dynamic>>(profilePropsString);
          if (profileProps != null) {
            CleverTapPlugin.profileSet(profileProps);
          }
          break;
        case 'onUserLogin':
          final profilePropsString = decodedMessage['profileProps'] as String?;
          final profileProps = tryParseJson<Map<String, dynamic>>(profilePropsString);
          if (profileProps != null) {
            CleverTapPlugin.onUserLogin(profileProps);
          }
          break;
        case 'addMultiValueForKey':
          final key = decodedMessage['key'] as String?;
          final value = decodedMessage['value'] as String?;
          if (key != null && value != null) {
            CleverTapPlugin.profileAddMultiValue(key, value);
          }
          break;
        case 'addMultiValuesForKey':
          final key = decodedMessage['key'] as String?;
          final valuesString = decodedMessage['values'] as String?;
          final values = tryParseJson<List<dynamic>>(valuesString)?.cast<String>();
          if (key != null && values != null) {
            CleverTapPlugin.profileAddMultiValues(key, values);
          }
          break;
        case 'removeMultiValueForKey':
          final key = decodedMessage['key'] as String?;
          final value = decodedMessage['value'] as String?;
          if (key != null && value != null) {
            CleverTapPlugin.profileRemoveMultiValue(key, value);
          }
          break;
        case 'removeMultiValuesForKey':
          final key = decodedMessage['key'] as String?;
          final valuesString = decodedMessage['values'] as String?;
          final values = tryParseJson<List<dynamic>>(valuesString)?.cast<String>();
          if (key != null && values != null) {
            CleverTapPlugin.profileRemoveMultiValues(key, values);
          }
          break;
        case 'removeValueForKey':
          final key = decodedMessage['key'] as String?;
          if (key != null) {
            CleverTapPlugin.profileRemoveValueForKey(key);
          }
          break;
        case 'setMultiValueForKey':
          final key = decodedMessage['key'] as String?;
          final valuesString = decodedMessage['values'] as String?;
          final values = tryParseJson<List<dynamic>>(valuesString)?.cast<String>();
          if (key != null && values != null) {
            CleverTapPlugin.profileSetMultiValues(key, values);
          }
          break;
        case 'incrementValue':
        case 'decrementValue':
          final key = decodedMessage['key'] as String?;
          final value = decodedMessage['value'] as num?;
          if (key != null && value != null) {
            if (method == 'incrementValue') {
              CleverTapPlugin.profileIncrementValue(key, value.toDouble());
            } else {
              CleverTapPlugin.profileDecrementValue(key, value.toDouble());
            }
          }
          break;
        default:
          debugPrint("CleverTapWebViewBridge: Unknown method '$method' received.");
      }
    } catch (e, s) {
      debugPrint('CleverTapWebViewBridge: Error processing message: $e\nStacktrace: $s');
    }
  }
}