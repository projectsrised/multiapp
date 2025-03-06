import 'package:stackfood_multivendor/common/models/product_model.dart';
import 'package:stackfood_multivendor/common/models/restaurant_model.dart';
import 'package:stackfood_multivendor/common/widgets/no_data_screen_widget.dart';
import 'package:stackfood_multivendor/common/widgets/product_shimmer_widget.dart';
import 'package:stackfood_multivendor/common/widgets/product_widget.dart';
import 'package:stackfood_multivendor/features/category/domain/models/category_model.dart';
import 'package:stackfood_multivendor/features/home/widgets/theme1/restaurant_widget.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/common/widgets/web_restaurant_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../features/restaurant/controllers/restaurant_controller.dart';

class ProductViewWidget extends StatelessWidget {
  final List<Product?>? products;
  final List<Restaurant?>? restaurants;

  final bool isRestaurant;
  final List<CategoryModel>? catlist;
  final Function(int)? scrol;
  final RestaurantController? restController;
  final EdgeInsetsGeometry padding;
  final bool isScrollable;
  final int shimmerLength;
  final String? noDataText;
  final bool isCampaign;
  final bool inRestaurantPage;
  final bool showTheme1Restaurant;
  final bool? isWebRestaurant;
  final bool? fromFavorite;
  final bool? fromSearch;
  const ProductViewWidget(
      {super.key,
      this.restController,
      this.scrol,
      required this.restaurants,
      required this.products,
      required this.isRestaurant,
      this.isScrollable = false,
      this.shimmerLength = 20,
      this.padding = const EdgeInsets.all(Dimensions.paddingSizeSmall),
      this.noDataText,
      this.isCampaign = false,
      this.catlist,
      this.inRestaurantPage = false,
      this.showTheme1Restaurant = false,
      this.isWebRestaurant = false,
      this.fromFavorite = false,
      this.fromSearch = false});

