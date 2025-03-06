import 'dart:collection';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:stackfood_multivendor/common/widgets/custom_asset_image_widget.dart';
import 'package:stackfood_multivendor/common/widgets/custom_text_field_widget.dart';
import 'package:stackfood_multivendor/common/widgets/validate_check.dart';
import 'package:stackfood_multivendor/features/auth/widgets/zone_selection_widget.dart';

import 'package:stackfood_multivendor/features/location/widgets/permission_dialog.dart';

import 'package:stackfood_multivendor/features/auth/controllers/restaurant_registration_controller.dart';
import 'package:stackfood_multivendor/features/auth/domain/models/zone_model.dart';
import 'package:stackfood_multivendor/features/location/widgets/location_search_dialog.dart';
import 'package:stackfood_multivendor/features/splash/controllers/theme_controller.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/images.dart';
import 'package:stackfood_multivendor/util/styles.dart';

import 'package:stackfood_multivendor/common/widgets/custom_button_widget.dart';
import 'package:stackfood_multivendor/common/widgets/custom_dropdown_widget.dart';
import 'package:stackfood_multivendor/common/widgets/custom_snackbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../location/controllers/location_controller.dart';

class SelectLocationViewWidget extends StatefulWidget {
  final bool fromView;
  final GoogleMapController? mapController;
  final bool zoneCuisinesView;
  final TextEditingController? addressController;
  final FocusNode? addressFocus;
  final bool inDialog;
  const SelectLocationViewWidget({super.key, required this.fromView, this.mapController, this.zoneCuisinesView = false, this.addressController, this.addressFocus, this.inDialog = false});

  @override
  State<SelectLocationViewWidget> createState() => _SelectLocationViewWidgetState();
}

class _SelectLocationViewWidgetState extends State<SelectLocationViewWidget> {
  late CameraPosition _cameraPosition;
  Set<Polygon> _polygone = {};
  GoogleMapController? _mapController;
  Position? _currentPosition;
  bool loading = false;
  bool show = true;

 String selectArea = "";
 late BitmapDescriptor customMarker;

  List<LatLng> polygonPoints = [];
  Set<Polygon> polygons = {};
  bool isAreaConfirmed = false;

  void _onMapTap(LatLng position) {
    if (!isAreaConfirmed) {
      setState(() {
        polygonPoints.add(position);
        _updatePolygon();
      });
    }
  }

  void _updatePolygon() {
    if (polygonPoints.length > 2) {
      setState(() {
        polygons.clear();
        polygons.add(
          Polygon(
            polygonId: PolygonId("selectedArea"),
            points: polygonPoints,
            strokeWidth: 2,
            strokeColor: Color(0xFFC11515),
            fillColor: Color(0xFFC11515).withOpacity(0.2), // Dolgu rengi ekledik
            geodesic: true,
          ),
        );
print("merhabalar ${polygonPoints  } ");
  String result = polygonPoints.map((c) => '(${c.latitude}, ${c.longitude})').join(',');
selectArea=result;
      });

      Get.find<LocationController>().setselectarea(selectArea);
    }
  }

