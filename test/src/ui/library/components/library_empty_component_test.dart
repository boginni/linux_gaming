import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/ui/library/components/library_empty_component.dart';

import '../../../../material_app_testing.dart';

void main() {
  testWidgets(
    'given an empty library when the button is pressed then a file is asked for',
    (tester) async {
      var choiceCount = 0;

      await tester.pumpWidget(
        MaterialAppTesting(
          builder: (context) {
            return LibraryEmptyComponent(
              onChooseGameFile: () {
                choiceCount++;
              },
            );
          },
        ),
      );

      expect(find.text('Your library is empty'), findsOneWidget);

      await tester.tap(find.text('Choose a .exe or .apk'));

      expect(choiceCount, 1);
    },
  );
}
