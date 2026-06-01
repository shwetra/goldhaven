import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../constants/images.dart';
import '../services/api_service.dart';

class BgplayScreen extends StatefulWidget {
  final String gameId;

  const BgplayScreen({super.key, required this.gameId});

  @override
  State<BgplayScreen> createState() => _BgplayScreenState();
}

class _BgplayScreenState extends State<BgplayScreen> {
  String? gameUrl;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _fetchGame();
  }

  Future<void> _fetchGame() async {
    try {
      final response = await ApiService.post(
        '/launch',
        data: {'game': widget.gameId},
      );

      setState(() {
        gameUrl = response.data['data']['game_url'];
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e is DioException ? e.message ?? 'Failed to load game' : 'Failed to load game';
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
                'Loading...',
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
          child: Text(
            error!,
            style: const TextStyle(color: Colors.red),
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
