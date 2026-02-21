import 'package:flutter/material.dart';

List<Widget> buildCorners(Color color) => [
  Positioned(
    top: 16,
    left: 16,
    child: Corner(color: color, top: true, left: true),
  ),
  Positioned(
    top: 16,
    right: 16,
    child: Corner(color: color, top: true, left: false),
  ),
  Positioned(
    bottom: 16,
    left: 16,
    child: Corner(color: color, top: false, left: true),
  ),
  Positioned(
    bottom: 16,
    right: 16,
    child: Corner(color: color, top: false, left: false),
  ),
];

class Corner extends StatelessWidget {
  final Color color;
  final bool top, left;

  const Corner({
    super.key,
    required this.color,
    required this.top,
    required this.left,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        border: Border(
          top: top ? BorderSide(color: color, width: 2) : BorderSide.none,
          bottom: !top ? BorderSide(color: color, width: 2) : BorderSide.none,
          left: left ? BorderSide(color: color, width: 2) : BorderSide.none,
          right: !left ? BorderSide(color: color, width: 2) : BorderSide.none,
        ),
      ),
    );
  }
}