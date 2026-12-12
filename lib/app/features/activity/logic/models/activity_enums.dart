enum ActivityType {
  system,
  spillFavorited,
  replyFavorited,
  replyReceived,
  spillLiked,
  replyLiked,
}

ActivityType getActivity(String value) {
  return ActivityType.values.firstWhere((type) => type.name == value);
}
