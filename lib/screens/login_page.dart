// import 'package:jaspr/dom.dart' hide Color;
// import 'package:jaspr/jaspr.dart';
//
// import '../constants/rs_color.dart';
// import '../services/api_service.dart';
// import '../widgets/style/rs_style.dart';
// import '../widgets/style/rs_t_i_b.dart';
// import '../models/category_model.dart';
// import 'otp_page.dart';
//
// @client
// class LoginPage extends StatefulComponent {
//   const LoginPage({Key? key}) : super(key: key);
//
//   @override
//   State<LoginPage> createState() => _LoginPageState();
// }
//
// class _LoginPageState extends State<LoginPage> {
//   String phoneNumber = '';
//   bool isLoading = true;
//   bool isSubmitting = false;
//   bool showOtpModal = false;
//   String? loginMessage;
//   List<CategoryModel> categories = [];
//
//   @override
//   void initState() {
//     super.initState();
//     _loadCategories();
//   }
//
//   // Future<void> _loadCategories() async {
//   //   final fetchedCategories = await ApiService.fetchCategories();
//   //   setState(() {
//   //     categories = fetchedCategories;
//   //     isLoading = false;
//   //   });
//   // }
//
//   Future<void> _loadCategories() async {
//     if (!kIsWeb) return; // 🔥 FIX: Yeh line server par setState hone se rok degi!
//
//     final fetchedCategories = await ApiService.fetchCategories();
//     setState(() {
//       categories = fetchedCategories;
//       isLoading = false;
//     });
//   }
//
//   void _handleLogin() async {
//     if (phoneNumber.isEmpty || phoneNumber.length < 10) {
//       setState(() => loginMessage = 'Please enter a valid phone number');
//       return;
//     }
//
//     setState(() {
//       isSubmitting = true;
//       loginMessage = null;
//     });
//
//     final result = await ApiService.sendOtp(phoneNumber);
//
//     setState(() {
//       isSubmitting = false;
//       loginMessage = result.message;
//
//       if (result.isSuccess) {
//         showOtpModal = true;
//       }
//     });
//   }
//
//   @override
//   Component build(BuildContext context) {
//     return div(classes: 'login-page-wrapper', [
//
//       div(classes: 'login-left-banner', [
//         div(classes: 'banner-content-box', [
//           div(classes: 'banner-header-row', [
//             img(src: '/logos/web-studyville-logo.png', alt: 'Logo', classes: 'banner-logo-box'),
//             div([
//               h2(classes: 'banner-brand-title', [text('DigiGyan')]),
//               p(classes: 'banner-brand-sub', [text('MAGIC LIBRARY ✨')])
//             ])
//           ]),
//
//           isLoading
//               ? div(classes: 'loading-box', [
//             RSText('Loading Dynamic Series...', style: NunitoStyle.f14_B.styleWith(color: RSColor.white))
//           ])
//               : div(
//             classes: 'mini-series-grid',
//             categories.map((cat) => _buildDynamicCard(cat.name, cat.icon)).toList(),
//           ),
//         ])
//       ]),
//
//       div(classes: 'login-right-form-area', [
//         div(classes: 'login-card-box animate-float', [
//           div(classes: 'login-card-header', [
//             div(classes: 'card-top-icon-circle', [
//               span(classes: 'material-symbols-outlined rocket-emoji-icon', [text('rocket_launch')])
//             ]),
//             h1(classes: 'login-main-heading', [text('Login')]),
//             p(classes: 'login-sub-heading', [text('Join the Magic Club! ✨')]),
//           ]),
//
//           if (loginMessage != null)
//             p(
//                 classes: 'api-response-msg',
//                 attributes: {'style': 'color: #FF5C5C; margin-bottom: 10px; font-weight: bold;'},
//                 [text(loginMessage!)]
//             ),
//
//           div(classes: 'phone-input-wrapper', [
//             span(classes: 'material-symbols-outlined input-prefix-icon', [text('call')]),
//             input(
//               type: InputType.tel,
//               classes: 'phone-number-field',
//               attributes: {'placeholder': 'Enter Phone Number', 'maxlength': '10'},
//               events: {'input': (e) => phoneNumber = (e.target as dynamic).value},
//             )
//           ]),
//
//           button(
//               classes: 'get-magic-code-btn',
//               events: {'click': (e) => isSubmitting ? null : _handleLogin()},
//               [
//                 text(isSubmitting ? 'Sending Code... ⏳' : 'Get Magic Code '),
//                 if (!isSubmitting) span(classes: 'material-symbols-outlined', [text('send')])
//               ]
//           )
//         ])
//       ]),
//
//       if (showOtpModal)
//         OtpPage(phoneNumber: phoneNumber)
//     ]);
//   }
//
//   Component _buildDynamicCard(String title, String iconUrl) {
//     return div(classes: 'mini-card card-dynamic', [
//       div(classes: 'mini-thumb-box', [
//         img(src: iconUrl, alt: title, classes: 'mini-logo-img')
//       ]),
//       div(classes: 'mini-card-text-pill', [text(title)])
//     ]);
//   }
// }

