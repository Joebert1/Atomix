import 'package:flutter/material.dart';
import '../../../widgets/app_header.dart';
import '../../../widgets/atomix_background.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_colors.dart';
import '../../../chemistry/models/chemical_element.dart';
import '../state/periodic_table_controller.dart';
import 'element_details_dialog.dart';
import '../../../core/audio/audio_controller.dart';

class PeriodicTableScreen extends StatefulWidget {
  const PeriodicTableScreen({super.key});

  @override
  State<PeriodicTableScreen> createState() => _PeriodicTableScreenState();
}

class _PeriodicTableScreenState extends State<PeriodicTableScreen> {
  late PeriodicTableController _controller;
  final TextEditingController _searchController = TextEditingController();
  final TransformationController _transformationController =
      TransformationController();

  @override
  void initState() {
    super.initState();
    _controller = PeriodicTableController();
    _controller.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChanged);
    _controller.dispose();
    _searchController.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    AudioController.instance.playSfx(SfxType.buttonTap);
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    if (currentScale < 0.45) {
      _transformationController.value = Matrix4.identity();
    } else {
      final screenWidth = MediaQuery.sizeOf(context).width;
      final scale = ((screenWidth - 24) / 1220.0).clamp(0.25, 1.0);
      _transformationController.value = Matrix4.diagonal3Values(
        scale,
        scale,
        1.0,
      );
    }
  }

  void _onStateChanged() {
    setState(() {});
  }

  void _showElementDetails(ChemicalElement element) {
    AudioController.instance.playSfx(SfxType.elementSelect);
    showDialog(
      context: context,
      builder: (context) => ElementDetailsDialog(element: element),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width <= 360;

    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: const AppHeader(
        title: 'Periodic Table',
        subtitle: '118 Elements \u2022 Interactive Explorer',
        showBackButton: true,
      ),
      body: AtomixBackground(
        child: Column(
          children: [
            // Search & Filter Bar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: isCompact ? 3 : 2,
                    child: TextField(
                      controller: _searchController,
                      onChanged: _controller.setSearchQuery,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        hintText: isCompact ? 'Search' : 'Search elements...',
                        hintStyle: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                        isDense: true,
                        prefixIcon: const Icon(
                          Icons.search,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  _controller.setSearchQuery('');
                                  setState(() {});
                                },
                              )
                            : null,
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        filled: true,
                        fillColor: AppColors.surfaceWhite.withValues(
                          alpha: 0.96,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: AppColors.primaryBlue.withValues(
                              alpha: 0.25,
                            ),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: AppColors.primaryBlue.withValues(
                              alpha: 0.25,
                            ),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: AppColors.darkBlue,
                            width: 1.8,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: isCompact ? 2 : 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primaryBlue.withValues(alpha: 0.3),
                        ),
                      ),
                      child: DropdownButton<String?>(
                        isDense: true,
                        isExpanded: true,
                        value: _controller.selectedCategory,
                        hint: const Text(
                          'Category',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        underline: const SizedBox(),
                        icon: const Icon(
                          Icons.filter_list,
                          size: 18,
                          color: AppColors.primaryBlue,
                        ),
                        items: [
                          DropdownMenuItem(
                            value: null,
                            child: Text(
                              isCompact ? 'Category' : 'All Categories',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          ..._controller.availableCategories.map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c, overflow: TextOverflow.ellipsis),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          AudioController.instance.playSfx(SfxType.buttonTap);
                          _controller.setCategory(val);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Horizontal Category Filter Chips for immediate visual category access
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                children: [
                  _buildCategoryFilterChip(
                    label: 'All',
                    category: null,
                    isSelected: _controller.selectedCategory == null,
                  ),
                  ..._controller.availableCategories.map(
                    (cat) => _buildCategoryFilterChip(
                      label: cat,
                      category: cat,
                      isSelected: _controller.selectedCategory == cat,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),

            // Exploration affordance hint with zoom controls
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 4,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.primaryBlue.withValues(alpha: 0.28),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.pinch_outlined,
                      size: 15,
                      color: AppColors.darkBlue,
                    ),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'Pan & pinch to explore all 18 groups',
                        style: TextStyle(
                          color: AppColors.textNavy,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: 'Fit all 118 elements to screen',
                      child: Tooltip(
                        message: 'Fit all elements to screen',
                        child: InkWell(
                          onTap: _toggleZoom,
                          borderRadius: BorderRadius.circular(8),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 36),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceWhite,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.primaryBlue.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.fit_screen_rounded,
                                    size: 14,
                                    color: AppColors.darkBlue,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Fit All',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.darkBlue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Periodic Table Grid
            Expanded(
              child: InteractiveViewer(
                transformationController: _transformationController,
                constrained: false,
                boundaryMargin: const EdgeInsets.all(AppSpacing.xxl),
                minScale: 0.25,
                maxScale: 3.0,
                child: RepaintBoundary(
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    width: 18 * 78.0 + AppSpacing.md * 2, // 18 cols
                    height: 10 * 88.0 + AppSpacing.md * 2, // 10 rows
                    child: Stack(
                      children: _controller.elements.map((e) {
                        final pos = _getGridPosition(e.atomicNumber!);
                        return Positioned(
                          left: pos.dx * 78.0,
                          top: pos.dy * 88.0,
                          width: 74.0,
                          height: 84.0,
                          child: _ElementCell(
                            element: e,
                            onTap: () => _showElementDetails(e),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Offset _getGridPosition(int z) {
    if (z == 1) return const Offset(0, 0);
    if (z == 2) return const Offset(17, 0);
    if (z >= 3 && z <= 4) return Offset((z - 3).toDouble(), 1);
    if (z >= 5 && z <= 10) return Offset((z - 5 + 12).toDouble(), 1);
    if (z >= 11 && z <= 12) return Offset((z - 11).toDouble(), 2);
    if (z >= 13 && z <= 18) return Offset((z - 13 + 12).toDouble(), 2);
    if (z >= 19 && z <= 36) return Offset((z - 19).toDouble(), 3);
    if (z >= 37 && z <= 54) return Offset((z - 37).toDouble(), 4);
    if (z >= 55 && z <= 56) return Offset((z - 55).toDouble(), 5);
    if (z >= 57 && z <= 71) {
      return Offset((z - 57 + 2).toDouble(), 8); // Lanthanides
    }
    if (z >= 72 && z <= 86) return Offset((z - 72 + 3).toDouble(), 5);
    if (z >= 87 && z <= 88) return Offset((z - 87).toDouble(), 6);
    if (z >= 89 && z <= 103) {
      return Offset((z - 89 + 2).toDouble(), 9); // Actinides
    }
    if (z >= 104 && z <= 118) return Offset((z - 104 + 3).toDouble(), 6);
    return const Offset(0, 0);
  }

  Widget _buildCategoryFilterChip({
    required String label,
    required String? category,
    required bool isSelected,
  }) {
    final catColor = _getCategoryColor(category);

    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Semantics(
        button: true,
        selected: isSelected,
        label: '$label category filter',
        child: Tooltip(
          message: 'Filter by $label',
          child: InkWell(
            onTap: () {
              AudioController.instance.playSfx(SfxType.buttonTap);
              _controller.setCategory(category);
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.darkBlue
                    : AppColors.surfaceWhite.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected
                      ? AppColors.darkBlue
                      : AppColors.primaryBlue.withValues(alpha: 0.35),
                  width: isSelected ? 1.8 : 1.0,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [],
              ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSelected) ...[
                const Icon(
                  Icons.check_circle_rounded,
                  size: 13,
                  color: Colors.white,
                ),
                const SizedBox(width: 5),
              ] else if (category != null) ...[
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: catColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black38, width: 0.8),
                  ),
                ),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected
                      ? AppColors.surfaceWhite
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  ),
);
  }

  static Color _getCategoryColor(String? category) {
    switch (category) {
      case 'Nonmetal':
        return const Color(0xFFDCFCE7);
      case 'Noble Gas':
        return const Color(0xFFF3E8FF);
      case 'Alkali Metal':
        return const Color(0xFFFFEDD5);
      case 'Alkaline Earth Metal':
        return const Color(0xFFFEF9C3);
      case 'Metalloid':
        return const Color(0xFFCCFBF1);
      case 'Halogen':
        return const Color(0xFFCFFAFE);
      case 'Post-transition Metal':
        return const Color(0xFFE2E8F0);
      case 'Transition Metal':
        return const Color(0xFFE0F2FE);
      case 'Lanthanide':
        return const Color(0xFFFCE7F3);
      case 'Actinide':
        return const Color(0xFFEDE9FE);
      default:
        return const Color(0xFFF1F5F9);
    }
  }
}

class _ElementCell extends StatefulWidget {
  final ChemicalElement element;
  final VoidCallback onTap;

  const _ElementCell({required this.element, required this.onTap});

  @override
  State<_ElementCell> createState() => _ElementCellState();
}

class _ElementCellState extends State<_ElementCell> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label:
          '${widget.element.name ?? widget.element.symbol}, symbol ${widget.element.symbol}, atomic number ${widget.element.atomicNumber}, category ${widget.element.category ?? "unknown"}',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedScale(
          scale: _isPressed ? 0.9 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: _PeriodicTableScreenState._getCategoryColor(
                widget.element.category,
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFF0F172A).withValues(alpha: 0.55),
                width: 1.4,
              ),
              boxShadow: _isPressed
                  ? []
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 4,
                        offset: const Offset(1, 2),
                      ),
                    ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 3.5, vertical: 3.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.element.atomicNumber.toString(),
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                      height: 1.0,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.element.symbol,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0F172A),
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.element.name ?? '',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                          height: 1.05,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
