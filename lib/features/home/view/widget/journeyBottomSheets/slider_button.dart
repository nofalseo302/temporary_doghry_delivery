// import 'package:delivery/core/utils/app_colors.dart';
// import 'package:flutter/material.dart';
//
// class SliderButton extends StatefulWidget {
//   final double width;
//   final double height;
//   final String label;
//   final Color backgroundColor;
//   final Color buttonColor;
//   final VoidCallback onSlideComplete;
//
//   const SliderButton({
//     super.key,
//     required this.width,
//     required this.height,
//     this.label = "Slide to unlock",
//     this.backgroundColor = Colors.grey,
//     this.buttonColor = Colors.blue,
//     required this.onSlideComplete,
//   });
//
//   @override
//   State<SliderButton> createState() => _SliderButtonState();
// }
//
// class _SliderButtonState extends State<SliderButton> {
//   double buttonPosition = 0.0;
//   bool isComplete = false;
//
//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         // Use actual available width instead of widget.width (which might be infinity)
//         final double actualWidth = widget.width == double.infinity
//             ? constraints.maxWidth
//             : widget.width;
//         final double maxSlide = actualWidth - widget.height;
//         final double threshold = maxSlide * 0.75; // 75% of the way (easier to trigger)
//
//         return Stack(
//           alignment: Alignment.centerLeft,
//           children: [
//             Container(
//               width: actualWidth,
//               height: widget.height,
//               decoration: BoxDecoration(
//                 color: widget.backgroundColor,
//                 borderRadius: BorderRadius.circular(widget.height / 2),
//               ),
//               alignment: Alignment.center,
//               child: Text(
//                 widget.label,
//                 style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//               ),
//             ),
//             Positioned(
//               left: buttonPosition,
//               child: GestureDetector(
//                 onHorizontalDragStart: (details) {
//                   // Reset state at the beginning of each drag
//                   setState(() {
//                     isComplete = false;
//                   });
//                 },
//                 onHorizontalDragUpdate: (details) {
//                   setState(() {
//                     buttonPosition += details.delta.dx;
//                     if (buttonPosition < 0) {
//                       buttonPosition = 0;
//                     }
//                     if (buttonPosition > maxSlide) {
//                       buttonPosition = maxSlide;
//                     }
//
//                     // Check if slider reached threshold
//                     if (buttonPosition >= threshold && !isComplete) {
//                       isComplete = true;
//                       final percentage = (buttonPosition / maxSlide * 100).toStringAsFixed(0);
//
//                       // Call callback immediately
//                       widget.onSlideComplete();
//                     }
//                   });
//                 },
//                 onHorizontalDragEnd: (details) {
//                   // Reset position immediately
//                   setState(() {
//                     buttonPosition = 0;
//                     isComplete = false;
//                   });
//                 },
//                 child: Padding(
//                   padding: const EdgeInsets.all(7.0),
//                   child: Container(
//                     width: widget.height - 10,
//                     height: widget.height - 10,
//                     decoration: BoxDecoration(
//                       color: widget.buttonColor,
//                       shape: BoxShape.circle,
//                     ),
//                     child: const Icon(
//                       Icons.keyboard_double_arrow_right_sharp,
//                       color: AppColors.redColor,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }
