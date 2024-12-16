import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/uiComponents/CardWithBgPageLayout/CardWithBgPageLayoutBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MapPageLayout/MapPageLayoutBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiAspectRatio/MiAspectRatioBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiBottomSheet/MiBottomSheetBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiButton/MiBackButton/MiBackButtonBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiButton/MiQuantityButton/MiQuantityButtonBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiButton/MiShareButton/MiShareButtonBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiButtonMenu/MiButtonMenuBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiButton/MiDrawerButton/MiDrawerButtonBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiCollapsibleCard/MiCollapsibleCardBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiColumn/MiColumnBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiCondition/MiConditionBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiContainer/MiContainerBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiDatePicker/MiDatePickerBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiDivider/MiDividerBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiDropdown/MiDropdownBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiFlexible/MiFlexibleBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiGroupCard/MiGroupCardBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiGroupCardList/MiGroupCardListBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiImageCarousal/MiImageCarousalBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiImagePicker/MiImagePickerBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiLargeCard/MiLargeCardBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImageBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiOrderCard/MiOrderCardBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiProgresBar/MiProgressBarBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiReorderList/MiReorderListBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiRadio/MiRadioBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiRow/MiRowBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiSearchField/MiSearchFieldBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiSection/MiSectionBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiSelectFromListButton/MiSelectFromListButtonBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiSideSheet/MiSideSheetBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiSlider/MiSliderBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiSmallCard/MiSmallCardBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiCheckbox/MiCheckboxBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiIcon/MiIconBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiListView/MiListViewBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiSpacing/MiSpacingBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiTable/MiTableBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiTextBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiTextFormField/MiTextFormFieldBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiTimePicker/MiTimePickerBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiToggleSwitch/MiToggleSwitchBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/PageLayout/PageLayoutBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiButton/MiButtonBuilder.dart';
import 'package:misrut_core/src/features/bottomSheet/ui/DefaultBottomSheet.dart/MiDefaultBottomSheetBuilder.dart';
import 'package:misrut_core/src/features/bottomSheet/ui/IMiBottomSheet/IMiBottomSheetBuilder.dart';
import 'package:misrut_core/src/features/bottomSheet/ui/MiListBottomSheet/MiListBottomSheetBuilder.dart';
import 'package:misrut_core/src/features/bottomSheet/ui/MiSelectFromListBottomSheet/MiSelectFromListBottomSheetBuilder.dart';
import 'package:misrut_core/src/features/default/ui/DefaultPageLayout/DefaultPageLayoutBuilder.dart';
import 'package:misrut_core/src/features/default/ui/MiHeader/MiHeaderBuilder.dart';
import 'package:misrut_core/src/features/progressForm/ui/MiProgressForm/MiProgressFormBuilder.dart';
import 'package:misrut_core/src/features/slivers/MiSliverAppBar/MiSliverAppBarBuilder.dart';

class MiFactory {
  final Map<String, IMiWidgetBuilder> _builders;
  late MiCubit _cubit;

  MiFactory({
    Map<String, IMiWidgetBuilder>? builders,
  }) : _builders = builders ?? {};

