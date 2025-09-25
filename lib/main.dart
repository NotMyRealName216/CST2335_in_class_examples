import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Layout Lab',
      debugShowCheckedModeBanner: false,
      home: RecipeBrowsePage(),
    );
  }
}

class RecipeBrowsePage extends StatelessWidget {
  const RecipeBrowsePage({super.key});

  static const double r = 50; // circle size

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          // PAGE-WIDE GREEN BORDER
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: Colors.green,
              width: 4,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            // ==== EXACTLY 8 CHILDREN ====
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1) Title (center)
                _textRow(
                  'BROWSE CATEGORIES',
                  centered: true,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),

                // 2) Paragraph (left)
                _textRow(
                  "Not sure about exactly which recipe you're looking for? "
                      "Do a search, or dive into our most popular categories.",
                  centered: false,
                  style: const TextStyle(fontSize: 14, height: 1.4, color: Colors.black87),
                ),

                // 3) By Meat (center)
                _textRow(
                  'BY MEAT',
                  centered: true,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 1.5),
                ),

                // 4) Meat images: text CENTER on image
                _imageRowSpaceAround(children: const [
                  CircleLabel(asset: 'images/beef.jpg', label: 'BEEF', style: OverlayStyle.center, radius: r),
                  CircleLabel(asset: 'images/chicken.jpg', label: 'CHICKEN', style: OverlayStyle.center, radius: r),
                  CircleLabel(asset: 'images/pork.jpg', label: 'PORK', style: OverlayStyle.center, radius: r),
                  CircleLabel(asset: 'images/seafood.jpg', label: 'SEAFOOD', style: OverlayStyle.center, radius: r),
                ]),

                // 5) By Course (center)
                _textRow(
                  'BY COURSE',
                  centered: true,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 1.5),
                ),

                // 6) Course images: text BOTTOM on image
                _imageRowSpaceAround(children: const [
                  CircleLabel(asset: 'images/maindish.jpg', label: 'Main Dishes', style: OverlayStyle.bottom, radius: r),
                  CircleLabel(asset: 'images/salad.jpg', label: 'Salad Recipes', style: OverlayStyle.bottom, radius: r),
                  CircleLabel(asset: 'images/sidedish.jpg', label: 'Side Dishes', style: OverlayStyle.bottom, radius: r),
                  CircleLabel(asset: 'images/crockpot.jpg', label: 'Crockpot', style: OverlayStyle.bottom, radius: r),
                ]),

                // 7) By Dessert (center)
                _textRow(
                  'BY DESSERT',
                  centered: true,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 1.5),
                ),

                // 8) Dessert images: text BOTTOM on image
                _imageRowSpaceAround(children: const [
                  CircleLabel(asset: 'images/icecream.jpg', label: 'Ice Cream', style: OverlayStyle.bottom, radius: r),
                  CircleLabel(asset: 'images/brownies.jpg', label: 'Brownies', style: OverlayStyle.bottom, radius: r),
                  CircleLabel(asset: 'images/pies.jpg', label: 'Pies', style: OverlayStyle.bottom, radius: r),
                  CircleLabel(asset: 'images/cookies.jpg', label: 'Cookies', style: OverlayStyle.bottom, radius: r),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ----- helpers -----

  static Widget _textRow(String s, {required bool centered, TextStyle? style}) {
    return Row(
      mainAxisAlignment: centered ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: [
        Flexible(
          child: Text(
            s,
            textAlign: centered ? TextAlign.center : TextAlign.left,
            style: style ?? const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  static Widget _imageRowSpaceAround({required List<Widget> children}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: children,
    );
  }
}

enum OverlayStyle { center, bottom }

class CircleLabel extends StatelessWidget {
  const CircleLabel({
    super.key,
    required this.asset,
    required this.label,
    this.style = OverlayStyle.center,
    this.radius = 50,
  });

  final String asset;
  final String label;
  final OverlayStyle style;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: Stack(
        children: [
          // Circle with image
          CircleAvatar(
            backgroundImage: AssetImage(asset),
            radius: radius,
            backgroundColor: Colors.transparent,
          ),

          // Overlay text
          if (style == OverlayStyle.center)
            Center(child: _overlayText(label, small: false))
          else
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _overlayText(label, small: true),
              ),
            ),
        ],
      ),
    );
  }

  Widget _overlayText(String s, {required bool small}) {
    return Text(
      s,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: small ? 12 : 16,
        fontWeight: FontWeight.w800,
        color: Colors.white,
        letterSpacing: small ? 0.3 : 1.2,
        shadows: const [
          Shadow(offset: Offset(0, 1), blurRadius: 2, color: Colors.black54),
        ],
      ),
    );
  }
}
