/// Shared hero / carousel banner proportions for template previews.
abstract final class SiteBannerLayout {
  static const double aspectRatio = 16 / 9;

  static double heightForWidth(double width) => width / aspectRatio;
}