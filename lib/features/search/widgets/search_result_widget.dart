import 'package:stackfood_multivendor/features/search/controllers/search_controller.dart' as search;
import 'package:stackfood_multivendor/features/search/widgets/item_view_widget.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SearchResultWidget extends StatefulWidget {
  final String searchText;
  const SearchResultWidget({super.key, required this.searchText});

  @override
  SearchResultWidgetState createState() => SearchResultWidgetState();
}

class SearchResultWidgetState extends State<SearchResultWidget> with TickerProviderStateMixin {
  TabController? _tabController;

  ScrollController scrollController = ScrollController();
  bool isNull = true;
  bool isNull2 = true;
  int length1 = 0;
  int length2 = 0;

  bool isres = true;

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 150), () async {
      await abcd();
      setState(() {});
    });

    search.SearchController searchController = Get.find<search.SearchController>();

    _tabController = TabController(length: 2, initialIndex: 0, vsync: this);

    scrollController.addListener(() {
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent && searchController.totalSize != null && searchController.pageOffset != null) {
        int totalPage = (searchController.totalSize! / 10).ceil();
        if (searchController.pageOffset! < totalPage) {
          searchController.searchData1(searchController.searchText, searchController.pageOffset! + 1);
          searchController.pageOffset = searchController.pageOffset! + 1;
        }
      }
    });
  }

  int alwaysrest = 0;
  int alwaysprodt = 0;
  bool show = false;
  Future<void> abcd() async {
    try {
      setState(() {
        shows = true;
      });
      print("objectssss naber 252");
      Get.find<search.SearchController>().setRestaurant2(true);
      print("objectssss naber 254132r");
      await Get.find<search.SearchController>().searchData12(widget.searchText, 1);

      print("objectssss naber 25afsda");
      var a = Get.find<search.SearchController>().searchRestList2!.length;

      setState(() {
        shows = false;
        alwaysrest = a;
      });

     
      print("objectssss naber $a");
    } catch (e) {
      print("objectsss $e");
    }
  }

  bool initialized = false;
  bool shows = false;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      //  deletese(context),

      GetBuilder<search.SearchController>(builder: (searchController) {
        if (searchController.isRestaurant == false) {
          print("objectssss naber 22 ");
          isNull = searchController.searchProductList == null;
          if (!isNull) {
            length1 = searchController.totalSize!;
          }
        }
        if (searchController.isRestaurant2) {
          isNull2 = searchController.searchRestList2 == null;
          if (!isNull2) {
            length2 = searchController.totalSize2!;
          }
        }

        return Center(
            child: Container(
          width: Dimensions.webMaxWidth,
          color: Theme.of(context).cardColor,
          child: Align(
            alignment: ResponsiveHelper.isDesktop(context) ? Alignment.centerLeft : Alignment.center,
            child: Container(
              width: ResponsiveHelper.isDesktop(context) ? 250 : Dimensions.webMaxWidth,
              color: ResponsiveHelper.isDesktop(context) ? Colors.transparent : Theme.of(context).cardColor,
              child: TabBar(
                controller: _tabController,
                indicatorColor: Theme.of(context).primaryColor,
                indicatorWeight: 3,
                labelColor: Theme.of(context).primaryColor,
                unselectedLabelColor: Theme.of(context).disabledColor,
                unselectedLabelStyle: robotoRegular.copyWith(color: Theme.of(context).disabledColor, fontSize: Dimensions.fontSizeSmall),
                labelStyle: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).primaryColor),
           
                tabs: [
                  Tab(text: "${'food'.tr} (${isNull ? "..." : length1})"),
                  Tab(text: "${'restaurants'.tr}${isNull2 ? " (...)" : " (${length2})"}"),
                ],
              ),
            ),
          ),
        ));
      }),

      Expanded(
        child: TabBarView(
          controller: _tabController,
          physics: NeverScrollableScrollPhysics(),
          children: [
            ItemViewWidget(isRestaurant: false, scrollController: scrollController),
            ItemViewWidget(isRestaurant: true, scrollController: scrollController),
          ],
        ),
      ),

      // Expanded(child: NotificationListener(
      //   onNotification: (dynamic scrollNotification) {
      //     if (scrollNotification is ScrollEndNotification) {
      //       Get.find<search.SearchController>().setRestaurant(_tabController!.index == 1);
      //       Get.find<search.SearchController>().searchData1(widget.searchText, 1);
      //     }
      //     return false;
      //   },
      //   child: TabBarView(
      //     controller: _tabController,
      //     children: [
      //       ItemViewWidget(isRestaurant: false, scrollController: scrollController),
      //       ItemViewWidget(isRestaurant: true, scrollController: scrollController),
      //     ],
      //   ),
      // )),
    ]);
  }
}
