/// Optional sound and haptics for game events.
abstract class FeedbackService {
  const FeedbackService();

  void tap();
  void place();
  void error();
  void win();
}

/// Silent implementation used by tests and as the AppState default.
class NoopFeedbackService extends FeedbackService {
  const NoopFeedbackService();

  @override
  void tap() {}

  @override
  void place() {}

  @override
  void error() {}

  @override
  void win() {}
}