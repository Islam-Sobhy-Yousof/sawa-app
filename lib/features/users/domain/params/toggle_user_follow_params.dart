class ToggleUserFollowParams {
  final String userId;
  final bool currentlyFollowing;

  const ToggleUserFollowParams({
    required this.userId,
    required this.currentlyFollowing,
  });
}
