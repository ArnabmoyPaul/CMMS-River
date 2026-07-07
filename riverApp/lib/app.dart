import 'package:flutter/material.dart';

import 'config/routes.dart';
import 'config/theme.dart';
import 'presentation/pages/comments_page.dart';
import 'presentation/pages/feed_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/hq_comments_page.dart';
import 'presentation/pages/photos_page.dart';
import 'presentation/pages/shelter_code_page.dart';
import 'presentation/pages/sync_page.dart';
import 'presentation/pages/tasks_page.dart';

class CmmsRiverApp extends StatelessWidget {
  const CmmsRiverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CMMS RIVER',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: Routes.home,
      routes: {
        Routes.home: (_) => const HomePage(),
        Routes.shelter: (_) => const ShelterCodePage(),
        Routes.tasks: (_) => const TasksPage(),
        Routes.comments: (_) => const CommentsPage(),
        Routes.photos: (_) => const PhotosPage(),
        Routes.sync: (_) => const SyncPage(),
        Routes.feed: (_) => const FeedPage(),
        Routes.hqComments: (_) => const HqCommentsPage(),
      },
    );
  }
}
