import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities.dart';
import 'iphone.dart';

List<Widget> screensFor(Product p) => [
  for (final s in p.screens) ScreenshotScreen(s, label: '${p.name} screen'),
  if (p.mock == MockKind.furniture) const FurnitureMock(),
  if (p.mock == MockKind.news) const NewsMock(),
];

TextStyle _t(double size, Color color, [FontWeight weight = FontWeight.w400]) =>
    AppText.body(size, color: color, weight: weight).copyWith(height: 1.25);

class FurnitureMock extends StatelessWidget {
  const FurnitureMock({super.key});

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF231F1A);
    return PhoneScreen(
      background: const Color(0xFFF6F2EC),
      darkText: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Discover', style: _t(26, ink, FontWeight.w700)),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final (i, c) in ['Chairs', 'Sofas', 'Tables'].indexed)
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: i == 0 ? ink : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    c,
                    style: _t(11, i == 0 ? Colors.white : ink, FontWeight.w600),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          for (final row in const [
            [
              ('Lounge chair', Icons.chair_rounded, Color(0xFFC9955C)),
              ('Dining chair', Icons.chair_alt_rounded, Color(0xFF6F8A72)),
            ],
            [
              ('Cloud sofa', Icons.weekend_rounded, Color(0xFF8B6F5C)),
              ('King bed', Icons.bed_rounded, Color(0xFF5F6F86)),
            ],
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  for (final (i, item) in row.indexed) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 170,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Center(
                                child: Icon(item.$2, size: 68, color: item.$3),
                              ),
                            ),
                            Text(item.$1, style: _t(12, ink, FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          const Spacer(),
          Container(
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              boxShadow: const [
                BoxShadow(color: Color(0x1F000000), blurRadius: 18),
              ],
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Icon(Icons.home_rounded, color: ink),
                Icon(Icons.search_rounded, color: Color(0xFFA8A29A)),
                Icon(Icons.favorite_border_rounded, color: Color(0xFFA8A29A)),
                Icon(Icons.shopping_bag_outlined, color: Color(0xFFA8A29A)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NewsMock extends StatelessWidget {
  const NewsMock({super.key});

  static Widget _bar(double width, [Color color = const Color(0x26FFFFFF)]) =>
      Container(
        width: width,
        height: 8,
        margin: const EdgeInsets.only(bottom: 7),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
      );

  @override
  Widget build(BuildContext context) => PhoneScreen(
    background: const Color(0xFF0C111C),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('News', style: _t(26, Colors.white, FontWeight.w700)),
        const SizedBox(height: 12),
        Container(
          height: 190,
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2B62B8), Color(0xFF111C33)],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('TOP HEADLINES', style: _t(10, Colors.white70)),
              const SizedBox(height: 10),
              _bar(200, Colors.white70),
              _bar(140, Colors.white70),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final source in const ['BBC News', 'ARY News', 'Al Jazeera'])
          Container(
            height: 76,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF151B28),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFF24304A),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.article_outlined,
                      color: Color(0xFF3D8BFF),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _bar(140),
                    _bar(100),
                    Text(source, style: _t(10, const Color(0xFF7D8AA5))),
                  ],
                ),
              ],
            ),
          ),
      ],
    ),
  );
}