class UpdatePartnerStatusParams {
  final String partnerId;
  final String status; // 'active' | 'rejected'

  const UpdatePartnerStatusParams({
    required this.partnerId,
    required this.status,
  });
}
