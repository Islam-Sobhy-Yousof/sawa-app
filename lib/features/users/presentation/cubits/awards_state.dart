part of 'awards_cubit.dart';

class AwardTier {
  final String title;
  final int minPoints;
  final int? maxPoints;
  final String svgPath;

  const AwardTier({
    required this.title,
    required this.minPoints,
    this.maxPoints,
    required this.svgPath,
  });

  String get rangeLabel {
    if (maxPoints == null) return '$minPoints+ نقطة';
    return '$minPoints – $maxPoints نقطة';
  }
}

const List<AwardTier> kAwardTiers = [
  AwardTier(title: 'مستكشف مبتدئ', minPoints: 0, maxPoints: 99, svgPath: AppVectors.beginnerIcon),
  AwardTier(title: 'صائد لقطات', minPoints: 100, maxPoints: 249, svgPath: AppVectors.shotCatcher),
  AwardTier(title: 'رحال الأماكن', minPoints: 250, maxPoints: 499, svgPath: AppVectors.traveler),
  AwardTier(title: 'مكتشف النكهات', minPoints: 500, maxPoints: 799, svgPath: AppVectors.flavorExplorer),
  AwardTier(title: 'خبير التجارب', minPoints: 800, maxPoints: 1299, svgPath: AppVectors.experimentExpertIcon),
  AwardTier(title: 'صائد اللحظات', minPoints: 1300, maxPoints: 1999, svgPath: AppVectors.momentHunter),
  AwardTier(title: 'مستكشف محترف', minPoints: 2000, maxPoints: 2999, svgPath: AppVectors.professionalExplorer),
  AwardTier(title: 'أسطورة التجارب', minPoints: 3000, maxPoints: 4499, svgPath: AppVectors.experimentLegend),
  AwardTier(title: 'ملهم الذواقه', minPoints: 4500, maxPoints: 6499, svgPath: AppVectors.gourmetInspirer),
  AwardTier(
      title: 'أسطورة الاستكشاف', minPoints: 6500, maxPoints: null, svgPath: AppVectors.legendaryExplorer),
];

abstract class AwardsState {
  const AwardsState();
}

class AwardsInitial extends AwardsState {}

class AwardsLoading extends AwardsState {}

class AwardsLoaded extends AwardsState {
  final UserEntity user;

  const AwardsLoaded({required this.user});

  int get points => user.points;
  int get lifetimePoints => user.lifetimePoints;

  int get tierIndex {
    for (int i = kAwardTiers.length - 1; i >= 0; i--) {
      if (lifetimePoints >= kAwardTiers[i].minPoints) return i;
    }
    return 0;
  }

  AwardTier get currentTier => kAwardTiers[tierIndex];

  AwardTier? get nextTier {
    final idx = tierIndex;
    if (idx >= kAwardTiers.length - 1) return null;
    return kAwardTiers[idx + 1];
  }

  double get progressToNext {
    final next = nextTier;
    if (next == null) return 1.0;
    final range = next.minPoints - currentTier.minPoints;
    final earned = lifetimePoints - currentTier.minPoints;
    return (earned / range).clamp(0.0, 1.0);
  }

  int get pointsToNext {
    final next = nextTier;
    if (next == null) return 0;
    return next.minPoints - lifetimePoints;
  }
}

class AwardsError extends AwardsState {
  final String message;
  const AwardsError({required this.message});
}
