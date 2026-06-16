import 'package:get_it/get_it.dart';
import 'package:sawa_app/features/admin/data/repositories/admin_repository_impl.dart';
import 'package:sawa_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:sawa_app/features/admin/domain/usecases/get_partners_usecase.dart';
import 'package:sawa_app/features/admin/domain/usecases/get_pending_partners_usecase.dart';
import 'package:sawa_app/features/admin/domain/usecases/get_users_usecase.dart';
import 'package:sawa_app/features/admin/domain/usecases/update_partner_status_usecase.dart';
import 'package:sawa_app/features/admin/presentation/cubits/partners_cubit.dart';
import 'package:sawa_app/features/admin/presentation/cubits/partners_management_cubit.dart';
import 'package:sawa_app/features/admin/presentation/cubits/users_cubit.dart';
import 'package:sawa_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:sawa_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:sawa_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:sawa_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:sawa_app/features/auth/domain/usecases/signup_partner_usecase.dart';
import 'package:sawa_app/features/auth/domain/usecases/signup_user_usecase.dart';
import 'package:sawa_app/features/auth/domain/usecases/update_avatar_usecase.dart';
import 'package:sawa_app/features/users/data/repositories/user_home_repository_impl.dart';
import 'package:sawa_app/features/users/domain/repositories/user_home_repository.dart';
import 'package:sawa_app/features/users/domain/usecases/get_active_partners_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/get_partner_by_id_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/get_partner_posts_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/get_user_posts_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/create_post_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/toggle_follow_usecase.dart';
import 'package:sawa_app/features/users/presentation/cubits/partner_profile_cubit.dart';
import 'package:sawa_app/features/users/presentation/cubits/user_home_cubit.dart';
import 'package:sawa_app/features/users/presentation/cubits/user_profile_cubit.dart';
import 'package:sawa_app/features/users/presentation/cubits/add_post_cubit.dart';
import 'package:sawa_app/features/auth/domain/usecases/update_profile_usecase.dart';
import 'package:sawa_app/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:sawa_app/features/auth/domain/usecases/verify_password_otp_usecase.dart';
import 'package:sawa_app/features/auth/domain/usecases/update_password_usecase.dart';
import 'package:sawa_app/features/users/presentation/cubits/edit_profile_cubit.dart';
import 'package:sawa_app/features/users/domain/usecases/get_post_comments_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/add_comment_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/toggle_comment_like_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/get_post_by_id_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/toggle_post_like_usecase.dart';
import 'package:sawa_app/features/users/presentation/cubits/post_details_cubit.dart';
import 'package:sawa_app/features/users/domain/usecases/delete_post_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/delete_comment_usecase.dart';
import 'package:sawa_app/features/admin/presentation/cubits/admin_partner_profile_cubit.dart';
import 'package:sawa_app/features/admin/presentation/cubits/admin_post_details_cubit.dart';
import 'package:sawa_app/features/partners/presentation/cubits/partner_home_cubit.dart';
import 'package:sawa_app/features/partners/presentation/cubits/partner_add_post_cubit.dart';
import 'package:sawa_app/features/partners/presentation/cubits/partner_edit_post_cubit.dart';
import 'package:sawa_app/features/users/domain/usecases/create_partner_post_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/update_post_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/get_leaderboard_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/redeem_reward_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/award_points_to_user_usecase.dart';
import 'package:sawa_app/features/users/presentation/cubits/awards_cubit.dart';
import 'package:sawa_app/features/users/presentation/cubits/leaderboard_cubit.dart';
import 'package:sawa_app/features/users/presentation/cubits/rewards_cubit.dart';
import 'package:sawa_app/features/partners/presentation/cubits/scanner_cubit.dart';
import 'package:sawa_app/features/auth/presentation/cubits/reset_password_cubit.dart';
import 'package:sawa_app/features/users/domain/usecases/get_active_users_usecase.dart';
import 'package:sawa_app/features/users/domain/usecases/toggle_user_follow_usecase.dart';
import 'package:sawa_app/features/users/presentation/cubits/users_list_cubit.dart';
import 'package:sawa_app/features/users/presentation/cubits/other_user_profile_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

