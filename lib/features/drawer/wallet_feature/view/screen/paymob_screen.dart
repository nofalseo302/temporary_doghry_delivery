// ignore_for_file: uri_does_not_exist, undefined_class, undefined_method, undefined_identifier
import 'dart:developer';

 import 'package:delivery/core/utils/app_colors.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/app_styles.dart';
import '../../../../../l10n/app_localizations.dart';

class PaymobScreen extends StatefulWidget {
  const PaymobScreen({super.key, required this.url, this.wallet});
  final String url;
  final String? wallet;
  @override
  _PaymobScreenState createState() => _PaymobScreenState();
}

class _PaymobScreenState extends State<PaymobScreen> {
  InAppWebViewController? webViewController;
  

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      appBar: AppBar(
          centerTitle: true,
          elevation: 0,
          surfaceTintColor: AppColors.whiteColor,
          backgroundColor: AppColors.whiteColor,
          title: Text(
            locale.pay,
            style: AppStyles.font22w600
                .copyWith(fontWeight: FontWeight.bold, fontSize: 18.sp),
          )),
      body: Stack(
        children: [
          InAppWebView(
            initialUrlRequest: URLRequest(
              url: WebUri.uri(
                Uri.parse(widget.url),
              ),
            ),
            onWebViewCreated: (controller) {
              webViewController = controller;
            },
            onLoadStart: (controller, url) {
              log("request: ${url.toString()}");
            },
            onTitleChanged: (controller, title) {},
            onLoadStop: (controller, url) async {
              if (url != null &&
                  url.queryParameters.containsKey('success') &&
                  url.queryParameters['success'] == 'true') {
                Navigator.of(context).pop(
                  extractTransactionId(
                    url.toString(),
                  ),
                );
              }
            },
            onReceivedError: (controller, request, error) {
              Navigator.of(context).pop();
            },
            onUpdateVisitedHistory: (controller, url, isReload) {
              log("Redirected to: $url");
            },
          ),
          Positioned(
              top: 0,
              child: Container(
                margin: EdgeInsets.zero,
                color: AppColors.whiteColor,
                child: SizedBox(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height * 0.1,
                ),
              )),
          Positioned(
              top: MediaQuery.of(context).size.height * 0.051,
              child: Container(
                decoration: const BoxDecoration(
                    color: AppColors.primaryColor,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(50))),
                margin: EdgeInsets.zero,
                child: SizedBox(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height * 0.05,
                ),
              ))
        ],
      ),
    );
  }

  String extractTransactionId(String url) {
    final uri = Uri.parse(url);
    final id = uri.queryParameters['id'];
    return id ?? 'Transaction ID not found';
  }
}
