// import 'package:jaspr/dom.dart' hide Color;
// import 'package:jaspr/jaspr.dart';
// import 'package:jaspr_router/jaspr_router.dart';
// import 'package:universal_web/web.dart' as web;
// import '../services/api_service.dart';
// import '../routes/app_routes.dart';
//
// class OtpPage extends StatefulComponent {
//   final String phoneNumber;
//   final void Function()? onClose;
//
//   const OtpPage({
//     Key? key,
//     this.phoneNumber = '',
//     this.onClose,
//   }) : super(key: key);
//
//   @override
//   State<OtpPage> createState() => _OtpPageState();
// }
//
// class _OtpPageState extends State<OtpPage> {
//   String otpCode = '';
//   bool isVerifying = false;
//   String? errorMessage;
//
//   void _verifyOtp() async {
//     final cleanOtp = otpCode.trim();
//     if (cleanOtp.isEmpty || cleanOtp.length < 4) {
//       setState(() => errorMessage = 'Please enter a valid OTP code');
//       return;
//     }
//
//     setState(() {
//       isVerifying = true;
//       errorMessage = null;
//     });
//
//     print('👉 Starting OTP verification for $cleanOtp');
//
//     try {
//       final response = await ApiService.verifyOtp(component.phoneNumber, cleanOtp);
//       print('👉 verifyOtp returned: status=${response.status}, msg=${response.message}');
//
//       if (!mounted) return;
//
//       if (response.status == 'SUCCESS' || response.isSuccess) {
//         setState(() => isVerifying = false);
//
//         if (component.onClose != null) {
//           component.onClose!();
//         }
//         web.window.location.href = AppRoutes.home;
//       } else {
//         setState(() {
//           isVerifying = false;
//           errorMessage = response.message.isNotEmpty ? response.message : 'Invalid OTP';
//         });
//       }
//     } catch (apiError) {
//       print('👉 Error in _verifyOtp try-catch: $apiError');
//       if (!mounted) return;
//       setState(() {
//         isVerifying = false;
//         errorMessage = 'Real API Error: $apiError';
//       });
//     }
//   }
//
//   @override
//   Component build(BuildContext context) {
//     return div(classes: 'otp-overlay', [
//       div(classes: 'otp-popup-card', [
//
//         button(
//             classes: 'otp-close-btn',
//             events: {
//               'click': (e) {
//                 e.preventDefault();
//                 if (component.onClose != null) {
//                   component.onClose!();
//                 } else {
//                   Router.of(context).push('/');
//                 }
//               }
//             },
//             [text('×')]
//         ),
//
//         div(classes: 'otp-icon-badge-outer', [
//           div(classes: 'otp-icon-badge-inner', [
//             span(classes: 'material-symbols-outlined icon-lock', [text('lock_person')])
//           ])
//         ]),
//
//         h2(classes: 'otp-heading', [text('Enter OTP')]),
//
//         p(classes: 'otp-subtext', [
//           text('We sent a magic code to'),
//           br(),
//           span(classes: 'highlighted-phone', [text('+91 ${component.phoneNumber}')])
//         ]),
//
//         if (errorMessage != null)
//           p(
//               classes: 'otp-error-msg',
//               attributes: {'style': 'color: #FF5C5C; margin-bottom: 15px; font-weight: bold;'},
//               [text(errorMessage!)]
//           ),
//
//         div(classes: 'otp-form-group', [
//           div(classes: 'otp-input-box-wrapper', [
//             span(classes: 'material-symbols-outlined input-icon-key', [text('key')]),
//             input(
//               type: InputType.number,
//               classes: 'otp-input',
//               attributes: {'placeholder': 'Code', 'maxlength': '6'},
//               events: {'input': (e) => otpCode = (e.target as dynamic).value},
//             )
//           ]),
//
//           div([], classes: 'spacer-15', attributes: {'style': 'height: 15px;'}),
//
//           button(
//               classes: 'otp-submit-btn',
//               events: {
//                 'click': (e) {
//                   e.preventDefault();
//                   if (!isVerifying) _verifyOtp();
//                 },
//               },
//               [
//                 text(isVerifying ? 'Verifying... ' : 'Verify & Login '),
//                 span(classes: 'material-symbols-outlined btn-arrow-icon', [text('rocket_launch')])
//               ]
//           )
//         ])
//       ])
//     ]);
//   }
// }


