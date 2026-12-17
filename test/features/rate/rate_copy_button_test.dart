import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shuyo/data/demo/demo_course_review_repository.dart';
import 'package:shuyo/data/demo/demo_data_bundle.dart';
import 'package:shuyo/data/demo/demo_repositories.dart';
import 'package:shuyo/data/models/academic_schedule.dart';
import 'package:shuyo/features/rate/rate_detail_pages.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AcademicSchedule schedule;

  setUpAll(() async => schedule = (await DemoDataBundle.load()).schedule);

  testWidgets('course and unit pages copy the course code', (tester) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });
    final timetable = DemoAcademicScheduleRepository(schedule);
    final repository = DemoCourseReviewRepository(
      schedule: schedule,
      scheduleRepository: timetable,
      scheduleLoader: timetable.loadCachedSchedule,
    );
    addTearDown(repository.dispose);
    final unit = (await repository.matchSchedule()).first.result.unit!;

    await tester.pumpWidget(MaterialApp(
      home: RateCoursePage(
        repository: repository,
        courseId: unit.course.id,
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining(unit.course.id), findsOneWidget);
    await tester.tap(find.byTooltip('复制课程号'));
    await tester.pump();
    expect(copied, [unit.course.id]);
    expect(find.text('课程号已复制'), findsOneWidget);

    await tester.pumpWidget(MaterialApp(
      home: RateUnitPage(repository: repository, unitId: unit.id),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining(unit.course.id), findsOneWidget);
    await tester.tap(find.byTooltip('复制课程号'));
    await tester.pump();
    expect(copied, [unit.course.id, unit.course.id]);
    expect(find.text('课程号已复制'), findsOneWidget);
  });
}
