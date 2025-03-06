import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PaginatedListViewWidget extends StatefulWidget {
  final ScrollController scrollController;
  final Function(int? offset) onPaginate;
  final int? totalSize;
  final int? offset;
  final Widget productView;
  final bool enabledPagination;
  final bool reverse;
  const PaginatedListViewWidget({
    super.key,
    required this.scrollController,
    required this.onPaginate,
    required this.totalSize,
    required this.offset,
    required this.productView,
    this.enabledPagination = true,
    this.reverse = false,
  });

  @override
  State<PaginatedListViewWidget> createState() => _PaginatedListViewWidgetState();
}

class _PaginatedListViewWidgetState extends State<PaginatedListViewWidget> {
  int? _offset;
  late List<int?> _offsetList;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    _offset = 1;
    _offsetList = [1];

    widget.scrollController.addListener(() {
      if (_shouldPaginate()) {
        _paginate();
      }
    });
  }

  bool _shouldPaginate() {
    if (!widget.enabledPagination || _isLoading || widget.totalSize == null) return false;

    double maxScroll = widget.scrollController.position.maxScrollExtent;
    double currentScroll = widget.scrollController.position.pixels;

    return currentScroll >= maxScroll - 50; // Kullanıcı en sona yaklaştığında yükleme başlasın
  }

  void _paginate() async {
    if (_isLoading) return; // Eğer zaten yükleme yapılıyorsa tekrar çağırma

    int pageSize = (widget.totalSize! / 10).ceil();
    if (_offset! < pageSize && !_offsetList.contains(_offset! + 1)) {
      setState(() {
        _isLoading = true;
      });

      // Belirli bir süre gecikmeli yükleme
      await Future.delayed(Duration(milliseconds: 700));

      _offset = _offset! + 1;
      _offsetList.add(_offset);

      await widget.onPaginate(_offset);

      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.offset != null) {
      _offset = widget.offset;
      _offsetList = [];
      for (int index = 1; index <= widget.offset!; index++) {
        _offsetList.add(index);
      }
    }

    return SingleChildScrollView(
      child: Column(children: [
        widget.reverse ? const SizedBox() : widget.productView,
        (ResponsiveHelper.isDesktop(context) && (widget.totalSize == null || _offset! >= (widget.totalSize! / 10).ceil() || _offsetList.contains(_offset! + 1)))
            ? const SizedBox()
            : Center(
                child: Padding(
                padding: (_isLoading || ResponsiveHelper.isDesktop(context)) ? const EdgeInsets.all(Dimensions.paddingSizeSmall) : EdgeInsets.zero,
                child: _isLoading
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 20.0, top: 20),
                        child: const CircularProgressIndicator(
                          backgroundColor: Colors.grey,
                        ),
                      )
                    : (ResponsiveHelper.isDesktop(context) && widget.totalSize != null)
                        ? InkWell(
                            onTap: _paginate,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall, horizontal: Dimensions.paddingSizeLarge),
                              margin: ResponsiveHelper.isDesktop(context) ? const EdgeInsets.only(top: Dimensions.paddingSizeSmall) : null,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                color: Theme.of(context).primaryColor,
                              ),
                              child: Text('view_more'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge, color: Colors.white)),
                            ),
                          )
                        : const SizedBox(
                            height: 40,
                          ),
              )),
        widget.reverse ? widget.productView : const SizedBox(),
      ]),
    );
  }
}
