import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../utils/utils.dart';
import '../view_models/pricing_plans_view_model/pricing_plans_view_model.dart';

Map<String, dynamic>? paymentIntentData;
String? paymentMethodId;

Future<String> getCountryCode() async {
  try {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    Position position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );

    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    String? country = placemarks.first.isoCountryCode?.toLowerCase();

    if (country == 'ca') return 'ca';
    return 'us';
  } catch (e) {
    return 'us';
  }
}

Future<void> startSubscriptionFlow(
  BuildContext context,
  String userId,
  int planId,
  PricingPlansViewModel provider, {
  bool isYearly = false,
  String? stripePriceId,
}) async {
  try {
    debugPrint("🚀 STEP 1: SetupIntent API");
    final billingPeriod = isYearly ? 'yearly' : 'monthly';

    final setupResponse = await provider.createSetupIntentApi({
      "user_id": userId,
      "plan_id": planId,
      "platform": Platform.isIOS ? "ios" : "android",
      "billing_period": billingPeriod,
      "is_yearly": isYearly,
      if (stripePriceId != null && stripePriceId.isNotEmpty)
        "price_id": stripePriceId,
    });

    debugPrint("📦 SetupIntent RESPONSE: $setupResponse");

    if (setupResponse == null) {
      Utils.toastMessage("Setup failed");
      return;
    }

    final clientSecret = setupResponse["client_secret"];
    final customerId = setupResponse["customer_id"];
    final ephemeralKey = setupResponse["ephemeral_key"];
    final plan = setupResponse["plan"];
    final priceId =
        (stripePriceId != null && stripePriceId.isNotEmpty)
            ? stripePriceId
            : plan?["stripe_price_id"];

    if (clientSecret == null ||
        customerId == null ||
        ephemeralKey == null ||
        priceId == null) {
      Utils.toastMessage("Stripe setup incomplete");
      return;
    }

    debugPrint("🔐 clientSecret: $clientSecret");
    debugPrint("👤 customerId: $customerId");
    debugPrint("🔑 ephemeralKey: $ephemeralKey");
    debugPrint("💲 priceId: $priceId");

    // ✅ STEP 2: Init Payment Sheet (UPDATED)
    debugPrint("🚀 STEP 2: Init Payment Sheet");

    await Stripe.instance.initPaymentSheet(
      paymentSheetParameters: SetupPaymentSheetParameters(
        customerId: customerId,
        customerEphemeralKeySecret: ephemeralKey,
        setupIntentClientSecret: clientSecret,
        merchantDisplayName: 'Stora Tax',
        style: ThemeMode.system,
      ),
    );

    debugPrint("✅ INIT SUCCESS");

    // ✅ STEP 3: Present Payment Sheet
    debugPrint("🚀 STEP 3: Present Payment Sheet");

    await Stripe.instance.presentPaymentSheet();

    debugPrint("✅ PAYMENT METHOD SAVED");

    // ✅ STEP 4: Retrieve SetupIntent
    debugPrint("🚀 STEP 4: Retrieve SetupIntent");

    final setupIntent = await Stripe.instance.retrieveSetupIntent(clientSecret);

    final paymentMethodId = setupIntent.paymentMethodId;

    if (paymentMethodId.isEmpty) {
      Utils.toastMessage("Payment method not found");
      return;
    }

    debugPrint("💳 PaymentMethodId: $paymentMethodId");

    // ✅ STEP 5: Create Subscription
    debugPrint("🚀 STEP 5: Create Subscription");

    final subPayload = {
      "price_id": priceId,
      "payment_method_id": paymentMethodId,
      "customer_id": customerId,
      "user_id": userId,
      "plan_id": planId,
      "platform": Platform.isIOS ? "ios" : "android",
      "billing_period": billingPeriod,
      "is_yearly": isYearly,
    };

    debugPrint("📌 SUBSCRIPTION REQUEST PAYLOAD: $subPayload");

    final subResponse = await provider.createSubscriptionApi(subPayload);

    debugPrint("📦 SUB RESPONSE: $subResponse");

    if (subResponse == null) {
      Utils.toastMessage("Subscription failed");
      return;
    }

    final subscriptionId = subResponse["subscription_id"];

    if (subscriptionId == null) {
      Utils.toastMessage("Invalid subscription response");
      return;
    }

    debugPrint("✅ Subscription ID: $subscriptionId");

    // ✅ STEP 6: Call paymentApi
    debugPrint("🚀 STEP 6: Call paymentApi");

    if (!context.mounted) return;

    await provider.paymentApi(context, {
      "subscription_id": subscriptionId,
      "user_id": userId,
    });

    debugPrint("✅ FLOW COMPLETED SUCCESSFULLY");
  } on StripeException catch (e) {
    debugPrint("❌ STRIPE ERROR: ${e.error.localizedMessage}");
    Utils.toastMessage(e.error.localizedMessage ?? "Payment cancelled");
  } catch (e, s) {
    debugPrint("❌ FINAL ERROR: $e\n$s");
    Utils.toastMessage("Something went wrong");
  }
}

