import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../core/app_theme.dart';
import '../l10n/l10n.dart';
import '../widgets/product_name_text.dart';
import '../widgets/main_scaffold.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _api = ApiService();
  final PageController _pageController = PageController();
  final NumberFormat _pointsFormat = NumberFormat('#,##0.00');

  List<_BannerSlide> _slides = const [];
  List<Product> _featured = const [];
  int _slideIndex = 0;
  Timer? _autoPlay;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _startAutoPlay();
    _loadBanners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AuthProvider>().refreshUser();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _slides = _buildSlides();
  }

  @override
  void dispose() {
    _autoPlay?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  List<_BannerSlide> _buildSlides() {
    if (_featured.isEmpty) return _defaultSlides();
    return [
      ..._defaultSlides().take(1),
      ..._featured.map(
        (p) => _BannerSlide(
          title: p.name,
          hindi: p.nameHi,
          subtitle: (p.brand ?? '').trim().isEmpty
              ? context.l10n.featuredCaps
              : p.brand!.trim().toUpperCase(),
          imageUrl: p.imageUrl,
          route: '/products/${p.slug}',
        ),
      ),
    ];
  }

  List<_BannerSlide> _defaultSlides() {
    return [
      _BannerSlide(
        title: context.l10n.earnExclusiveRewards,
        subtitle: context.l10n.loyaltyProgram,
      ),
      _BannerSlide(
        title: context.l10n.shopFromTrustedSellers,
        subtitle: context.l10n.eShopCaps,
        route: '/eshop',
      ),
      _BannerSlide(
        title: context.l10n.redeemPointsWithShops,
        subtitle: context.l10n.rewardsCaps,
      ),
    ];
  }

  Future<void> _loadBanners() async {
    try {
      final data = await _api.getHome();
      final featured =
          (data['featured_products'] as List<dynamic>?)
              ?.map((e) => Product.fromJson(e as Map<String, dynamic>))
              .where((p) => p.imageUrl != null)
              .take(4)
              .toList() ??
          [];
      if (!mounted) return;
      if (featured.isEmpty) {
        setState(() => _loading = false);
        return;
      }
      setState(() {
        _featured = featured;
        _slides = _buildSlides();
        _loading = false;
        _slideIndex = 0;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  void _startAutoPlay() {
    _autoPlay?.cancel();
    _autoPlay = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_pageController.hasClients || _slides.isEmpty) return;
      final next = (_slideIndex + 1) % _slides.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    });
  }

  void _goSlide(int delta) {
    if (_slides.isEmpty || !_pageController.hasClients) return;
    final next = (_slideIndex + delta + _slides.length) % _slides.length;
    _pageController.animateToPage(
      next,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final name = (user?.name ?? '').trim().isEmpty
        ? context.l10n.guest
        : user!.name.trim();
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final points = user?.rewardPoints ?? 0;
    final isPartner = user?.isPartner ?? false;
    final canCreateOrder = user?.permissions?.contains('create_order') ?? false;
    final canManageShops =
        user?.permissions?.contains('view_any_shop') == true ||
        user?.permissions?.contains('create_shop') == true;
    final canManageProducts =
        user?.permissions?.contains('view_any_product') == true;

    return MainScaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                children: [
                  _RewardCard(
                    name: name,
                    initial: initial,
                    rewardPoints: _pointsFormat.format(points.toDouble()),
                  ),
                  const SizedBox(height: 16),
                  _PromoCarousel(
                    controller: _pageController,
                    slides: _slides,
                    loading: _loading,
                    onPageChanged: (i) => setState(() => _slideIndex = i),
                    onPrev: () => _goSlide(-1),
                    onNext: () => _goSlide(1),
                  ),
                  const SizedBox(height: 10),
                  _PageDots(count: _slides.length, index: _slideIndex),
                  const SizedBox(height: 20),
                  _ActionGrid(
                    isPartner: isPartner,
                    canCreateOrder: canCreateOrder,
                    canManageShops: canManageShops,
                    canManageProducts: canManageProducts,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RewardCard extends StatelessWidget {
  const _RewardCard({
    required this.name,
    required this.initial,
    required this.rewardPoints,
  });

  final String name;
  final String initial;
  final String rewardPoints;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white.withValues(alpha: 0.14),
            child: Text(
              initial,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.welcomeComma,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 12,
                  ),
                ),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                context.l10n.rewardPoints,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 11,
                ),
              ),
              Text(
                rewardPoints,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PromoCarousel extends StatelessWidget {
  const _PromoCarousel({
    required this.controller,
    required this.slides,
    required this.loading,
    required this.onPageChanged,
    required this.onPrev,
    required this.onNext,
  });

  final PageController controller;
  final List<_BannerSlide> slides;
  final bool loading;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 148,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PageView.builder(
            controller: controller,
            itemCount: slides.length,
            onPageChanged: onPageChanged,
            itemBuilder: (context, i) {
              final slide = slides[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: _BannerCard(slide: slide),
              );
            },
          ),
          if (loading)
            const IgnorePointer(
              child: Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 4,
            child: _ChevronButton(icon: Icons.chevron_left, onTap: onPrev),
          ),
          Positioned(
            right: 4,
            child: _ChevronButton(icon: Icons.chevron_right, onTap: onNext),
          ),
        ],
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.slide});

  final _BannerSlide slide;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: slide.route == null ? null : () => context.push(slide.route!),
        borderRadius: BorderRadius.circular(16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: AppColors.primary),
              if (slide.imageUrl != null)
                CachedNetworkImage(
                  imageUrl: slide.imageUrl!,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => const SizedBox.shrink(),
                ),
              ColoredBox(
                color: AppColors.navy.withValues(
                  alpha: slide.imageUrl == null ? 0 : 0.55,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(36, 16, 36, 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      slide.subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 11,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (slide.route?.startsWith('/products/') ?? false)
                      ProductNameText(
                        slide.title,
                        hindi: slide.hindi,
                        englishUpperCase: true,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        hindiMaxLines: 1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          height: 1.25,
                        ),
                        hindiStyle: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          height: 1.25,
                        ),
                      )
                    else
                      Text(
                        slide.title.toUpperCase(),
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          height: 1.25,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChevronButton extends StatelessWidget {
  const _ChevronButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.18),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          height: 7,
          width: active ? 18 : 7,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.border,
            borderRadius: BorderRadius.circular(8),
          ),
        );
      }),
    );
  }
}

