import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:webapp/core/domain/category_type.dart';
import 'package:webapp/features/export_admin/export_admin_media_field.dart';
import 'package:webapp/features/export_admin/export_admin_qr.dart';
import 'package:webapp/features/export_admin/export_admin_reel_slot.dart';
import 'package:webapp/core/social/social_platforms.dart';
import 'package:webapp/features/export_admin/export_admin_ui.dart';
import 'package:webapp/features/export_admin/export_github_service.dart';
import 'package:webapp/features/export_admin/export_runtime_config.dart';
import 'package:webapp/features/templates/preview/shared/catalog_product_utils.dart';
import 'package:webapp/features/templates/preview/shared/site_banner_layout.dart';
import 'package:webapp/features/templates/preview/shared/site_section_config.dart';
import 'package:webapp/features/website/domain/entities/website_document.dart';

class _AdminSection {
  const _AdminSection(this.id, this.title, this.icon, this.subtitle);
  final String id;
  final String title;
  final IconData icon;
  final String subtitle;
}

class ExportAdminEditorScreen extends StatefulWidget {
  const ExportAdminEditorScreen({
    super.key,
    required this.config,
    required this.initialDocument,
    required this.onSaved,
  });

  final ExportRuntimeConfig config;
  final WebsiteDocument initialDocument;
  final ValueChanged<WebsiteDocument> onSaved;

  @override
  State<ExportAdminEditorScreen> createState() => _ExportAdminEditorScreenState();
}

class _ExportAdminEditorScreenState extends State<ExportAdminEditorScreen> {
  late WebsiteDocument _doc;
  bool _saving = false;
  String? _sectionId;
  int? _editIndex;
  final _picker = ImagePicker();
  final _uuid = const Uuid();

  static final _defaultSocial = [
    SocialPlatforms.jsonEntry(SocialPlatforms.instagram),
    SocialPlatforms.jsonEntry(SocialPlatforms.facebook),
    SocialPlatforms.jsonEntry(SocialPlatforms.twitter),
    SocialPlatforms.jsonEntry(SocialPlatforms.linkedin),
    SocialPlatforms.jsonEntry(SocialPlatforms.youtube),
  ];

  @override
  void initState() {
    super.initState();
    _doc = widget.initialDocument;
    if (_doc.blockByContentType(1) == null) {
      _doc = _doc.copyWith(
        data: [
          const WebsiteContentBlock(seqId: 1, contentType: 1, contentData: {}),
          ..._doc.data,
        ],
      );
    }
    final links = _list(1, 'socialLinks');
    if (links.isEmpty) {
      final data = _block(1);
      data['socialLinks'] = _defaultSocial.map((e) => Map<String, dynamic>.from(e)).toList();
      _doc = _doc.updateBlockContent(1, data);
    }
    if (_isCatalog) {
      final data = _block(1);
      data.putIfAbsent('currency', () => r'$');
      data.putIfAbsent(kCatalogAddToCartEnabledKey, () => true);
      _doc = _doc.updateBlockContent(1, data);
    }
    if (_isProfileSite) {
      final data = _block(1);
      data.putIfAbsent('siteSections', () => SiteSectionConfig.defaults(_doc.type));
      data.putIfAbsent('contactForm', () => <String, dynamic>{});
      data.putIfAbsent('footer', () => <String, dynamic>{'body': '', 'note': ''});
      _doc = _doc.updateBlockContent(1, data);
    }
  }

  bool get _isCatalog =>
      _doc.type == CategoryType.ecommerce || _doc.type == CategoryType.restaurantMenu;

  bool get _isProfileSite =>
      _doc.type == CategoryType.businessProfile || _doc.type == CategoryType.portfolio;

  String get _titleKey {
    if (_doc.type == CategoryType.restaurantMenu) return 'restaurantName';
    if (_doc.type == CategoryType.businessProfile) return 'businessName';
    if (_doc.type == CategoryType.portfolio) return 'name';
    return 'storeName';
  }

  String get _itemsKey => _doc.type == CategoryType.restaurantMenu ? 'menuItems' : 'products';

  Map<String, dynamic> _block(int type) =>
      Map<String, dynamic>.from(_doc.blockByContentType(type)?.contentData ?? {});

  void _setBlock(int type, Map<String, dynamic> data) {
    setState(() => _doc = _doc.updateBlockContent(type, data));
  }

  List<Map<String, dynamic>> _list(int block, String key) => List<Map<String, dynamic>>.from(
        (_block(block)[key] as List?)?.whereType<Map<String, dynamic>>() ?? [],
      );

  void _writeList(int block, String key, List<Map<String, dynamic>> items) {
    final data = _block(block);
    data[key] = items;
    _setBlock(block, data);
  }

