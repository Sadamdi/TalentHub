import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class SearchFilterBar extends StatelessWidget {
  final TextEditingController? searchController;
  final String? searchQuery;
  final Function(String)? onSearchChanged;
  final VoidCallback? onFilterPressed;

  const SearchFilterBar({
    super.key,
    this.searchController,
    this.searchQuery,
    this.onSearchChanged,
    this.onFilterPressed,
  });

  @override
  Widget build(BuildContext context) {
    final card = AppColors.getCardColor(context);
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                    color: AppColors.shadowMedium,
                    blurRadius: 24,
                    offset: Offset(0, 10)),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.search_rounded,
                    size: 22, color: AppColors.textLight),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) =>
                        onSearchChanged?.call(searchController?.text ?? ''),
                    style: TextStyle(
                        fontSize: 14,
                        color: AppColors.getTextPrimaryColor(context)),
                    decoration: const InputDecoration(
                      hintText: 'Cari posisi, perusahaan, skill…',
                      filled: false,
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                if (searchController != null)
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: searchController!,
                    builder: (_, v, __) => v.text.isEmpty
                        ? const SizedBox.shrink()
                        : GestureDetector(
                            onTap: () {
                              searchController!.clear();
                              onSearchChanged?.call('');
                            },
                            child: const Icon(Icons.close_rounded,
                                size: 18, color: AppColors.textLight),
                          ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Material(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onFilterPressed ??
                () => onSearchChanged?.call(searchController?.text ?? ''),
            child: const SizedBox(
              width: 52,
              height: 52,
              child: Icon(Icons.tune_rounded, color: Colors.white, size: 22),
            ),
          ),
        ),
      ],
    );
  }
}