import 'package:jaspr/dom.dart' hide Color;
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';
import 'package:universal_web/web.dart' as web;
import '../services/api_service.dart';
import '../routes/app_routes.dart';

class OtpPage extends StatefulComponent {
  final String phoneNumber;
  final void Function()? onClose;

  const OtpPage({
    Key? key,
    this.phoneNumber = '',
    this.onClose,
  }) : super(key: key);

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  String otpCode = '';
  bool isVerifying = false;
  String? errorMessage;

  void _closeModal(BuildContext context) {
    if (component.onClose != null) {
      component.onClose!();
    } else {
      Router.of(context).push('/');
    }
  }

  void _verifyOtp() async {
    final cleanOtp = otpCode.trim();
    if (cleanOtp.isEmpty || cleanOtp.length < 4) {
      setState(() => errorMessage = 'Please enter a valid OTP code');
      return;
    }

    setState(() {
      isVerifying = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.verifyOtp(component.phoneNumber, cleanOtp);

      if (!mounted) return;

      if (response.status == 'SUCCESS' || response.isSuccess) {
        setState(() => isVerifying = false);

        // if (component.onClose != null) {
        //   component.onClose!();
        // }
        // web.window.location.href = AppRoutes.home;

        if (component.onClose != null) {
          component.onClose!();
        }
        web.window.location.replace(AppRoutes.home);

      } else {
        setState(() {
          isVerifying = false;
          errorMessage = response.message.isNotEmpty ? response.message : 'Invalid OTP';
        });
      }
    } catch (apiError) {
      if (!mounted) return;
      setState(() {
        isVerifying = false;
        errorMessage = 'Real API Error: $apiError';
      });
    }
  }

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'otp-overlay',
      events: {
        'click': (e) => _closeModal(context),
      },
      [
        div(
          classes: 'otp-popup-card',
          events: {
            'click': (e) => e.stopPropagation(),
          },
          [
            // Top-right soft lavender close button
            button(
              type: ButtonType.button,
              classes: 'otp-close-btn',
              attributes: {'aria-label': 'Close OTP'},
              events: {
                'click': (e) {
                  e.preventDefault();
                  e.stopPropagation();
                  _closeModal(context);
                },
              },
              [
                span(
                  classes: 'material-symbols-outlined otp-close-icon',
                  [text('close')],
                ),
              ],
            ),

            // Mint-green padlock badge
            div(classes: 'otp-icon-badge-outer', [
              div(classes: 'otp-icon-badge-inner', [
                span(classes: 'otp-lock-emoji', [text('🔒')]),
              ]),
            ]),

            h2(classes: 'otp-heading', [text('Enter OTP')]),

            p(classes: 'otp-subtext', [
              text('We sent a magic code to'),
              br(),
              span(classes: 'highlighted-phone', [text('+91 ${component.phoneNumber}')]),
            ]),

            if (errorMessage != null)
              p(
                classes: 'otp-error-msg',
                [text(errorMessage!)],
              ),

            div(classes: 'otp-form-group', [
              div(classes: 'otp-input-box-wrapper', [
                span(
                  classes: 'material-symbols-outlined input-icon-key',
                  [text('vpn_key')],
                ),
                input(
                  type: InputType.tel,
                  classes: 'otp-input',
                  attributes: {
                    'placeholder': 'C o d e',
                    'maxlength': '6',
                    'autocomplete': 'one-time-code',
                  },
                  events: {
                    'input': (e) {
                      otpCode = (e.target as web.HTMLInputElement).value;
                      if (errorMessage != null) {
                        setState(() => errorMessage = null);
                      }
                    },
                    'keydown': (e) {
                      final key = (e as web.KeyboardEvent).key;
                      if (key == 'Enter' && !isVerifying) {
                        _verifyOtp();
                      }
                    },
                  },
                ),
              ]),

              div(classes: 'spacer-15', []),

              button(
                type: ButtonType.button,
                classes: 'otp-submit-btn',
                attributes: isVerifying ? {'disabled': 'true'} : null,
                events: {
                  'click': (e) {
                    e.preventDefault();
                    if (!isVerifying) _verifyOtp();
                  },
                },
                [
                  text(isVerifying ? 'Verifying... ' : 'Verify & Login '),
                  span(
                    classes: 'material-symbols-outlined btn-arrow-icon',
                    [text('rocket_launch')],
                  ),
                ],
              ),
            ]),
          ],
        ),
      ],
    );
  }
}