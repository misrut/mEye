import 'package:flutter/material.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/uiComponents/CardWithBgPageLayout/CardWithBgPageLayout.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:meye/src/core/uiComponents/MapPageLayout/MapPageLayout.dart';
import 'package:meye/src/core/uiComponents/MiAspectRatio/MiAspectRatioBuilder.dart';
import 'package:meye/src/core/uiComponents/MiBottomCard/MiBottomCard.dart';
import 'package:meye/src/core/uiComponents/MiBottomSheet/MiBottomSheetBuilder.dart';
import 'package:meye/src/core/uiComponents/MiButton/MiBackButton/MiBackButtonBuilder.dart';
import 'package:meye/src/core/uiComponents/MiButton/MiButton.dart';
import 'package:meye/src/core/uiComponents/MiButton/MiAudioRecorder/MiAudioRecorder.dart';
import 'package:meye/src/core/uiComponents/MiButton/MiMicButton/MiMicButton.dart';
import 'package:meye/src/core/uiComponents/MiButton/MiQuantityButton/MiQuantityButtonBuilder.dart';
import 'package:meye/src/core/uiComponents/MiButton/MiShareButton/MiShareButtonBuilder.dart';
import 'package:meye/src/core/uiComponents/MiButton/MiSliderButton/MiSliderButtonBuilder.dart';
import 'package:meye/src/core/uiComponents/MiButtonMenu/MiButtonMenu.dart';
import 'package:meye/src/core/uiComponents/MiButton/MiDrawerButton/MiDrawerButtonBuilder.dart';
import 'package:meye/src/core/uiComponents/MiChip/MiChip.dart';
import 'package:meye/src/core/uiComponents/MiCollapsibleCard/MiCollapsibleCardBuilder.dart';
import 'package:meye/src/core/uiComponents/MiColumn/MiColumn.dart';
import 'package:meye/src/core/uiComponents/MiCondition/MiConditionBuilder.dart';
import 'package:meye/src/core/uiComponents/MiContainer/MiContainer.dart';
import 'package:meye/src/core/uiComponents/MiCheckbox/MiCheckbox.dart';
import 'package:meye/src/core/uiComponents/MiDatePicker/MiDatePicker.dart';
import 'package:meye/src/core/uiComponents/MiDropdown/MiDropdown.dart';
import 'package:meye/src/core/uiComponents/MiDatePicker/MiDatePickerBuilder.dart';
import 'package:meye/src/core/uiComponents/MiDiscoveryCard/MiDiscoveryCard.dart';
import 'package:meye/src/core/uiComponents/MiDivider/MiDividerBuilder.dart';
import 'package:meye/src/core/uiComponents/MiDropdown/MiDropdownBuilder.dart';
import 'package:meye/src/core/uiComponents/MiFlexible/MiFlexibleBuilder.dart';
import 'package:meye/src/core/uiComponents/MiGroupCard/MiGroupCard.dart';
import 'package:meye/src/core/uiComponents/MiGroupCardList/MiGroupCardList.dart';
import 'package:meye/src/core/uiComponents/MiHorizontalListView/MiHorizontalListView.dart';
import 'package:meye/src/core/uiComponents/MiHeaderWithNavButtons/MiHeaderWithNavButtons.dart';
import 'package:meye/src/core/uiComponents/MiIcon/MiIcon.dart';
import 'package:meye/src/core/uiComponents/MiImageCarousal/MiImageCarousalBuilder.dart';
import 'package:meye/src/core/uiComponents/MiImagePicker/MiImagePicker.dart';
import 'package:meye/src/core/uiComponents/MiLargeCard/MiLargeCard.dart';
import 'package:meye/src/core/uiComponents/MiLineChart/MiLineChart.dart';
import 'package:meye/src/core/uiComponents/MiListView/MiListView.dart';
import 'package:meye/src/core/uiComponents/MiNetworkImage/MiNetworkImageBuilder.dart';
import 'package:meye/src/core/uiComponents/MiOrderCard/MiOrderCardBuilder.dart';
import 'package:meye/src/core/uiComponents/MiProgresBar/MiProgressBarBuilder.dart';
import 'package:meye/src/core/uiComponents/MiReorderList/MiReorderListBuilder.dart';
import 'package:meye/src/core/uiComponents/MiRadio/MiRadioBuilder.dart';
import 'package:meye/src/core/uiComponents/MiRichTextEditor/MiRichTextEditor.dart';
import 'package:meye/src/core/uiComponents/MiRow/MiRow.dart';
import 'package:meye/src/core/uiComponents/MiScrollableRow/MiScrollableRow.dart';
import 'package:meye/src/core/uiComponents/MiSearchField/MiSearchField.dart';
import 'package:meye/src/core/uiComponents/MiSection/MiSection.dart';
import 'package:meye/src/core/uiComponents/MiSelectFromListButton/MiSelectFromListButtonBuilder.dart';
import 'package:meye/src/core/uiComponents/MiSideSheet/MiSideSheetBuilder.dart';
import 'package:meye/src/core/uiComponents/MiSlider/MiSliderBuilder.dart';
import 'package:meye/src/core/uiComponents/MiSmallCard/MiSmallCard.dart';
import 'package:meye/src/core/uiComponents/MiCheckbox/MiCheckboxBuilder.dart';
import 'package:meye/src/core/uiComponents/MiSpacing/MiSpacingBuilder.dart';
import 'package:meye/src/core/uiComponents/MiTable/MiTableBuilder.dart';
import 'package:meye/src/core/uiComponents/MiTableCalendar/MiTableCalendarBuilder.dart';
import 'package:meye/src/core/uiComponents/MiTabs/MiTabs.dart';
import 'package:meye/src/core/uiComponents/MiText/MiText.dart';
import 'package:meye/src/core/uiComponents/MiTextFormField/MiTextFormField.dart';
import 'package:meye/src/core/uiComponents/MiTextFieldWithSuggestions/MiTextFieldWithSuggestions.dart';
import 'package:meye/src/core/uiComponents/MiTimePicker/MiTimePickerBuilder.dart';
import 'package:meye/src/core/uiComponents/MiToggleSwitch/MiToggleSwitchBuilder.dart';
import 'package:meye/src/core/uiComponents/MiTooltipButton/MiTooltipButton.dart';
import 'package:meye/src/core/uiComponents/PageLayout/PageLayout.dart';
import 'package:meye/src/features/bottomSheet/ui/DefaultBottomSheet.dart/MiDefaultBottomSheetBuilder.dart';
import 'package:meye/src/features/bottomSheet/ui/IMiBottomSheet/IMiBottomSheetBuilder.dart';
import 'package:meye/src/features/bottomSheet/ui/MiListBottomSheet/MiListBottomSheetBuilder.dart';
import 'package:meye/src/features/bottomSheet/ui/MiSelectFromListBottomSheet/MiSelectFromListBottomSheetBuilder.dart';
import 'package:meye/src/features/chat/ui/ChatBottomBar/ChatBottomBar.dart';
import 'package:meye/src/features/chat/ui/ChatPageLayout/ChatPageLayout.dart';
import 'package:meye/src/features/default/ui/DefaultPageLayout/DefaultPageLayout.dart';
import 'package:meye/src/features/default/ui/MiHeader/MiHeader.dart';
import 'package:meye/src/features/drawer/MiDrawer.dart';
import 'package:meye/src/features/filter/ui/FilterPageLayout/FilterPageLayout.dart';
import 'package:meye/src/features/drawer/MiSidebar.dart';
import 'package:meye/src/features/list/ui/ListPageLayout/ListPageLayout.dart';
import 'package:meye/src/features/list/ui/NestedListPageLayout/NestedListPageLayout.dart';
import 'package:meye/src/features/ordering/ui/OrderingPageLayout.dart';
import 'package:meye/src/features/purchase_ordering/ui/PurchaseOrderingPageLayout.dart';
import 'package:meye/src/features/progressForm/ui/MiProgressForm/MiProgressFormBuilder.dart';
import 'package:meye/src/features/slivers/MiSliverAppBar/MiSliverAppBarBuilder.dart';

