// import 'package:flutter/material.dart';

// import 'package:misrut_core/src/core/uiComponents/CardWithBgPageLayout/CardWithBgPageLayoutBuilder.dart';
// import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
// import 'package:misrut_core/src/core/uiComponents/MapPageLayout/MapPageLayoutBuilder.dart';
// import 'package:misrut_core/src/features/chat/ui/ChatPageLayout/ChatPageLayoutBuilder.dart';
// import 'package:misrut_core/src/features/default/ui/DefaultPageLayout/DefaultPageLayoutBuilder.dart';

// class PageLayoutBuilder implements IMiWidgetBuilder {
//   static const String componentName = 'page';
//   static const String typeKey = 'pageLayout';

//   const PageLayoutBuilder();

//   @override
//   Widget build(
//     Map component,
//     MiFactory factory,
//     MiCubit cubit,
//     Map widgetArgs,
//   ) {
//     switch (component[typeKey]) {
//       case DefaultPageLayoutBuilder.typeValue:
//         component['component'] = DefaultPageLayoutBuilder.componentName;
//         return factory.resolve(component, cubit, widgetArgs);
//       case ChatPageLayoutBuilder.typeValue:
//         component['component'] = ChatPageLayoutBuilder.componentName;
//         return factory.resolve(component, cubit, widgetArgs);
//       case CardWithBgPageLayoutBuilder.typeValue:
//         component['component'] = CardWithBgPageLayoutBuilder.componentName;
//         return factory.resolve(component, cubit, widgetArgs);
//       case MapPageLayoutBuilder.typeValue:
//         component['component'] = MapPageLayoutBuilder.componentName;
//         return factory.resolve(component, cubit, widgetArgs);
//       default:
//         return const SizedBox.shrink();
//     }
//   }
// }
