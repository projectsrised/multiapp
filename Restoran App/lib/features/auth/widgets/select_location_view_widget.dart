import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:stackfood_multivendor_restaurant/common/widgets/custom_app_bar_widget.dart';
import 'package:stackfood_multivendor_restaurant/common/widgets/custom_button_widget.dart';
import 'package:stackfood_multivendor_restaurant/common/widgets/custom_dropdown_widget.dart';
import 'package:stackfood_multivendor_restaurant/common/widgets/custom_snackbar_widget.dart';
import 'package:stackfood_multivendor_restaurant/features/auth/controllers/location_controller.dart';
import 'package:stackfood_multivendor_restaurant/features/auth/widgets/location_search_dialog_widget.dart';
import 'package:stackfood_multivendor_restaurant/features/auth/widgets/zone_selection_view_widget.dart';
import 'package:stackfood_multivendor_restaurant/util/dimensions.dart';
import 'package:stackfood_multivendor_restaurant/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../common/widgets/custom_asset_image_widget.dart';

class SelectLocationViewWidget extends StatefulWidget {
  final bool fromView;
  final GoogleMapController? mapController;
  const SelectLocationViewWidget({super.key, required this.fromView, this.mapController});

  @override
  State<SelectLocationViewWidget> createState() => _SelectLocationViewWidgetState();
}

class _SelectLocationViewWidgetState extends State<SelectLocationViewWidget> {
  late CameraPosition _cameraPosition;
 // final Set<Polygon> _polygons = HashSet<Polygon>();
  GoogleMapController? _mapController;
  GoogleMapController? _screenMapController;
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
print("merhabalar $polygonPoints   ");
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
  
