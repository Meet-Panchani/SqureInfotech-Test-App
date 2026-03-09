import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:squreinfotech_test/core/utils/AppColors.dart';
import 'package:squreinfotech_test/core/utils/AppStrings.dart';
import 'package:squreinfotech_test/provider/DashBoardProvider.dart';
import 'package:squreinfotech_test/screen/DashBoard/widgets/CharacterCard.dart';

class Dashboardscreen extends StatefulWidget {
  const Dashboardscreen({super.key});

  @override
  State<Dashboardscreen> createState() => _DashboardscreenState();
}

class _DashboardscreenState extends State<Dashboardscreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashBoardProvider>().getPeople();
    });
  }

  void _onScroll() {
    final provider = context.read<DashBoardProvider>();
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      if (!provider.isPaginating && !provider.isInitialLoading && provider.hasMore) {
        provider.getPeople(loadMore: true);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.bgPage,
      appBar: AppBar(
        title: const Text(AppStrings.appBarHome),
      ),
      body: Consumer<DashBoardProvider>(
        builder: (context, provider, _) {
          return _buildBody(provider);
        },
      ),
    );
  }

  Widget _buildBody(DashBoardProvider provider) {
    if (provider.isInitialLoading) {
      return _buildLoadingState();
    }

    if (provider.hasError && provider.peopleList.isEmpty) {
      return _buildErrorState(provider);
    }

    if (provider.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(top: 12, bottom: 24),
      itemCount: provider.peopleList.length + 1,
      itemBuilder: (context, index) {
        if (index == provider.peopleList.length) {
          if (provider.isPaginating) return _buildPaginationLoader();
          if (!provider.hasMore) return _buildEndOfList(provider);
          return const SizedBox.shrink();
        }
        return CharacterCard(
          character: provider.peopleList[index],
          index: index,
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppColor.primaryColor,
            ),
          ),
          SizedBox(height: 18),
          Text(
            AppStrings.loadingCharacters,
            style: TextStyle(
              color: AppColor.textSecondary,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(DashBoardProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColor.errorColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 36,
                color: AppColor.errorColor,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              AppStrings.connectionFailed,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColor.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColor.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: provider.retry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text(AppStrings.tryAgain),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded,
              size: 48, color: AppColor.textSecondary),
          SizedBox(height: 16),
          Text(
            AppStrings.noCharactersFound,
            style: TextStyle(color: AppColor.textSecondary, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationLoader() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Column(
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColor.primaryColor,
              ),
            ),
            SizedBox(height: 8),
            Text(
              AppStrings.loadingMore,
              style: TextStyle(color: AppColor.textSecondary, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEndOfList(DashBoardProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      child: Column(
        children: [
          const Divider(color: AppColor.dividerColor),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_outline,
                  size: 16, color: AppColor.successColor),
              const SizedBox(width: 8),
              Text(
                'All ${provider.totalCount} ${AppStrings.allCharactersLoaded}',
                style: const TextStyle(
                  color: AppColor.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}