  void init({
    MiConditionBuilder miConditionBuilder = const MiConditionBuilder(),
    PageLayoutBuilder pageLayoutBuilder = const PageLayoutBuilder(),
    DefaultPageLayoutBuilder defaultPageLayoutBuilder =
        const DefaultPageLayoutBuilder(),
    CardWithBgPageLayoutBuilder cardWithBgPageLayoutBuilder =
        const CardWithBgPageLayoutBuilder(),
    MapPageLayoutBuilder mapPageLayoutBuilder = const MapPageLayoutBuilder(),
    MiColumnBuilder miColumnBuilder = const MiColumnBuilder(),
    MiRowBuilder miRowBuilder = const MiRowBuilder(),
    MiHeaderBuilder miHeaderBuilder = const MiHeaderBuilder(),
    MiListViewBuilder miListViewBuilder = const MiListViewBuilder(),
    IMiBottomSheetBuilder iMiBottomSheetBuilder = const IMiBottomSheetBuilder(),
    MiListBottomSheetBuilder miListBottomSheetBuilder =
        const MiListBottomSheetBuilder(),
    MiDefaultBottomSheetBuilder miDefaultBottomSheetBuilder =
        const MiDefaultBottomSheetBuilder(),
    MiSelectFromListBottomSheetBuilder miSelectFromListBottomSheetBuilder =
        const MiSelectFromListBottomSheetBuilder(),
    MiGroupCardBuilder miGroupCardBuilder = const MiGroupCardBuilder(),
    MiGroupCardListBuilder miGroupCardListBuilder =
        const MiGroupCardListBuilder(),
    MiSmallCardBuilder mismallCardBuilder = const MiSmallCardBuilder(),
    MiButtonBuilder miButtonBuilder = const MiButtonBuilder(),
    MiTextBuilder miTextBuilder = const MiTextBuilder(),
    MiIconBuilder miIconBuilder = const MiIconBuilder(),
    MiTextFormFieldBuilder miTextFormFieldBuilder =
        const MiTextFormFieldBuilder(),
    MiSearchFieldBuilder miSearchFieldBuilder = const MiSearchFieldBuilder(),
    MiDropdownBuilder miDropdownBuilder = const MiDropdownBuilder(),
    MiCheckboxBuilder miCheckboxBuilder = const MiCheckboxBuilder(),
    MiToggleSwitchBuilder miToggleSwitchBuilder = const MiToggleSwitchBuilder(),
    MiButtonMenuBuilder miButtonMenuBuilder = const MiButtonMenuBuilder(),
    MiDrawerButtonBuilder miDrawerButtonBuilder = const MiDrawerButtonBuilder(),
    MiBackButtonBuilder miBackButtonBuilder = const MiBackButtonBuilder(),
    MiShareButtonBuilder miShareButtonBuilder = const MiShareButtonBuilder(),
    MiReorderListBuilder miReorderListBuilder = const MiReorderListBuilder(),
    MiNetworkImageBuilder miNetworkImageBuilder = const MiNetworkImageBuilder(),
    MiRadioBuilder miRadioBuilder = const MiRadioBuilder(),
    MiSpacingBuilder miSpacingBuilder = const MiSpacingBuilder(),
    MiImagePickerBuilder miImagePickerBuilder = const MiImagePickerBuilder(),
    MiDatePickerBuilder miDatePickerBuilder = const MiDatePickerBuilder(),
    MiProgressFormBuilder miProgressFormBuilder = const MiProgressFormBuilder(),
    MiSelectFromListButtonBuilder miSelectFromListButtonBuilder =
        const MiSelectFromListButtonBuilder(),
    MiBottomSheetBuilder miBottomSheetBuilder = const MiBottomSheetBuilder(),
    MiQuantityButtonBuilder miQuantityButtonBuilder =
        const MiQuantityButtonBuilder(),
    MiOrderCardBuilder miOrderCardBuilder = const MiOrderCardBuilder(),
    MiOrderCardBuilder miOrderCardTwoBuilder = const MiOrderCardBuilder(),
    MiDividerBuilder miDividerBuilder = const MiDividerBuilder(),
    MiCollapsibleCardBuilder miCollapsibleCardBuilder =
        const MiCollapsibleCardBuilder(),
    MiSideSheetBuilder miSideSheetBuilder = const MiSideSheetBuilder(),
    MiTableBuilder miTableBuilder = const MiTableBuilder(),
    MiImageCarouselBuilder miImageCarouselBuilder =
        const MiImageCarouselBuilder(),
    MiProgressBarBuilder miProgressBarBuilder = const MiProgressBarBuilder(),
    MiFlexibleBuilder miFlexibleBuilder = const MiFlexibleBuilder(),
    MiLargeCardBuilder miLargeCard = const MiLargeCardBuilder(),
    MiSliderBuilder miSliderBuilder = const MiSliderBuilder(),
    MiContainerBuilder miContainerBuilder = const MiContainerBuilder(),
    MiSectionBuilder miSectionBuilder = const MiSectionBuilder(),
    MiAspectRatioBuilder miAspectRatioBuilder = const MiAspectRatioBuilder(),
    MiTimePickerBuilder miTimePickerBuilder = const MiTimePickerBuilder(),
    MiSliverAppBarBuilder miSliverAppBarBuilder = const MiSliverAppBarBuilder(),
    Map<String, IMiWidgetBuilder>? additionalBuilders,
  }) {
    _builders[MiConditionBuilder.componentName] = miConditionBuilder;
    _builders[PageLayoutBuilder.componentName] = pageLayoutBuilder;
    _builders[DefaultPageLayoutBuilder.componentName] =
        defaultPageLayoutBuilder;
    _builders[CardWithBgPageLayoutBuilder.componentName] =
        cardWithBgPageLayoutBuilder;
    _builders[MapPageLayoutBuilder.componentName] = mapPageLayoutBuilder;
    _builders[MiColumnBuilder.componentName] = miColumnBuilder;
    _builders[MiRowBuilder.componentName] = miRowBuilder;
    _builders[MiHeaderBuilder.componentName] = miHeaderBuilder;
    _builders[MiListViewBuilder.componentName] = miListViewBuilder;
    _builders[IMiBottomSheetBuilder.componentName] = iMiBottomSheetBuilder;
    _builders[MiListBottomSheetBuilder.componentName] =
        miListBottomSheetBuilder;
    _builders[MiDefaultBottomSheetBuilder.componentName] =
        miDefaultBottomSheetBuilder;
    _builders[MiSelectFromListBottomSheetBuilder.componentName] =
        miSelectFromListBottomSheetBuilder;
    _builders[MiGroupCardBuilder.componentName] = miGroupCardBuilder;
    _builders[MiGroupCardListBuilder.componentName] = miGroupCardListBuilder;
    _builders[MiSmallCardBuilder.componentName] = mismallCardBuilder;
    _builders[MiButtonBuilder.componentName] = miButtonBuilder;
    _builders[MiTextBuilder.componentName] = miTextBuilder;
    _builders[MiIconBuilder.componentName] = miIconBuilder;
    _builders[MiTextFormFieldBuilder.componentName] = miTextFormFieldBuilder;
    _builders[MiSearchFieldBuilder.componentName] = miSearchFieldBuilder;
    _builders[MiDropdownBuilder.componentName] = miDropdownBuilder;
    _builders[MiCheckboxBuilder.componentName] = miCheckboxBuilder;
    _builders[MiToggleSwitchBuilder.componentName] = miToggleSwitchBuilder;
    _builders[MiButtonMenuBuilder.componentName] = miButtonMenuBuilder;
    _builders[MiDrawerButtonBuilder.componentName] = miDrawerButtonBuilder;
    _builders[MiBackButtonBuilder.componentName] = miBackButtonBuilder;
    _builders[MiShareButtonBuilder.componentName] = miShareButtonBuilder;
    _builders[MiReorderListBuilder.componentName] = miReorderListBuilder;
    _builders[MiNetworkImageBuilder.componentName] = miNetworkImageBuilder;
    _builders[MiRadioBuilder.componentName] = miRadioBuilder;
    _builders[MiSpacingBuilder.componentName] = miSpacingBuilder;
    _builders[MiImagePickerBuilder.componentName] = miImagePickerBuilder;
    _builders[MiDatePickerBuilder.componentName] = miDatePickerBuilder;
    _builders[MiProgressFormBuilder.componentName] = miProgressFormBuilder;
    _builders[MiSelectFromListButtonBuilder.componentName] =
        miSelectFromListButtonBuilder;
    _builders[MiBottomSheetBuilder.componentName] = miBottomSheetBuilder;
    _builders[MiQuantityButtonBuilder.componentName] = miQuantityButtonBuilder;
    _builders[MiOrderCardBuilder.componentName] = miOrderCardBuilder;
    _builders[MiOrderCardBuilder.componentName] = miOrderCardTwoBuilder;
    _builders[MiDividerBuilder.componentName] = miDividerBuilder;
    _builders[MiCollapsibleCardBuilder.componentName] =
        miCollapsibleCardBuilder;
    _builders[MiSideSheetBuilder.componentName] = miSideSheetBuilder;
    _builders[MiTableBuilder.componentName] = miTableBuilder;
    _builders[MiImageCarouselBuilder.componentName] = miImageCarouselBuilder;
    _builders[MiProgressBarBuilder.componentName] = miProgressBarBuilder;
    _builders[MiFlexibleBuilder.componentName] = miFlexibleBuilder;
    _builders[MiLargeCardBuilder.componentName] = miLargeCard;
    _builders[MiSliderBuilder.componentName] = miSliderBuilder;
    _builders[MiContainerBuilder.componentName] = miContainerBuilder;
    _builders[MiSectionBuilder.componentName] = miSectionBuilder;
    _builders[MiAspectRatioBuilder.componentName] = miAspectRatioBuilder;
    _builders[MiTimePickerBuilder.componentName] = miTimePickerBuilder;
    _builders[MiSliverAppBarBuilder.componentName] = miSliverAppBarBuilder;
    if (additionalBuilders != null) {
      _builders.addAll(additionalBuilders);
    }
  }

  MiCubit get cubit => _cubit;

  Widget? build(
    Map component,
    MiCubit cubit, [
    Map? widgetArgs,
  ]) {
    _cubit = cubit;
    return _builders[component['component']]
        ?.build(component, this, widgetArgs ?? {});
  }

  dynamic resolve(dynamic component, Map widgetArgs) {
    if (component == null) {
      return null;
    }
    if (component is Map && component['component'] != null) {
      return _builders[component['component']]
          ?.build(component, this, widgetArgs);
    }
    if (component is Map && component['condition'] != null) {
      // component['true'] = resolve(component['true'], widgetArgs);
      // component['false'] = resolve(component['false'], widgetArgs);
      Map newComponent = {
        "component": MiConditionBuilder.componentName,
        "widgetCondition": component,
      };
      return resolve(newComponent, widgetArgs);
    }
    if (component is List) {
      return component.map((e) => resolve(e, widgetArgs)).toList();
    }
    return component;
  }
}
