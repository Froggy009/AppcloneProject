import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppUser {
  final String phone;
  final String name;
  final String dob; // yyyy-MM-dd
  final String nrc;
  final String address;
  final String referral;
  /// One PIN signs the user in and approves transfers.
  final String pinHash;
  final double balance;

  const AppUser({
    required this.phone,
    required this.name,
    required this.dob,
    required this.nrc,
    required this.address,
    this.referral = '',
    this.pinHash = '',
    this.balance = 0,
  });

  AppUser copyWith({String? pinHash}) => AppUser(
        phone: phone,
        name: name,
        dob: dob,
        nrc: nrc,
        address: address,
        referral: referral,
        pinHash: pinHash ?? this.pinHash,
        balance: balance,
      );

  String get maskedPhone => phone.length > 4
      ? '*******${phone.substring(phone.length - 4)}'
      : phone;

  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isEmpty || parts.first.isEmpty ? name : parts.first;
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'name': name,
        'dob': dob,
        'nrc': nrc,
        'address': address,
        'referral': referral,
        'pinHash': pinHash,
        'balance': balance,
      };

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        phone: j['phone'] as String,
        name: j['name'] as String,
        dob: j['dob'] as String,
        nrc: j['nrc'] as String,
        address: j['address'] as String,
        referral: (j['referral'] ?? '') as String,
        pinHash: (j['pinHash'] ?? j['signInPinHash'] ?? '') as String,
        balance: ((j['balance'] ?? 0) as num).toDouble(),
      );
}

/// Local persistence for users, onboarding state and the signed-in session.
/// Swap the internals for Supabase/your API later without touching the screens.
class UserStore {
  UserStore._();

  static const _usersKey = 'gp_users';
  static const _onboardingKey = 'gp_onboarding_done';

  static SharedPreferences? _prefs;
  static final Map<String, AppUser> _users = {};
  static AppUser? currentUser;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_usersKey);
    if (raw != null) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      for (final e in decoded.entries) {
        _users[e.key] = AppUser.fromJson(e.value as Map<String, dynamic>);
      }
    }
  }

  static bool get onboardingDone => _prefs?.getBool(_onboardingKey) ?? false;

  static Future<void> markOnboardingDone() async =>
      _prefs?.setBool(_onboardingKey, true);

  static AppUser? findByPhone(String phone) => _users[phone];

  static Future<void> saveUser(AppUser user) async {
    _users[user.phone] = user;
    currentUser = user;
    await _persist();
  }

  static void signIn(AppUser user) => currentUser = user;

  static void signOut() => currentUser = null;

  static String hashPin(String pin) =>
      sha256.convert(utf8.encode('greenpay:$pin')).toString();

  static Future<void> _persist() async {
    final data = _users.map((k, v) => MapEntry(k, v.toJson()));
    await _prefs?.setString(_usersKey, jsonEncode(data));
  }
}
