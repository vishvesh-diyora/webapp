import 'package:flutter/material.dart';
import 'package:webapp/features/templates/catalog/template_catalog.dart';

const _panelHorizontalPadding = 16.0;

class TemplateSelectionPanel extends StatelessWidget {
  const TemplateSelectionPanel({
    super.key,
    required this.templates,
    required this.selectedTemplateType,
    required this.onSelected,
    required this.isMobileLayout,
  });

  final List<TemplateDefinition> templates;
  final int selectedTemplateType;
  final ValueChanged<TemplateDefinition> onSelected;
  final bool isMobileLayout;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            _panelHorizontalPadding,
            10,
            _panelHorizontalPadding,
            6,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose Website Layout',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: isMobileLayout ? 15 : 16,
                  color: const Color(0xFF0F172A),
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: _panelHorizontalPadding,
            ),
            child: isMobileLayout
                ? _MobileTemplateStrip(
                    templates: templates,
                    selectedTemplateType: selectedTemplateType,
                    onSelected: onSelected,
                  )
                : _WebTemplateGrid(
                    templates: templates,
                    selectedTemplateType: selectedTemplateType,
                    onSelected: onSelected,
                  ),
          ),
        ),
      ],
    );
  }
}

class _MobileTemplateStrip extends StatelessWidget {
  const _MobileTemplateStrip({
    required this.templates,
    required this.selectedTemplateType,
    required this.onSelected,
  });

  final List<TemplateDefinition> templates;
  final int selectedTemplateType;
  final ValueChanged<TemplateDefinition> onSelected;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      itemCount: templates.length,
      separatorBuilder: (context, index) => const SizedBox(width: 10),
      itemBuilder: (context, index) {
        final template = templates[index];
        return RepaintBoundary(
          child: SizedBox(
            width: 152,
            child: _TemplateCard(
              template: template,
              isSelected: template.templateType == selectedTemplateType,
              onTap: () => onSelected(template),
            ),
          ),
        );
      },
    );
  }
}

class _WebTemplateGrid extends StatelessWidget {
  const _WebTemplateGrid({
    required this.templates,
    required this.selectedTemplateType,
    required this.onSelected,
  });

  final List<TemplateDefinition> templates;
  final int selectedTemplateType;
  final ValueChanged<TemplateDefinition> onSelected;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      addAutomaticKeepAlives: false,
      addRepaintBoundaries: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.65,
      ),
      itemCount: templates.length,
      itemBuilder: (context, index) {
        final template = templates[index];
        return _TemplateCard(
          template: template,
          isSelected: template.templateType == selectedTemplateType,
          onTap: () => onSelected(template),
        );
      },
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.template,
    required this.isSelected,
    required this.onTap,
  });

  final TemplateDefinition template;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = template.style;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: isSelected
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      style.primary.withValues(alpha: 0.12),
                      style.primary.withValues(alpha: 0.04),
                    ],
                  )
                : null,
            color: isSelected ? null : Colors.white,
            border: Border.all(
              color: isSelected ? style.primary : const Color(0xFFE2E8F0),
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: style.primary.withValues(alpha: 0.18),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(12, 10, isSelected ? 28 : 12, 10),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: LinearGradient(
                          colors: [style.primary, style.secondary],
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${template.templateType}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        template.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          fontSize: 13,
                          color: isSelected
                              ? style.primary
                              : const Color(0xFF0F172A),
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: style.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
