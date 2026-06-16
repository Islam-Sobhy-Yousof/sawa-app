import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sawa_app/core/apis_helper/api_result.dart';
import 'package:sawa_app/core/common/widgets/error/api_error_retry_view.dart';
import 'package:sawa_app/core/configs/assets/app_images.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/constants/screen_names.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/users/domain/entities/comment_entity.dart';
import 'package:sawa_app/features/users/domain/entities/partner_entity.dart';
import 'package:sawa_app/features/users/domain/entities/post_entity.dart';
import 'package:sawa_app/features/users/domain/usecases/get_partner_by_id_usecase.dart';
import 'package:sawa_app/features/users/presentation/cubits/post_details_cubit.dart';

class PostDetailsScreen extends StatelessWidget {
  final PostEntity post;

  const PostDetailsScreen({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PostDetailsCubit>()..loadComments(post),
      child: _PostDetailsView(post: post),
    );
  }
}

class _PostDetailsView extends StatefulWidget {
  final PostEntity post;

  const _PostDetailsView({required this.post});

  @override
  State<_PostDetailsView> createState() => _PostDetailsViewState();
}

class _PostDetailsViewState extends State<_PostDetailsView> {
  final _commentCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  late final Future<String?> _partnerAvatarFuture;

  @override
  void initState() {
    super.initState();
    _partnerAvatarFuture = _loadPartnerAvatarPath(widget.post.partnerId);
  }

  Future<String?> _loadPartnerAvatarPath(String partnerId) async {
    final result = await sl<GetPartnerByIdUsecase>().call(partnerId: partnerId);
    if (result is Success<PartnerEntity>) {
      final path = result.data.avatarPath;
      if (path != null && path.isNotEmpty) return path;
    }
    return null;
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  PostEntity _getCurrentPost() {
    final s = context.read<PostDetailsCubit>().state;
    if (s is PostDetailsLoaded) return s.post;
    if (s is PostDetailsAddingComment) return s.post;
    return widget.post;
  }

  void _sendComment() {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    context.read<PostDetailsCubit>().addComment(text);
    _commentCtrl.clear();
    FocusScope.of(context).unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pop(_getCurrentPost());
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            'تفاصيل المنشور',
            style: TextStyle(
              color: AppColors.primary2,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: AppColors.primary2),
            onPressed: () => Navigator.pop(context, _getCurrentPost()),
          ),
        ),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<PostDetailsCubit, PostDetailsState>(
              builder: (context, state) {
                if (state is PostDetailsLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (state is PostDetailsError) {
                  return ApiErrorRetryView(
                    message: state.message,
                    onRetry: () => context
                        .read<PostDetailsCubit>()
                        .loadComments(widget.post),
                  );
                }
                if (state is PostDetailsLoaded ||
                    state is PostDetailsAddingComment) {
                  final PostEntity post;
                  final List<CommentEntity> comments;
                  final bool isAdding;

                  if (state is PostDetailsLoaded) {
                    post = state.post;
                    comments = state.comments;
                    isAdding = false;
                  } else {
                    final s = state as PostDetailsAddingComment;
                    post = s.post;
                    comments = s.comments;
                    isAdding = true;
                  }

                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async {
                      await context
                          .read<PostDetailsCubit>()
                          .loadComments(_getCurrentPost());
                    },
                    child: CustomScrollView(
                      controller: _scrollCtrl,
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                      // Post image
                      if (post.imageUrl != null && post.imageUrl!.isNotEmpty)
                        SliverToBoxAdapter(
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: Image.network(
                              post.imageUrl!,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                      // Post content card
                      SliverToBoxAdapter(
                        child: _PostContentSection(
                          post: post,
                          partnerAvatarFuture: _partnerAvatarFuture,
                        ),
                      ),

                      // Comments header
                      SliverToBoxAdapter(
                        child: _CommentsHeader(
                          count: comments.length,
                        ),
                      ),

                      // Comments list or empty state
                      if (comments.isEmpty && !isAdding)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(40),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.chat_bubble_outline_rounded,
                                      size: 48, color: Colors.black12),
                                  SizedBox(height: 12),
                                  Text(
                                    'لا توجد تعليقات بعد\nكن أول من يعلق!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: Colors.black38, fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        SliverList.separated(
                          itemCount: comments.length + (isAdding ? 1 : 0),
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1, indent: 72),
                          itemBuilder: (context, index) {
                            if (index == comments.length) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Center(
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.primary),
                                  ),
                                ),
                              );
                            }
                            final comment = comments[index];
                            return _CommentTile(
                              comment: comment,
                              onLikeTap: () => context
                                  .read<PostDetailsCubit>()
                                  .toggleCommentLike(comment.id),
                            );
                          },
                        ),

                      // Bottom padding so last comment clears input bar
                      const SliverToBoxAdapter(child: SizedBox(height: 8)),
                      ],
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),

          // Pinned comment input bar
          _CommentInputBar(
            controller: _commentCtrl,
            onSend: _sendComment,
          ),
        ],
      ),
      ),
    );
  }
}

