// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:misrut_core/src/core/models/Param.dart';
// import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
// import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

// class MyDrawer extends MiStatelessWidget {
//   const MyDrawer({
//     super.key,
//     required super.cubit,
//     required super.widgetArgs,
//     super.padding,
//     super.margin,
//     super.alignment,
//     super.color,
//     super.width,
//     super.height,
//   });

//   List<Widget> setChildren(BuildContext context, Map<String, dynamic> user) {
//     if (user['MERCH_ID'] == null) {
//       return [];
//     }
//     if (user['MERCH_ROLE'] == Constants.userRoleOwner) {
//       return [
//         _buildDrawerListELements(
//           context: context,
//           listTitle: 'Home',
//           listTitleIcon: Icons.home_filled,
//           index: 0,
//         ),
//         _buildDrawerListELements(
//           context: context,
//           listTitle: 'Manage Menu',
//           listTitleIcon: Icons.menu_book_outlined,
//           index: 1,
//         ),
//         _buildDrawerListELements(
//           context: context,
//           listTitle: 'Manage Team',
//           listTitleIcon: Icons.group,
//           index: 2,
//         ),
//         _buildDrawerListELements(
//           context: context,
//           listTitle: 'Previous Orders',
//           listTitleIcon: Icons.history,
//           index: 3,
//         ),
//         _buildDrawerListELements(
//           context: context,
//           listTitle: 'My Deliveries',
//           listTitleIcon: Icons.delivery_dining_rounded,
//           index: 4,
//         ),
//         _buildDrawerListELements(
//           context: context,
//           listTitle: 'Manage Customers',
//           listTitleIcon: Icons.person,
//           index: 5,
//         ),
//       ];
//     } else if (user['MERCH_ROLE'] == Constants.userRoleManager) {
//       return [
//         _buildDrawerListELements(
//           context: context,
//           listTitle: 'Home',
//           listTitleIcon: Icons.home_filled,
//           index: 0,
//         ),
//         _buildDrawerListELements(
//           context: context,
//           listTitle: 'Manage Menu',
//           listTitleIcon: Icons.menu_book_outlined,
//           index: 1,
//         ),
//         _buildDrawerListELements(
//           context: context,
//           listTitle: 'Manage Team',
//           listTitleIcon: Icons.group,
//           index: 2,
//         ),
//         _buildDrawerListELements(
//           context: context,
//           listTitle: 'Previous Orders',
//           listTitleIcon: Icons.history,
//           index: 3,
//         ),
//         _buildDrawerListELements(
//           context: context,
//           listTitle: 'My Deliveries',
//           listTitleIcon: Icons.delivery_dining_rounded,
//           index: 4,
//         ),
//         _buildDrawerListELements(
//           context: context,
//           listTitle: 'Manage Customers',
//           listTitleIcon: Icons.person,
//           index: 5,
//         ),
//       ];
//     } else if (user['MERCH_ROLE'] == Constants.userRoleDeliveryBoy) {
//       return [
//         _buildDrawerListELements(
//           context: context,
//           listTitle: 'Home',
//           listTitleIcon: Icons.home_filled,
//           index: 1,
//         ),
//       ];
//     }
//     return [];
//   }

//   @override
//   Widget? buildWidget(BuildContext context) {
//     return null;
//   }

