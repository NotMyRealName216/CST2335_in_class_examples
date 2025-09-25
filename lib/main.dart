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
          // PAGE-WIDE GREEN BORDER + WHITE BACKGROUND
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: Colors.green,
              width: 4,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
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

                // 4) Meat images
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    stackImageText('images/beef.jpg', 'BEEF'),
                    const SizedBox(width: 12),
                    stackImageText('images/chicken.jpg', 'CHICKEN'),
                    const SizedBox(width: 12),
                    stackImageText('images/pork.jpg', 'PORK'),
                    const SizedBox(width: 12),
                    stackImageText('images/seafood.jpg', 'SEAFOOD'),
                  ],
                ),

                // 5) By Course
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    const Text("BY COURSE", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ImageStackText('images/maindish.jpg', 'Main Dishes'),
                        const SizedBox(width: 12),
                        ImageStackText('images/salad.jpg', 'Salad Recipes'),
                        const SizedBox(width: 12),
                        ImageStackText('images/sidedish.jpg', 'Side Dishes'),
                        const SizedBox(width: 12),
                        ImageStackText('images/crockpot.jpg', 'Crockpot'),
                      ],
                    ),
                  ],
                ),

                // 7) By Dessert
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 10),
                    const Text("BY DESSERT", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ImageStackText('images/icecream.jpg', 'Ice Cream'),
                        const SizedBox(width: 12),
                        ImageStackText('images/brownies.jpg', 'Brownies'),
                        const SizedBox(width: 12),
                        ImageStackText('images/pies.jpg', 'Pies'),
                        const SizedBox(width: 12),
                        ImageStackText('images/cookies.jpg', 'Cookies'),
                      ],
                    ),
                  ],
                ),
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

// Text in the center of image
Widget stackImageText(String imagePath, String text) {
  return Stack(
    alignment: Alignment.center,
    children: [
      CircleAvatar(
        backgroundImage: AssetImage(imagePath),
        radius: 50,
      ),
      Text(
        text,
        style: TextStyle(
            color: Colors.white, fontWeight: FontWeight.bold),
      ),
    ],
  );
}
// widgets bottom of my images
Widget ImageStackText(String imagePath, String text) {
  return Column(
    children: [
      CircleAvatar(
        backgroundImage: AssetImage(imagePath),
        radius: 50,
      ),
      Container(
        //color: Colors.black54,
        width: 100,
        padding: EdgeInsets.symmetric(vertical: 2),
        child: Text(
          text, textAlign: TextAlign.center,
          style: TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),

    ],
  );
}

