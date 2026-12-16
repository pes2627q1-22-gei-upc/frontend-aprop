import 'package:aprop/features/activities/models/activity.dart';
import 'package:aprop/features/agenda/presentation/widgets/agenda_plan_card.dart';
import 'package:aprop/features/ratings/data/demo_rating_repository.dart';
import 'package:aprop/features/ratings/presentation/view_models/rating_view_model.dart';
import 'package:aprop/features/ratings/presentation/widgets/activity_rating.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final activity = Activity(
    id: 'jazz',
    title: 'Vermut amb jazz al parc de la Ciutadella',
    category: 'Concerts',
    municipality: 'Barcelona',
    startsAt: DateTime(2026, 12, 13, 12),
    imageAsset: 'assets/images/jazz_al_parc.jpg',
    source: ActivitySource.culturalAgenda,
  );

  Future<RatingViewModel> pumpCard(WidgetTester tester, {int? score}) async {
    // Galaxy S22: 360 dp wide, with the Agenda's 16 dp side padding.
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final viewModel = RatingViewModel(
      userId: 'u',
      repository: DemoRatingRepository(),
    );
    addTearDown(viewModel.dispose);
    if (score != null) await viewModel.submit('jazz', score);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AgendaPlanCard(
                activity: activity,
                onTap: () {},
                rating: ActivityRating(
                  viewModel: viewModel,
                  activityId: 'jazz',
                  organizer: const ActivityCreator(
                    name: 'Laia Soler',
                    isFriend: false,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return viewModel;
  }

  testWidgets(
    'On a 360 dp phone the five stars fit under the thumbnail (Issue #377)',
    (tester) async {
      final viewModel = await pumpCard(tester);

      expect(tester.takeException(), isNull);
      final panel = tester.getRect(
        find.byKey(const ValueKey('activity-rating-panel')),
      );
      final image = tester.getRect(find.byType(ClipRRect).first);
      expect(panel.top, greaterThan(image.bottom));
      for (var star = 1; star <= 5; star++) {
        final rect = tester.getRect(find.byKey(ValueKey('star-$star')));
        expect(rect.right, lessThanOrEqualTo(panel.right));
        expect(rect.width, 48);
      }

      await tester.tap(find.byKey(const ValueKey('star-5')));
      await tester.pumpAndSettle();
      expect(viewModel.scoreFor('jazz'), 5);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('A rated plan shows its score and actions without overflow', (
    tester,
  ) async {
    await pumpCard(tester, score: 4);

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(4));
    expect(find.text('Modifica'), findsOneWidget);
    expect(find.text('Elimina'), findsOneWidget);
  });

  testWidgets('Stars shrink instead of overflowing in a very narrow space', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(220, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final viewModel = RatingViewModel(
      userId: 'u',
      repository: DemoRatingRepository(),
    );
    addTearDown(viewModel.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 200,
            child: ActivityRating(viewModel: viewModel, activityId: 'jazz'),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.star_outline_rounded), findsNWidgets(5));
  });
}
