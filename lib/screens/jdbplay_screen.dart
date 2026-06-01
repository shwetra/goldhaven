import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../constants/images.dart';
import '../services/api_service.dart';

class JdbplayScreen extends StatefulWidget {
  final String? gType;
  final String? mType;

  const JdbplayScreen({super.key, required this.gType, required this.mType});

  @override
  State<JdbplayScreen> createState() => _JdbplayScreenState();
}

class _JdbplayScreenState extends State<JdbplayScreen> {
  String? gameUrl;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _launchGame();
  }

  Future<void> _launchGame() async {
    if (widget.gType == null || widget.mType == null) {
      setState(() {
        error = 'Invalid game data';
        loading = false;
      });
      return;
    }

    final payload = {
      'gType': int.tryParse(widget.gType!) ?? 0,
      'mType': int.tryParse(widget.mType!) ?? 0,
      'isDemo': false,
      'language': 'en',
      'device': 'MOBILE',
      'currency': 'USD',
    };

    try {
      final response = await ApiService.post(
        '/jdb/launch',
        data: payload,
      );

      final data = response.data;
      if (data['raw']['status'] == '0000' && data['raw']['path'] != null) {
        setState(() {
          gameUrl = data['raw']['path'];
          loading = false;
        });
      } else {
        setState(() {
          error = data['error'] ?? 'Failed to launch JDB game';
          loading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = e is DioException
            ? (e.response?.data['error'] ?? e.message ?? 'Server error')
            : 'Server error';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                AppImages.splashIcon,
                width: 140,
                height: 140,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.casino, size: 140, color: Colors.grey);
                },
              ),
              const SizedBox(height: 10),
              const Text(
                'Launching JDB Game...',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      );
    }

    if (error != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                error!,
                style: const TextStyle(color: Color(0xFFff4d4d)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                ),
                child: const Text('← Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: WebViewWidget(
        controller: WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setNavigationDelegate(
            NavigationDelegate(
              onPageStarted: (String url) {
                // Handle page start
              },
              onPageFinished: (String url) {
                // Handle page finish
              },
              onWebResourceError: (WebResourceError error) {
                debugPrint('WebView error: ${error.description}');
              },
            ),
          )
          ..loadRequest(Uri.parse(gameUrl!)),
      ),
    );
  }
}