// import 'package:jaspr/dom.dart' hide Color;
// import 'package:jaspr/jaspr.dart';
//
// import '../constants/rs_color.dart';
// import '../services/api_service.dart';
// import '../widgets/style/rs_style.dart';
// import '../widgets/style/rs_t_i_b.dart';
// import '../models/category_model.dart';
// import 'otp_page.dart';
//
// @client
// class LoginPage extends StatefulComponent {
//   const LoginPage({Key? key}) : super(key: key);
//
//   @override
//   State<LoginPage> createState() => _LoginPageState();
// }
//
// class _LoginPageState extends State<LoginPage> {
//   String phoneNumber = '';
//   bool isLoading = true;
//   bool isSubmitting = false;
//   bool showOtpModal = false;
//   String? loginMessage;
//   List<CategoryModel> categories = [];
//
//   @override
//   void initState() {
//     super.initState();
//     _loadCategories();
//   }
//
//   Future<void> _loadCategories() async {
//     try {
//       final fetchedCategories = await ApiService.fetchCategories();
//       if (mounted) {
//         setState(() {
//           categories = fetchedCategories;
//           isLoading = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() => isLoading = false);
//       }
//     }
//   }
//
//   void _handleLogin() async {
//     if (phoneNumber.isEmpty || phoneNumber.length < 10) {
//       setState(() => loginMessage = 'Please enter a valid phone number');
//       return;
//     }
//
//     setState(() {
//       isSubmitting = true;
//       loginMessage = null;
//     });
//
//     try {
//       final result = await ApiService.sendOtp(phoneNumber);
//
//       if (mounted) {
//         setState(() {
//           isSubmitting = false;
//           loginMessage = result.message;
//
//           if (result.status == 'SUCCESS' || result.isSuccess) {
//             showOtpModal = true;
//           }
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           isSubmitting = false;
//           loginMessage = 'Network Error';
//         });
//       }
//     }
//   }
//
//   @override
//   Component build(BuildContext context) {
//     return div(classes: 'login-page-wrapper', [
//
//       div(classes: 'login-left-banner', [
//         div(classes: 'banner-content-box', [
//           div(classes: 'banner-header-row', [
//             img(src: '/logos/web-studyville-logo.png', alt: 'Logo', classes: 'banner-logo-box'),
//             div([
//               h2(classes: 'banner-brand-title', [text('DigiGyan')]),
//               p(classes: 'banner-brand-sub', [text('MAGIC LIBRARY ✨')])
//             ])
//           ]),
//
//           isLoading
//               ? div(classes: 'loading-box', [
//             RSText('Loading Dynamic Series...', style: NunitoStyle.f14_B.styleWith(color: RSColor.white))
//           ])
//               : div(
//             classes: 'mini-series-grid',
//             categories.map((cat) => _buildDynamicCard(cat.name, cat.icon)).toList(),
//           ),
//         ])
//       ]),
//
//       div(classes: 'login-right-form-area', [
//         div(classes: 'login-card-box animate-float', [
//           div(classes: 'login-card-header', [
//             div(classes: 'card-top-icon-circle', [
//               span(classes: 'material-symbols-outlined rocket-emoji-icon', [text('rocket_launch')])
//             ]),
//             h1(classes: 'login-main-heading', [text('Login')]),
//             p(classes: 'login-sub-heading', [text('Join the Magic Club! ✨')]),
//           ]),
//
//           if (loginMessage != null)
//             p(
//                 classes: 'api-response-msg',
//                 attributes: {'style': 'color: #FF5C5C; margin-bottom: 10px; font-weight: bold;'},
//                 [text(loginMessage!)]
//             ),
//
//           div(classes: 'phone-input-wrapper', [
//             span(classes: 'material-symbols-outlined input-prefix-icon', [text('call')]),
//             input(
//               type: InputType.tel,
//               classes: 'phone-number-field',
//               attributes: {'placeholder': 'Enter Phone Number', 'maxlength': '10'},
//               events: {'input': (e) => phoneNumber = (e.target as dynamic).value},
//             )
//           ]),
//
//           button(
//               classes: 'get-magic-code-btn',
//               events: {
//                 'click': (e) {
//                   e.preventDefault();
//                   if (!isSubmitting) _handleLogin();
//                 }
//               },
//               [
//                 text(isSubmitting ? 'Sending Code... ⏳' : 'Get Magic Code '),
//                 if (!isSubmitting) span(classes: 'material-symbols-outlined', [text('send')])
//               ]
//           )
//         ])
//       ]),
//
//       // 🔥 Modal Close ka issue yahan handle kiya gaya hai
//       if (showOtpModal)
//         OtpPage(
//           phoneNumber: phoneNumber,
//           onClose: () {
//             setState(() {
//               showOtpModal = false;
//             });
//           },
//         )
//     ]);
//   }
//
//   Component _buildDynamicCard(String title, String iconUrl) {
//     return div(classes: 'mini-card card-dynamic', [
//       div(classes: 'mini-thumb-box', [
//         img(src: iconUrl, alt: title, classes: 'mini-logo-img')
//       ]),
//       div(classes: 'mini-card-text-pill', [text(title)])
//     ]);
//   }
//
// }