  @override
  Widget build(BuildContext context) {
    bool height = false;
    int indexzz = 0;
    bool isNull = true;
    List<bool> boolList = List.generate(10, (index) => false);
    int length = 0;
    if (isRestaurant) {
      isNull = restaurants == null;
      if (!isNull) {
        length = restaurants!.length;
      }
    } else {
      isNull = products == null;
      if (!isNull) {
        length = products!.length;
      }
    }

    return GetBuilder<RestaurantController>(builder: (restController) {
      return Column(children: [
        !isNull
            ? length > 0
                ? GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisSpacing: Dimensions.paddingSizeLarge,
                      mainAxisSpacing: ResponsiveHelper.isDesktop(context) && !isWebRestaurant!
                          ? Dimensions.paddingSizeLarge
                          : isWebRestaurant!
                              ? Dimensions.paddingSizeLarge
                              : 0.01,
                      //childAspectRatio: ResponsiveHelper.isDesktop(context) && !isWebRestaurant! ? 3 : isWebRestaurant! ? 1.5 : showTheme1Restaurant ? 1.9 : 3.3,
                      mainAxisExtent: ResponsiveHelper.isDesktop(context) && !isWebRestaurant!
                          ? 142
                          : isWebRestaurant!
                              ? 280
                              : showTheme1Restaurant
                                  ? 200
                                  : boolList[indexzz]
                                      ? 300
                                      : catlist != null
                                          ? 160
                                          : 150,

                      crossAxisCount: ResponsiveHelper.isMobile(context) && !isWebRestaurant!
                          ? 1
                          : isWebRestaurant!
                              ? 4
                              : 3,
                    ),
                    physics: isScrollable ? const BouncingScrollPhysics() : const NeverScrollableScrollPhysics(),
                    shrinkWrap: isScrollable ? false : true,
                    itemCount: length,
                    padding: padding,
                    itemBuilder: (context, index) {
                      if (catlist != null) {
                        Map<int, int> categoryOrderMap = {for (var cat in catlist!) cat.id!: cat.orders ?? 9999};

                        // Ürünleri sıralama bilgisine göre sırala
                        products!.sort((a, b) {
                          int orderA = categoryOrderMap[a!.categoryId] ?? 9999; // Varsayılan büyük değer
                          int orderB = categoryOrderMap[b!.categoryId] ?? 9999;
                          return orderA.compareTo(orderB);
                        });
                      }

                      bool a = false;
                      String b = "";

                      if (catlist != null) {
                        print("selam aleyküm ${products![index]!.categoryId}");

                        a = index == 0 || products!.sublist(0, index).every((p) => p!.categoryId != products![index]!.categoryId);

                        List c = catlist!.where((e) => e.id.toString() == products![index]!.categoryId!.toString()).toList();

                        b = c[0].name.toString();

                        // Önce kategori sıralamalarını içeren bir map oluştur
                      }
                      return showTheme1Restaurant
                          ? RestaurantWidget(restaurant: restaurants![index], index: index, inStore: inRestaurantPage)
                          : isWebRestaurant!
                              ? WebRestaurantWidget(restaurant: restaurants![index])
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    catlist != null && a
                                        ? Padding(
                                            padding: const EdgeInsets.only(bottom: 7.0, top: 2, left: 5),
                                            child: Text(
                                              b,
                                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                            ),
                                          )
                                        : SizedBox(),
                                    OnlyFunctionWidget(
                                      index: index,
                                      onUpdate: () {
                                        if (catlist != null && a) {
                                          int where = catlist!.indexWhere((test) => test.id! == products![index]!.categoryId);
                                          if (restController.typetap == 0) {
                                            Future.delayed(Duration(seconds: 2), () {
                                              restController.settaps(1);
                                            });
                                          } else {
                                            restController.setCategoryIndexn(
                                              where,
                                            );
                                          }

                                          scrol!(where);
                                        }
                                      },
                                    ),
                                    Expanded(
                                      child: SizedBox(
                                        child: ProductWidget(
                                          category: b,
                                          isRestaurant: isRestaurant,
                                          product: isRestaurant ? null : products![index],
                                          restaurant: isRestaurant ? restaurants![index] : null,
                                          index: index,
                                          length: length,
                                          isCampaign: isCampaign,
                                          inRestaurant: inRestaurantPage,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                    },
                  )
                : NoDataScreen(
                    isEmptyRestaurant: isRestaurant ? true : false,
                    isEmptyWishlist: fromFavorite! ? true : false,
                    isEmptySearchFood: fromSearch! ? true : false,
                    title: noDataText ?? (isRestaurant ? 'there_is_no_restaurant'.tr : 'there_is_no_food'.tr),
                  )
            : GridView.builder(
                key: UniqueKey(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisSpacing: Dimensions.paddingSizeLarge,
                  mainAxisSpacing: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeLarge : 0.01,
                  //childAspectRatio: ResponsiveHelper.isDesktop(context) && !isWebRestaurant! ? 3 : isWebRestaurant! ? 1.5 : showTheme1Restaurant ? 1.9 : 3.3,
                  mainAxisExtent: ResponsiveHelper.isDesktop(context) && !isWebRestaurant!
                      ? 142
                      : isWebRestaurant!
                          ? 280
                          : showTheme1Restaurant
                              ? 200
                              : 150,
                  crossAxisCount: ResponsiveHelper.isMobile(context) && !isWebRestaurant!
                      ? 1
                      : isWebRestaurant!
                          ? 4
                          : 3,
                ),
                physics: isScrollable ? const BouncingScrollPhysics() : const NeverScrollableScrollPhysics(),
                shrinkWrap: isScrollable ? false : true,
                itemCount: shimmerLength,
                padding: padding,
                itemBuilder: (context, index) {
                  return showTheme1Restaurant
                      ? RestaurantShimmer(isEnable: isNull)
                      : isWebRestaurant!
                          ? const WebRestaurantShimmer()
                          : ProductShimmer(isEnabled: isNull, isRestaurant: isRestaurant, hasDivider: index != shimmerLength - 1);
                },
              ),
      ]);
    });
  }
}

class OnlyFunctionWidget extends StatefulWidget {
  final VoidCallback onUpdate;
  final int index;

  const OnlyFunctionWidget({super.key, required this.onUpdate, required this.index});

  @override
  _OnlyFunctionWidgetState createState() => _OnlyFunctionWidgetState();
}

class _OnlyFunctionWidgetState extends State<OnlyFunctionWidget> {
  bool hasExecuted = false;

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key(widget.index.toString()),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.1 && !hasExecuted) {
          if (mounted) {
            setState(() {
              hasExecuted = true;
              widget.onUpdate();
            });
          }
        } else if (info.visibleFraction == 0) {
          if (mounted) {
            setState(() {
              hasExecuted = false;
            });
          }
        }
      },
      child: Container(
        height: 1,
        color: Colors.transparent,
        alignment: Alignment.center,
        child: SizedBox(),
      ),
    );
  }
}
