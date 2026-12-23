import 'dart:async';

import 'package:fleather/fleather.dart';
import 'package:flutter/material.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiRichTextEditor/RichTextMarkdown.dart';
import 'package:meye/src/core/uiComponents/MiRichTextEditor/RichTextValueSync.dart';
import 'package:meye/src/core/uiComponents/MiStatefulWidget.dart';

/// WYSIWYG editor bound to a Markdown string (see [RichTextMarkdown] for the
/// stored subset). Behaves like `textField`: `value` is a `${...}` binding that
/// is written back on every edit, `isRequired` takes part in `validateForm`.
class MiRichTextEditor extends MiStatefulWidget {
  final Param<String, String> value = const Param('value');
  final Param<String, String> label = const Param('label');
  final Param<bool, bool> isRequired = const Param('isRequired');
  final Param<bool, bool> enabled = const Param('enabled');
  final Param<double, num> editorHeight = const Param(
    'editorHeight',
    helper: DoubleHelper.get,
  );
  final Param<dynamic, dynamic> onChangedAction = const Param(
    'onChangedAction',
  );

  static const String componentName = 'richTextEditor';
  @override
  String get getComponentName => componentName;

  const MiRichTextEditor({super.key, required super.componentConfig});

  const MiRichTextEditor.builder(ComponentConfig componentConfig, {super.key})
    : super(componentConfig: componentConfig);

  MiRichTextEditor.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    List? padding,
    List? margin,
    String? value,
    String? label,
    bool? isRequired,
    bool? enabled,
    num? editorHeight,
    dynamic onChangedAction,
  }) : super(
         componentConfig: ComponentConfig(
           cubit: cubit,
           widgetArgs: widgetArgs,
           config: {
             "padding": padding,
             "margin": margin,
             "value": value,
             "label": label,
             "isRequired": isRequired,
             "enabled": enabled,
             "editorHeight": editorHeight,
             "onChangedAction": onChangedAction,
           },
         ),
       );

  @override
  State<MiRichTextEditor> createState() => _MiRichTextEditorState();
}

class _MiRichTextEditorState extends MiWidgetState<MiRichTextEditor> {
  static const double _defaultEditorHeight = 220;

  late FleatherController _controller;
  StreamSubscription<ParchmentChange>? _changes;
  final FocusNode _focusNode = FocusNode();

  late final RichTextValueSync _sync;

  @override
  void initState() {
    super.initState();
    _sync = RichTextValueSync(_boundValue());
    _controller = _createController(_sync.current);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _changes?.cancel();
    _controller.dispose();
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  String? _boundValue() {
    final resolved = resolveParam(widget.value);
    return (resolved == null || resolved.trim().isEmpty) ? null : resolved;
  }

  FleatherController _createController(String? markdown) {
    final controller = FleatherController(
      document: RichTextMarkdown.decode(markdown),
      // Default set minus AutoTextDirection, whose RTL/alignment styles have
      // no Markdown form.
      autoFormats: AutoFormats(
        autoFormats: const [
          AutoFormatLinks(),
          MarkdownInlineShortcuts(),
          MarkdownLineShortcuts(),
          EmojiShortcuts(),
        ],
      ),
    );
    _changes?.cancel();
    _changes = controller.document.changes.listen((_) => _onDocumentChanged());
    return controller;
  }

  void _reloadFromBoundValue(String? markdown) {
    final old = _controller;
    _controller = _createController(markdown);
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  void _onDocumentChanged() {
    final markdown = RichTextMarkdown.encode(_controller.document);
    if (!_sync.wrote(markdown)) return;
    final rawValue = getRawValue(widget.value);
    if (rawValue == null) return;
    final resolvedOnChangedAction = resolveParam(widget.onChangedAction);
    cubit?.invokeAction(
      action: [
        {"actionType": "updateData", "key": rawValue, "value": markdown},
        ?resolvedOnChangedAction,
      ],
      widgetArgs: widgetArgs,
    );
  }

  String? _validate(String? _) {
    if ((resolveParam(widget.isRequired) ?? false) && _sync.current == null) {
      return 'This field is required';
    }
    return null;
  }

  @override
  Widget buildWidget(BuildContext context) {
    final bound = _boundValue();
    if (_sync.shouldReload(bound)) {
      _reloadFromBoundValue(bound);
    }
    final resolvedEnabled = resolveParam(widget.enabled) ?? true;
    final resolvedLabel = resolveParam(widget.label);
    final resolvedRequired = resolveParam(widget.isRequired) ?? false;

    return FormField<String>(
      validator: _validate,
      builder: (field) {
        final Color borderColor = field.hasError
            ? (resolveColor('red') ?? Colors.red)
            : _focusNode.hasFocus
            ? (resolveColor('accent') ?? Colors.black)
            : (resolveColor('outline') ?? Colors.black);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (resolvedLabel != null)
              Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 8),
                child: Row(
                  children: [
                    Text(
                      resolvedLabel,
                      style: TextStyle(
                        color: resolveColor('t4'),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (resolvedRequired)
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Text(
                          '*',
                          style: TextStyle(
                            color: resolveColor('red'),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: resolvedEnabled ? null : Colors.grey.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (resolvedEnabled) ...[
                    _toolbar(),
                    Divider(height: 1, color: resolveColor('outline')),
                  ],
                  SizedBox(
                    height:
                        resolveParam(widget.editorHeight) ??
                        _defaultEditorHeight,
                    child: FleatherEditor(
                      controller: _controller,
                      focusNode: _focusNode,
                      readOnly: !resolvedEnabled,
                      padding: const EdgeInsets.all(12),
                    ),
                  ),
                ],
              ),
            ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 8),
                child: Text(
                  field.errorText!,
                  style: TextStyle(color: resolveColor('red'), fontSize: 12),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Only formats that map onto the stored Markdown subset.
  Widget _toolbar() {
    return FleatherToolbar(
      children: [
        ToggleStyleButton(
          attribute: ParchmentAttribute.bold,
          icon: Icons.format_bold,
          controller: _controller,
        ),
        ToggleStyleButton(
          attribute: ParchmentAttribute.italic,
          icon: Icons.format_italic,
          controller: _controller,
        ),
        ToggleStyleButton(
          attribute: ParchmentAttribute.h3,
          icon: Icons.title,
          controller: _controller,
        ),
        ToggleStyleButton(
          attribute: ParchmentAttribute.block.bulletList,
          icon: Icons.format_list_bulleted,
          controller: _controller,
        ),
        ToggleStyleButton(
          attribute: ParchmentAttribute.block.numberList,
          icon: Icons.format_list_numbered,
          controller: _controller,
        ),
        LinkStyleButton(controller: _controller),
        UndoRedoButton.undo(controller: _controller),
        UndoRedoButton.redo(controller: _controller),
      ],
    );
  }
}
