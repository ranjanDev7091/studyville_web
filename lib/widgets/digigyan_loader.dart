import 'package:jaspr/dom.dart' hide Color;
import 'package:jaspr/jaspr.dart';

import '../constants/rs_color.dart';
import 'style/rs_style.dart';
import 'style/rs_t_i_b.dart';

class DigigyanLoader extends StatelessComponent {
  final String message;
  final double size;
  final bool fullScreen;

  const DigigyanLoader({
    Key? key,
    this.message = 'Loading magic...',
    this.size = 110,
    this.fullScreen = false,
  }) : super(key: key);

  @override
  Component build(BuildContext context) {
    final content = div(
      classes: 'dg-loader-box',
      attributes: {
        'style': 'display: flex; flex-direction: column; align-items: center; justify-content: center; padding: 32px 16px; text-align: center;',
      },
      [
        img(
          src: '/loaders/digigyan_loader.svg',
          alt: 'DigiGyan Loading',
          classes: 'dg-loader-svg',
          attributes: {
            'style': 'width: ${size}px; height: ${size}px; object-fit: contain;',
          },
        ),
        if (message.isNotEmpty) ...[
          div(classes: 'spacer-15', attributes: {'style': 'height: 14px;'}, []),
          RSText(
            message,
            style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtblue),
          ),
        ],
      ],
    );

    if (fullScreen) {
      return div(
        classes: 'dg-loader-fullscreen',
        attributes: {
          'style': 'position: fixed; inset: 0; background: rgba(255, 255, 255, 0.85); backdrop-filter: blur(4px); z-index: 9999; display: flex; align-items: center; justify-content: center;',
        },
        [content],
      );
    }

    return content;
  }
}