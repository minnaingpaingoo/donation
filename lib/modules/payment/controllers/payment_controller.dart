import 'package:get/get.dart';
import '../services/payment_service.dart';
import 'package:pgw_sdk/pgw_sdk.dart';

enum PaymentStatus { idle, loading, success, failure, redirect }

class PaymentController extends GetxController {
  final PaymentService _paymentService = PaymentService();

  final isLoading = false.obs;
  final status = PaymentStatus.idle.obs;
  final message = ''.obs;

  /// Start payment process
  Future<void> startPayment(String channelCode) async {
    try {
      isLoading.value = true;
      status.value = PaymentStatus.loading;

      // Example invoice & amount (replace with your donation data)
      final invoiceNo = 'INV-${DateTime.now().millisecondsSinceEpoch}';
      final amount = 1000.0; // MMK

      // Step 1: Get token from Firebase Function
      final token = await _paymentService.getPaymentToken(
        invoiceNo: invoiceNo,
        amount: amount,
        channelCode: channelCode,
      );

      if (token == null) throw Exception('Token generation failed');

      // Step 2: Call 2C2P SDK
      final response = await _paymentService.proceedPayment(
        paymentToken: token,
        channelCode: channelCode,
      );

      // Step 3: Handle SDK response
      // Normalize response code (handles enum or plain string/int)
      final rawCode = response?.responseCode;
      final codeName = rawCode == null ? null : rawCode.toString().split('.').last;

      if (codeName == 'TransactionCompleted') {
        status.value = PaymentStatus.success;
        message.value = "Payment Successful 🎉";
      } else if (codeName == 'TransactionAuthenticateRedirect' ||
             codeName == 'TransactionAuthenticateFullRedirect') {
        status.value = PaymentStatus.redirect;
        message.value = "Redirecting to wallet...";
      } else {
        status.value = PaymentStatus.failure;
        message.value = response?.responseDescription ?? "Payment Failed ❌";
      }
    } catch (e) {
      status.value = PaymentStatus.failure;
      message.value = "Error: ${e.toString()}";
    } finally {
      isLoading.value = false;
    }
  }
}