class MiFactory {
  Map<String, IMiWidgetBuilder> _builders;
  Map<String, Widget Function(ComponentConfig)> _newBuilders;

  MiFactory({
    Map<String, IMiWidgetBuilder>? builders,
    Map<String, Widget Function(ComponentConfig)>? newBuilders,
  }) : _builders = builders ??
            {
              ..._coreBuilders,
              ...builders ?? {},
            },
        _newBuilders = newBuilders ?? {
          ..._coreNewBuilders,
          ...newBuilders ?? {},
        };

  factory MiFactory.custom({
    Map<String, IMiWidgetBuilder>? additionalBuilders,
    Map<String, Widget Function(ComponentConfig)>? additionalNewBuilders,
  }) {
    Map<String, IMiWidgetBuilder> builders = {};
    builders.addAll(_coreBuilders);
    if (additionalBuilders != null) {
      builders.addAll(additionalBuilders);
    }
    Map<String, Widget Function(ComponentConfig)> newBuilders = {};
    newBuilders.addAll(_coreNewBuilders);
    if (additionalNewBuilders != null) {
      newBuilders.addAll(additionalNewBuilders);
    }
    return MiFactory(builders: builders, newBuilders: newBuilders);
  }

  static const Map<String, IMiWidgetBuilder> _coreBuilders = {
    MiConditionBuilder.componentName: MiConditionBuilder(),
    // PageLayoutBuilder.componentName: PageLayoutBuilder(),
    // DefaultPageLayoutBuilder.componentName: DefaultPageLayoutBuilder(),
    // CardWithBgPageLayoutBuilder.componentName: CardWithBgPageLayoutBuilder(),
    // MapPageLayoutBuilder.componentName: MapPageLayoutBuilder(),
    // MiColumnBuilder.componentName: MiColumnBuilder(),
    // MiRowBuilder.componentName: MiRowBuilder(),
    // MiHeaderBuilder.componentName: MiHeaderBuilder(),
    // MiListViewBuilder.componentName: MiListViewBuilder(),
    IMiBottomSheetBuilder.componentName: IMiBottomSheetBuilder(),
    MiListBottomSheetBuilder.componentName: MiListBottomSheetBuilder(),
    MiDefaultBottomSheetBuilder.componentName: MiDefaultBottomSheetBuilder(),
    MiSelectFromListBottomSheetBuilder.componentName:
        MiSelectFromListBottomSheetBuilder(),
    // MiGroupCardBuilder.componentName: MiGroupCardBuilder(),
    // MiGroupCardListBuilder.componentName: MiGroupCardListBuilder(),
    // MiSmallCardBuilder.componentName: MiSmallCardBuilder(),
    // MiButtonBuilder.componentName: MiButtonBuilder(),
    // MiText.componentName: MiText(),
    // MiIconBuilder.componentName: MiIconBuilder(),
    // MiTextFormFieldBuilder.componentName: MiTextFormFieldBuilder(),
    // MiSearchFieldBuilder.componentName: MiSearchFieldBuilder(),
    MiDropdownBuilder.componentName: MiDropdownBuilder(),
    MiCheckboxBuilder.componentName: MiCheckboxBuilder(),
    MiToggleSwitchBuilder.componentName: MiToggleSwitchBuilder(),
    // MiButtonMenuBuilder.componentName: MiButtonMenuBuilder(),
    MiDrawerButtonBuilder.componentName: MiDrawerButtonBuilder(),
    MiBackButtonBuilder.componentName: MiBackButtonBuilder(),
    MiShareButtonBuilder.componentName: MiShareButtonBuilder(),
    MiReorderListBuilder.componentName: MiReorderListBuilder(),
    MiNetworkImageBuilder.componentName: MiNetworkImageBuilder(),
    MiRadioBuilder.componentName: MiRadioBuilder(),
    MiSpacingBuilder.componentName: MiSpacingBuilder(),
    // MiImagePickerBuilder.componentName: MiImagePickerBuilder(),
    MiDatePickerBuilder.componentName: MiDatePickerBuilder(),
    MiProgressFormBuilder.componentName: MiProgressFormBuilder(),
    MiSelectFromListButtonBuilder.componentName:
        MiSelectFromListButtonBuilder(),
    MiBottomSheetBuilder.componentName: MiBottomSheetBuilder(),
    MiQuantityButtonBuilder.componentName: MiQuantityButtonBuilder(),
    MiOrderCardBuilder.componentName: MiOrderCardBuilder(),
    MiDividerBuilder.componentName: MiDividerBuilder(),
    MiCollapsibleCardBuilder.componentName: MiCollapsibleCardBuilder(),
    MiSideSheetBuilder.componentName: MiSideSheetBuilder(),
    MiTableBuilder.componentName: MiTableBuilder(),
    MiImageCarouselBuilder.componentName: MiImageCarouselBuilder(),
    MiProgressBarBuilder.componentName: MiProgressBarBuilder(),
    MiFlexibleBuilder.componentName: MiFlexibleBuilder(),
    // MiLargeCardBuilder.componentName: MiLargeCardBuilder(),
    MiSliderBuilder.componentName: MiSliderBuilder(),
    // MiContainerBuilder.componentName: MiContainerBuilder(),
    // MiSectionBuilder.componentName: MiSectionBuilder(),
    MiAspectRatioBuilder.componentName: MiAspectRatioBuilder(),
    MiTimePickerBuilder.componentName: MiTimePickerBuilder(),
    MiSliverAppBarBuilder.componentName: MiSliverAppBarBuilder(),
    MiSliderButtonBuilder.componentName: MiSliderButtonBuilder(),
  };