GetIt sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  // External
  sl.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl<SupabaseClient>()),
  );

  // Auth use cases
  sl.registerLazySingleton(() => SignupUserUsecase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => SignupPartnerUsecase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => LoginUsecase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => UpdateAvatarUsecase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => GetCurrentUserUsecase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => UpdateProfileUsecase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => ResetPasswordUsecase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => VerifyPasswordOtpUsecase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => UpdatePasswordUsecase(sl<AuthRepository>()));

  // Reset password cubit
  sl.registerFactory(() => ResetPasswordCubit(
        sl<ResetPasswordUsecase>(),
        sl<VerifyPasswordOtpUsecase>(),
        sl<UpdatePasswordUsecase>(),
      ));

  // Comments use cases
  sl.registerLazySingleton(
      () => GetPostCommentsUsecase(sl<UserHomeRepository>()));
  sl.registerLazySingleton(
      () => AddCommentUsecase(sl<UserHomeRepository>()));
  sl.registerLazySingleton(
      () => ToggleCommentLikeUsecase(sl<UserHomeRepository>()));
  sl.registerLazySingleton(
      () => GetPostByIdUsecase(sl<UserHomeRepository>()));
  sl.registerLazySingleton(
      () => TogglePostLikeUsecase(sl<UserHomeRepository>()));
  sl.registerLazySingleton(
      () => DeletePostUsecase(sl<UserHomeRepository>()));
  sl.registerLazySingleton(
      () => DeleteCommentUsecase(sl<UserHomeRepository>()));

  // Admin repository
  sl.registerLazySingleton<AdminRepository>(
    () => AdminRepositoryImpl(sl<SupabaseClient>()),
  );

  // Admin use cases
  sl.registerLazySingleton(() => GetUsersUsecase(sl<AdminRepository>()));
  sl.registerLazySingleton(() => GetPartnersUsecase(sl<AdminRepository>()));
  sl.registerLazySingleton(() => GetPendingPartnersUsecase(sl<AdminRepository>()));
  sl.registerLazySingleton(() => UpdatePartnerStatusUsecase(sl<AdminRepository>()));

  // Admin cubits (factory so each screen gets a fresh instance)
  sl.registerFactory(() => UsersCubit(sl<GetUsersUsecase>()));
  sl.registerFactory(() => PartnersCubit(sl<GetPartnersUsecase>()));
  sl.registerFactory(() => PartnersManagementCubit(
        sl<GetPendingPartnersUsecase>(),
        sl<UpdatePartnerStatusUsecase>(),
      ));

  // User home repository
  sl.registerLazySingleton<UserHomeRepository>(
    () => UserHomeRepositoryImpl(sl<SupabaseClient>()),
  );

  // User home use cases
  sl.registerLazySingleton(
      () => GetActivePartnersUsecase(sl<UserHomeRepository>()));
  sl.registerLazySingleton(
      () => ToggleFollowUsecase(sl<UserHomeRepository>()));
  sl.registerLazySingleton(
      () => GetPartnerByIdUsecase(sl<UserHomeRepository>()));
  sl.registerLazySingleton(
      () => GetPartnerPostsUsecase(sl<UserHomeRepository>()));
  sl.registerLazySingleton(
      () => GetUserPostsUsecase(sl<UserHomeRepository>()));

  sl.registerLazySingleton(
      () => CreatePostUsecase(sl<UserHomeRepository>()));

  sl.registerLazySingleton(
      () => CreatePartnerPostUsecase(sl<UserHomeRepository>()));
  sl.registerLazySingleton(
      () => UpdatePostUsecase(sl<UserHomeRepository>()));
  sl.registerLazySingleton(
      () => GetLeaderboardUsecase(sl<UserHomeRepository>()));
  sl.registerLazySingleton(
      () => RedeemRewardUsecase(sl<UserHomeRepository>()));
  sl.registerLazySingleton(
      () => AwardPointsToUserUsecase(sl<UserHomeRepository>()));
  sl.registerLazySingleton(
      () => GetActiveUsersUsecase(sl<UserHomeRepository>()));
  sl.registerLazySingleton(
      () => ToggleUserFollowUsecase(sl<UserHomeRepository>()));

  // User home cubit
  sl.registerFactory(() => UserHomeCubit(
        sl<GetActivePartnersUsecase>(),
        sl<ToggleFollowUsecase>(),
        sl<GetCurrentUserUsecase>(),
        sl<UserHomeRepository>(),
      ));

  // Partner profile cubit
  sl.registerFactory(() => PartnerProfileCubit(
        sl<GetPartnerByIdUsecase>(),
        sl<GetPartnerPostsUsecase>(),
        sl<ToggleFollowUsecase>(),
        sl<UserHomeRepository>(),
      ));

  // User profile cubit
  sl.registerFactory(() => UserProfileCubit(
        sl<GetCurrentUserUsecase>(),
        sl<GetUserPostsUsecase>(),
        sl<UserHomeRepository>(),
      ));

  // Add post cubit
  sl.registerFactory(() => AddPostCubit(
        sl<GetActivePartnersUsecase>(),
        sl<CreatePostUsecase>(),
        sl<GetCurrentUserUsecase>(),
        sl<UserHomeRepository>(),
      ));

  // Edit profile cubit
  sl.registerFactory(() => EditProfileCubit(
        sl<GetCurrentUserUsecase>(),
        sl<UpdateProfileUsecase>(),
      ));

  // Post details cubit
  sl.registerFactory(() => PostDetailsCubit(
        sl<GetPostByIdUsecase>(),
        sl<GetPostCommentsUsecase>(),
        sl<AddCommentUsecase>(),
        sl<ToggleCommentLikeUsecase>(),
        sl<TogglePostLikeUsecase>(),
        sl<GetCurrentUserUsecase>(),
      ));

  // Admin partner profile cubit
  sl.registerFactory(() => AdminPartnerProfileCubit(
        sl<GetPartnerByIdUsecase>(),
        sl<GetPartnerPostsUsecase>(),
        sl<DeletePostUsecase>(),
      ));

  // Admin post details cubit
  sl.registerFactory(() => AdminPostDetailsCubit(
        sl<GetPostCommentsUsecase>(),
        sl<DeleteCommentUsecase>(),
      ));

  // Partner home cubit
  sl.registerFactory(() => PartnerHomeCubit(
        sl<GetCurrentUserUsecase>(),
        sl<GetPartnerByIdUsecase>(),
        sl<GetPartnerPostsUsecase>(),
      ));

  // Partner add post cubit
  sl.registerFactory(
      () => PartnerAddPostCubit(sl<CreatePartnerPostUsecase>()));

  // Partner edit post cubit
  sl.registerFactory(() => PartnerEditPostCubit(
        sl<UpdatePostUsecase>(),
        sl<DeletePostUsecase>(),
      ));

  // Awards cubit
  sl.registerFactory(() => AwardsCubit(sl<GetCurrentUserUsecase>()));

  // Leaderboard cubit
  sl.registerFactory(() => LeaderboardCubit(sl<GetLeaderboardUsecase>()));

  // Rewards cubit
  sl.registerFactory(() => RewardsCubit(
        sl<GetCurrentUserUsecase>(),
        sl<RedeemRewardUsecase>(),
      ));

  // Scanner cubit
  sl.registerFactory(
      () => ScannerCubit(sl<AwardPointsToUserUsecase>()));

  // Users list cubit
  sl.registerFactory(() => UsersListCubit(
        sl<GetActiveUsersUsecase>(),
        sl<ToggleUserFollowUsecase>(),
        sl<GetCurrentUserUsecase>(),
        sl<UserHomeRepository>(),
      ));

  // Other user profile cubit
  sl.registerFactory(() => OtherUserProfileCubit(
        sl<GetUserPostsUsecase>(),
        sl<ToggleUserFollowUsecase>(),
        sl<UserHomeRepository>(),
      ));
}