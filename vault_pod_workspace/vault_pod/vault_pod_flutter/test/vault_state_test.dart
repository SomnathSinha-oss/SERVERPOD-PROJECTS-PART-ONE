// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_pod/controllers/vault_controller.dart';
import 'package:vault_pod/main.dart';
import 'package:vault_pod/widgets/vault_sidebar.dart';

void main() {
  group('VaultController filtering & sorting', () {
    late InMemoryVaultController controller;

    setUp(() {
      controller = InMemoryVaultController();
    });

    tearDown(() {
      controller.dispose();
    });

    test('separates pinned and unpinned notes sorted by updatedAt desc', () {
      final pinned = controller.pinnedNotes;
      final unpinned = controller.unpinnedNotes;

      expect(pinned, isNotEmpty);
      expect(pinned.every((n) => n.isPinned), isTrue);
      expect(unpinned.every((n) => !n.isPinned), isTrue);

      for (var i = 0; i < pinned.length - 1; i++) {
        expect(
          pinned[i].updatedAt.isBefore(pinned[i + 1].updatedAt),
          isFalse,
        );
      }
      for (var i = 0; i < unpinned.length - 1; i++) {
        expect(
          unpinned[i].updatedAt.isBefore(unpinned[i + 1].updatedAt),
          isFalse,
        );
      }
    });

    test('filters pinned and all notes by title and content search query', () {
      final total = controller.notes.length;

      // Matches content inside pinned & unpinned notes
      controller.setSearchQuery('hybrid logical clocks');
      expect(controller.pinnedNotes, hasLength(1));
      expect(controller.pinnedNotes.first.title, 'Welcome to VaultPod');

      // Case-insensitive title & link-reference match (`UUIDv5 Join Rows` + `CRDT Sync Architecture`)
      controller.setSearchQuery('uuidv5');
      expect(
        controller.filteredNotes.map((n) => n.title).toSet(),
        {'UUIDv5 Join Rows', 'CRDT Sync Architecture'},
      );

      // Non-matching query yields empty lists
      controller.setSearchQuery('zzznonexistentquery');
      expect(controller.pinnedNotes, isEmpty);
      expect(controller.unpinnedNotes, isEmpty);

      // Clearing search restores full list
      controller.setSearchQuery('');
      expect(controller.filteredNotes, hasLength(total));
    });

    test('filters notes with tag intersection and clears filters', () {
      final total = controller.notes.length;
      controller.toggleTagFilter('tag-crdt');
      expect(controller.filteredNotes, isNotEmpty);
      expect(
        controller.filteredNotes.every((n) => n.tagIds.contains('tag-crdt')),
        isTrue,
      );

      controller.toggleTagFilter('tag-research');
      expect(controller.filteredNotes, hasLength(1));
      expect(controller.filteredNotes.first.title, 'UUIDv5 Join Rows');

      controller.clearTagFilters();
      expect(controller.filteredNotes, hasLength(total));
    });

    test('resolves and creates wikilinks and tracks backlinks', () {
      final created = controller.openOrCreateWikilink('Graph View Roadmap');
      expect(created.title, 'Graph View Roadmap');
      expect(controller.activeNoteId, created.id);
      expect(controller.backlinksForActiveNote, isNotEmpty);
    });
  });

  group('VaultPodApp widget smoke & sidebar search', () {
    testWidgets(
      'renders clean snippets without \$1 and filters/clears search reactively',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final controller = InMemoryVaultController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(VaultPodApp(controller: controller));
        await tester.pumpAndSettle();

        // Ensure literal $1 never appears anywhere in rendered UI
        expect(find.textContaining(r'$1'), findsNothing);

        final sidebar = find.byType(VaultSidebar);

        // Both pinned and unpinned sections visible initially
        expect(
          find.descendant(of: sidebar, matching: find.text('PINNED')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: sidebar, matching: find.text('ALL NOTES')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: sidebar, matching: find.text('UUIDv5 Join Rows')),
          findsOneWidget,
        );

        // Type into the sidebar search box
        final searchField = find.widgetWithText(TextField, 'Search notes…');
        expect(searchField, findsOneWidget);
        await tester.enterText(searchField, 'UUIDv5');
        await tester.pumpAndSettle();

        expect(controller.searchQuery, 'UUIDv5');
        expect(
          find.descendant(of: sidebar, matching: find.text('UUIDv5 Join Rows')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: sidebar,
            matching: find.text('Design System Tokens'),
          ),
          findsNothing,
        );

        // Tap clear button (×) and confirm full list returns
        final clearButton = find.byTooltip('Clear search');
        expect(clearButton, findsOneWidget);
        await tester.tap(clearButton);
        await tester.pumpAndSettle();

        expect(controller.searchQuery, isEmpty);
        expect(
          find.descendant(
            of: sidebar,
            matching: find.text('Design System Tokens'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(of: sidebar, matching: find.text('PINNED')),
          findsOneWidget,
        );
      },
    );
  });
}