  void addBuilders({
    Map<String, IMiWidgetBuilder>? additionalBuilders,
  }) {
    if (additionalBuilders != null) {
      _builders.addAll(additionalBuilders);
    }
  }

  static const Map<String, Widget Function(ComponentConfig)> _coreNewBuilders = {
    MiText.componentName: MiText.builder,
    MiIcon.componentName: MiIcon.builder,
    MiColumn.componentName: MiColumn.builder,
    MiButtonMenu.componentName: MiButtonMenu.builder,
    PageLayout.componentName: PageLayout.builder,
    DefaultPageLayout.componentName: DefaultPageLayout.builder,
    MiHeader.componentName: MiHeader.builder,
    MapPageLayout.componentName: MapPageLayout.builder,
    CardWithBgPageLayout.componentName: CardWithBgPageLayout.builder,
    ChatPageLayout.componentName: ChatPageLayout.builder,
    OrderingPageLayout.componentName: OrderingPageLayout.builder,
    PurchaseOrderingPageLayout.componentName: PurchaseOrderingPageLayout.builder,
    MiDrawer.componentName: MiDrawer.builder,
    MiSidebar.componentName: MiSidebar.builder,
    MiImagePicker.componentName: MiImagePicker.builder,
    MiLineChart.componentName: MiLineChart.builder,
    MiMicButton.componentName: MiMicButton.builder,
    MiAudioRecorder.componentName: MiAudioRecorder.builder,
    MiRow.componentName: MiRow.builder,
    MiGroupCard.componentName: MiGroupCard.builder,
    MiListView.componentName: MiListView.builder,
    MiHorizontalListView.componentName: MiHorizontalListView.builder,
    MiGroupCardList.componentName: MiGroupCardList.builder,
    MiSmallCard.componentName: MiSmallCard.builder,
    MiScrollableRow.componentName: MiScrollableRow.builder,
    MiButton.componentName: MiButton.builder,
    MiLargeCard.componentName: MiLargeCard.builder,
    MiSection.componentName: MiSection.builder,
    MiContainer.componentName: MiContainer.builder,
    MiChip.componentName: MiChip.builder,
    ChatBottomBar.componentName: ChatBottomBar.builder,
    MiTextFormField.componentName: MiTextFormField.builder,
    MiSearchField.componentName: MiSearchField.builder,
    MiBottomCard.componentName: MiBottomCard.builder,
    MiTooltipButton.componentName: MiTooltipButton.builder,
    MiTextFieldWithSuggestions.componentName:
        MiTextFieldWithSuggestions.builder,
    MiHeaderWithNavButtons.componentName: MiHeaderWithNavButtons.builder,
    MiDiscoveryCard.componentName: MiDiscoveryCard.builder,
    ListPageLayout.componentName: ListPageLayout.builder,
    NestedListPageLayout.componentName: NestedListPageLayout.builder,
    FilterPageLayout.componentName: FilterPageLayout.builder,
    MiTabs.componentName: MiTabs.builder,
    MiTableCalendarBuilder.componentName: MiTableCalendarBuilder.builder,
    MiDatePicker.componentName: MiDatePicker.builder,
    MiCheckbox.componentName: MiCheckbox.builder,
    MiDropdown.componentName: MiDropdown.builder,
    MiRichTextEditor.componentName: MiRichTextEditor.builder,
  };

