import 'package:flutter/material.dart';

import '../data/user_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_logo.dart';
import '../widgets/news_carousel.dart';
import '../widgets/pin_sheet.dart';
import 'phone_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  bool _balanceVisible = true;

  AppUser get _user =>
      UserStore.currentUser ??
      const AppUser(phone: '', name: 'Guest', dob: '', nrc: '', address: '');

  void _soon(String name) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text('$name is coming soon')));

  Future<void> _transfer() async {
    final ok = await confirmTransferPin(context, _user);
    if (!mounted || !ok) return;
    _soon('Transfer');
  }

  void _onService(_Service s) {
    if (s.label == 'Transfer') {
      _transfer();
    } else {
      _soon(s.label);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_buildHome(), _placeholder('Wallet', Icons.account_balance_wallet_outlined),
        _placeholder('History', Icons.history), _buildProfile()];
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: IndexedStack(index: _tab, children: pages),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.green,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: const CircleBorder(),
        onPressed: () => _soon('QR scanner'),
        child: const Icon(Icons.qr_code_scanner_rounded, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(0, Icons.home_rounded, 'Home'),
            _navItem(1, Icons.account_balance_wallet_outlined, 'Wallet'),
            const SizedBox(width: 48),
            _navItem(2, Icons.access_time_rounded, 'History'),
            _navItem(3, Icons.person_outline_rounded, 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final selected = _tab == index;
    final color = selected ? AppColors.green : AppColors.muted;
    return InkWell(
      onTap: () => setState(() => _tab = index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            Text(label, style: TextStyle(color: color, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildHome() {
    final user = _user;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const BrandLogo(size: 26, color: AppColors.green),
                const Spacer(),
                Stack(
                  children: [
                    IconButton(
                      onPressed: () => _soon('Notifications'),
                      icon: const Icon(Icons.notifications_none_rounded, color: AppColors.greenDark, size: 28),
                    ),
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.mint,
                  child: Text(user.initials,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, color: AppColors.greenDark, fontSize: 18)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name.toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text(user.maskedPhone, style: const TextStyle(color: AppColors.muted)),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => _soon('My QR'),
                  child: const Column(
                    children: [
                      Icon(Icons.qr_code_2_rounded, size: 36, color: AppColors.greenDark),
                      Text('My QR', style: TextStyle(color: AppColors.green, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _balanceCard(user),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Services', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                TextButton(onPressed: () => _soon('All services'), child: const Text('Show all')),
              ],
            ),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 4,
              mainAxisSpacing: 16,
              crossAxisSpacing: 8,
              childAspectRatio: 0.78,
              children: [for (final s in _services) _serviceTile(s)],
            ),
            const SizedBox(height: 16),
            const Text('News', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            const NewsCarousel(),
          ],
        ),
      ),
    );
  }

  Widget _balanceCard(AppUser user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Account Balance', style: TextStyle(color: Colors.white70, fontSize: 15)),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => setState(() => _balanceVisible = !_balanceVisible),
                child: Icon(
                  _balanceVisible ? Icons.visibility : Icons.visibility_off,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _balanceVisible ? '${user.balance.toStringAsFixed(2)} MMK' : '•••••• MMK',
            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _serviceTile(_Service s) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _onService(s),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: s.color,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(s.icon, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 6),
          Text(
            s.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(fontSize: 12, height: 1.2),
          ),
        ],
      ),
    );
  }

  Widget _placeholder(String title, IconData icon) {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: AppColors.green),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            const Text('Nothing here yet', style: TextStyle(color: AppColors.muted)),
          ],
        ),
      ),
    );
  }

  Widget _buildProfile() {
    final user = _user;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 8),
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.mint,
            child: Text(user.initials,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.greenDark)),
          ),
          const SizedBox(height: 12),
          Center(child: Text(user.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
          const SizedBox(height: 20),
          _profileRow(Icons.phone_outlined, 'Phone', user.maskedPhone),
          _profileRow(Icons.cake_outlined, 'Date of birth', user.dob),
          _profileRow(Icons.badge_outlined, 'NRC', user.nrc),
          _profileRow(Icons.home_outlined, 'Address', user.address),
          if (user.referral.isNotEmpty) _profileRow(Icons.card_giftcard_outlined, 'Referral code', user.referral),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () {
              UserStore.signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const PhoneScreen()),
                (_) => false,
              );
            },
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
        ],
      ),
    );
  }

  Widget _profileRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                Text(value.isEmpty ? '-' : value, style: const TextStyle(fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Service {
  final String label;
  final IconData icon;
  final Color color;
  const _Service(this.label, this.icon, this.color);
}

const _services = [
  _Service('Transfer', Icons.swap_horiz_rounded, AppColors.green),
  _Service('Top Up', Icons.phone_iphone_rounded, Color(0xFF0E8C7E)),
  _Service('Pay Bill', Icons.receipt_long_rounded, Color(0xFF2E9E4F)),
  _Service('Gift Cards', Icons.card_giftcard_rounded, Color(0xFF5FA52E)),
  _Service('Credit Card Repayment', Icons.credit_card_rounded, Color(0xFFE8862A)),
  _Service('Cash In', Icons.arrow_circle_down_rounded, AppColors.greenDark),
  _Service('Cash Out', Icons.arrow_circle_up_rounded, Color(0xFFE25B5B)),
  _Service('Support', Icons.chat_bubble_outline_rounded, Color(0xFF24A8BF)),
];

