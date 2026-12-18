import 'dart:async';

import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bamboo_art.dart';
import '../widgets/common.dart';
import '../widgets/loop_icon.dart';
import 'sheets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({this.initialQuery = '', super.key});

  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _query;
  final _focus = FocusNode();
  Timer? _focusTimer;

  @override
  void initState() {
    super.initState();
    _query = TextEditingController(text: widget.initialQuery);
    _focusTimer = Timer(const Duration(milliseconds: 400), () {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusTimer?.cancel();
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final term = _query.text.trim().toLowerCase();
    final posts = term.isEmpty
        ? state.posts
        : state.posts.where((post) {
            final haystack = '${post.user}${post.caption}${post.tags}${post.loc}'.toLowerCase();
            return haystack.contains(term);
          }).toList();
    final products = term.isEmpty
        ? const <Product>[]
        : state.products.where((product) {
            final haystack = '${product.name}${product.category}${product.seller}'.toLowerCase();
            return haystack.contains(term);
          }).toList();

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: colors.card,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: colors.shadow,
                      ),
                      child: Row(
                        children: [
                          LoopIcon('search', size: 20, color: colors.muted),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _query,
                              focusNode: _focus,
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                hintText: 'Search bamboo, posts, sellers',
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                contentPadding: EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Pressable(
                    onTap: () => Navigator.pop(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Text('Cancel', style: BambooType.body(15, colors.green, weight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  if (term.isEmpty) ...[
                    Text('Try searching', style: BambooType.body(16, colors.ink, weight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final suggestion in searchSuggestions)
                          AppChip(
                            label: suggestion,
                            onTap: () {
                              _query.text = suggestion;
                              setState(() {});
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('Trending posts', style: BambooType.body(16, colors.ink, weight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    _PostGrid(posts: posts),
                  ] else if (products.isEmpty && posts.isEmpty)
                    EmptyState(
                      icon: 'search',
                      title: 'Nothing found',
                      message: 'No products or posts match "$term". Try another word.',
                      action: 'Clear search',
                      onAction: () => setState(_query.clear),
                    )
                  else ...[
                    if (products.isNotEmpty) ...[
                      Text(
                        'Products (${products.length})',
                        style: BambooType.body(16, colors.ink, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      for (final product in products) _ProductRow(product: product),
                    ],
                    if (posts.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('Posts (${posts.length})', style: BambooType.body(16, colors.ink, weight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      _PostGrid(posts: posts),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostGrid extends StatelessWidget {
  const _PostGrid({required this.posts});

  final List<Post> posts;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: posts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemBuilder: (context, index) {
        final post = posts[index];
        return Pressable(
          onTap: () => openPostPreview(context, post),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ArtOrPhoto(seed: post.artIndex, photo: post.photo),
                Positioned(
                  left: 5,
                  bottom: 4,
                  child: Row(
                    children: [
                      const LoopIcon('heart', size: 13, color: Colors.white, filled: true),
                      const SizedBox(width: 3),
                      Text('${post.likes}', style: BambooType.body(12, Colors.white, weight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 58,
              height: 58,
              child: ArtOrPhoto(seed: product.artIndex, photo: product.photo, asset: product.asset),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: BambooType.body(14, colors.ink, weight: FontWeight.w700)),
                Text('${product.category}, by ${product.seller}', style: BambooType.body(13, colors.muted)),
                Text(inr(product.price), style: BambooType.body(14, colors.ink, weight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