  Widget? build(
    Map? component,
    MiCubit cubit, [
    Map? widgetArgs,
  ]) {
    if (component == null) return null;
    Widget? widget = _builders[component['component']]
        ?.build(component, this, cubit, widgetArgs ?? {});
    if (widget != null) {
      return widget;
    } else {
      Widget Function(ComponentConfig)? builder =
          _newBuilders[component['component']];
      if (builder != null) {
        return builder(ComponentConfig(
          config: component,
          cubit: cubit,
          widgetArgs: widgetArgs,
        ));
      }
    }
    return null;
  }

  dynamic resolve(dynamic component, MiCubit cubit, Map widgetArgs) {
    if (component == null) {
      return null;
    }
    if (component is Map && component['component'] != null) {
      Widget? widget = _builders[component['component']]
          ?.build(component, this, cubit, widgetArgs);
      if (widget != null) {
        return widget;
      } else {
        Widget Function(ComponentConfig)? builder =
            _newBuilders[component['component']];
        if (builder != null) {
          return builder(ComponentConfig(
            config: component,
            cubit: cubit,
            widgetArgs: widgetArgs,
          ));
        }
      }
    }
    if (component is Map && component['condition'] != null) {
      // component['true'] = resolve(component['true'], widgetArgs);
      // component['false'] = resolve(component['false'], widgetArgs);
      Map newComponent = {
        "component": MiConditionBuilder.componentName,
        "widgetCondition": component,
      };
      return resolve(newComponent, cubit, widgetArgs);
    }
    if (component is List) {
      return component.map((e) => resolve(e, cubit, widgetArgs)).toList();
    }
    return component;
  }
}
