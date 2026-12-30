class Validators {
  Validators._();

  static final _phone = RegExp(r'^09\d{7,9}$');
  static final _nrc = RegExp(r'^\d{1,2}/[A-Z]+\([A-Z]\)\d{6}$');
  static final _pin = RegExp(r'^\d{6}$');
  static final _referral = RegExp(r'^[A-Z0-9]{4,12}$');

  static bool isValidPhone(String v) => _phone.hasMatch(v);
  static bool isValidNrc(String v) => _nrc.hasMatch(v.trim().toUpperCase());
  static bool isValidPin(String v) => _pin.hasMatch(v);
  static bool isValidReferral(String v) => _referral.hasMatch(v.trim().toUpperCase());

  static String? required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label is required' : null;
}
