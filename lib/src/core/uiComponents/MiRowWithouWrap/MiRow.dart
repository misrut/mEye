// import 'package:flutter/material.dart';
// import 'package:misrut_core/src/core/models/Param.dart';
// import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';

// class MiRowWithoutWrap extends MiStatelessWidget {
//   final Param<List, List>? children;
//   final Param<MainAxisAlignment, String>? mainAxisAlignment;
//   final Param<CrossAxisAlignment, String>? crossAxisAlignment;
//   final Param<WrapAlignment, String>? runAxisAlignment;
//   final Param<double, num>? spacing;

//   const MiRowWithoutWrap({
//     super.key,
//     required super.cubit,
//     required super.widgetArgs,
//     super.padding,
//     super.margin,
//     super.alignment,
//     super.color,
//     super.width,
//     super.height,
//     this.children,
//     this.mainAxisAlignment,
//     this.crossAxisAlignment,
//     this.runAxisAlignment,
//     this.spacing,
//     this.runSpacing,
//   });

//   List<Widget>? processChildren(List? children, double? spacing) {
//     return children
//         ?.map((e) => (e is Widget)
//             ? Padding(
//                 padding: EdgeInsets.only(right: spacing ?? 16),
//                 child: e,
//               )
//             : const SizedBox.shrink())
//         .toList();
//   }

//   @override
//   Widget buildWidget(BuildContext context) {
//     return StreamBuilder(
//       stream: cubit?.stream,
//       builder: (context, snapshot) {
//         return Wrap(
//           alignment: resolveParam(mainAxisAlignment) ?? WrapAlignment.start,
//           crossAxisAlignment:
//               resolveParam(crossAxisAlignment) ?? WrapCrossAlignment.start,
//           runAlignment: resolveParam(runAxisAlignment) ?? WrapAlignment.start,
//           spacing: resolveParam(spacing) ?? 0,
//           runSpacing: resolveParam(runSpacing) ?? 0,
//           children: resolveParam(children)?.whereType<Widget>().toList() ?? [],
//         );
//       },
//     );
//   }
// }