import 'package:jaspr/dom.dart' hide Color;
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../constants/rs_color.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../widgets/style/rs_style.dart';
import '../widgets/style/rs_t_i_b.dart';
import '../models/category_model.dart';
import 'otp_page.dart';

@client
class LoginPage extends StatefulComponent {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String phoneNumber = '';
  bool isLoading = true;
  bool isSubmitting = false;
  bool showOtpModal = false;
  String? loginMessage;
  List<CategoryModel> categories = [];

  static const List<String> _cardColorClasses = [
    'card-red',
    'card-mint',
    'card-yellow',
    'card-purple',
    'card-peach',
    'card-blue',
    'card-pink',
    'card-teal',
  ];

  // @override
  // void initState() {
  //   super.initState();
  //   _loadCategories();
  // }

  @override
  void initState() {
    super.initState();
    if (kIsWeb && ApiService.isLoggedIn) {
      web.window.location.replace(AppRoutes.home);
      return;
    }
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final fetchedCategories = await ApiService.fetchCategories();
      if (mounted) {
        setState(() {
          categories = fetchedCategories;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _handleLogin() async {
    if (phoneNumber.isEmpty || phoneNumber.length < 10) {
      setState(() => loginMessage = 'Please enter a valid phone number');
      return;
    }

    setState(() {
      isSubmitting = true;
      loginMessage = null;
    });

    try {
      final result = await ApiService.sendOtp(phoneNumber);

      if (mounted) {
        setState(() {
          isSubmitting = false;
          loginMessage = result.message;

          if (result.status == 'SUCCESS' || result.isSuccess) {
            showOtpModal = true;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isSubmitting = false;
          loginMessage = 'Network Error';
        });
      }
    }
  }

  void _openSeriesInAllContent(CategoryModel cat) {
    if (kIsWeb) {
      web.window.location.href = '${AppRoutes.allContent}?categoryId=${cat.id}';
    }
  }

  void _scrollToLoginSection() {
    if (!kIsWeb) return;
    final target = web.document.getElementById('login-form-section');
    if (target != null) {
      target.scrollIntoView(
        web.ScrollIntoViewOptions(behavior: 'smooth', block: 'center'),
      );
    }
  }

  @override
  Component build(BuildContext context) {
    return div(classes: 'login-page-wrapper', [
      // LEFT PURPLE SHOWCASE BANNER
      div(classes: 'login-left-banner', [
        div(classes: 'banner-content-box', [
          div(classes: 'banner-header-row', [
            div(classes: 'banner-logo-wrap', [
              img(
                src: '/logos/web-studyville-logo.png',
                alt: 'StudyVille Logo',
                classes: 'banner-logo-box',
              ),
            ]),
            div(classes: 'banner-brand-texts', [
              h2(classes: 'banner-brand-title', [text('StudyVille')]),
              p(classes: 'banner-brand-sub', [text('MAGIC LIBRARY ✨')]),
            ]),
          ]),

          isLoading
              ? div(classes: 'loading-box', [
            div(classes: 'login-series-spinner', []),
            RSText(
              'Loading Dynamic Series...',
              style: NunitoStyle.f14_B.styleWith(color: RSColor.white),
            ),
          ])
              : div(
            classes: 'mini-series-grid',
            categories.asMap().entries.map((entry) {
              return _buildDynamicCard(entry.value, entry.key);
            }).toList(),
          ),

          // Mobile Floating Pill Button ("Login v") -> Smoothly scrolls down to login box
          div(classes: 'mobile-bottom-login-btn', [
            button(
              type: ButtonType.button,
              classes: 'mobile-pill-btn',
              events: {
                'click': (e) {
                  e.preventDefault();
                  _scrollToLoginSection();
                },
              },
              [
                span([text('Login')]),
                span(
                  classes: 'material-symbols-outlined mobile-pill-arrow',
                  [text('keyboard_arrow_down')],
                ),
              ],
            ),
          ]),
        ]),
      ]),

      // RIGHT LOGIN CARD AREA
      div(
        id: 'login-form-section',
        classes: 'login-right-form-area',
        [
          div(classes: 'login-card-box animate-float', [
            div(classes: 'login-card-header', [
              div(classes: 'card-top-icon-circle', [
                span(classes: 'wave-hand-emoji', [text('👋')]),
              ]),
              h1(classes: 'login-main-heading', [text('Login')]),
              p(classes: 'login-sub-heading', [
                text('Join the Magic Club! '),
                span(classes: 'sparkle-pulse', [text('✨')]),
              ]),
            ]),

            if (loginMessage != null)
              p(
                classes: 'api-response-msg',
                [text(loginMessage!)],
              ),

            div(classes: 'phone-input-wrapper', [
              span(
                classes: 'material-symbols-outlined input-prefix-icon',
                [text('call')],
              ),
              input(
                type: InputType.tel,
                classes: 'phone-number-field',
                attributes: {
                  'placeholder': 'Phone Number',
                  'maxlength': '10',
                },
                events: {
                  'input': (e) => phoneNumber =
                      (e.target as web.HTMLInputElement).value,
                },
              ),
            ]),

            button(
              type: ButtonType.button,
              classes: 'get-magic-code-btn',
              events: {
                'click': (e) {
                  e.preventDefault();
                  if (!isSubmitting) _handleLogin();
                },
              },
              [
                text(isSubmitting ? 'Sending Code... ⏳' : 'Get Magic Code '),
                if (!isSubmitting)
                  span(classes: 'btn-rocket-emoji', [text('🚀')]),
              ],
            ),
          ]),
        ],
      ),

      // OTP MODAL (Unchanged Functionality)
      if (showOtpModal)
        OtpPage(
          phoneNumber: phoneNumber,
          onClose: () {
            setState(() {
              showOtpModal = false;
            });
          },
        ),
    ]);
  }

  Component _buildDynamicCard(CategoryModel cat, int index) {
    final colorClass = _cardColorClasses[index % _cardColorClasses.length];
    final delayMs = (index * 55).clamp(0, 600);

    return div(
      classes: 'mini-card $colorClass',
      attributes: {
        'style':
        'cursor: pointer; pointer-events: auto; position: relative; z-index: 10; animation-delay: ${delayMs}ms;',
      },
      events: {
        'click': (e) {
          e.stopPropagation();
          _openSeriesInAllContent(cat);
        },
      },
      [
        div(classes: 'mini-card-dashed-frame', [
          div(classes: 'mini-thumb-box', [
            img(src: cat.icon, alt: cat.name, classes: 'mini-logo-img'),
          ]),
          div(classes: 'mini-card-text-pill', [text(cat.name)]),
        ]),
      ],
    );
  }
}