  @override
  void initState() {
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
    return GetBuilder<LocationController>(builder: (locationController) {
      List<int> zoneIndexList = [];
      List<DropdownItem<int>> zoneList = [];
      if (locationController.zoneList != null && locationController.zoneIds != null) {
        for (int index = 0; index < locationController.zoneList!.length; index++) {
          zoneIndexList.add(index);
          zoneList.add(DropdownItem<int>(
              value: index,
              child: SizedBox(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text('${locationController.zoneList![index].name}'),
                ),
              )));
        }
      }

      return SizedBox(
          child: Padding(
        padding: EdgeInsets.all(widget.fromView ? 0 : Dimensions.paddingSizeSmall),
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Row(children: [
              Expanded(child: ZoneSelectionWidget(locationController: locationController, zoneList: zoneList)),
            ]),
            const SizedBox(height: Dimensions.paddingSizeExtraLarge),
            mapView(locationController),
        
           Row(
             children: [
           isAreaConfirmed? TextButton(onPressed:null, child: Text("BÖLGE KAYDEDİLDİ",style: TextStyle(color: Colors.green),)):    TextButton(onPressed:_confirmArea, child: Text(polygonPoints.length<3? "Hizmet bölgenizi belirlemek için haritaya\ndokunarak sınırları belirleyin": "BÖLGEYİ KAYDET (${polygonPoints.length})",style: TextStyle(color:polygonPoints.length<3?Colors.black: Colors.green.shade700), )),
           polygonPoints.length>2?  TextButton(onPressed:_clearSelection, child: Text("TEMİZLE (${polygonPoints.length})")):SizedBox(),



             ],
           ),
        
        
        
        
            SizedBox(height: !widget.fromView ? Dimensions.paddingSizeSmall : 0),
            !widget.fromView
                ? CustomButtonWidget(
                    buttonText: 'set_location'.tr,
                    onPressed: () {
                      try {
                        widget.mapController!.moveCamera(CameraUpdate.newCameraPosition(_cameraPosition));
                        Get.back();
                      } catch (e) {
                        showCustomSnackBar('please_setup_the_marker_in_your_required_location'.tr);
                      }
                    },
                  )
                : const SizedBox()
          ]),
        ),
      ));
    });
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
      print("Konum izni verildi!");
      getCurrentLocation();
    }
  }

  Future<void> getCurrentLocation() async {
    print("Konum izniisteme");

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

  // Uyarı mesajını göster
 

  Widget mapView(LocationController locationController) {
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

    return locationController.zoneList!.isNotEmpty
        ? Container(
            height: widget.fromView ? 350 : (context.height * 0.55),
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              border: Border.all(width: 1, color: Theme.of(context).primaryColor),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              child: Stack(clipBehavior: Clip.none, children: [
                GestureDetector(
                  onVerticalDragStart: (details) {},
                  child: GoogleMap(

                    
                    initialCameraPosition: CameraPosition(
                      target: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                      zoom: 12,
                    ),
                    minMaxZoomPreference: const MinMaxZoomPreference(0, 16),
                    zoomControlsEnabled: true,
                    compassEnabled: true,
                    indoorViewEnabled: true,
                    mapToolbarEnabled: true,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    zoomGesturesEnabled: true,
  onMapCreated: (GoogleMapController controller) {
              _mapController = controller;
            },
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
                      locationController.setLocation(_cameraPosition.target);
                      if (!widget.fromView) {
                        print("naber nasılsın 5");
                        widget.mapController!.moveCamera(CameraUpdate.newCameraPosition(_cameraPosition));
                      }
                    },
                    onCameraMove: ((position) {
                      _cameraPosition = position;

                      print("naber nasılsın 9");
                    }),
                    gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                      Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
                      Factory<PanGestureRecognizer>(() => PanGestureRecognizer()),
                      Factory<ScaleGestureRecognizer>(() => ScaleGestureRecognizer()),
                      Factory<TapGestureRecognizer>(() => TapGestureRecognizer()),
                      Factory<VerticalDragGestureRecognizer>(() => VerticalDragGestureRecognizer()),
                    },
                  ),
                ),
                Center(child: CustomAssetImageWidget(image: 'assets/image/picRestaurantMarker.svg', height: 50, width: 50)),
                  
                widget.fromView
                    ? Positioned(
                        top: 10,
                        left: 10,
                        child: InkWell(
                          onTap: () async {
                            var p = await Get.dialog(LocationSearchDialogWidget(mapController: widget.fromView ? _mapController : _screenMapController));
                            Position? position = p;
                            if (position != null) {
                              print("merhabaa 11");
                              _cameraPosition = CameraPosition(target: LatLng(position.latitude, position.longitude), zoom: 12);
                              if (!widget.fromView) {
                              _cameraPosition = CameraPosition(target: LatLng(position.latitude, position.longitude), zoom: 12);
                                widget.mapController!.moveCamera(CameraUpdate.newCameraPosition(_cameraPosition));
                                locationController.setLocation(_cameraPosition.target);
                              }
                            }
                          },
                          child: Container(
                            height: 30,
                            width: 200,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                              color: Theme.of(context).cardColor,
                              boxShadow: const [BoxShadow(color: Colors.black12, spreadRadius: 0, blurRadius: 5)],
                            ),
                            padding: const EdgeInsets.only(left: 10),
                            alignment: Alignment.centerLeft,
                            child: Text('search'.tr, style: robotoRegular.copyWith(color: Theme.of(context).hintColor)),
                          ),
                        ),
                      )
                    : const SizedBox(),
                widget.fromView
                    ?SizedBox() //full()
                    : const SizedBox(),
              ]),
            ),
          )
        : const SizedBox();
  }

  Positioned full() {
    return Positioned(
                      left: 10,
                      bottom: 10,
                      child: InkWell(



                        onTap: () {
                          Get.to(Scaffold(
                            appBar: CustomAppBarWidget(title: 'set_your_store_location'.tr),
                            body: SelectLocationViewWidget(fromView: false, mapController: _mapController),
                          ));
                        },
                        child: Container(
                          width: 35,
                          height: 35,
                          margin: const EdgeInsets.only(right: Dimensions.paddingSizeLarge),
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(Dimensions.radiusSmall), color: Colors.white),
                          child: Icon(Icons.fullscreen, color: Theme.of(context).primaryColor, size: 30),
                        ),
                      ),
                    );
  }
}
