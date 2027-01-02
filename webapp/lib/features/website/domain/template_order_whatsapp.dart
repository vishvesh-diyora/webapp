import 'package:url_launcher/url_launcher.dart';

const _orderWhatsAppPhone = '919687231345';

String buildTemplateOrderWhatsAppMessage({
  required String categoryTitle,
  required String templateName,
  required int templateNumber,
}) {
  return 'Hi, I would like to place an order for my website:\n'
      'Category: $categoryTitle\n'
      'Name: $templateName\n'
      'Type: $templateNumber';
}

Future<bool> openTemplateOrderWhatsApp({
  required String categoryTitle,
  required String templateName,
  required int templateNumber,
}) async {
  final text = buildTemplateOrderWhatsAppMessage(
    categoryTitle: categoryTitle,
    templateName: templateName,
    templateNumber: templateNumber,
  );
  final uri = Uri.parse(
    'https://wa.me/$_orderWhatsAppPhone?text=${Uri.encodeComponent(text)}',
  );
  if (!await canLaunchUrl(uri)) return false;
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}
