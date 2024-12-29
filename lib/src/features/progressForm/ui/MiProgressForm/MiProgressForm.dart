import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/actions/ValidateFormAction.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiIcon/MiIcon.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';

class MiProgressForm extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<Widget, Map>? mainHeading;
  final ParamDeprecated<String, String>? mainTitle;
  final ParamDeprecated<String, String>? mainSubTitle;
  final ParamDeprecated<List, List>? sections;

  const MiProgressForm({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.mainHeading,
    required this.mainTitle,
    required this.mainSubTitle,
    required this.sections,
  });

  static const sectionIndexKey = "\${sectionIndex}";
  static const pageIndexKey = "\${pageIndex}";

  int get currentSectionIndex =>
      cubit?.getData(key: sectionIndexKey, widgetArgs: {}) ?? 0;

  int get currentPageIndex =>
      cubit?.getData(key: pageIndexKey, widgetArgs: {}) ?? 0;

  List get resolvedSections {
    List resolvedSections = [];
    for (int i = 0; i < (sections?.value.length ?? 0); i++) {
      var resolvedSection = resolve(sections?.value[i]);
      if (resolvedSection != null) {
        resolvedSections.add(resolvedSection);
      }
    }
    return resolvedSections;
  }

  List resolvedPages(Map currentSection) {
    List resolvedPages = [];
    for (int i = 0;
        i < ((currentSection["pages"] as List? ?? []).length);
        i++) {
      var resolvedPage = resolve(currentSection["pages"][i]);
      if (resolvedPage != null) {
        resolvedPages.add(resolvedPage);
      }
    }
    return resolvedPages;
  }

  @override
  Widget buildWidget(BuildContext context) {
    return StreamBuilder(
      stream: cubit?.stream,
      builder: (context, snapshot) {
        Map currentSection = resolvedSections[currentSectionIndex];
        Map currentPage = resolvedPages(currentSection)[currentPageIndex];
        Map page = currentPage;
        page['mainTitle'] = currentPage['mainTitle'] ??
            currentSection['mainTitle'] ??
            resolveParam(mainTitle);
        page['mainSubTitle'] = currentPage['mainSubTitle'] ??
            currentSection['mainSubTitle'] ??
            resolveParam(mainSubTitle);
        page['mainSubTitle'] = currentPage['mainSubTitle'] ??
            currentSection['mainSubTitle'] ??
            resolveParam(mainSubTitle);
        page['pageTitle'] =
            currentPage['pageTitle'] ?? currentSection['pageTitle'];
        page['pageSubTitle'] =
            currentPage['pageSubTitle'] ?? currentSection['pageSubTitle'];
        page['hideSidebar'] = currentPage['hideSidebar'] ??
            currentSection['hideSidebar'] ??
            false;
        page['runSpacing'] =
            currentPage['runSpacing'] ?? currentSection['runSpacing'] ?? 24;
        bool hideSidebar = page['hideSidebar'];
        return WillPopScope(
          onWillPop: () async {
            if (currentSectionIndex == 0 && currentPageIndex == 0) {
              return true;
            }
            bool enabled = true;
            if (page['previousButton']?['enabled'] != null) {
              var enabledValue = page['previousButton']['enabled'];
              dynamic newEnabled;
              if (enabledValue is String) {
                newEnabled = cubit?.getData(
                    key: page['previousButton']?['enabled'], widgetArgs: {});
              } else {
                newEnabled = resolveParam(ParamDeprecated(enabledValue));
              }
              if (newEnabled is bool) {
                enabled = newEnabled;
              }
            }
            if (enabled) {
              previousStep(page: page);
            }
            return false;
          },
          child: ResponsiveBuilder(
            builder: (context, constraints, layoutType) {
              double sidebarWidth = 0;
              double bodyWidth = 0;
              switch (layoutType) {
                case LayoutType.compact:
                  sidebarWidth = 0;
                  bodyWidth = constraints.maxWidth;
                  break;
                case LayoutType.medium:
                  if (!hideSidebar) {
                    sidebarWidth = 320;
                    bodyWidth = constraints.maxWidth - sidebarWidth;
                  } else {
                    bodyWidth = constraints.maxWidth;
                  }
                  break;
                case LayoutType.expanded ||
                      LayoutType.large ||
                      LayoutType.extraLarge:
                  if (!hideSidebar) {
                    sidebarWidth = constraints.maxWidth * 0.34;
                    bodyWidth = constraints.maxWidth * 0.66;
                  } else {
                    bodyWidth = constraints.maxWidth;
                  }
                  break;
              }
              return Stack(
                children: [
                  Positioned.fill(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (sidebarWidth > 0)
                          Container(
                            width: sidebarWidth,
                            color: resolveColor('surface'),
                          ),
                        Container(
                          width: bodyWidth,
                          color: resolveColor('white'),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (sidebarWidth > 0)
                        SizedBox(
                          width: sidebarWidth,
                          child: buildSideBar(page: currentPage),
                        ),
                      SizedBox(
                        width: bodyWidth,
                        child: buildBody(
                          page: currentPage,
                          layoutType: layoutType,
                        ),
                      ),
                    ],
                  ),
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding:
                            EdgeInsets.fromLTRB(sidebarWidth + 28, 0, 28, 28),
                        child: buildNavigationButtons(page: page),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget buildBody({required Map page, required LayoutType layoutType}) {
    var resolvedMainHeading = resolveParam(mainHeading);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (resolvedMainHeading != null)
          if (page['hideSidebar'] == true || layoutType == LayoutType.compact)
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: 18,
                horizontal: layoutType == LayoutType.compact ? 12 : 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 60,
                    child: resolvedMainHeading,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 8, top: 8),
                    child: Text(
                      resolve(page['mainTitle']) ?? '',
                      style: TextStyle(
                        color: resolveColor('onSurface'),
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            )
          else
            const SizedBox(height: 96)
        else
          const SizedBox(height: 32),
        if (layoutType == LayoutType.compact && page['hideSidebar'] != true)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: buildLinearProgress(),
          ),
        Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (page['hideMainTitleAndSubtitle'] != true)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resolve(page['pageTitle']) ?? '',
                      style: TextStyle(
                        color: resolveColor('onSurface'),
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      resolve(page['pageSubTitle']) ?? '',
                      style: TextStyle(
                        color: resolveColor('outlineVariant'),
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              buildFields(page: page, layoutType: layoutType),
              const SizedBox(height: 90),
            ],
          ),
        ),
      ],
    );
  }

  double getProgress() {
    int progress = 0;
    int total = 0;
    for (int i = 0; i < resolvedSections.length; i++) {
      Map section = resolvedSections[i];
      for (int j = 0; j < section["pages"].length; j++) {
        total++;
        if (currentSectionIndex > i) {
          progress++;
        } else if (currentSectionIndex == i && currentPageIndex > j) {
          progress++;
        }
      }
    }
    return (progress + 1) / total;
  }

  Widget buildLinearProgress() {
    return LinearProgressIndicator(
      value: getProgress(),
      color: resolveColor('coreTertiary'),
      backgroundColor: resolveColor('neutral90'),
      borderRadius: BorderRadius.circular(2),
    );
  }

  Widget buildFields({required Map page, required LayoutType layoutType}) {
    List unresolvedFields = [];
    for (var field in page['fields'] ?? []) {
      var newField = resolveParam(ParamDeprecated(field));
      if (newField != null) {
        unresolvedFields.add(newField);
      }
    }
    List fields =
        resolveComponent(unresolvedFields, widgetArgs ?? {}) as List? ?? [];
    List resolvedList = [];
    if (page['listKey'] != null) {
      List listData = resolveParam(ParamDeprecated(page['listKey'])) ?? [];
      var childComponent =
          resolveParam(ParamDeprecated(page['childComponent']));
      if (childComponent != null) {
        for (int i = 0; i < listData.length; i++) {
          Map newWidgetArgs = DataUtil.updateWidgetArgs(
              widgetArgs, [page['listKey'], '\${[$i]}']);
          var resolvedChildComponent =
              buildComponent(childComponent, newWidgetArgs) ?? [];
          resolvedList.add(resolvedChildComponent);
        }
      }
    }
    if (fields.isEmpty && resolvedList.isEmpty) {
      return const SizedBox();
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        double fullWidth = 0;
        double halfWidth = 0;
        if (page['hideSidebar'] == true) {
          if (layoutType == LayoutType.compact) {
            fullWidth = constraints.maxWidth - 40;
          } else {
            fullWidth = constraints.maxWidth * 0.7;
          }
        } else {
          switch (layoutType) {
            case LayoutType.compact:
              fullWidth = constraints.maxWidth - 40;
              break;
            case LayoutType.medium:
              fullWidth = 300;
              break;
            case LayoutType.expanded ||
                  LayoutType.large ||
                  LayoutType.extraLarge:
              if (constraints.maxWidth > 640) {
                fullWidth = 600;
              } else {
                fullWidth = constraints.maxWidth * 0.8;
              }
              break;
          }
        }
        switch (layoutType) {
          case LayoutType.compact || LayoutType.medium:
            halfWidth = fullWidth;
            break;
          case LayoutType.expanded || LayoutType.large || LayoutType.extraLarge:
            halfWidth = fullWidth / 2 - 24 / 2;
            break;
        }
        return SizedBox(
          width: fullWidth,
          child: Wrap(
            spacing: 24,
            runSpacing: 24,
            children: [
              for (int i = 0; i < fields.length; i++)
                if (fields[i] is Widget)
                  SizedBox(
                    key: Key('$currentSectionIndex,$currentPageIndex,$i'),
                    width: unresolvedFields[i]['full'] == true
                        ? fullWidth
                        : halfWidth,
                    child: fields[i],
                  ),
              if (resolvedList.isNotEmpty)
                for (int i = 0; i < resolvedList.length; i++)
                  if (resolvedList[i] is Widget)
                    SizedBox(
                      key:
                          Key('$currentSectionIndex,$currentPageIndex,list:$i'),
                      width: page['childComponent']['full'] == true
                          ? fullWidth
                          : halfWidth,
                      child: resolvedList[i],
                    ),
              SizedBox(
                width: fullWidth,
                child: buildNextButton(page: page),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildNavigationButtons({required Map page}) {
    return Row(
      children: [
        buildPreviousButton(page: page),
      ],
    );
  }

  void nextStep({required Map page}) {
    int currentSectionIndex = this.currentSectionIndex;
    int currentPageIndex = this.currentPageIndex;
    var onNextAction = page["nextButton"]?["onNext"];
    var resolvedPages =
        this.resolvedPages(resolvedSections[currentSectionIndex]);
    if (resolvedPages.length > currentPageIndex + 1) {
      cubit?.invokeAction(
        action: [
          {
            "actionType": ValidateFormAction.actionType,
          },
          onNextAction,
          {
            "actionType": "updateData",
            "key": pageIndexKey,
            "value": currentPageIndex + 1
          }
        ],
        widgetArgs: widgetArgs,
      );
    } else {
      if (currentSectionIndex + 1 < resolvedSections.length) {
        cubit?.invokeAction(
          action: [
            {
              "actionType": ValidateFormAction.actionType,
            },
            onNextAction,
            {
              "actionType": "updateData",
              "key": sectionIndexKey,
              "value": currentSectionIndex + 1
            },
            {
              "actionType": "updateData",
              "key": pageIndexKey,
              "value": 0,
            }
          ],
          widgetArgs: widgetArgs,
        );
      }
    }
    if (currentSectionIndex == resolvedSections.length - 1 &&
        currentPageIndex == resolvedPages.length - 1) {
      cubit?.invokeAction(
        action: [
          {
            "actionType": ValidateFormAction.actionType,
          },
          onNextAction,
        ],
        widgetArgs: widgetArgs,
      );
    }
  }

  Widget buildNextButton({required Map page}) {
    bool enabled = true;
    if (page['nextButton']?['enabled'] != null) {
      var enabledValue = page['nextButton']['enabled'];
      dynamic newEnabled;
      if (enabledValue is String) {
        newEnabled =
            cubit?.getData(key: page['nextButton']?['enabled'], widgetArgs: {});
      } else {
        newEnabled = resolveParam(ParamDeprecated(enabledValue));
      }
      if (newEnabled is bool) {
        enabled = newEnabled;
      }
    }
    return GestureDetector(
      onTap: () {
        if (enabled) {
          nextStep(page: page);
        }
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 16, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: enabled
              ? resolveColor('coreTertiary')
              : resolveColor('neutral80'),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              page['nextButton']?['label'] ?? 'Next step',
              style: TextStyle(
                color: resolveColor('onTertiary'),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            MiIcon.builder(
              ComponentConfig(
                cubit: cubit,
                config: const {
                  "icon": 'arrow_forward_ios_rounded',
                  "color": 'onTertiary',
                  "size": 18,
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void previousStep({required Map page}) {
    int currentSectionIndex = this.currentSectionIndex;
    int currentPageIndex = this.currentPageIndex;
    var onPreviousAction = page["previousButton"]?["onPrevious"];
    if (currentPageIndex > 0) {
      cubit?.invokeAction(action: [
        onPreviousAction,
        {
          "actionType": "updateData",
          "key": pageIndexKey,
          "value": currentPageIndex - 1
        }
      ], widgetArgs: widgetArgs);
    } else {
      if (currentSectionIndex > 0) {
        int previousSectionIndex = currentSectionIndex - 1;
        int previousSectionLastPageIndex =
            resolvedPages(resolvedSections[previousSectionIndex]).length - 1;
        cubit?.invokeAction(action: [
          onPreviousAction,
          {
            "actionType": "updateData",
            "key": sectionIndexKey,
            "value": previousSectionIndex
          },
          {
            "actionType": "updateData",
            "key": pageIndexKey,
            "value": previousSectionLastPageIndex,
          }
        ], widgetArgs: widgetArgs);
      }
    }
  }

  Widget buildPreviousButton({required Map page}) {
    if (currentPageIndex == 0 && currentSectionIndex == 0) {
      return const SizedBox();
    }
    bool enabled = true;
    if (page['previousButton']?['enabled'] != null) {
      var enabledValue = page['previousButton']['enabled'];
      dynamic newEnabled;
      if (enabledValue is String) {
        newEnabled = cubit
            ?.getData(key: page['previousButton']?['enabled'], widgetArgs: {});
      } else {
        newEnabled = resolveParam(ParamDeprecated(enabledValue));
      }
      if (newEnabled is bool) {
        enabled = newEnabled;
      }
    }
    return GestureDetector(
      onTap: () {
        if (enabled) {
          previousStep(page: page);
        }
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
        decoration: BoxDecoration(
          color: resolveColor('transparent'),
        ),
        child: Row(
          children: [
            MiIcon.builder(ComponentConfig(
              cubit: cubit,
              widgetArgs: widgetArgs,
              config: {
                "icon": 'arrow_back_ios_rounded',
                "color": enabled ? 'coreTertiary' : 'neutral80',
                "size": 18,
              },
            )),
            const SizedBox(width: 8),
            Text(
              page['previousButton']?['label'] ?? 'Previous step',
              style: TextStyle(
                color: enabled
                    ? resolveColor('coreTertiary')
                    : resolveColor('neutral80'),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSideBar({required Map page}) {
    var resolvedMainHeading = resolveParam(mainHeading);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (resolvedMainHeading != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            child: SizedBox(
              height: 60,
              child: resolvedMainHeading,
            ),
          )
        else
          const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: buildMainContent(page: page),
              ),
              buildProgressIndicator(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildMainContent({required Map page}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            page['mainTitle'] ?? '',
            style: TextStyle(
              color: resolveColor('onSurface'),
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            page['mainSubTitle'] ?? '',
            style: TextStyle(
              color: resolveColor('outlineVariant'),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildProgressIndicator() {
    return Stack(
      fit: StackFit.loose,
      children: [
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.only(left: 48, top: 16, bottom: 32),
            child: DottedLine(
              dashColor: resolveColor('outlineVariant') ?? Colors.black,
              lineThickness: 2,
              dashRadius: 1,
              dashLength: 5,
              direction: Axis.vertical,
            ),
          ),
        ),
        Column(
          children: [
            for (int i = 0; i < resolvedSections.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: buildProgressIndicatorButtons(index: i),
              ),
          ],
        ),
      ],
    );
  }

  Widget buildProgressIndicatorButtons({required int index}) {
    Map section = resolvedSections[index];
    String? iconColor;
    String? iconBgColor;
    String? iconBgBorderColor;
    String? textColor;
    String? bgColor;
    String status = index == currentSectionIndex
        ? 'current'
        : index < currentSectionIndex
            ? 'done'
            : 'pending';
    switch (status) {
      case 'done':
        iconColor = 'green-onContainer';
        iconBgColor = 'green-container';
        iconBgBorderColor = 'surface';
        textColor = 'green-primary';
        bgColor = 'transparent';
        break;
      case 'current':
        iconColor = 'onPrimary';
        iconBgColor = 'primary';
        iconBgBorderColor = 'primaryContainer';
        textColor = 'onSurface';
        bgColor = 'primaryContainer';
        break;
      case 'pending':
        iconColor = 'neutral60';
        iconBgColor = 'neutral90';
        iconBgBorderColor = 'surface';
        textColor = 'neutral70';
        bgColor = 'transparent';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      decoration: BoxDecoration(
        color: resolveColor(bgColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: resolveColor(iconBgBorderColor),
              shape: BoxShape.circle,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: resolveColor(iconBgColor),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: MiIcon.builder(ComponentConfig(
                cubit: cubit,
                widgetArgs: widgetArgs,
                config: {
                  "icon": status == 'done' ? 'check' : section['sectionIcon'],
                  "size": 24,
                  "color": iconColor,
                },
              )),
            ),
          ),
          const SizedBox(width: 17),
          Text(
            section['sectionName'] ?? '',
            style: TextStyle(
              color: resolveColor(textColor),
              fontSize: 16,
              fontWeight:
                  status == 'current' ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
