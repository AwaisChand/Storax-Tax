import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:storatax/res/components/app_button.dart';
import 'package:storatax/utils/app_colors.dart';
import '../../res/helper.dart';
import '../../utils/utils.dart';
import '../../view_models/auth_view_model/auth_view_model.dart';
import '../../view_models/pricing_plans_view_model/pricing_plans_view_model.dart';

class PlanSummaryScreen extends StatefulWidget {
  const PlanSummaryScreen({super.key, required this.planId, this.userId});
  final int planId;
  final String? userId;

  @override
  State<PlanSummaryScreen> createState() => _PlanSummaryScreenState();
}

class _PlanSummaryScreenState extends State<PlanSummaryScreen> {
  bool _isProcessingPayment = false;
  Map<String, dynamic>? paymentIntentData;
  String? customerId;
  String? paymentMethodId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PricingPlansViewModel>().getPlanDetailApi(
        context,
        widget.planId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PricingPlansViewModel>(
      builder: (context, planDetail, _) {
        return Scaffold(
          body: Padding(
            padding: EdgeInsets.only(
              top: Utils.setHeight(context) * 0.08,
              right: 20,
              left: 20,
            ),
            child:
                planDetail.isLoading
                    ? Center(
                      child: SizedBox(
                        height: 25,
                        width: 25,
                        child: CircularProgressIndicator(
                          color: AppColors.blackColor,
                          strokeWidth: 4,
                        ),
                      ),
                    )
                    : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            InkWell(
                              onTap: () => Navigator.of(context).pop(),
                              child: const Icon(
                                Icons.arrow_back_ios_new_outlined,
                              ),
                            ),
                            Expanded(
                              child: Align(
                                alignment: Alignment.center,
                                child: Text(
                                  "Plan Summary",
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 25,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "Try ${planDetail.planDetailModel?.plan?.name}",
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "15 Days Free",
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          Utils.isYearly
                              ? "Then \$${planDetail.planDetailModel?.plan?.yearlyPrice} per year"
                              : "Then \$${planDetail.planDetailModel?.plan?.monthlyPrice} per month",
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.darkMidnightColor,
                          ),
                        ),
                        SizedBox(height: Utils.setHeight(context) * 0.08),
                        _rowWidget(
                          "${planDetail.planDetailModel?.plan?.name}",
                          "15 Days Free",
                        ),
                        const SizedBox(height: 15),
                        Text(
                          "${planDetail.planDetailModel?.plan?.details}",
                          style: GoogleFonts.poppins(fontSize: 11),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.topRight,
                          child: Text(
                            Utils.isYearly
                                ? "\$${planDetail.planDetailModel?.plan?.yearlyPrice}/ year after"
                                : "\$${planDetail.planDetailModel?.plan?.monthlyPrice}/ month after",
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppColors.mediumGrayColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        _dividerWidget(),
                        const SizedBox(height: 15),
                        _rowWidget(
                          "Subtotal",
                          Utils.isYearly
                              ? "\$${planDetail.planDetailModel?.plan?.yearlyPrice}"
                              : "\$${planDetail.planDetailModel?.plan?.monthlyPrice}",
                        ),
                        const SizedBox(height: 15),
                        _rowWidget("Tax", "\$0.00"),
                        const SizedBox(height: 15),
                        _dividerWidget(),
                        const SizedBox(height: 15),
                        _rowWidget(
                          "Total after trial",
                          Utils.isYearly
                              ? "\$${planDetail.planDetailModel?.plan?.yearlyPrice}"
                              : "\$${planDetail.planDetailModel?.plan?.monthlyPrice}",
                        ),
                        _rowWidget("Total due today", "\$0.00"),
                        const Spacer(),
                        AppButton(
                          btnText:
                              _isProcessingPayment
                                  ? "Processing..."
                                  : "Start Trial",
                          isLoading: _isProcessingPayment,
                          onPressed:
                              _isProcessingPayment
                                  ? null
                                  : () async {
                                    setState(() => _isProcessingPayment = true);

                                    try {
                                      final provider =
                                          context.read<PricingPlansViewModel>();
                                      final authProvider =
                                          context.read<AuthViewModel>();

                                      final plan =
                                          provider.planDetailModel?.plan;
                                      if (plan == null) {
                                        Utils.toastMessage(
                                          "Plan data not loaded",
                                        );
                                        return;
                                      }

                                      // Fallback to widget.userId if AuthViewModel user is not populated yet
                                      final resolvedUserId =
                                          authProvider.user?.id.toString() ??
                                          widget.userId;

                                      if (resolvedUserId == null ||
                                          resolvedUserId.isEmpty) {
                                        Utils.toastMessage(
                                          "User not found. Please log in again.",
                                        );
                                        return;
                                      }

                                      // Parse String ID to int
                                      final intUserId = int.tryParse(
                                        resolvedUserId,
                                      );

                                      if (intUserId == null) {
                                        Utils.toastMessage(
                                          "Invalid User ID format",
                                        );
                                        return;
                                      }

                                      // PLATFORM BASED FLOW
                                      if (Platform.isIOS) {
                                        debugPrint(
                                          "🍎 iOS detected → Apple IAP flow",
                                        );

                                        final productId =
                                            Utils.isYearly
                                                ? (plan.yearlyAppleProductId ??
                                                    '')
                                                : (plan.monthlyAppleProductId ??
                                                    '');

                                        await saveAppleSubscriptionFlow(
                                          context: context,
                                          userId: intUserId, // Passed as int
                                          planId: plan.id!,
                                          productId: productId,
                                          provider: provider,
                                          isYearly: Utils.isYearly,
                                        );
                                      } else {
                                        debugPrint(
                                          "🤖 Android detected → Stripe flow",
                                        );
                                        final country = await getCountryCode();
                                        final stripePriceId = plan
                                            .stripePriceIdFor(
                                              isYearly: Utils.isYearly,
                                              country: country,
                                            );

                                        await startSubscriptionFlow(
                                          context,
                                          intUserId.toString(),
                                          plan.id!,
                                          provider,
                                          isYearly: Utils.isYearly,
                                          stripePriceId: stripePriceId,
                                        );
                                      }
                                    } catch (e, s) {
                                      debugPrint("❌ Payment error: $e\n$s");
                                      Utils.toastMessage("Payment failed");
                                    } finally {
                                      if (mounted) {
                                        setState(
                                          () => _isProcessingPayment = false,
                                        );
                                      }
                                    }
                                  },
                        ),
                        const SizedBox(height: 15),
                      ],
                    ),
          ),
        );
      },
    );
  }

  Widget _dividerWidget() => const Divider(thickness: 0.3);
  Widget _rowWidget(String text1, String text2) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            text1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          text2,
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
