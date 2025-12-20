// import 'package:flutter/material.dart';
// import 'package:life_message_ai/l10n/l10n.dart';

// class LogoutButton extends StatelessWidget {
//   final Animation<Offset> slideAnimation;
//   final VoidCallback onLogout;
//   final BuildContext parentContext;

//   const LogoutButton({
//     super.key,
//     required this.slideAnimation,
//     required this.onLogout,
//     required this.parentContext,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(parentContext).size.width;
//     final isSmallScreen = screenWidth < 400;

//     return Positioned(
//       top: 16,
//       left: 16,
//       child: SlideTransition(
//         position: slideAnimation,
//         child: GestureDetector(
//           onTap: onLogout,
//           child: Container(
//             padding: EdgeInsets.symmetric(
//               horizontal: isSmallScreen ? 12 : 16,
//               vertical: isSmallScreen ? 8 : 10,
//             ),
//             decoration: BoxDecoration(
//               color: Colors.red.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(20),
//               border: Border.all(
//                 color: Colors.red.withOpacity(0.3),
//                 width: 1.5,
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.1),
//                   blurRadius: 10,
//                   offset: const Offset(0, 4),
//                 ),
//               ],
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(
//                   Icons.logout,
//                   size: isSmallScreen ? 16 : 18,
//                   color: Colors.red,
//                 ),
//                 if (!isSmallScreen) ...[
//                   const SizedBox(width: 6),
//                   Text(
//                     context.l10n.logout,
//                     style: const TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.red,
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }