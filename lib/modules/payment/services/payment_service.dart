import 'package:cloud_functions/cloud_functions.dart';
import 'package:pgw_sdk/builder/digital_payment_builder.dart';
import 'package:pgw_sdk/models/payment_code.dart';
import 'package:pgw_sdk/models/transaction_result_request_builder.dart';
import 'package:pgw_sdk/pgw_sdk.dart';

class PaymentService {
  final _functions = FirebaseFunctions.instance;

  /// Get payment token from Firebase
  Future<String?> getPaymentToken({
    required String invoiceNo,
    required double amount,
    required String channelCode, // "KPY" or "WAVE"
  }) async {
    final result = await _functions.httpsCallable('getPaymentToken').call({
      'invoiceNo': invoiceNo,
      'amount': amount,
      'channelCode': channelCode,
    });

    final data = Map<String, dynamic>.from(result.data);
    return data['paymentToken'] as String?;
  }

  /// Proceed payment using 2C2P SDK
  Future<dynamic> proceedPayment({
    required String paymentToken,
    required String channelCode,
  }) async {
    final paymentCode = PaymentCode(channelCode: channelCode); // KPY or WAVE
    final paymentRequest = DigitalPaymentBuilder(paymentCode: paymentCode).build();

    final transactionRequest = TransactionResultRequestBuilder(paymentToken: paymentToken, paymentRequest: paymentRequest)
      .build();

    // Return dynamic object (SDK returns Map-like object)
    return await PGWSDK.proceedTransaction(transactionRequest);
  }
}

extension TransactionResultRequestBuilderBuildExtension on TransactionResultRequestBuilder {
  dynamic build() => this;
}