Future saveSubscriptionFlow(
  BuildContext context,
  int userId,
  int planId,
  int? couponId,
  PricingPlansViewModel provider, {
  bool isYearly = false,
  String? stripePriceId,
}) async {
  try {
    debugPrint("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
    debugPrint("🚀 START SUBSCRIPTION FLOW");
    final billingPeriod = isYearly ? 'yearly' : 'monthly';

    /// ✅ STEP 1: PREPARE REQUEST BODY
    final requestBody = {
      "user_id": userId,
      "plan_id": planId,
      "platform": Platform.isIOS ? "ios" : "android",
      "billing_period": billingPeriod,
      "is_yearly": isYearly,
      if (stripePriceId != null && stripePriceId.isNotEmpty)
        "price_id": stripePriceId,
      if (couponId != null) "coupon_id": couponId,
    };

    debugPrint("📤 SETUP INTENT REQUEST: $requestBody");

    /// ✅ STEP 2: CALL SETUP INTENT
    final setupResponse = await provider.createSetupIntentApi(requestBody);

    debugPrint("📥 SETUP RESPONSE: $setupResponse");

    if (setupResponse == null) {
      Utils.toastMessage("❌ Failed to create SetupIntent");
      return;
    }

    /// ✅ STEP 3: EXTRACT DATA
    final clientSecret = setupResponse["client_secret"];
    final customerId = setupResponse["customer_id"];
    final ephemeralKey = setupResponse["ephemeral_key"];
    final planData = setupResponse["plan"];

    debugPrint("🔍 VERIFY RESPONSE DATA:");
    debugPrint("clientSecret: $clientSecret");
    debugPrint("customerId: $customerId");
    debugPrint("ephemeralKey: $ephemeralKey");
    debugPrint("planData: $planData");

    final resolvedPriceId =
        (stripePriceId != null && stripePriceId.isNotEmpty)
            ? stripePriceId
            : planData?["stripe_price_id"]?.toString();

    if (clientSecret == null ||
        customerId == null ||
        ephemeralKey == null ||
        resolvedPriceId == null ||
        resolvedPriceId.isEmpty) {
      debugPrint("❌ MISSING REQUIRED STRIPE VALUES");
      Utils.toastMessage("Missing Stripe required values");
      return;
    }

    final String priceId = resolvedPriceId;

    debugPrint("💲 FINAL PRICE ID: $priceId");

    /// ✅ STEP 4: INIT PAYMENT SHEET
    debugPrint("🚀 INIT PAYMENT SHEET");

    await Stripe.instance.initPaymentSheet(
      paymentSheetParameters: SetupPaymentSheetParameters(
        customerId: customerId,
        customerEphemeralKeySecret: ephemeralKey,
        setupIntentClientSecret: clientSecret,
        merchantDisplayName: 'Stora Tax',
        style: ThemeMode.system,
      ),
    );

    debugPrint("✅ PAYMENT SHEET INITIALIZED");

    /// ✅ STEP 5: PRESENT SHEET
    debugPrint("🚀 PRESENT PAYMENT SHEET");

    await Stripe.instance.presentPaymentSheet();

    debugPrint("✅ PAYMENT SHEET COMPLETED");

    /// ✅ STEP 6: GET PAYMENT METHOD
    debugPrint("🚀 RETRIEVE SETUP INTENT");

    final setupIntent = await Stripe.instance.retrieveSetupIntent(clientSecret);

    final paymentMethodId = setupIntent.paymentMethodId;

    debugPrint("💳 PAYMENT METHOD ID: $paymentMethodId");

    if (paymentMethodId.isEmpty) {
      Utils.toastMessage("Payment method not found");
      return;
    }

    /// ✅ STEP 7: CREATE SUBSCRIPTION
    final subPayload = {
      "price_id": priceId,
      "payment_method_id": paymentMethodId,
      "customer_id": customerId,
      "user_id": userId,
      "plan_id": planId,
      "platform": Platform.isIOS ? "ios" : "android",
      "billing_period": billingPeriod,
      "is_yearly": isYearly,
      if (couponId != null) "coupon_id": couponId,
    };

    debugPrint("📤 SUBSCRIPTION PAYLOAD: $subPayload");

    final subResponse = await provider.createSubscriptionApi(subPayload);

    debugPrint("📥 SUB RESPONSE: $subResponse");

    if (subResponse == null) {
      Utils.toastMessage("Subscription creation failed");
      return;
    }

    final subscriptionId = subResponse["subscription_id"];

    if (subscriptionId == null) {
      debugPrint("❌ INVALID SUB RESPONSE");
      Utils.toastMessage("Invalid subscription response");
      return;
    }

    debugPrint("✅ SUBSCRIPTION ID: $subscriptionId");

    if (!context.mounted) return;

    /// ✅ STEP 8: SAVE SUBSCRIPTION
    await provider.saveSubscriptionApi(context, {
      "subscription_id": subscriptionId,
      "user_id": userId,
      "plan_id": planId,
      if (couponId != null) "coupon_id": couponId,
    });

    debugPrint("✅ SUBSCRIPTION SAVED SUCCESSFULLY");
    debugPrint("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
  } on StripeException catch (e) {
    debugPrint("❌ STRIPE ERROR: ${e.error.localizedMessage}");
    Utils.toastMessage(e.error.localizedMessage ?? "Payment cancelled");
  } catch (e, s) {
    debugPrint("❌ FINAL ERROR: $e");
    debugPrint("STACK TRACE: $s");
    Utils.toastMessage("Something went wrong during subscription");
  }
}

// Future<void> saveAppleSubscriptionFlow({
//   required BuildContext context,
//   required int userId,
//   required int planId,
//   required String productId,
//   int? couponId,
//   required PricingPlansViewModel provider,
// }) async {
//   final InAppPurchase iap = InAppPurchase.instance;
//
//   try {
//     debugPrint("🚀 STEP 1: Check Store Availability");
//
//     final bool isAvailable = await iap.isAvailable();
//     if (!isAvailable) {
//       Utils.toastMessage("App Store not available");
//       return;
//     }
//
//     // 🔥 STEP 2: Get Product Details
//     debugPrint("🚀 STEP 2: Fetch Product id=$productId");
//
//     final ProductDetailsResponse response =
//     await iap.queryProductDetails({productId});
//
//     debugPrint(
//       "🔍 IAP query result: found=${response.productDetails.map((p) => p.id).toList()} "
//       "notFound=${response.notFoundIDs} error=${response.error}",
//     );
//
//     if (response.notFoundIDs.isNotEmpty) {
//       Utils.toastMessage(
//         "This subscription isn't available on the App Store yet. "
//         "Please try again later.",
//       );
//       return;
//     }
//
//     final productDetails = response.productDetails.first;
//
//     debugPrint("✅ Product Found: ${productDetails.id}");
//
//     // 🔥 STEP 3: Listen to Purchase Updates
//     late StreamSubscription<List<PurchaseDetails>> subscription;
//
//     subscription = iap.purchaseStream.listen(
//           (List<PurchaseDetails> purchases) async {
//         for (final purchase in purchases) {
//           debugPrint("📦 Purchase Status: ${purchase.status}");
//
//           if (purchase.status == PurchaseStatus.purchased ||
//               purchase.status == PurchaseStatus.restored) {
//
//             // 🔐 RECEIPT
//             final receiptData =
//                 purchase.verificationData.serverVerificationData;
//
//             final transactionId = purchase.purchaseID ??"";
//
//             debugPrint("🧾 Receipt: $receiptData");
//             debugPrint("🆔 TransactionId: $transactionId");
//
//             // 🔥 STEP 4: VERIFY WITH BACKEND
//             final verifyPayload = {
//               "user_id": userId,
//               "plan_id": planId,
//               "product_id": productId,
//               "transaction_id": transactionId,
//               "receipt_data": receiptData,
//               if (couponId != null) "coupon_id": couponId,
//             };
//
//             debugPrint("📤 VERIFY PAYLOAD: $verifyPayload");
//
//             final verifyResponse =
//             await provider.appleVerifyPurchaseApi(verifyPayload);
//
//             debugPrint("📦 VERIFY RESPONSE: $verifyResponse");
//
//             if (verifyResponse != null &&
//                 verifyResponse["status"] == true) {
//
//               // ✅ SUCCESS
//               Utils.toastMessage("Subscription Activated");
//
//               // 🔥 OPTIONAL: COMPLETE TRANSACTION
//               if (purchase.pendingCompletePurchase) {
//                 await iap.completePurchase(purchase);
//               }
//
//               await subscription.cancel();
//               return;
//             } else {
//               Utils.toastMessage("Verification failed");
//             }
//           }
//
//           if (purchase.status == PurchaseStatus.error) {
//             debugPrint("❌ Purchase Error: ${purchase.error}");
//             Utils.toastMessage("Purchase failed");
//           }
//
//           if (purchase.pendingCompletePurchase) {
//             await iap.completePurchase(purchase);
//           }
//         }
//       },
//       onError: (error) {
//         debugPrint("❌ STREAM ERROR: $error");
//         Utils.toastMessage("Something went wrong");
//       },
//     );
//
//     // 🔥 STEP 5: Start Purchase
//     debugPrint("🚀 STEP 5: Start Purchase");
//
//     final PurchaseParam purchaseParam =
//     PurchaseParam(productDetails: productDetails);
//
//     await iap.buyNonConsumable(purchaseParam: purchaseParam);
//
//   } catch (e, s) {
//     debugPrint("❌ FINAL ERROR: $e");
//     debugPrint("$s");
//     Utils.toastMessage("Something went wrong");
//   }
// }

Future<void> saveAppleSubscriptionFlow({
  required BuildContext context,
  required int userId,
  required int planId,
  required String productId,
  int? couponId,
  required PricingPlansViewModel provider,
  bool isYearly = false,
}) async {
  final InAppPurchase iap = InAppPurchase.instance;

  try {
    debugPrint("🚀 STEP 1: Check Store Availability");

    final bool isAvailable = await iap.isAvailable();
    if (!isAvailable) {
      Utils.toastMessage("App Store not available");
      return;
    }

    // 🔥 STEP 2: Get Product Details
    debugPrint("🚀 STEP 2: Fetch Product id=$productId");

    final ProductDetailsResponse response = await iap.queryProductDetails({
      productId,
    });

    if (response.notFoundIDs.isNotEmpty) {
      Utils.toastMessage(
        "This subscription isn't available on the App Store yet. "
        "Please try again later.",
      );
      return;
    }

    final productDetails = response.productDetails.first;
    debugPrint("✅ Product Found: ${productDetails.id}");

    // 🔥 STEP 3: Listen to Purchase Updates FIRST (Before triggering buy)
    late StreamSubscription<List<PurchaseDetails>> subscription;

    var didFinish = false;

    bool isVerifySuccess(Map<String, dynamic>? response) {
      if (response == null) return false;
      final status = response["status"];
      if (status == true || status == 1) return true;
      return status.toString() == "1";
    }

    Future<void> finishSuccessfulPurchase(PurchaseDetails purchase) async {
      if (didFinish) return;
      if (purchase.productID != productId) return;

      final receipt = purchase.verificationData.serverVerificationData;
      final localReceipt = purchase.verificationData.localVerificationData;
      final receiptToSend =
          (receipt.isNotEmpty) ? receipt : localReceipt;

      debugPrint(
        "🧾 IAP receipt source=${purchase.verificationData.source} "
        "len=${receiptToSend.length} prefix=${receiptToSend.substring(0, receiptToSend.length > 20 ? 20 : receiptToSend.length)}",
      );

      final billingPeriod = isYearly ? "yearly" : "monthly";
      final verifyPayload = {
        "user_id": userId,
        "plan_id": planId,
        "product_id": productId,
        "transaction_id": purchase.purchaseID ?? "",
        "receipt": receiptToSend,
        "receipt_data": receiptToSend,
        "platform": "ios",
        "source": purchase.verificationData.source,
        "billing_period": billingPeriod,
        "is_yearly": isYearly,
        if (couponId != null) "coupon_id": couponId,
      };

      debugPrint(
        "📤 IAP VERIFY PAYLOAD keys=${verifyPayload.keys.toList()} "
        "user_id=$userId plan_id=$planId product_id=$productId "
        "transaction_id=${purchase.purchaseID} "
        "billing_period=$billingPeriod is_yearly=$isYearly",
      );

      Map<String, dynamic>? verifyResponse;
      try {
        verifyResponse = await provider.appleVerifyPurchaseApi(verifyPayload);
      } catch (e) {
        debugPrint("❌ IAP verify call error: $e");
      }

      if (purchase.pendingCompletePurchase) {
        await iap.completePurchase(purchase);
      }

      if (!isVerifySuccess(verifyResponse)) {
        debugPrint("❌ IAP verify not accepted: $verifyResponse");
        return;
      }

      didFinish = true;
      Utils.toastMessage("Subscription Activated");

      await subscription.cancel();
      if (context.mounted) {
        await provider.navigateAfterPlanPayment(context);
      }
    }

    subscription = iap.purchaseStream.listen(
      (List<PurchaseDetails> purchases) async {
        for (final purchase in purchases) {
          debugPrint("📦 Purchase Status: ${purchase.status}");

          if (purchase.status == PurchaseStatus.purchased ||
              purchase.status == PurchaseStatus.restored) {
            await finishSuccessfulPurchase(purchase);
            continue;
          }

          if (purchase.status == PurchaseStatus.error ||
              purchase.status == PurchaseStatus.canceled) {
            debugPrint("❌ Purchase Error: ${purchase.error}");
            final message = (purchase.error?.message ?? "").toLowerCase();
            final alreadySubscribed =
                message.contains("subscribed") ||
                message.contains("already");

            if (purchase.pendingCompletePurchase) {
              await iap.completePurchase(purchase);
            }

            if (alreadySubscribed ||
                purchase.status == PurchaseStatus.canceled) {
              if (!didFinish) {
                await iap.restorePurchases();
              }
            } else {
              Utils.toastMessage("Purchase failed");
            }
          }
        }
      },
      onError: (error) {
        debugPrint("❌ STREAM ERROR: $error");
        Utils.toastMessage("Something went wrong");
      },
    );

    // 🔥 STEP 5: Start Purchase AFTER stream is active
    debugPrint("🚀 STEP 5: Start Purchase");

    final PurchaseParam purchaseParam = PurchaseParam(
      productDetails: productDetails,
    );

    await iap.buyNonConsumable(purchaseParam: purchaseParam);
  } catch (e, s) {
    debugPrint("❌ FINAL ERROR: $e");
    debugPrint("$s");
    Utils.toastMessage("Something went wrong");
  }
}