  String get _qrSubtitle {
    final text = (_block(1)[kExportAdminQrTextKey] as String? ?? '').trim();
    if (text.isEmpty) return 'Add any text or link to generate a QR code';
    return text.length > 42 ? '${text.substring(0, 42)}…' : text;
  }

  List<_AdminSection> get _sections {
    final sections = <_AdminSection>[
      _AdminSection('qr', 'QR code', Icons.qr_code_2_outlined, _qrSubtitle),
      const _AdminSection('profile', 'Profile', Icons.storefront_outlined, 'Logo, name, contact'),
      const _AdminSection('social', 'Social links', Icons.share_outlined, 'Instagram, Facebook, and more'),
    ];
    if (_isCatalog) {
      sections.addAll(const [
        _AdminSection('banners', 'Banners', Icons.view_carousel_outlined, 'Hero slides'),
        _AdminSection('categories', 'Categories', Icons.grid_view_rounded, 'Shop categories'),
        _AdminSection('items', 'Products', Icons.shopping_bag_outlined, 'Menu & catalog items'),
      ]);
      return sections;
    }
    if (_isProfileSite) {
      final primary = _block(1);
      final siteSections = SiteSectionConfig.mergeWithDefaults(primary, _doc.type);
      final offerings = SiteSectionConfig.offeringsSource(siteSections, _doc.type);
      final offeringsTitle = SiteSectionConfig.title(
        siteSections,
        SiteSectionConfig.offerings,
        'Products / Services / Skills',
      );
      sections.addAll([
        const _AdminSection(
          'section_settings',
          'Section visibility',
          Icons.tune_rounded,
          'Toggle sections & edit titles',
        ),
        if (_doc.type == CategoryType.businessProfile)
          _AdminSection('banners', 'Banners', Icons.view_carousel_outlined, _listSubtitle(1, 'banners')),
        _AdminSection(
          '${offerings.block}:${offerings.key}',
          offeringsTitle,
          Icons.handyman_outlined,
          _listSubtitle(offerings.block, offerings.key),
        ),
        _AdminSection('2:testimonials', 'Testimonials', Icons.rate_review_outlined, _listSubtitle(2, 'testimonials')),
        _AdminSection('2:offersDiscounts', 'Offers & discounts', Icons.local_offer_outlined, _listSubtitle(2, 'offersDiscounts')),
        if (_doc.type == CategoryType.businessProfile)
          _AdminSection('3:branches', 'Our branches', Icons.store_mall_directory_outlined, _listSubtitle(3, 'branches')),
        _AdminSection('3:awards', 'Awards & achievements', Icons.emoji_events_outlined, _listSubtitle(3, 'awards')),
        if (_doc.type == CategoryType.portfolio)
          _AdminSection('3:projects', 'Projects', Icons.work_outline, _listSubtitle(3, 'projects')),
        const _AdminSection('contact_form', 'Contact form', Icons.chat_outlined, 'WhatsApp submit message'),
        const _AdminSection('footer_form', 'Footer', Icons.vertical_align_bottom_outlined, 'Footer text'),
      ]);
      return sections;
    }
    for (final type in [1, 2, 3]) {
      final data = _block(type);
      for (final entry in data.entries) {
        final value = entry.value;
        if (value is! List || value.isEmpty) continue;
        if (value.first is! Map) continue;
        if (entry.key == 'socialLinks' || entry.key == 'theme') continue;
        sections.add(
          _AdminSection(
            '$type:${entry.key}',
            _label(entry.key),
            Icons.list_alt_outlined,
            '${value.length} items',
          ),
        );
      }
    }
    return sections;
  }

  String _listSubtitle(int block, String key) {
    final n = _list(block, key).length;
    return n == 0 ? 'No items yet' : '$n items';
  }

