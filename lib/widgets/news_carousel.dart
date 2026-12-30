import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class NewsItem {
  final String title;
  final String subtitle;
  final List<Color> colors;
  const NewsItem(this.title, this.subtitle, this.colors);
}

const newsItems = [
  NewsItem('Cash back on every MMQR payment', 'Earn up to 5% at partner shops',
      [AppColors.greenDark, AppColors.greenBright]),
  NewsItem('Pay your bills without fees', 'Electricity, water and internet this month',
      [Color(0xFF1E7A5A), Color(0xFF48C78E)]),
  NewsItem('Refer a friend, earn rewards', 'Both of you get a bonus after sign-up',
      [Color(0xFF2F6B2F), Color(0xFF8BC34A)]),
  NewsItem('Top up with zero fees', 'All mobile operators, instantly',
      [Color(0xFF0E8C7E), Color(0xFF3BD1B5)]),
  NewsItem('Gift cards are here', 'Shop your favourite brands with GreenPay',
      [Color(0xFF5FA52E), Color(0xFFB5E36B)]),
  NewsItem('Stay safe with your PIN', 'Never share your PIN or OTP with anyone',
      [Color(0xFF1B5E3B), Color(0xFF2EB85C)]),
];

/// Auto-sliding news carousel with page dots. Loops every few seconds.
class NewsCarousel extends StatefulWidget {
  const NewsCarousel({super.key});

  @override
  State<NewsCarousel> createState() => _NewsCarouselState();
}

class _NewsCarouselState extends State<NewsCarousel> {
  final _controller = PageController(viewportFraction: 0.9);
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_controller.hasClients) return;
      final next = (_index + 1) % newsItems.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 150,
          child: PageView.builder(
            controller: _controller,
            itemCount: newsItems.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) => _NewsSlide(item: newsItems[i]),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(newsItems.length, (i) {
            final active = i == _index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 18 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: active ? AppColors.green : const Color(0xFFBFD9C8),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _NewsSlide extends StatelessWidget {
  final NewsItem item;
  const _NewsSlide({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Container(
        padding: const EdgeInsets.all(18),
        alignment: Alignment.bottomLeft,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: item.colors),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(item.title,
                style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(item.subtitle, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
