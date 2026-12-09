import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/repositories/notice_repository.dart';

part 'notice_repository_provider.g.dart';

/// The repository as the presentation layer sees it: only the domain
/// interface.
///
/// `main.dart` overrides it with the data layer's implementation, and tests
/// override it with a fake. That keeps the rule "screens never import the data
/// layer" true.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) {
  throw UnimplementedError(
    'noticeRepositoryProvider must be overridden in main()',
  );
}