class _ActionGrid extends StatelessWidget {
  const _ActionGrid({
    required this.isPartner,
    required this.canCreateOrder,
    required this.canManageShops,
    required this.canManageProducts,
  });

  final bool isPartner;
  final bool canCreateOrder;
  final bool canManageShops;
  final bool canManageProducts;

  @override
  Widget build(BuildContext context) {
    final items = <_HomeAction>[
      if (canManageProducts)
        _HomeAction(
          label: context.l10n.productsSearchCaps,
          icon: Icons.search,
          route: '/owner/products/search',
        ),
      if (!canManageShops)
        _HomeAction(
          label: context.l10n.myPurchaseCaps,
          icon: Icons.shopping_cart_outlined,
          route: '/orders',
        ),
      if (canCreateOrder || isPartner)
        _HomeAction(
          label: context.l10n.createOrderCaps,
          icon: Icons.add_shopping_cart_outlined,
          route: canCreateOrder
              ? '/owner/orders/create'
              : '/partner/orders/create',
        ),
      if (isPartner)
        _HomeAction(
          label: context.l10n.redeemPointsCaps,
          icon: Icons.workspace_premium_outlined,
          route: '/partner/rewards',
        ),
      _HomeAction(
        label: context.l10n.meetingsCaps,
        icon: Icons.event_outlined,
        route: canCreateOrder
            ? '/owner/meetings'
            : isPartner
            ? '/partner/meetings'
            : null,
      ),
      _HomeAction(
        label: context.l10n.contactUsCaps,
        icon: Icons.phone_outlined,
      ),
      _HomeAction(label: context.l10n.galleryCaps, icon: Icons.badge_outlined),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        mainAxisExtent: 92,
      ),
      itemBuilder: (context, index) => _ActionButton(action: items[index]),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.action});

  final _HomeAction action;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: action.route == null ? null : () => context.push(action.route!),
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(action.icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            action.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerSlide {
  const _BannerSlide({
    required this.title,
    required this.subtitle,
    this.hindi,
    this.imageUrl,
    this.route,
  });

  final String title;
  final String? hindi;
  final String subtitle;
  final String? imageUrl;
  final String? route;
}

class _HomeAction {
  const _HomeAction({required this.label, required this.icon, this.route});

  final String label;
  final IconData icon;
  final String? route;
}