  void _confirmArea() {
    if (polygonPoints.length > 2) {
      setState(() {
        isAreaConfirmed = true;
        _updatePolygon();
      });
      
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Alan oluşturmak için en az 3 nokta seçmelisiniz.")),
      );
    }
  }

  void _clearSelection() {
    setState(() {
      selectArea="";
      polygonPoints.clear();
      polygons.clear();
      isAreaConfirmed = false;
    });
     Get.find<LocationController>().setselectarea(selectArea);
  }


  List<DropdownItem<int>> _generateDropDownZoneList(List<ZoneModel>? zoneList, List<int>? zoneIds) {
    List<DropdownItem<int>> dropDownZoneList = [];
    if (zoneList != null && zoneIds != null) {
      for (int index = 0; index < zoneList.length; index++) {
        dropDownZoneList.add(DropdownItem<int>(
            value: index,
            child: SizedBox(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text('${zoneList[index].name}'.tr),
              ),
            )));
      }
    }
    return dropDownZoneList;
  }

  Future<void> requestLocationPermission() async {
    // Konum izni durumunu kontrol et
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.deniedForever) {
        // Kullanıcı izni kalıcı olarak reddetti

        openAppSettings(); // Ayarlar sayfasını açabiliriz
      }
    }

    if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
  
      getCurrentLocation();
    }
  }

  Future<void> getCurrentLocation() async {


    setState(() {
      loading = false;
    });
    Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high).catchError((e) {
      setState(() {
        loading = true;
      });
    });

    setState(() {
      loading = true;
      _currentPosition = position;

      show = false;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestLocationPermission();
    // Resmi yükle
    BitmapDescriptor.fromAssetImage(
      ImageConfiguration(size: Size(24, 24)), GetPlatform.isIOS? 'assets/image/circleios.png':'assets/image/circle.png'
    ).then((onValue) {
      customMarker = onValue;
    });

  }

  @override
  Widget build(BuildContext context) {
    bool isDesktop = ResponsiveHelper.isDesktop(context);
    return GetBuilder<RestaurantRegistrationController>(builder: (restaurantRegController) {
      List<DropdownItem<int>> zoneList = _generateDropDownZoneList(restaurantRegController.zoneList, restaurantRegController.zoneIds);

      return Container(
        decoration: widget.fromView && !isDesktop
            ? BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.1), spreadRadius: 1, blurRadius: 10, offset: const Offset(0, 1))],
              )
            : null,
        height: widget.fromView ? null : context.height,
        padding: widget.fromView && !isDesktop ? const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeDefault) : EdgeInsets.zero,
        child: Center(
          child: SizedBox(
              width: Dimensions.webMaxWidth,
              child: SingleChildScrollView(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  widget.fromView
                      ? ZoneSelectionWidget(
                          restaurantRegController: restaurantRegController,
                          zoneList: zoneList,
                          callBack: () {
                            _setPolygon(restaurantRegController.zoneList![restaurantRegController.selectedZoneIndex!]);
                          })
                      : const SizedBox(),
                  widget.fromView ? const SizedBox(height: Dimensions.paddingSizeExtraLarge) : const SizedBox(),
                  mapView(restaurantRegController),

           Row(
             children: [
           isAreaConfirmed? TextButton(onPressed:null, child: Text("BÖLGE KAYDEDİLDİ",style: TextStyle(color: Colors.green),)):    TextButton(onPressed:_confirmArea, child: Text(polygonPoints.length<3? "Hizmet bölgenizi belirlemek için haritaya\ndokunarak sınırları belirleyin": "BÖLGEYİ KAYDET (${polygonPoints.length})",style: TextStyle(color:polygonPoints.length<3?Colors.black: Colors.green.shade700), )),
              polygonPoints.isNotEmpty?   TextButton(onPressed:_clearSelection, child: Text("TEMİZLE (${polygonPoints.length})")):SizedBox(),



             ],
           ),
        
        
        
        
            SizedBox(height: !widget.fromView ? Dimensions.paddingSizeSmall : 0),
                  !restaurantRegController.inZone
                      ? Padding(
                          padding: const EdgeInsets.only(top: 5.0),
                          child: Row(children: [
                            Text('* ', style: robotoBold.copyWith(color: Colors.red)),
                            Text('please_place_the_marker_inside_the_zone'.tr, style: robotoRegular.copyWith(color: Theme.of(context).colorScheme.error)),
                          ]),
                        )
                      : const SizedBox(),
                  !isDesktop ? SizedBox(height: !widget.fromView ? Dimensions.paddingSizeSmall : 0) : const SizedBox(),
                  SizedBox(height: widget.fromView ? Dimensions.paddingSizeOverLarge : 0),
                  widget.fromView && !isDesktop
                      ? CustomTextFieldWidget(
                          titleText: 'write_restaurant_address'.tr,
                          controller: widget.addressController,
                          focusNode: widget.addressFocus,
                          inputAction: TextInputAction.done,
                          inputType: TextInputType.text,
                          capitalization: TextCapitalization.sentences,
                          maxLines: 3,
                          showTitle: isDesktop,
                          required: true,
                          labelText: 'restaurant_address'.tr,
                          validator: (value) => ValidateCheck.validateEmptyText(value, "restaurant_address_field_is_required".tr),
                        )
                      : const SizedBox(),
                ]),
              )),
        ),
      );
    });
  }

  Widget mapView(RestaurantRegistrationController restaurantRegController) {
    if (GetPlatform.isAndroid) {
      if (_currentPosition == null && loading) {
        return Center(child: ElevatedButton(onPressed: requestLocationPermission, child: Text("Lütfen Konuma İzin Ver")));
      }
      if (_currentPosition == null) {
        return Center(child: CircularProgressIndicator());
      }
    } else if (_currentPosition == null) {
      return Center(child: CircularProgressIndicator());
    }

    return restaurantRegController.zoneList!.isNotEmpty
        ? Container(
            height:350,
            width: MediaQuery.of(context).size.width,
            decoration: widget.fromView
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                    border: Border.all(width: 1, color: Theme.of(context).primaryColor),
                  )
                : null,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              child: Stack(clipBehavior: Clip.none, children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                    zoom: 16,
                  ),
                  minMaxZoomPreference: const MinMaxZoomPreference(0, 16),
                  zoomControlsEnabled: true,
                    onMapCreated: (GoogleMapController controller) {
              _mapController = controller;
            },
                  compassEnabled: true,
                  indoorViewEnabled: true,
                  mapToolbarEnabled: false,
                  myLocationButtonEnabled: true,
                  myLocationEnabled: true,
                  zoomGesturesEnabled: true,
                   onTap: _onMapTap,
            polygons: polygons,
         markers: polygonPoints
                .map((point) => Marker(
                      markerId: MarkerId(point.toString()),
                      position: point,
                      icon: customMarker, // Özel marker'ı kullanıyoruz
                    ))
                .toSet(),
                  onCameraIdle: () {
                    restaurantRegController.setLocation(
                      _cameraPosition.target,
                      forRestaurantRegistration: true,
                      zoneId: restaurantRegController.zoneList![restaurantRegController.selectedZoneIndex!].id,
                    );
                    if (!widget.fromView) {
                      widget.mapController!.moveCamera(CameraUpdate.newCameraPosition(_cameraPosition));
                    }
                  },
                  onCameraMove: ((position) => _cameraPosition = position),
                  gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                    Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
                    Factory<PanGestureRecognizer>(() => PanGestureRecognizer()),
                    Factory<ScaleGestureRecognizer>(() => ScaleGestureRecognizer()),
                    Factory<TapGestureRecognizer>(() => TapGestureRecognizer()),
                    Factory<VerticalDragGestureRecognizer>(() => VerticalDragGestureRecognizer()),
                  },
                  style: Get.isDarkMode ? Get.find<ThemeController>().darkMap : Get.find<ThemeController>().lightMap,
                ),
                const Center(child: CustomAssetImageWidget(Images.picRestaurantMarker, height: 50, width: 50)),



                
                Positioned(
                  top: widget.fromView ? 10 : 60,
                  left: widget.fromView ? 10 : 20,
                  right: widget.fromView ? null : 20,
                  child: LocationSearchDialog(
                    mapController: _mapController,
                    pickedLocation: restaurantRegController.restaurantAddress.toString(),
                    callBack: (Position? position) {
           setState(() {
                        if (position != null) {
                        _cameraPosition = CameraPosition(target: LatLng(position.latitude, position.longitude), zoom: 16);
                        if (!widget.fromView) {
                          widget.mapController!.moveCamera(CameraUpdate.newCameraPosition(_cameraPosition));
                          restaurantRegController.setLocation(
                            _cameraPosition.target,
                            forRestaurantRegistration: true,
                            zoneId: restaurantRegController.zoneList![restaurantRegController.selectedZoneIndex!].id,
                          );
                        }
                      }
           });
                    },
                    child: Container(
                      height: widget.fromView ? 30 : 40,
                      width: 200,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(widget.fromView ? Dimensions.radiusSmall : 50),
                        color: Theme.of(context).cardColor,
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 2)],
                      ),
                      padding: const EdgeInsets.only(left: 10),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        (GetPlatform.isWeb && !widget.fromView) ? restaurantRegController.restaurantAddress.toString() : 'search'.tr,
                        style: robotoRegular.copyWith(color: Theme.of(context).hintColor),
                      ),
                    ),
                  ),
                ),
                widget.inDialog
                    ? Positioned(
                        top: 0,
                        right: 0,
                        child: IconButton(onPressed: () => Get.back(), icon: const Icon(Icons.clear)),
                      )
                    : const SizedBox(),
          
                !widget.fromView
                    ? Positioned(
                        bottom: 100,
                        right: 0,
                        child: Container(
                          margin: const EdgeInsets.only(right: Dimensions.paddingSizeDefault),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                            color: Theme.of(context).cardColor,
                          ),
                          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            InkWell(
                              onTap: () async {
                                var currentZoomLevel = await _mapController?.getZoomLevel();
                                currentZoomLevel = (currentZoomLevel! + 1);
                                _mapController?.animateCamera(
                                  CameraUpdate.newCameraPosition(
                                    CameraPosition(
                                      target: _cameraPosition.target,
                                      zoom: currentZoomLevel,
                                    ),
                                  ),
                                );
                              },
                              child: const Icon(Icons.add, size: 25),
                            ),
                            const Divider(),
                            InkWell(
                              onTap: () async {
                                var currentZoomLevel = await _mapController?.getZoomLevel();
                                currentZoomLevel = (currentZoomLevel! - 1);
                                _mapController?.animateCamera(
                                  CameraUpdate.newCameraPosition(
                                    CameraPosition(
                                      target: _cameraPosition.target,
                                      zoom: currentZoomLevel,
                                    ),
                                  ),
                                );
                              },
                              child: const Icon(Icons.remove, size: 25),
                            ),
                          ]),
                        ),
                      )
                    : const SizedBox(),
                !widget.fromView
                    ? Positioned(
                        left: 20,
                        right: GetPlatform.isIOS ? 70 : 20,
                        bottom: ResponsiveHelper.isDesktop(context) ? 40 : 20,
                        child: CustomButtonWidget(
                          buttonText: restaurantRegController.inZone ? 'set_location'.tr : 'not_in_zone'.tr,
                          onPressed: restaurantRegController.inZone
                              ? () {
                                  try {
                                    widget.mapController!.moveCamera(CameraUpdate.newCameraPosition(_cameraPosition));
                                    Get.back();
                                  } catch (e) {
                                    showCustomSnackBar('please_setup_the_marker_in_your_required_location'.tr);
                                  }
                                }
                              : null,
                        ),
                      )
                    : const SizedBox()
              ]),
            ),
          )
        : const SizedBox();
  }

  _setPolygon(ZoneModel zoneModel) {
    List<Polygon> polygonList = [];
    List<LatLng> zoneLatLongList = [];

    zoneModel.formatedCoordinates?.forEach((coordinate) {
      zoneLatLongList.add(LatLng(coordinate.lat!, coordinate.lng!));
    });

    polygonList.add(
      Polygon(
        polygonId: PolygonId('${zoneModel.id!}'),
        points: zoneLatLongList,
        strokeWidth: 2,
        strokeColor: Get.theme.colorScheme.primary,
        fillColor: Get.theme.colorScheme.primary.withValues(alpha: .2),
      ),
    );

    _polygone = HashSet<Polygon>.of(polygonList);

    Future.delayed(const Duration(milliseconds: 500), () {
      _mapController?.animateCamera(CameraUpdate.newLatLngBounds(
        boundsFromLatLngList(zoneLatLongList),
        ResponsiveHelper.isDesktop(Get.context) ? 30 : 100.5,
      ));
    });

    setState(() {});
  }

  static LatLngBounds boundsFromLatLngList(List<LatLng> list) {
    double? x0, x1, y0, y1;
    for (LatLng latLng in list) {
      if (x0 == null) {
        x0 = x1 = latLng.latitude;
        y0 = y1 = latLng.longitude;
      } else {
        if (latLng.latitude > x1!) x1 = latLng.latitude;
        if (latLng.latitude < x0) x0 = latLng.latitude;
        if (latLng.longitude > y1!) y1 = latLng.longitude;
        if (latLng.longitude < y0!) y0 = latLng.longitude;
      }
    }
    return LatLngBounds(northeast: LatLng(x1 ?? 0, y1 ?? 0), southwest: LatLng(x0 ?? 0, y0 ?? 0));
  }

  void _checkPermission(Function onTap) async {
    LocationPermission permission = await Geolocator.checkPermission();
    print("denemeyeri $permission 3");
    if (permission == LocationPermission.denied) {
      print("denemeyeri 1");
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      print("denemeyeri 2");
      showCustomSnackBar('you_have_to_allow'.tr);
    } else if (permission == LocationPermission.deniedForever) {
      Get.dialog(const PermissionDialog());
    } else {
      print("denemeyeri 153 bura");
      onTap();
    }
  }
}
