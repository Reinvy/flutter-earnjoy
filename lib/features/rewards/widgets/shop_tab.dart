import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:earnjoy/core/theme.dart';
import 'package:earnjoy/core/widgets/app_empty_state.dart';
import 'package:earnjoy/core/widgets/app_snackbar.dart';
import 'package:earnjoy/core/widgets/slide_fade_in.dart';
import 'package:earnjoy/features/rewards/providers/reward_provider.dart';
import 'package:earnjoy/features/rewards/widgets/reward_category_filter.dart';
import 'package:earnjoy/features/rewards/widgets/template_card.dart';

class ShopTab extends StatelessWidget {
  const ShopTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RewardProvider>();
    final templates = provider.filteredTemplates;
    final addedNames = provider.addedTemplateNames;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            0,
            AppSpacing.screenH,
            AppSpacing.sm,
          ),
          child: Text(
            'Template reward siap pakai — pilih dan langsung masukkan ke Wishlist.',
            style: AppText.caption,
          ),
        ),
        RewardCategoryFilter(
          selectedCategory: provider.shopCategoryFilter,
          onSelect: provider.setShopCategoryFilter,
        ),
        const SizedBox(height: AppSpacing.smd),
        Expanded(
          child: templates.isEmpty
              ? const AppEmptyState(
                  emoji: '🛍️',
                  title: 'Katalog Kosong',
                  subtitle: 'Tidak ada template reward pada kategori ini.',
                )
              : GridView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenH,
                    0,
                    AppSpacing.screenH,
                    AppSpacing.lg,
                  ),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount:
                        MediaQuery.of(context).size.width >= 600 ? 3 : 2,
                    crossAxisSpacing: AppSpacing.sm,
                    mainAxisSpacing: AppSpacing.sm,
                    mainAxisExtent: 256,
                  ),
                  itemCount: templates.length,
                  itemBuilder: (context, index) {
                    final t = templates[index];
                    final isAdded = addedNames.contains(t.name.toLowerCase());
                    return SlideFadeIn(
                      index: index,
                      child: TemplateCard(
                        template: t,
                        isAdded: isAdded,
                        onAdd: () {
                          provider.addFromTemplate(t);
                          AppSnackBar.show(
                            context,
                            '"${t.name}" ditambahkan ke Wishlist!',
                            type: AppSnackBarType.success,
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
