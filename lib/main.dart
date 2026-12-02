import 'package:flutter/material.dart';
import 'package:plotline_engage_web/plotline.dart';

import 'web_push.dart';

// Loaded at build time from .env (see .env.example).
// Build with: flutter build web --release --dart-define-from-file=.env
const String _apiKey = String.fromEnvironment('PLOTLINE_API_KEY');
const String _userId = 'webpush_test_user_1';
const String _endpoint = 'https://api.plotline.so';

const String _eventNameAll = 'plotline_test_event_all';
const String _eventNameNonNull = 'plotline_test_event_non_null';

const Map<String, dynamic> _loginBtnClickedProperties = {
  'platformFrom': 'FLUTTER_WEB',
  'reason': null,
  'txnStatus': null,
  'page': 'LoginController',
  'mode': 'Web',
  'language': null,
  'status': null,
  'autoRead': null,
  'type': 'mpin',
  'product': null,
  'action': null,
  'service': null,
  'tileName': null,
  'bc': null,
  'mobile': null,
  'fingerPrint': null,
  'otpRead': null,
  'otpSkip': null,
  'otpType': null,
  'errorCode': null,
  'bankName': null,
  'aggregator': null,
  'errorRes': null,
  'version': 490,
  'origin': '',
  'serviceRequest': null,
  'from': null,
  'entryPoint': null,
  'accountType': null,
  'requestType': null,
  'stage': null,
  'device': null,
  'category': null,
  'biller_name': null,
  'step': null,
  'serviceName': null,
  'video-status': null,
  'interested': null,
  'advanceTrainingInterest': null,
  'response_code': null,
  'state': null,
  'city': null,
  'district': null,
  'operator': null,
  'circle': null,
  'amount': null,
  'servedOn': null,
  'campaignName': null,
  'campaignId': null,
  'duration': null,
  'actionType': null,
  'popupStatus': null,
  'navigateTo': null,
  'networkType': '4g',
  'lender': null,
  'count': null,
};

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Plotline.init(_apiKey, _userId, endpoint: _endpoint);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return PlotlineWrapper(
      child: MaterialApp(
        title: 'Flutter Web Demo',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        home: const HomePage(),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Plotline.trackPage('HomePage', context);
    });
  }

  void _trackAllProperties() {
    Plotline.track(_eventNameAll, properties: _loginBtnClickedProperties);
    _showSnackBar(
      'Tracked "$_eventNameAll" with all '
      '${_loginBtnClickedProperties.length} properties',
    );
  }

  void _trackNonNullProperties() {
    final Map<String, dynamic> nonNullProperties =
        Map<String, dynamic>.fromEntries(
      _loginBtnClickedProperties.entries.where((entry) => entry.value != null),
    );

    Plotline.track(_eventNameNonNull, properties: nonNullProperties);
    _showSnackBar(
      'Tracked "$_eventNameNonNull" with '
      '${nonNullProperties.length} non-null properties',
    );
  }

  Future<void> _enableNotifications() async {
    final WebPushPermissionResult result = await requestWebPushPermission();
    if (!mounted) return;
    final String message = switch (result) {
      WebPushPermissionResult.granted => 'Notification permission granted',
      WebPushPermissionResult.denied => 'Notification permission denied',
      WebPushPermissionResult.sdkNotReady => 'Plotline SDK not ready yet',
      WebPushPermissionResult.blocked =>
        'Notifications are blocked in browser settings. Allow them for this site, then retry.',
    };
    _showSnackBar(message);
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Web App'),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Hello Flutter Web 👋',
              style: TextStyle(fontSize: 28),
            ),
            const SizedBox(height: 20),
            Text('Total properties: ${_loginBtnClickedProperties.length}'),
            const SizedBox(height: 20),
            PView(
              valueKey: 'track_all_properties_btn',
              child: ElevatedButton(
                onPressed: _trackAllProperties,
                child: Text(
                  'Track ALL ${_loginBtnClickedProperties.length} properties',
                ),
              ),
            ),
            const SizedBox(height: 12),
            PView(
              valueKey: 'track_non_null_properties_btn',
              child: ElevatedButton(
                onPressed: _trackNonNullProperties,
                child: const Text('Track NON-NULL properties only'),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _enableNotifications,
              child: const Text('Enable notifications'),
            ),
            const SizedBox(height: 20),
            PlotlineWidget(valueKey: 'native2'),
          ],
        ),
      ),
    );
  }
}
