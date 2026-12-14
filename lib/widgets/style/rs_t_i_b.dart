import 'package:jaspr/dom.dart' hide Color;
import 'package:jaspr/jaspr.dart';
import '../style/rs_style.dart';
import '../../constants/rs_color.dart';

enum TextAlign { left, right, center, justify, start, end }

// class EdgeInsets {
//   final String cssValue;
//   const EdgeInsets(this.cssValue);
//
//   static EdgeInsets symmetric({double vertical = 0, double horizontal = 0}) {
//     return EdgeInsets('${vertical}px ${horizontal}px');
//   }
//   static EdgeInsets only({double left = 0, double right = 0, double top = 0, double bottom = 0}) {
//     return EdgeInsets('${top}px ${right}px ${bottom}px ${left}px');
//   }
//   static EdgeInsets all(double value) {
//     return EdgeInsets('${value}px');
//   }
// }

class TextEditingController {
  String text;
  TextEditingController({this.text = ""});
}

enum TextInputType { text, multiline, number, emailAddress, phone, datetime }
class TextInputFormatter {}
class RSText extends StatelessComponent {
  final String mTitle;
  final TextAlign? textAlign;
  final String? style;
  final int maxLine;
  final bool mBold;
  final double mSize;
  final Color? color;
  final bool? isBlink;

  const RSText(this.mTitle, {
    this.textAlign,
    this.maxLine = 1,
    this.mBold = false,
    this.mSize = 14,
    this.color,
    this.style,
    this.isBlink,
    super.key,
  });

  @override
  Component build(BuildContext context) {
    String baseCss = style ?? TStyle.f14_M.style;
    String extraCss = "";

    if (textAlign != null) {
      extraCss += "text-align: ${textAlign!.name}; ";
    }

    if (maxLine == 1) {
      extraCss += "overflow: hidden; text-overflow: ellipsis; white-space: nowrap; ";
    } else {
      extraCss += "overflow: hidden; display: -webkit-box; -webkit-line-clamp: $maxLine; -webkit-box-orient: vertical; ";
    }

    return span(
      attributes: {'style': '$baseCss $extraCss'},
      [Component.text(mTitle)],
    );
  }
}

class RSIText extends StatefulComponent {
  final String hintText;
  final String? valueText;
  final Function()? onClick;
  final Function()? onSubmit;
  final Function()? onTap;
  final Function(String)? onChanged;
  final bool enabled;

  final Component? sufixIcon;
  final TextEditingController? controller;
  final bool isEditable;
  final bool isUnderLine;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final int minLines;
  final String? Function(String?)? validator;
  final Component? prefixIcon;
  final bool showDefaultPrefixIcon;
  final bool showDefaultSuffixIcon;
  final double? hintTextSize;
  final bool autofocus;
  final bool obscureText;
  final bool isPreSelectedTextMode;
  final bool readOnly;
  final int borderRadius;

  RSIText({
    required this.hintText,
    required this.valueText,
    this.onClick,
    this.hintTextSize,
    this.onChanged,
    this.borderRadius = 2,
    this.readOnly = false,
    this.sufixIcon,
    this.enabled = true,
    this.isEditable = true,
    this.isUnderLine = false,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    TextEditingController? controller,
    this.maxLines = 1,
    this.minLines = 1,
    this.onSubmit,
    this.validator,
    this.showDefaultPrefixIcon = false,
    this.showDefaultSuffixIcon = false,
    this.prefixIcon,
    this.autofocus = false,
    this.obscureText = false,
    this.isPreSelectedTextMode = false,
    this.onTap,
    super.key,
  }) : controller = controller ?? TextEditingController(text: valueText ?? "");

  @override
  State<RSIText> createState() => _RSITextState();
}

