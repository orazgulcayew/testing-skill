class CheckoutResponse {
  final String checkoutUrl;
  final String chargeId;

  const CheckoutResponse({
    required this.checkoutUrl,
    required this.chargeId,
  });

  factory CheckoutResponse.fromJson(Map<String, dynamic> json) {
    return CheckoutResponse(
      checkoutUrl: json['checkoutUrl'] as String,
      chargeId: json['chargeId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'checkoutUrl': checkoutUrl,
      'chargeId': chargeId,
    };
  }
}