// ─── Post content section ──────────────────────────────────────────────────

class _PostContentSection extends StatelessWidget {
  final PostEntity post;
  final Future<String?> partnerAvatarFuture;

  const _PostContentSection({
    required this.post,
    required this.partnerAvatarFuture,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.pushNamed(
                context,
                ScreenNames.partnerProfileScreen,
                arguments: post.partnerId,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'عرض الشريك',
                    style: TextStyle(
                      color: AppColors.primary2,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FutureBuilder<String?>(
                    future: partnerAvatarFuture,
                    builder: (context, snapshot) {
                      final avatarPath = snapshot.data;
                      final ImageProvider provider;

                      if (avatarPath != null && avatarPath.isNotEmpty) {
                        provider = avatarPath.startsWith('http')
                            ? NetworkImage(avatarPath)
                            : AssetImage(avatarPath) as ImageProvider;
                      } else {
                        provider = const AssetImage(AppImages.partnerAvatar1);
                      }

                      return CircleAvatar(
                        radius: 16,
                        backgroundImage: provider,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (post.ratingGiven != null) ...[
            _StarRating(rating: post.ratingGiven!),
            const SizedBox(height: 10),
          ],
          if (post.content != null && post.content!.isNotEmpty) ...[
            Text(
              post.content!,
              style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                  height: 1.6),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 10),
          ],
          Text(
            _formatDate(post.createdAt),
            style:
                const TextStyle(fontSize: 11, color: Colors.black38),
          ),
          const SizedBox(height: 8),
          // Like button row
          Row(
            children: [
              GestureDetector(
                onTap: () =>
                    context.read<PostDetailsCubit>().togglePostLike(),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      post.isLikedByMe
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: post.isLikedByMe
                          ? Colors.redAccent
                          : Colors.black38,
                      size: 22,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${post.likesCount}',
                      style: TextStyle(
                        fontSize: 13,
                        color: post.isLikedByMe
                            ? Colors.redAccent
                            : Colors.black38,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }
}

class _StarRating extends StatelessWidget {
  final double rating;

  const _StarRating({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final IconData icon;
        if (i < rating.floor()) {
          icon = Icons.star_rounded;
        } else if (i < rating) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        return Icon(icon, color: Colors.amber, size: 18);
      }),
    );
  }
}

// ─── Comments header ───────────────────────────────────────────────────────

class _CommentsHeader extends StatelessWidget {
  final int count;

  const _CommentsHeader({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: const Border(
          top: BorderSide(color: Colors.black12),
          bottom: BorderSide(color: Colors.black12),
        ),
      ),
      child: Text(
        'التعليقات ($count)',
        textDirection: TextDirection.rtl,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.primary2,
        ),
      ),
    );
  }
}

// ─── Comment tile ──────────────────────────────────────────────────────────

class _CommentTile extends StatelessWidget {
  final CommentEntity comment;
  final VoidCallback onLikeTap;

  const _CommentTile({required this.comment, required this.onLikeTap});

  @override
  Widget build(BuildContext context) {
    final avatarPath = comment.authorAvatarPath;
    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author avatar
          CircleAvatar(
            radius: 20,
            backgroundColor:
                AppColors.primary.withOpacity(0.1),
            backgroundImage: avatarPath != null && avatarPath.isNotEmpty
              ? (avatarPath.startsWith('http')
                  ? NetworkImage(avatarPath)
                  : AssetImage(avatarPath))
                as ImageProvider
                : const AssetImage(AppImages.userAvatar1),
          ),
          const SizedBox(width: 10),

          // Comment body
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${comment.authorFirstname} ${comment.authorLastname}'
                      .trim(),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  comment.content,
                  style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black87,
                      height: 1.45),
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // Like button
          GestureDetector(
            onTap: onLikeTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      comment.isLikedByMe
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      key: ValueKey(comment.isLikedByMe),
                      color: comment.isLikedByMe
                          ? Colors.red
                          : Colors.black38,
                      size: 20,
                    ),
                  ),
                  if (comment.likesCount > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${comment.likesCount}',
                      style: const TextStyle(
                          fontSize: 10, color: Colors.black38),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Comment input bar ─────────────────────────────────────────────────────

class _CommentInputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const _CommentInputBar(
      {required this.controller, required this.onSend});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black12)),
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        8 + MediaQuery.of(context).viewPadding.bottom,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              textDirection: TextDirection.rtl,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                hintText: 'أضف تعليقاً...',
                hintTextDirection: TextDirection.rtl,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide:
                      const BorderSide(color: Colors.black12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide:
                      const BorderSide(color: Colors.black12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide:
                      const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onSend,
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send_rounded,
                  color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