  String _label(String key) {
    final spaced = key.replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m[1]}');
    if (spaced.isEmpty) return key;
    return spaced[0].toUpperCase() + spaced.substring(1);
  }

  Future<void> _pickAndUploadImage(void Function(String url) onUrl) async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final github = widget.config.github;
    if (github == null || !github.isConfigured) {
      _showSnack('Photo upload is not available yet. Please try again later.');
      return;
    }
    final name = '${_uuid.v4()}.${file.name.split('.').last}';
    final url = await ExportGithubService(github).uploadBytes(bytes: bytes, fileName: name);
    onUrl(url);
    _showSnack('Photo updated');
  }

  /// Uploads a short reel MP4 to the site `media/` folder (same as product photos).
  Future<String?> _pickAndUploadReelVideo() async {
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file == null) return null;
    final github = widget.config.github;
    if (github == null || !github.isConfigured) {
      _showSnack('Video upload is not available yet. Please try again later.');
      return null;
    }
    try {
      final bytes = await file.readAsBytes();
      final rawExt = file.name.contains('.') ? file.name.split('.').last.toLowerCase() : 'mp4';
      final ext = RegExp(r'^[a-z0-9]{2,5}$').hasMatch(rawExt) ? rawExt : 'mp4';
      final name = '${_uuid.v4()}.$ext';
      final url = await ExportGithubService(github).uploadBytes(
        bytes: bytes,
        fileName: name,
        commitMessage: 'Upload reel video',
      );
      _showSnack('Reel video uploaded');
      return url;
    } catch (e) {
      final msg = e.toString().replaceFirst('Bad state: ', '').replaceFirst('StateError: ', '');
      _showSnack(msg.startsWith('GitHub') ? msg : 'Reel upload failed: $msg');
      return null;
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final github = widget.config.github;
      if (github != null && github.isConfigured) {
        await ExportGithubService(github).publishSiteJson(_doc.toJson());
        _showSnack('Saved — live site will update shortly.');
      } else {
        _showSnack('GitHub not configured — publish when Remote Config is ready.');
      }
      widget.onSaved(_doc);
    } catch (e) {
      final msg = e.toString().replaceFirst('Bad state: ', '').replaceFirst('StateError: ', '');
      _showSnack(msg.startsWith('GitHub') ? msg : 'Save failed: $msg');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _openSection(String id) {
    setState(() {
      _sectionId = id;
      _editIndex = null;
    });
  }

  void _back() {
    setState(() {
      if (_editIndex != null && MediaQuery.sizeOf(context).width < 900) {
        _editIndex = null;
        return;
      }
      _sectionId = null;
      _editIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: _sectionId == null
            ? null
            : IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: _back),
        title: Text(_sectionId == null ? 'Admin Panel' : _sectionTitle(_sectionId!)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: theme.dividerColor),
        ),
        actions: [
          if (_saving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withValues(alpha: 0.32),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: FilledButton.icon(
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      elevation: 2,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                      minimumSize: const Size(0, 42),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.cloud_done_outlined, size: 18),
                    label: const Text('Save changes'),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _sectionId == null
          ? _home()
          : _sectionBody(wide),
    );
  }

  String _sectionTitle(String id) {
    for (final s in _sections) {
      if (s.id == id) return s.title;
    }
    return 'Edit';
  }

  Widget _home() {
    final sections = _sections;
    final name = _doc.name.isEmpty ? 'Your website' : _doc.name;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        ExportAdminHomeHeader(
          siteName: name,
          categoryLabel: CategoryType.label(_doc.type),
          sectionCount: sections.length + (_isCatalog ? 1 : 0),
        ),
        for (final section in sections) ...[
          ExportAdminHomeTile(
            icon: section.icon,
            title: section.title,
            subtitle: section.subtitle,
            onTap: () => _openSection(section.id),
          ),
          if (_isCatalog && section.id == 'items') _addToCartSwitchRow(),
        ],
      ],
    );
  }

  Widget _sectionBody(bool wide) {
    if (_sectionId == 'qr') return _qrForm();
    if (_sectionId == 'profile') return _profileForm();
    if (_sectionId == 'section_settings') return _sectionSettingsForm();
    if (_sectionId == 'contact_form') return _contactFormSettings();
    if (_sectionId == 'footer_form') return _footerFormSettings();
    final list = _sectionList();
    final editor = _editIndex == null
        ? _emptyEditor()
        : _editorFor(_sectionId!, _editIndex!);
    if (!wide) {
      if (_editIndex != null) return editor;
      return list;
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 360,
          child: ColoredBox(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: list,
          ),
        ),
        const VerticalDivider(width: 1, thickness: 1),
        Expanded(
          child: ColoredBox(
            color: Colors.white,
            child: editor,
          ),
        ),
      ],
    );
  }

  Widget _emptyEditor() {
    return const ExportAdminEmptyState(
      icon: Icons.touch_app_outlined,
      title: 'Select an item to edit',
      message: 'Choose a row on the left, or tap Add to create something new.',
    );
  }

  Widget _sectionList() {
    final id = _sectionId!;
    if (id == 'qr' || id == 'section_settings' || id == 'contact_form' || id == 'footer_form') {
      return const SizedBox.shrink();
    }
    if (id == 'social') return _socialList();
    if (id == 'banners') return _bannerList();
    if (id == 'categories') return _categoryList();
    if (id == 'items') return _itemList();
    final parts = id.split(':');
    return _genericList(int.parse(parts[0]), parts[1]);
  }

  Widget _editorFor(String id, int index) {
    if (id == 'social') return _socialEditor(index);
    if (id == 'banners') return _bannerEditor(index);
    if (id == 'categories') return _categoryEditor(index);
    if (id == 'items') return _itemEditor(index);
    final parts = id.split(':');
    return _genericEditor(int.parse(parts[0]), parts[1], index);
  }

  Widget _rowTile({
    required String title,
    required String subtitle,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
    Widget? leading,
    bool selected = false,
  }) {
    return ExportAdminEntityRow(
      title: title,
      subtitle: subtitle,
      leading: leading,
      selected: selected,
      onEdit: onEdit,
      onDelete: onDelete,
    );
  }

  Widget _socialList() {
    final links = _list(1, 'socialLinks');
    return _listScaffold(
      onAdd: () {
        links.add(SocialPlatforms.jsonEntry(SocialPlatforms.instagram));
        _writeList(1, 'socialLinks', links);
        setState(() => _editIndex = links.length - 1);
      },
      addLabel: 'Add social link',
      children: [
        for (var i = 0; i < links.length; i++)
          _rowTile(
            title: links[i]['platform'] as String? ?? 'Link',
            subtitle: (links[i]['url'] as String? ?? '').isEmpty ? 'No URL yet' : links[i]['url'] as String,
            selected: _editIndex == i,
            onEdit: () => setState(() => _editIndex = i),
            onDelete: () {
              links.removeAt(i);
              _writeList(1, 'socialLinks', links);
              setState(() => _editIndex = null);
            },
          ),
      ],
    );
  }

  Widget _socialEditor(int index) {
    final links = _list(1, 'socialLinks');
    if (index >= links.length) return _emptyEditor();
    final item = links[index];
    return _formPad(
      children: [
        ExportAdminSocialPlatformField(
          value: SocialPlatforms.normalizeId(item['icon'] as String? ?? item['platform'] as String?),
          onChanged: (platformId) {
            SocialPlatforms.applyPlatformToMap(item, platformId);
            links[index] = item;
            _writeList(1, 'socialLinks', links);
            setState(() {});
          },
        ),
        const SizedBox(height: 12),
        ExportAdminTextField(
          decoration: exportAdminInputDecoration(context, 'URL'),
          value: item['url'] as String? ?? '',
          onChanged: (v) {
            item['url'] = v;
            links[index] = item;
            _writeList(1, 'socialLinks', links);
          },
        ),
      ],
    );
  }

  Widget _bannerList() {
    final banners = _list(1, 'banners');
    return _listScaffold(
      onAdd: () {
        banners.add({'image': ''});
        _writeList(1, 'banners', banners);
        setState(() => _editIndex = banners.length - 1);
      },
      addLabel: 'Add banner',
      children: [
        for (var i = 0; i < banners.length; i++)
          _rowTile(
            title: 'Banner ${i + 1}',
            subtitle: (banners[i]['image'] as String? ?? '').isEmpty ? 'No image' : 'Image set',
            selected: _editIndex == i,
            leading: ExportAdminCompactImageButton(
              imageUrl: banners[i]['image'] as String?,
              size: 44,
              shape: BoxShape.rectangle,
              onTap: () => setState(() => _editIndex = i),
            ),
            onEdit: () => setState(() => _editIndex = i),
            onDelete: () {
              banners.removeAt(i);
              _writeList(1, 'banners', banners);
              setState(() => _editIndex = null);
            },
          ),
      ],
    );
  }

  Widget _bannerEditor(int index) {
    final banners = _list(1, 'banners');
    if (index >= banners.length) return _emptyEditor();
    return _formPad(
      children: [
        ExportAdminEditableImage(
          imageUrl: banners[index]['image'] as String?,
          aspectRatio: SiteBannerLayout.aspectRatio,
          onChange: () => _pickAndUploadImage((url) {
            banners[index]['image'] = url;
            _writeList(1, 'banners', banners);
          }),
        ),
      ],
    );
  }

  Widget _categoryList() {
    final cats = _list(2, 'categories');
    return _listScaffold(
      onAdd: () {
        cats.add({'name': 'New category', 'image': ''});
        _writeList(2, 'categories', cats);
        setState(() => _editIndex = cats.length - 1);
      },
      addLabel: 'Add category',
      children: [
        for (var i = 0; i < cats.length; i++)
          _rowTile(
            title: cats[i]['name'] as String? ?? 'Category',
            subtitle: (cats[i]['image'] as String? ?? '').isEmpty ? 'No photo' : 'Photo set',
            selected: _editIndex == i,
            leading: ExportAdminCompactImageButton(
              imageUrl: cats[i]['image'] as String?,
              size: 44,
              shape: BoxShape.rectangle,
              onTap: () => setState(() => _editIndex = i),
            ),
            onEdit: () => setState(() => _editIndex = i),
            onDelete: () {
              cats.removeAt(i);
              _writeList(2, 'categories', cats);
              setState(() => _editIndex = null);
            },
          ),
      ],
    );
  }

  Widget _categoryEditor(int index) {
    final cats = _list(2, 'categories');
    if (index >= cats.length) return _emptyEditor();
    return _formPad(
      children: [
        ExportAdminEditableImage(
          imageUrl: cats[index]['image'] as String?,
          height: 120,
          width: 160,
          onChange: () => _pickAndUploadImage((url) {
            cats[index]['image'] = url;
            _writeList(2, 'categories', cats);
          }),
        ),
        ExportAdminTextField(
          decoration: exportAdminInputDecoration(context, 'Name'),
          value: cats[index]['name'] as String? ?? '',
          onChanged: (v) {
            cats[index]['name'] = v;
            _writeList(2, 'categories', cats);
          },
        ),
      ],
    );
  }

  Widget _itemList() {
    final items = _list(3, _itemsKey);
    return _listScaffold(
      onAdd: () {
        final cats = _list(2, 'categories');
        if (cats.isEmpty) {
          _showSnack('Add a category first.');
          return;
        }
        items.add({
          'name': 'New item',
          'category': cats.first['name'],
          'price': 0,
          'discount': 0,
          'description': '',
          'image': '',
          'images': <String>[],
        });
        _writeList(3, _itemsKey, items);
        setState(() => _editIndex = items.length - 1);
      },
      addLabel: 'Add item',
      children: [
        for (var i = 0; i < items.length; i++)
          _rowTile(
            title: items[i]['name'] as String? ?? 'Item',
            subtitle: items[i]['category'] as String? ?? '',
            selected: _editIndex == i,
            leading: ExportAdminCompactImageButton(
              imageUrl: items[i]['image'] as String?,
              size: 44,
              shape: BoxShape.rectangle,
              onTap: () => setState(() => _editIndex = i),
            ),
            onEdit: () => setState(() => _editIndex = i),
            onDelete: () {
              items.removeAt(i);
              _writeList(3, _itemsKey, items);
              setState(() => _editIndex = null);
            },
          ),
      ],
    );
  }

  Widget _itemEditor(int index) {
    final items = _list(3, _itemsKey);
    if (index >= items.length) return _emptyEditor();
    final item = Map<String, dynamic>.from(items[index]);
    final categories = _list(2, 'categories')
        .map((c) => c['name'] as String? ?? '')
        .where((n) => n.isNotEmpty)
        .toList();
    final images = <String>[];
    final extra = item['images'];
    if (extra is List) {
      for (final e in extra) {
        if (e is String && e.isNotEmpty) images.add(e);
      }
    }
    final primary = item['image'] as String?;
    if (primary != null && primary.isNotEmpty && !images.contains(primary)) {
      images.insert(0, primary);
    }
    void commit() {
      items[index] = item;
      _writeList(3, _itemsKey, items);
    }

    return _formPad(
      children: [
        ExportAdminTextField(
          decoration: exportAdminInputDecoration(context, 'Name'),
          value: item['name'] as String? ?? '',
          onChanged: (v) {
            item['name'] = v;
            commit();
          },
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: categories.contains(item['category']) ? item['category'] as String : (categories.isEmpty ? null : categories.first),
          decoration: exportAdminInputDecoration(context, 'Category'),
          items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
          onChanged: (v) {
            if (v == null) return;
            item['category'] = v;
            commit();
          },
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 64,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (var i = 0; i < images.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ExportAdminImageThumb(
                    url: images[i],
                    size: 72,
                    onTap: () => _pickAndUploadImage((url) {
                      images[i] = url;
                      item['images'] = images;
                      item['image'] = images.first;
                      commit();
                    }),
                    onRemove: () {
                      images.removeAt(i);
                      item['images'] = images;
                      item['image'] = images.isEmpty ? '' : images.first;
                      commit();
                    },
                  ),
                ),
              if (images.length < 5)
                ExportAdminAddTile(
                  label: 'Photo',
                  width: 64,
                  height: 64,
                  onTap: () => _pickAndUploadImage((url) {
                    images.add(url);
                    item['images'] = images;
                    item['image'] = images.first;
                    commit();
                  }),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExportAdminReelSlot(
          videoUrl: item['videoUrl'] as String?,
          onUploadVideo: _pickAndUploadReelVideo,
          onUrlChanged: (v) {
            item['videoUrl'] = v;
            commit();
          },
        ),
        const SizedBox(height: 10),
        ExportAdminTextField(
          decoration: exportAdminInputDecoration(context, 'Price'),
          value: '${item['price'] ?? ''}',
          onChanged: (v) {
            item['price'] = num.tryParse(v) ?? v;
            commit();
          },
        ),
        const SizedBox(height: 10),
        ExportAdminTextField(
          decoration: exportAdminInputDecoration(context, 'Description'),
          maxLines: 2,
          value: item['description'] as String? ?? '',
          onChanged: (v) {
            item['description'] = v;
            commit();
          },
        ),
      ],
    );
  }

  Widget _genericList(int block, String key) {
    final items = _list(block, key);
    return _listScaffold(
      onAdd: () {
        items.add(_blankLikeExisting(items));
        _writeList(block, key, items);
        setState(() => _editIndex = items.length - 1);
      },
      addLabel: 'Add',
      children: [
        for (var i = 0; i < items.length; i++)
          _rowTile(
            title: _itemTitle(items[i]),
            subtitle: _itemSubtitle(items[i]),
            selected: _editIndex == i,
            onEdit: () => setState(() => _editIndex = i),
            onDelete: () {
              items.removeAt(i);
              _writeList(block, key, items);
              setState(() => _editIndex = null);
            },
          ),
      ],
    );
  }

  Map<String, dynamic> _blankLikeExisting(List<Map<String, dynamic>> items) {
    if (items.isEmpty) return {'title': 'New'};
    final keys = <String>{};
    for (final item in items) {
      keys.addAll(item.keys);
    }
    keys.remove('theme');
    final sample = items.first;
    final blank = <String, dynamic>{};
    for (final key in keys) {
      final value = sample[key] ?? items.map((e) => e[key]).firstWhere((v) => v != null, orElse: () => '');
      if (value is int) {
        blank[key] = 0;
      } else if (value is double) {
        blank[key] = 0.0;
      } else if (value is num) {
        blank[key] = 0;
      } else if (value is bool) {
        blank[key] = false;
      } else if (value is List) {
        blank[key] = <dynamic>[];
      } else if (value is Map) {
        blank[key] = <String, dynamic>{};
      } else if (key == 'name' || key == 'title') {
        blank[key] = 'New';
      } else {
        blank[key] = '';
      }
    }
    return blank;
  }

  Widget _sectionSettingsForm() {
    final primary = _block(1);
    final sections = SiteSectionConfig.mergeWithDefaults(primary, _doc.type);
  final keys = [
      if (_doc.type == CategoryType.businessProfile) SiteSectionConfig.banners,
      SiteSectionConfig.about,
      SiteSectionConfig.offerings,
      SiteSectionConfig.testimonials,
      SiteSectionConfig.offers,
      SiteSectionConfig.branches,
      SiteSectionConfig.awards,
      SiteSectionConfig.contact,
      SiteSectionConfig.footer,
    ];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        for (final key in keys) ...[
          if (key == SiteSectionConfig.branches && _doc.type == CategoryType.portfolio)
            const SizedBox.shrink()
          else ...[
            SwitchListTile(
              title: Text(_label(key)),
              value: SiteSectionConfig.enabled(sections, key),
              onChanged: (on) {
                final row = Map<String, dynamic>.from(sections[key] as Map? ?? {});
                row['enabled'] = on;
                sections[key] = row;
                final next = _block(1);
                next['siteSections'] = sections;
                _setBlock(1, next);
              },
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4, right: 4, bottom: 12),
              child: ExportAdminTextField(
                decoration: exportAdminInputDecoration(context, 'Section title'),
                value: SiteSectionConfig.title(sections, key, _label(key)),
                onChanged: (v) {
                  final row = Map<String, dynamic>.from(sections[key] as Map? ?? {});
                  row['title'] = v;
                  sections[key] = row;
                  final next = _block(1);
                  next['siteSections'] = sections;
                  _setBlock(1, next);
                },
              ),
            ),
          ],
        ],
        if (_doc.type == CategoryType.businessProfile) ...[
          const Divider(),
          Text('Offerings list key', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Text(
            'Use services (block 2), skills, products, etc. Advanced: block 2 or 3 + JSON key.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: 8),
        ExportAdminTextField(
          decoration: exportAdminInputDecoration(context, 'List block (1, 2, or 3)'),
          value: '${(sections[SiteSectionConfig.offerings] as Map?)?['listBlock'] ?? 2}',
          keyboardType: TextInputType.number,
          onChanged: (v) {
            final row = Map<String, dynamic>.from(sections[SiteSectionConfig.offerings] as Map? ?? {});
            row['listBlock'] = int.tryParse(v) ?? 2;
            sections[SiteSectionConfig.offerings] = row;
            final next = _block(1);
            next['siteSections'] = sections;
            _setBlock(1, next);
          },
        ),
        const SizedBox(height: 10),
        ExportAdminTextField(
          decoration: exportAdminInputDecoration(context, 'List key (e.g. services, skills, products)'),
          value: (sections[SiteSectionConfig.offerings] as Map?)?['listKey'] as String? ?? 'services',
          onChanged: (v) {
            final row = Map<String, dynamic>.from(sections[SiteSectionConfig.offerings] as Map? ?? {});
            row['listKey'] = v.trim();
            sections[SiteSectionConfig.offerings] = row;
            final next = _block(1);
            next['siteSections'] = sections;
            _setBlock(1, next);
          },
        ),
      ],
    );
  }

  Widget _contactFormSettings() {
    final primary = _block(1);
    final form = Map<String, dynamic>.from(primary['contactForm'] as Map? ?? {});
    void commit() {
      final next = _block(1);
      next['contactForm'] = form;
      _setBlock(1, next);
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ExportAdminTextField(
          decoration: exportAdminInputDecoration(context, 'Submit button label'),
          value: form['submitLabel'] as String? ?? 'Send via WhatsApp',
          onChanged: (v) {
            form['submitLabel'] = v;
            commit();
          },
        ),
        const SizedBox(height: 12),
        ExportAdminTextField(
          decoration: exportAdminInputDecoration(
            context,
            'WhatsApp message template',
          ),
          maxLines: 6,
          value: form['messageTemplate'] as String? ??
              'Name: {{name}}\nPhone: {{phone}}\nEmail: {{email}}\n\n{{message}}',
          onChanged: (v) {
            form['messageTemplate'] = v;
            commit();
          },
        ),
        const SizedBox(height: 8),
        Text(
          'Placeholders: {{name}}, {{phone}}, {{email}}, {{message}}. WhatsApp number comes from Profile.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _footerFormSettings() {
    final primary = _block(1);
    final footer = Map<String, dynamic>.from(primary['footer'] as Map? ?? {});
    void commit() {
      final next = _block(1);
      next['footer'] = footer;
      _setBlock(1, next);
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ExportAdminTextField(
          decoration: exportAdminInputDecoration(context, 'Footer body'),
          maxLines: 3,
          value: footer['body'] as String? ?? '',
          onChanged: (v) {
            footer['body'] = v;
            commit();
          },
        ),
        const SizedBox(height: 12),
        ExportAdminTextField(
          decoration: exportAdminInputDecoration(context, 'Footer note (optional)'),
          maxLines: 2,
          value: footer['note'] as String? ?? '',
          onChanged: (v) {
            footer['note'] = v;
            commit();
          },
        ),
      ],
    );
  }

  String _itemTitle(Map<String, dynamic> item) {
    for (final k in ['name', 'title', 'platform', 'degree', 'quote', 'review', 'text']) {
      final v = item[k];
      if (v is String && v.isNotEmpty) return v;
    }
    return 'Item';
  }

  String _itemSubtitle(Map<String, dynamic> item) {
    for (final k in ['category', 'role', 'description', 'url', 'address', 'badge', 'location']) {
      final v = item[k];
      if (v is String && v.isNotEmpty) return v;
    }
    return '';
  }

  Widget _genericEditor(int block, String key, int index) {
    final items = _list(block, key);
    if (index >= items.length) return _emptyEditor();
    final item = Map<String, dynamic>.from(items[index]);
    final fields = <String>{};
    for (final row in items) {
      fields.addAll(row.keys);
    }
    fields.remove('theme');
    return _formPad(
      children: [
        for (final field in fields) ...[
          if (_fieldIsImage(items, field))
            ExportAdminEditableImage(
              imageUrl: item[field] as String? ?? '',
              height: 150,
              onChange: () => _pickAndUploadImage((url) {
                item[field] = url;
                items[index] = item;
                _writeList(block, key, items);
              }),
            )
          else if (_fieldIsText(items, field))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ExportAdminTextField(
                decoration: exportAdminInputDecoration(context, _label(field)),
                value: '${item[field] ?? ''}',
                onChanged: (v) {
                  final sample = items.map((e) => e[field]).firstWhere((value) => value != null, orElse: () => '');
                  item[field] = sample is num ? (num.tryParse(v) ?? v) : v;
                  items[index] = item;
                  _writeList(block, key, items);
                },
              ),
            ),
        ],
      ],
    );
  }

  bool _fieldIsImage(List<Map<String, dynamic>> items, String field) {
    final key = field.toLowerCase();
    if (key.contains('image') || key == 'logo' || key == 'photo') return true;
    for (final row in items) {
      final value = row[field];
      if (value is String && (value.startsWith('http') || value.startsWith('assets/'))) {
        return key.contains('image') || key == 'logo' || key == 'photo';
      }
    }
    return false;
  }

  bool _fieldIsText(List<Map<String, dynamic>> items, String field) {
    if (_fieldIsImage(items, field)) return false;
    for (final row in items) {
      final value = row[field];
      if (value is String || value is num) return true;
    }
    return false;
  }

  Widget _qrForm() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        ExportAdminQrForm(
          key: const ValueKey('export-admin-qr'),
          initialText: _block(1)[kExportAdminQrTextKey] as String? ?? '',
          onChanged: (value) {
            final next = _block(1);
            next[kExportAdminQrTextKey] = value;
            _setBlock(1, next);
          },
        ),
      ],
    );
  }

  Widget _addToCartSwitchRow() {
    final enabled = catalogAddToCartEnabled(_block(1));
    return ExportAdminHomeSwitchRow(
      icon: Icons.add_shopping_cart_outlined,
      title: 'Add to cart',
      subtitle: enabled ? 'Shown on lists and detail pages' : 'Hidden on your live site',
      value: enabled,
      onChanged: (on) {
        final next = _block(1);
        next[kCatalogAddToCartEnabledKey] = on;
        _setBlock(1, next);
      },
    );
  }

  Widget _profileForm() {
    final p = _block(1);
    final name = p[_titleKey] as String? ?? _doc.name;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        ExportAdminSectionCard(
          icon: Icons.storefront_outlined,
          title: 'Store profile',
          subtitle: 'Logo, name, and contact details',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ExportAdminEditableImage(
              imageUrl: _doc.logo.isEmpty ? p['logo'] as String? : _doc.logo,
              width: 72,
              height: 72,
              onChange: () => _pickAndUploadImage((url) {
                setState(() => _doc = _doc.copyWith(logo: url));
                final next = _block(1);
                next['logo'] = url;
                _setBlock(1, next);
              }),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ExportAdminTextField(
                decoration: exportAdminInputDecoration(context, 'Name'),
                value: name,
                onChanged: (v) {
                  final next = _block(1);
                  next[_titleKey] = v;
                  _setBlock(1, next);
                  setState(() => _doc = _doc.copyWith(name: v));
                },
              ),
            ),
          ],
        ),
              const SizedBox(height: 14),
              ExportAdminTextField(
                decoration: exportAdminInputDecoration(context, 'Tagline'),
                value: p['tagline'] as String? ?? '',
                onChanged: (v) {
                  final next = _block(1);
                  next['tagline'] = v;
                  _setBlock(1, next);
                },
              ),
              const SizedBox(height: 14),
              ExportAdminTextField(
                decoration: exportAdminInputDecoration(context, 'Phone'),
                value: p['phone'] as String? ?? '',
                onChanged: (v) {
                  final next = _block(1);
                  next['phone'] = v;
                  _setBlock(1, next);
                },
              ),
              const SizedBox(height: 14),
              ExportAdminTextField(
                decoration: exportAdminInputDecoration(context, 'Email'),
                value: p['email'] as String? ?? '',
                onChanged: (v) {
                  final next = _block(1);
                  next['email'] = v;
                  _setBlock(1, next);
                },
              ),
              const SizedBox(height: 14),
              ExportAdminTextField(
                decoration: exportAdminInputDecoration(context, 'Address'),
                value: p['address'] as String? ?? '',
                onChanged: (v) {
                  final next = _block(1);
                  next['address'] = v;
                  _setBlock(1, next);
                },
              ),
              const SizedBox(height: 14),
              ExportAdminTextField(
                decoration: exportAdminInputDecoration(context, 'WhatsApp'),
                value: p['whatsapp'] as String? ?? '',
                onChanged: (v) {
                  final next = _block(1);
                  next['whatsapp'] = v;
                  _setBlock(1, next);
                },
              ),
              if (_isCatalog) ...[
                const SizedBox(height: 14),
                ExportAdminTextField(
                  decoration: exportAdminInputDecoration(context, 'Currency symbol'),
                  value: p['currency'] as String? ?? r'$',
                  onChanged: (v) {
                    final next = _block(1);
                    next['currency'] = v;
                    _setBlock(1, next);
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _listScaffold({
    required VoidCallback onAdd,
    required String addLabel,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 8),
            children: children,
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: theme.dividerColor)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: Text(addLabel),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _formPad({required List<Widget> children}) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: 14),
          children[i],
        ],
      ],
    );
  }
}
