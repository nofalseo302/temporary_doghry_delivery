import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:delivery/core/utils/app_colors.dart';

class PaymentWebView extends StatefulWidget {
  final String initialUrl;
  final String successUrlPrefix;
  final String failureUrlPrefix;

  const PaymentWebView({
    super.key,
    required this.initialUrl,
    required this.successUrlPrefix,
    this.failureUrlPrefix = '',
  });

  @override
  State<PaymentWebView> createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<PaymentWebView> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String? _errorMessage;

  bool _isPaymobSuccessUrl(String url) {
    try {
      final uri = Uri.tryParse(url);
      if (uri == null) return false;

      final isPaymobHost = uri.host.contains('accept.paymobsolutions.com') ||
          uri.host.contains('accept.paymob.com');
      final isPostPayPath = uri.path.contains('/api/acceptance/post_pay');
      if (!isPaymobHost || !isPostPayPath) return false;

      final successFlag = uri.queryParameters['success'] == 'true';
      final txnApproved =
          (uri.queryParameters['txn_response_code'] ?? '').toUpperCase() ==
              'APPROVED';
      final messageApproved =
          (uri.queryParameters['data.message'] ?? '').toLowerCase() == 'approved';

      return successFlag || txnApproved || messageApproved;
    } catch (e) {
      debugPrint('Error checking success URL: $e');
      return false;
    }
  }

  bool _isPaymobFailureUrl(String url) {
    try {
      final uri = Uri.tryParse(url);
      if (uri == null) return false;

      final isPaymobHost = uri.host.contains('accept.paymobsolutions.com') ||
          uri.host.contains('accept.paymob.com');
      final isPostPayPath = uri.path.contains('/api/acceptance/post_pay');
      if (!isPaymobHost || !isPostPayPath) return false;

      final successFlag = uri.queryParameters['success'];
      final txnResponseCode =
          (uri.queryParameters['txn_response_code'] ?? '').toUpperCase();

      return successFlag == 'false' ||
          (txnResponseCode.isNotEmpty && txnResponseCode != 'APPROVED');
    } catch (e) {
      debugPrint('Error checking failure URL: $e');
      return false;
    }
  }

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            try {
              final url = request.url;
              debugPrint('Navigation to: $url');

              if (_isPaymobSuccessUrl(url)) {
                final uri = Uri.parse(url);
                if (mounted) {
                  Navigator.of(context).pop({
                    'status': 'success',
                    'url': url,
                    'paymentProvider': 'paymob',
                    'transactionId': uri.queryParameters['id'],
                    'merchantOrderId': uri.queryParameters['merchant_order_id'],
                  });
                }
                return NavigationDecision.prevent;
              }

              if (_isPaymobFailureUrl(url)) {
                if (mounted) {
                  Navigator.of(context).pop({
                    'status': 'failure',
                    'url': url,
                    'paymentProvider': 'paymob',
                  });
                }
                return NavigationDecision.prevent;
              }

              if (url.startsWith(widget.successUrlPrefix)) {
                if (mounted) {
                  Navigator.of(context).pop({'status': 'success', 'url': url});
                }
                return NavigationDecision.prevent;
              }

              if (widget.failureUrlPrefix.isNotEmpty &&
                  url.startsWith(widget.failureUrlPrefix)) {
                if (mounted) {
                  Navigator.of(context).pop({'status': 'failure', 'url': url});
                }
                return NavigationDecision.prevent;
              }

              return NavigationDecision.navigate;
            } catch (e) {
              debugPrint('Navigation error: $e');
              return NavigationDecision.navigate;
            }
          },
          onPageStarted: (url) {
            if (mounted) {
              setState(() {
                _isLoading = true;
                _errorMessage = null;
              });
            }
          },
          onPageFinished: (url) {
            if (mounted) {
              setState(() => _isLoading = false);
            }
          },
          onWebResourceError: (error) {
            debugPrint('WebView error: ${error.description}');
            if (mounted) {
              setState(() {
                _isLoading = false;
                _errorMessage = error.description;
              });
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.initialUrl));
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop({'status': 'cancelled'});
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: const Text('الدفع'),
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop({'status': 'cancelled'}),
          ),
        ),
        body: Stack(
          children: [
            if (_errorMessage == null)
              WebViewWidget(controller: _controller)
            else
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      'حدث خطأ أثناء تحميل صفحة الدفع',
                      style: const TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _errorMessage = null;
                          _isLoading = true;
                        });
                        _controller.loadRequest(Uri.parse(widget.initialUrl));
                      },
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
            if (_isLoading && _errorMessage == null)
              const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
