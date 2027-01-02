import 'package:equatable/equatable.dart';

/// Locally saved template order awaiting confirmation on WhatsApp.
class PendingWebsiteOrder extends Equatable {
  const PendingWebsiteOrder({
    required this.id,
    required this.categoryType,
    required this.templateType,
    required this.categoryTitle,
    required this.templateName,
    required this.updatedAt,
  });

  final String id;
  final int categoryType;
  final int templateType;
  final String categoryTitle;
  final String templateName;
  final DateTime updatedAt;

  String get displayLabel => 'Pending Website';

  Map<String, dynamic> toJson() => {
        'id': id,
        'category_type': categoryType,
        'template_type': templateType,
        'category_title': categoryTitle,
        'template_name': templateName,
        'updated_at': updatedAt.toIso8601String(),
      };

  factory PendingWebsiteOrder.fromJson(Map<String, dynamic> json) {
    return PendingWebsiteOrder(
      id: json['id'] as String,
      categoryType: json['category_type'] as int,
      templateType: json['template_type'] as int,
      categoryTitle: json['category_title'] as String? ?? '',
      templateName: json['template_name'] as String? ?? '',
      updatedAt:
          DateTime.tryParse(json['updated_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        categoryType,
        templateType,
        categoryTitle,
        templateName,
        updatedAt,
      ];
}