class _RSITextState extends State<RSIText> {
  @override
  Component build(BuildContext context) {
    return div(
        events: {'click': (e) => component.onClick?.call()},
        attributes: {
          'style': component.isUnderLine
              ? 'border-bottom: 1px solid grey; position: relative; display: flex; align-items: center; width: 100%; opacity: ${component.enabled ? 1.0 : 0.6};'
              : '${RSStyle.rsDecoration(fillColor: component.isEditable ? RSColor.white : const Color(0xFFEEEEEE), isFilled: true, radius: component.borderRadius.toDouble())} position: relative; display: flex; align-items: center; width: 100%; opacity: ${component.enabled ? 1.0 : 0.6};'
        },
        [
          if (component.prefixIcon != null)
            div(attributes: {'style': 'padding-right: 8px;'}, [component.prefixIcon!]),

          component.maxLines == 1
              ? input(
            attributes: {
              'type': component.obscureText ? 'password' : 'text',
              'placeholder': component.hintText,
              'value': component.controller!.text,
              if (!component.isEditable || !component.enabled) 'disabled': 'true',
              'style': 'flex-grow: 1; border: none; outline: none; font-size: 14px; color: black; background-color: transparent; height: 35px;'
            },
            events: {
              'input': (e) {
                final val = (e.target as dynamic).value;
                component.controller!.text = val;
                if (component.onChanged != null) component.onChanged!(val);
              },
              'keydown': (e) {
                if (component.onSubmit != null) component.onSubmit!();
              }
            },
          )
          :textarea(
              attributes: {
                'placeholder': component.hintText,
                if (!component.isEditable || !component.enabled) 'disabled': 'true',
                'style': 'flex-grow: 1; border: none; outline: none; font-size: 14px; color: black; background-color: transparent; min-height: ${component.minLines * 25}px;'
              },
              events: {
                'input': (e) {
                  final val = (e.target as dynamic).value;
                  component.controller!.text = val;
                  if (component.onChanged != null) component.onChanged!(val);
                }
              },
              [Component.text(component.controller!.text)]
          ),

          if (component.sufixIcon != null)
            div(attributes: {'style': 'padding-left: 8px;'}, [component.sufixIcon!]),
        ]
    );
  }
}
class RSITextTBI extends RSIText {
  RSITextTBI({
    required super.hintText,
    required super.valueText,
    super.onClick, super.hintTextSize, super.onChanged, super.borderRadius,
    super.readOnly, super.sufixIcon, super.enabled, super.isEditable,
    super.isUnderLine, super.keyboardType, super.inputFormatters,
    super.controller, super.maxLines, super.minLines, super.onSubmit,
    super.validator, super.showDefaultPrefixIcon, super.showDefaultSuffixIcon,
    super.prefixIcon, super.autofocus, super.obscureText,
    super.isPreSelectedTextMode, super.onTap, super.key,
  });
}

class RSButton extends StatelessComponent {
  final Function() onPressed;
  final String textTitle;
  final Color bgColor;
  final Color textColor;
  final String textStyle;
  final EdgeInsets? padding;
  final Color borderColor;
  final bool isCross;

  const RSButton({
    required this.onPressed,
    required String text,
    this.borderColor = const Color(0xFF000000),
    this.padding,
    this.bgColor = const Color(0xFFFFFFFF),
    this.textColor = const Color(0xFFFFFFFF),
    required this.textStyle,
    this.isCross = false,
    super.key,
  }) : textTitle = text;

  @override
  Component build(BuildContext context) {
    return button(
        events: {'click': (e) => onPressed()},
        attributes: {
          'style': '$textStyle background-color: ${bgColor.toCss}; padding: ${padding?.cssValue ?? '8px 16px'}; border-radius: 4px; display: flex; align-items: center; justify-content: center; cursor: pointer; border: 1px solid ${borderColor.toCss};'
        },
        [
          if (isCross)
            span(
                classes: 'material-icons-outlined',
                attributes: {'style': 'color: white; font-size: 18px; margin-right: 10px;'},
                [Component.text('close')]
            ),
          span([Component.text(textTitle)])
        ]
    );
  }
}

class RSIconBtn extends StatelessComponent {
  final Component? child;
  final Color? color;
  final VoidCallback? onPress;

  const RSIconBtn({this.child, this.color, this.onPress, super.key});

  @override
  Component build(BuildContext context) {
    return button(
        events: {'click': (e) => onPress?.call()},
        attributes: {
          'style': 'width: 25px; height: 25px; background-color: white; border-radius: 2px; display: flex; justify-content: center; align-items: center; cursor: pointer; padding: 0; border: 1px solid ${(color ?? const Color(0xFF000000)).toCss};'
        },
        [child ?? Component.text('')]
    );
  }
}