class GetMyPlansModel {
  int? status;
  String? success;
  List<MyPlans>? plans;

  GetMyPlansModel({this.status, this.success, this.plans});

  GetMyPlansModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    success = json['success'];
    if (json['plans'] != null) {
      final parsed = <MyPlans>[];
      final seenIds = <int>{};
      for (final v in json['plans']) {
        final plan = MyPlans.fromJson(v);
        if (plan.id != null && seenIds.contains(plan.id)) continue;
        if (plan.id != null) seenIds.add(plan.id!);
        parsed.add(plan);
      }
      plans = parsed;
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['success'] = success;
    if (plans != null) {
      data['plans'] = plans!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class MyPlans {
  int? id;
  int? sequence;
  String? name;
  String? nameFr;
  String? type;
  String? status;
  double? yearlyPrice;
  double? monthlyPrice;
  int? trialDays;
  String? details;
  String? planFor;
  String? include;
  String? connect;
  int? noOfClients;
  String? createdAt;
  String? updatedAt;
  String? yearlyUsdStripeId;
  String? yearlyUsdPriceId;
  String? yearlyCadStripeId;
  String? yearlyCadPriceId;
  String? stripeProductId;
  String? monthlyUsdStripeId;
  String? monthlyUsdPriceId;
  String? monthlyCadStripeId;
  String? monthlyCadPriceId;
  String? monthlyAppleProductId;
  String? yearlyAppleProductId;

  MyPlans({
    this.id,
    this.sequence,
    this.name,
    this.nameFr,
    this.type,
    this.status,
    this.yearlyPrice,
    this.monthlyPrice,
    this.trialDays,
    this.details,
    this.planFor,
    this.include,
    this.connect,
    this.noOfClients,
    this.createdAt,
    this.updatedAt,
    this.yearlyUsdStripeId,
    this.yearlyUsdPriceId,
    this.yearlyCadStripeId,
    this.yearlyCadPriceId,
    this.stripeProductId,
    this.monthlyUsdStripeId,
    this.monthlyUsdPriceId,
    this.monthlyCadStripeId,
    this.monthlyCadPriceId,
    this.monthlyAppleProductId,
    this.yearlyAppleProductId,
  });

  bool get isYearly => (type ?? '').toLowerCase() == 'yearly';

  double get displayPrice =>
      isYearly ? (yearlyPrice ?? 0) : (monthlyPrice ?? 0);

  MyPlans.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    sequence = json['sequence'];
    name = json['name'];
    nameFr = json['name_fr'];
    type = json['type'];
    status = json['status'];
    yearlyPrice = _toDouble(json['yearly_price']);
    monthlyPrice = _toDouble(json['monthly_price']);
    trialDays = json['trial_days'];
    details = json['details'];
    planFor = json['plan_for'];
    include = json['include'];
    connect = json['connect'];
    noOfClients = json['no_of_clients'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    yearlyUsdStripeId = json['yearly_usd_stripe_id'];
    yearlyUsdPriceId = json['yearly_usd_price_id'];
    yearlyCadStripeId = json['yearly_cad_stripe_id'];
    yearlyCadPriceId = json['yearly_cad_price_id'];
    stripeProductId = json['stripe_product_id'];
    monthlyUsdStripeId = json['monthly_usd_stripe_id'];
    monthlyUsdPriceId = json['monthly_usd_price_id'];
    monthlyCadStripeId = json['monthly_cad_stripe_id'];
    monthlyCadPriceId = json['monthly_cad_price_id'];
    monthlyAppleProductId = json['monthly_apple_product_id'];
    yearlyAppleProductId = json['yearly_apple_product_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['sequence'] = sequence;
    data['name'] = name;
    data['name_fr'] = nameFr;
    data['type'] = type;
    data['status'] = status;
    data['yearly_price'] = yearlyPrice;
    data['monthly_price'] = monthlyPrice;
    data['trial_days'] = trialDays;
    data['details'] = details;
    data['plan_for'] = planFor;
    data['include'] = include;
    data['connect'] = connect;
    data['no_of_clients'] = noOfClients;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['yearly_usd_stripe_id'] = yearlyUsdStripeId;
    data['yearly_usd_price_id'] = yearlyUsdPriceId;
    data['yearly_cad_stripe_id'] = yearlyCadStripeId;
    data['yearly_cad_price_id'] = yearlyCadPriceId;
    data['stripe_product_id'] = stripeProductId;
    data['monthly_usd_stripe_id'] = monthlyUsdStripeId;
    data['monthly_usd_price_id'] = monthlyUsdPriceId;
    data['monthly_cad_stripe_id'] = monthlyCadStripeId;
    data['monthly_cad_price_id'] = monthlyCadPriceId;
    data['monthly_apple_product_id'] = monthlyAppleProductId;
    data['yearly_apple_product_id'] = yearlyAppleProductId;
    return data;
  }
}

double? _toDouble(dynamic value) {
  if (value == null) return null;
  if (value is int) return value.toDouble();
  if (value is double) return value;
  if (value is String) return double.tryParse(value);
  return null;
}