//   @override
//   Widget build(BuildContext context) {
//     Map<String, dynamic> user = context.read<UserRepository>().user!;
//     return Container(
//       color: CustomTheme.white,
//       width: 327,
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.start,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding: const EdgeInsets.only(top: 16, right: 16),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 GestureDetector(
//                   onTap: () {
//                     Navigator.of(context).pop();
//                   },
//                   child: const Icon(Icons.close, size: 30),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 12),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.start,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 user['MERCH_LOGO_PATH'] == null
//                     ? const SizedBox.shrink()
//                     : SizedBox(
//                         height: 60,
//                         width: 60,
//                         child: MiNetworkImage(
//                           cubit: cubit,
//                           widgetArgs: widgetArgs,
//                           imageUrl: Param.nullable(user['MERCH_LOGO_PATH']),
//                         ),
//                       ),
//                 const SizedBox(height: 12),
//                 Text(
//                   '${user['USER_FIRST_NAME']} ${user['USER_LAST_NAME']}',
//                   style: TextStyle(
//                     color: resolveColor('t1'),
//                     fontSize: 20,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 LayoutBuilder(builder: (context, constaints) {
//                   return Row(
//                     children: [
//                       user['MERCH_UNIQUE_URL'] == null
//                           ? const SizedBox.shrink()
//                           : GestureDetector(
//                               onTap: () async {
//                                 // Clipboard.setData(
//                                 //   ClipboardData(
//                                 //     text: user['MERCH_UNIQUE_URL'],
//                                 //   ),
//                                 // ).then(
//                                 //   (_) {
//                                 //     ScaffoldMessenger.of(context)
//                                 //         .showSnackBar(
//                                 //       const SnackBar(
//                                 //         content: Text(
//                                 //             "Link copied to clipboard!"),
//                                 //       ),
//                                 //     );
//                                 //   },
//                                 // );
//                                 await Share.share(
//                                   "Hey! Have you seen our menu? \nClick the below link to see what we have to offer. \n${user['MERCH_UNIQUE_URL']}",
//                                 );
//                               },
//                               child: Container(
//                                 width: constaints.maxWidth * 0.45,
//                                 decoration: BoxDecoration(
//                                     color: CustomTheme.white,
//                                     borderRadius: BorderRadius.circular(6),
//                                     boxShadow: [
//                                       BoxShadow(
//                                         color: CustomTheme.cardShadow,
//                                         blurRadius: 8,
//                                         offset: const Offset(1, 1),
//                                       ),
//                                     ],
//                                     border: Border.all(
//                                         color: CustomTheme.accent, width: 1)),
//                                 padding:
//                                     const EdgeInsets.symmetric(vertical: 6),
//                                 child: Row(
//                                   mainAxisSize: MainAxisSize.min,
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     Icon(
//                                       Icons.share,
//                                       color: CustomTheme.accent,
//                                       size: 12,
//                                     ),
//                                     const SizedBox(width: 2),
//                                     Text(
//                                       "Share Menu",
//                                       style: TextStyle(
//                                         color: CustomTheme.accent,
//                                         fontSize: 16,
//                                         fontWeight: FontWeight.w600,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                       SizedBox(
//                         width: constaints.maxWidth * 0.05,
//                       ),
//                       user['GOOGLE_REVIEW_LINK'] == null
//                           ? const SizedBox.shrink()
//                           : GestureDetector(
//                               onTap: () async {
//                                 // Clipboard.setData(
//                                 //   ClipboardData(
//                                 //     text: user['GOOGLE_REVIEW_LINK'],
//                                 //   ),
//                                 // ).then(
//                                 //   (_) {
//                                 //     ScaffoldMessenger.of(context)
//                                 //         .showSnackBar(
//                                 //       const SnackBar(
//                                 //         content: Text(
//                                 //             "Link copied to clipboard!"),
//                                 //       ),
//                                 //     );
//                                 //   },
//                                 // );
//                                 await Share.share(
//                                   "Hey! \nWe hope you are enjoying our services. We would love to hear about your experience to improve our services at \n${user['GOOGLE_REVIEW_LINK']}",
//                                 );
//                               },
//                               child: Container(
//                                 width: constaints.maxWidth * 0.45,
//                                 decoration: BoxDecoration(
//                                     color: CustomTheme.white,
//                                     borderRadius: BorderRadius.circular(6),
//                                     boxShadow: [
//                                       BoxShadow(
//                                         color: CustomTheme.cardShadow,
//                                         blurRadius: 8,
//                                         offset: const Offset(1, 1),
//                                       ),
//                                     ],
//                                     border: Border.all(
//                                         color: CustomTheme.accent, width: 1)),
//                                 padding:
//                                     const EdgeInsets.symmetric(vertical: 6),
//                                 child: Row(
//                                   mainAxisSize: MainAxisSize.min,
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     Icon(
//                                       Icons.share,
//                                       color: CustomTheme.accent,
//                                       size: 12,
//                                     ),
//                                     const SizedBox(width: 2),
//                                     Text(
//                                       "Get Review",
//                                       style: TextStyle(
//                                         color: CustomTheme.accent,
//                                         fontSize: 16,
//                                         fontWeight: FontWeight.w600,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                     ],
//                   );
//                 }),
//                 const SizedBox(height: 12),
//                 user['MERCH_QR_PATH'] == null
//                     ? const SizedBox.shrink()
//                     : Center(
//                         child: GestureDetector(
//                           onTap: () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => const ViewQrPage(),
//                               ),
//                             );
//                           },
//                           child: Container(
//                             height: 56,
//                             decoration: BoxDecoration(
//                               color: CustomTheme.accent,
//                               borderRadius: BorderRadius.circular(14),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: CustomTheme.cardShadow,
//                                   blurRadius: 14,
//                                   offset: const Offset(2, 2),
//                                 ),
//                               ],
//                             ),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               crossAxisAlignment: CrossAxisAlignment.center,
//                               children: [
//                                 Icon(
//                                   Icons.qr_code_scanner_outlined,
//                                   color: CustomTheme.t2,
//                                   size: 24,
//                                 ),
//                                 const SizedBox(
//                                   width: 10,
//                                 ),
//                                 Text(
//                                   "View Menu QR",
//                                   style: TextStyle(
//                                     color: CustomTheme.t2,
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w700,
//                                   ),
//                                 ),
//                                 const SizedBox(
//                                   width: 11,
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                 const SizedBox(height: 24),
//                 const Divider(),
//                 const SizedBox(height: 22),
//                 Column(
//                     mainAxisAlignment: MainAxisAlignment.start,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: children)
//               ],
//             ),
//           ),
//           const Spacer(),
//           TextButton(
//             style: TextButton.styleFrom(
//               padding: const EdgeInsets.fromLTRB(5, 12, 10, 12),
//             ),
//             onPressed: () {
//               // context.read<AuthBloc>().add(LoggedOut());
//               showDialog(
//                 context: context,
//                 builder: (context) {
//                   return const SignOutPrompt();
//                 },
//               );
//               // ZoomDrawer.of(context)!.close();
//             },
//             child: Row(
//               children: [
//                 const SizedBox(width: 20),
//                 const SizedBox(width: 10),
//                 Icon(
//                   Icons.logout,
//                   size: 28,
//                   color: CustomTheme.darkAccent,
//                 ),
//                 const SizedBox(width: 22),
//                 Text(
//                   'Signout',
//                   style: TextStyle(
//                     color: CustomTheme.darkAccent,
//                     fontSize: 17,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 20),
//           Center(
//             child: RichText(
//               textAlign: TextAlign.justify,
//               text: TextSpan(
//                 text: 'Powered by',
//                 style: TextStyle(
//                   fontSize: 15,
//                   fontWeight: FontWeight.w500,
//                   color: CustomTheme.t1,
//                   fontFamily: "Montserrat",
//                 ),
//                 children: <TextSpan>[
//                   TextSpan(
//                     text: " misrut",
//                     style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w700,
//                         color: CustomTheme.accent,
//                         fontFamily: "Montserrat"),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(height: 16),
//         ],
//       ),
//     );
//   }

//   Widget _buildDrawerListELements({
//     required BuildContext context,
//     required String listTitle,
//     required IconData listTitleIcon,
//     required int index,
//   }) {
//     return InkWell(
//       onTap: () {
//         context.read<DrawerProvider>().updatePage(index);
//         Navigator.of(context).pop();
//       },
//       child: Padding(
//         padding: const EdgeInsets.only(bottom: 4),
//         child: Center(
//           child: Container(
//             decoration: BoxDecoration(
//               color: (index == context.read<DrawerProvider>().index)
//                   ? CustomTheme.lightAccent
//                   : Colors.transparent,
//               borderRadius: BorderRadius.circular(14),
//             ),
//             height: 56,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.start,
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 const SizedBox(
//                   width: 20,
//                 ),
//                 Icon(
//                   listTitleIcon,
//                   color: CustomTheme.darkAccent,
//                   size: 24,
//                 ),
//                 const SizedBox(
//                   width: 16,
//                 ),
//                 Text(
//                   listTitle,
//                   style: TextStyle(
//                     color: CustomTheme.darkAccent,
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
