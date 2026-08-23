/// Serverdan qaytgan qurilma holati: sinov muddati va bloklanganlik.
class DeviceStatus {
  final DateTime trialEnd;
  final bool blocked;

  DeviceStatus({required this.trialEnd, required this.blocked});

  int get daysLeft {
    final diff = trialEnd.difference(DateTime.now());
    return diff.inHours <= 0 ? 0 : (diff.inHours / 24).ceil();
  }

  bool get isTrialExpired => DateTime.now().isAfter(trialEnd);

  Map<String, dynamic> toCache() => {
        'trialEnd': trialEnd.toIso8601String(),
        'blocked': blocked,
      };

  factory DeviceStatus.fromCache(Map<String, dynamic> map) => DeviceStatus(
        trialEnd: DateTime.parse(map['trialEnd'] as String),
        blocked: map['blocked'] as bool? ?? false,
      );

  /// Backend javobidagi turli mumkin bo'lgan kalit nomlarini (trialEnd,
  /// trial_end, trialEndsAt va h.k.) hisobga olib parslaydi - backend
  /// sxemasi biroz farqli bo'lsa ham ishlaydi.
  factory DeviceStatus.fromJson(Map<String, dynamic> json) {
    final trialEndRaw = json['trialEnd'] ??
        json['trial_end'] ??
        json['trialEndsAt'] ??
        json['trial_ends_at'];
    final blockedRaw = json['blocked'] ?? json['isBlocked'] ?? json['is_blocked'] ?? false;
    return DeviceStatus(
      trialEnd: trialEndRaw != null
          ? DateTime.parse(trialEndRaw.toString())
          : DateTime.now().add(const Duration(days: 7)),
      blocked: blockedRaw == true,
    );
  }
}
