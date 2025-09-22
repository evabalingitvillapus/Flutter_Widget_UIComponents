// Modified Code

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show timeDilation;

void main() {
  runApp(MaterialApp(home: RadialExpansionDemo()));
}

class Photo extends StatelessWidget {
  const Photo({
    super.key,
    required this.photo,
    required this.color,
    required this.onTap,
  });

  final String photo;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).primaryColor.withOpacity(0.1),
      child: InkWell(
        onTap: onTap,
        child: Image.asset(
          photo,
          fit: BoxFit.cover, // ✅ Modified from contain → cover for better filling
        ),
      ),
    );
  }
}

class RadialExpansion extends StatelessWidget {
  RadialExpansion({
    super.key,
    required this.maxRadius,
    required this.child,
  }) : clipRectSize = 2.0 * (maxRadius / math.sqrt2);

  final double maxRadius;
  final double clipRectSize;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Center(
        child: SizedBox(
          width: clipRectSize,
          height: clipRectSize,
          child: ClipRect(
            child: child,
          ),
        ),
      ),
    );
  }
}

class RadialExpansionDemo extends StatelessWidget {
  static const double kMinRadius = 100.0;
  static const double kMaxRadius = 150.0;
  static const opacityCurve = Interval(0.0, 0.75, curve: Curves.fastOutSlowIn);

  static Tween<Rect?> _createRectTween(Rect? begin, Rect? end) {
    return MaterialRectCenterArcTween(begin: begin, end: end);
  }

  // ✅ Used planets instead of superheroes
  final List<Map<String, String>> planets = [
    {
      "name": "Mercury",
      "image": "assets/images/mercury.jpg",
      "desc": "Mercury is the smallest planet and closest to the Sun."
    },
    {
      "name": "Venus",
      "image": "assets/images/venus.jpg",
      "desc": "Venus is the hottest planet with thick toxic atmosphere."
    },
    {
      "name": "Earth",
      "image": "assets/images/earth.jpg",
      "desc": "Earth is our home planet with abundant life and water."
    },
    {
      "name": "Mars",
      "image": "assets/images/mars.jpg",
      "desc": "Mars is the red planet known for its iron-rich soil."
    },
    {
      "name": "Jupiter",
      "image": "assets/images/jupiter.jpg",
      "desc": "Jupiter is the largest planet with a giant red spot."
    },
  ];

  // ✅ Fullscreen page with circular Hero
  static Widget _buildPage(
      BuildContext context, String imageName, String title, String description) {
    return Scaffold(
      backgroundColor: Colors.grey[300],
      body: Center(
        child: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Hero(
            tag: imageName,
            createRectTween: _createRectTween,
            // ✅ Added ClipRRect with large borderRadius for circular final shape
            child: ClipRRect(
              borderRadius: BorderRadius.circular(kMaxRadius), // Circle at full page
              child: SizedBox(
                width: kMaxRadius * 2,
                height: kMaxRadius * 2,
                child: Image.asset(imageName, fit: BoxFit.cover),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        color: Colors.black87,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 10),
            Text(description,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.white70)),
          ],
        ),
      ),
    );
  }

  // ✅ Grid tile with rounded square that transitions to circle during Hero
  Widget _buildHero(
      BuildContext context, String imageName, String title, String desc) {
    return SizedBox(
      width: kMinRadius * 4,
      height: kMinRadius * 4,
      child: Hero(
        tag: imageName,
        createRectTween: _createRectTween,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) {
                    return FadeTransition(
                      opacity: animation,
                      child: _buildPage(context, imageName, title, desc),
                    );
                  },
                ),
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4.0), // ✅ Start as rounded square
              // Explanation: This small border radius on the grid tile makes it a rounded square.
              // During Hero animation, Flutter interpolates borderRadius to the larger kMaxRadius in _buildPage,
              // creating a smooth square → circle morph effect.
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 8,
                      spreadRadius: 2,
                      offset: const Offset(2, 4),
                    ),
                  ],
                ),
                child: Image.asset(imageName, fit: BoxFit.cover),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    timeDilation = 3.0; // ✅ Slower animation for smooth Hero transition

    return Scaffold(
      backgroundColor: Colors.grey[500], // ✅ Overall background color
      appBar: AppBar(
        title: const Text('Planets Radial Hero'),
        backgroundColor: Colors.deepPurple, // ✅ Modified AppBar color
      ),
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: GridView.count(
          crossAxisCount: 5,
          crossAxisSpacing: 15,
          mainAxisSpacing: 20,
          children: planets
              .map((planet) => _buildHero(
              context, planet["image"]!, planet["name"]!, planet["desc"]!))
              .toList(),
        ),
      ),
    );
  }
}
