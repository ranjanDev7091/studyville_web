import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class CounterWidget extends StatelessComponent {
  const CounterWidget({this.count = 0, required this.onChange, super.key});

  final int count;
  final void Function(int) onChange;

  @override
  Component build(BuildContext context) {
    return div(
        attributes: {
          'style': 'border: 1.5px solid #01589B; border-radius: 10px; display: flex; flex-direction: row; justify-content: space-evenly; align-items: center; padding: 10px 15px; background-color: white; width: fit-content; margin: auto;'
        },
        [
          button(
              events: {'click': (e) => onChange(count - 1)},
              attributes: {
                'style': 'cursor: pointer; background-color: transparent; border: none; display: flex; align-items: center; justify-content: center; padding: 8px;'
              },
              [
                span(
                    classes: 'material-icons-outlined',
                    attributes: {'style': 'color: #01589B; font-size: 24px;'},
                    [Component.text('remove')]
                )
              ]
          ),

          div(attributes: {'style': 'width: 10px;'}, []),
          div(
              attributes: {
                'style': 'display: flex; flex-direction: column; justify-content: center; align-items: center;'
              },
              [
                span(
                    attributes: {'style': 'font-size: 14px; color: #333;'},
                    [Component.text('Web Counter')] // Aap chaho toh wapas 'Flutter Counter' likh sakte ho
                ),
                span(
                    attributes: {'style': 'font-weight: bold; font-size: 18px; margin-top: 4px; color: black;'},
                    [Component.text('$count')]
                ),
              ]
          ),

          div(attributes: {'style': 'width: 10px;'}, []),

          button(
              events: {'click': (e) => onChange(count + 1)},
              attributes: {
                'style': 'cursor: pointer; background-color: transparent; border: none; display: flex; align-items: center; justify-content: center; padding: 8px;'
              },
              [
                span(
                    classes: 'material-icons-outlined',
                    attributes: {'style': 'color: #01589B; font-size: 24px;'},
                    [Component.text('add')]
                )
              ]
          ),
        ]
    );
  }
}