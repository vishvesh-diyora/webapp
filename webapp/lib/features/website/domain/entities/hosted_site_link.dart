import 'package:equatable/equatable.dart';

/// A deployed site URL bookmarked on this device (not a configurator project).
class HostedSiteLink extends Equatable {
  const HostedSiteLink({
    required this.id,
    required this.url,
    required this.displayName,
    required this.updatedAt,
  });

  final String id;
  final String url;
  final String displayName;
  final DateTime updatedAt;

  HostedSiteLink copyWith({
    String? id,
    String? url,
    String? displayName,
    DateTime? updatedAt,
  }) {
    return HostedSiteLink(
      id: id ?? this.id,
      url: url ?? this.url,
      displayName: displayName ?? this.displayName,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'url': url,
        'display_name': displayName,
        'updated_at': updatedAt.toIso8601String(),
      };

  factory HostedSiteLink.fromJson(Map<String, dynamic> json) {
    return HostedSiteLink(
      id: json['id'] as String,
      url: json['url'] as String,
      displayName: json['display_name'] as String? ?? json['url'] as String,
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [id, url, displayName, updatedAt];
}