// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:study_pod/controllers/study_controller.dart';
import 'package:study_pod/screens/study_shell.dart';
import 'package:study_pod/theme/study_theme.dart';
import 'package:study_pod/widgets/latex_content_view.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: StudyTheme.dark,
      home: Scaffold(body: child),
    );
  }

  group('LatexContentView', () {
    testWidgets('renders valid inline and block LaTeX equations cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const LatexContentView(
            content:
                r'Inline $V_{out} = A_v V_{in}$ and block $$f_0 = \frac{1}{2\pi RC}$$',
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(Math), findsNWidgets(2));
      expect(find.text('TeX'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('falls back gracefully on malformed LaTeX syntax', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const LatexContentView(content: r'$$\frac{1}{$$')),
      );
      await tester.pump();

      expect(find.textContaining('LaTeX syntax fallback:'), findsOneWidget);
      expect(find.text(r'$$\frac{1}{$$'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders empty preview placeholder safely', (tester) async {
      await tester.pumpWidget(wrap(const LatexContentView(content: '   ')));
      await tester.pump();

      expect(find.text('Nothing to preview yet.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('StudyShell filtering and empty states', () {
    testWidgets(
      'filters doubts by subject and shows empty state on no search match',
      (
        tester,
      ) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final controller = InMemoryStudyController.seeded();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: StudyTheme.dark,
            home: StudyShell(controller: controller),
          ),
        );
        await tester.pump();

        // Initially shows all seeded doubts.
        expect(find.text('5 doubts'), findsOneWidget);

        // Filter by Analog Electronics subject chip in sidebar.
        await tester.tap(find.text('Analog Electronics').first);
        await tester.pump();
        expect(find.text('1 doubts'), findsOneWidget);

        // Search for a non-existent term to trigger empty filter state.
        await tester.enterText(
          find.byType(TextField).first,
          'zzzxxyyy-nonexistent-query',
        );
        await tester.pump();
        expect(
          find.text('No doubts match your active filters'),
          findsOneWidget,
        );
        expect(find.text('Reset Filters'), findsOneWidget);

        // Reset filters restores the full feed.
        await tester.tap(find.text('Reset Filters'));
        await tester.pump();
        expect(find.text('5 doubts'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('renders empty state cleanly when vault has zero doubts', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = InMemoryStudyController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: StudyTheme.dark,
          home: StudyShell(controller: controller),
        ),
      );
      await tester.pump();

      expect(find.text('No doubts posted yet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
