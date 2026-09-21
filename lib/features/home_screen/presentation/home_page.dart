import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:tempogo/core/network/websocket.dart';
import 'package:tempogo/core/routes/routes_generator.dart';
import 'package:tempogo/core/utils/color.dart';
import 'package:tempogo/core/utils/helper.dart';
import 'package:tempogo/core/utils/local_storage.dart';
import 'package:tempogo/core/utils/path.dart';
import 'package:tempogo/core/utils/status_util.dart';
import 'package:tempogo/features/home_screen/bloc/home_bloc.dart';
import 'package:tempogo/features/home_screen/bloc/home_event.dart';
import 'package:tempogo/features/home_screen/bloc/home_state.dart';
import 'package:latlong2/latlong.dart';
import 'package:tempogo/features/home_screen/model/route_request_model.dart';
import 'package:tempogo/main.dart';
import 'package:tempogo/shared_widgets/custom_button.dart';
import 'package:tempogo/shared_widgets/custom_text.dart';
import 'package:tempogo/shared_widgets/custom_textformfield.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MapController _mapController = MapController();
  final TextEditingController searchConteroller = TextEditingController();
  final TextEditingController priceConteroller = TextEditingController();
  Rider? destination;

  String? role;

  @override
  void initState() {
    super.initState();
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   context.read<HomeBloc>().add(LiveLocationEvent());
    // });
    getRole();
  }

  getRole() async {
    String getrole = await LocalStorage.getString(LocalStorage.role);

    setState(() {
      role = getrole;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back_ios_new_outlined),
        ),
        title: Image.asset(
          introImg,
          fit: BoxFit.contain,
          height: 100,
          width: 100,
        ),
      ),
      body: SafeArea(
        child: Container(
          color: white,
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          child: BlocConsumer<HomeBloc, HomeState>(
            builder: (context, state) {
              return Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      onMapEvent: (event) {
                        if (event is MapEventMove) {
                          if (state.isCentered == true) {
                            context.read<HomeBloc>().add(
                              CenterPositionEvent(false),
                            );
                          }
                        }
                      },
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all,
                      ),
                      initialCenter: state.currentPosition != null
                          ? LatLng(
                              state.currentPosition!.latitude,
                              state.currentPosition!.longitude,
                            )
                          : LatLng(
                              locationResponse!.latitude,
                              locationResponse!.longitude,
                            ),
                      initialZoom:
                          (locationResponse?.latitude != null &&
                                  locationResponse?.longitude != null ||
                              state.currentPosition?.latitude != null &&
                                  state.currentPosition?.longitude != null)
                          ? 18
                          : 15,
                      maxZoom: 100,
                      minZoom: 0,
                      keepAlive: true,
                    ),
                    children: [
                      TileLayer(
                        // Bring your own tiles
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.tempogo.app',
                      ),

                      BlocBuilder<HomeBloc, HomeState>(
                        builder: (context, state) => CurrentLocationLayer(
                          alignPositionOnUpdate: state.alignPositionOnUpdate!,
                          alignDirectionOnUpdate: AlignOnUpdate.never,

                          style: LocationMarkerStyle(
                            marker: DefaultLocationMarker(
                              child: role == "PASSENGER"
                                  ? Icon(Icons.person, color: Colors.white)
                                  : Transform.scale(
                                      scale: 0.7,
                                      child: SvgPicture.asset(
                                        'assets/icons/tempo.svg',
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                            markerSize: const Size(40, 40),
                            markerDirection: MarkerDirection.heading,
                          ),
                        ),
                      ),

                      BlocBuilder<HomeBloc, HomeState>(
                        builder: (context, state) {
                          if (state.routeRespondModel?.polyline?.isNotEmpty ??
                              false) {
                            return PolylineLayer(
                              polylines: [
                                Polyline(
                                  points: state.routeRespondModel!.polyline!
                                      .map(
                                        (coord) => LatLng(coord.lat, coord.lon),
                                      )
                                      .toList(),
                                  color: tertiary,
                                  strokeWidth: 5,
                                ),
                              ],
                            );
                          } else {
                            return SizedBox.shrink();
                          }
                        },
                      ),
                      BlocBuilder<HomeBloc, HomeState>(
                        builder: (context, state) {
                          final riders = role == "PASSENGER"
                              ? (state.nearbyRiders ?? [])
                              : [];

                          final passengers = role == "RIDER"
                              ? (state.nearbyPassengers ?? [])
                              : [];

                          return MarkerLayer(
                            markers: [
                              ...riders.map((r) {
                                final rider = r.rider!;
                                return Marker(
                                  point: LatLng(rider.lat!, rider.lng!),
                                  width: 40,
                                  height: 40,
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.car_rental,
                                        color: Colors.blue,
                                      ),
                                      CustomText(
                                        text: rider.tempoPlateNumber!,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ],
                                  ),
                                );
                              }),
                              ...passengers.map((p) {
                                final passenger = p.passenger!;
                                return Marker(
                                  point: LatLng(passenger.lat!, passenger.lng!),
                                  width: 40,
                                  height: 40,
                                  child: Column(
                                    children: [
                                      Icon(Icons.person, color: Colors.orange),
                                      CustomText(
                                        text: passenger.fullName!,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                  state.status == StatusUtil.loading
                      ? backdropfilter(
                          context,
                          MediaQuery.of(context).size.height,
                        )
                      : const SizedBox(),
                  Positioned(
                    bottom: 100,
                    right: 15,
                    child: IconButton(
                      onPressed: () {
                        context.read<HomeBloc>().add(CenterPositionEvent(true));
                      },
                      iconSize: 35,
                      color: tertiary,
                      icon: Icon(Icons.my_location_outlined),
                    ),
                  ),
                ],
              );
            },
            listener: (context, state) {
              if (state.currentPosition != null) {
                _mapController.move(
                  LatLng(
                    state.currentPosition!.latitude,
                    state.currentPosition!.longitude,
                  ),
                  18,
                );
              } else {
                _mapController.move(
                  LatLng(
                    locationResponse!.latitude,
                    locationResponse!.longitude,
                  ),
                  18,
                );
              }
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: DraggableScrollableSheet(
                  initialChildSize: 0.4, // starts at 40% height
                  minChildSize: 0.2, // can shrink to 20%
                  maxChildSize: 0.9, // can expand to 90%
                  builder: (_, controller) {
                    return Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                      child: SingleChildScrollView(
                        controller: controller,
                        child: BlocBuilder<HomeBloc, HomeState>(
                          builder: (context, state) => Column(
                            children: [
                              SizedBox(height: 10),
                              Visibility(
                                visible: state.visible!,
                                child: Container(
                                  padding: EdgeInsets.all(10),
                                  width: MediaQuery.of(context).size.width,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.black,
                                      width: 1,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.location_on, color: primary),
                                      CustomText(text: "Your Current Location"),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 10),
                              CustomTextFormField(
                                controller: searchConteroller,
                                labelText: "Where you want to go?",
                                onChanged: (location) {
                                  context.read<HomeBloc>().add(
                                    RoutingEvent(address: location),
                                  );
                                },
                              ),
                              SizedBox(height: 10),
                              Visibility(
                                visible: state.visible!,
                                child: CustomTextFormField(
                                  keyboardType: TextInputType.number,
                                  controller: priceConteroller,
                                  labelText: "Offer your price.",
                                ),
                              ),
                              SizedBox(height: 10),
                              BlocBuilder<HomeBloc, HomeState>(
                                builder: (context, state) {
                                  if (state.searchResult != null &&
                                      state.searchResult!.isNotEmpty) {
                                    int count = state.searchResult!.length;
                                    return Container(
                                      color: const Color.fromARGB(
                                        255,
                                        192,
                                        114,
                                        114,
                                      ),
                                      height: 100,
                                      child: ListView.builder(
                                        itemCount: count,
                                        itemBuilder: (context, index) {
                                          final result =
                                              state.searchResult![index];
                                          return ListTile(
                                            title: Text(result.name ?? ""),
                                            onTap: () {
                                              final double? endLat =
                                                  double.tryParse(
                                                    result.lat?.toString() ??
                                                        "",
                                                  );
                                              final double? endLon =
                                                  double.tryParse(
                                                    result.lon?.toString() ??
                                                        "",
                                                  );
                                              if ((state.currentPosition !=
                                                          null ||
                                                      locationResponse !=
                                                          null) &&
                                                  endLat != null &&
                                                  endLon != null) {
                                                destination = Rider(
                                                  lat: endLat,
                                                  lng: endLon,
                                                );
                                                searchConteroller.text =
                                                    result.name!;
                                                context.read<HomeBloc>().add(
                                                  ClearSearchResult(),
                                                );
                                              } else {
                                                debugPrint(
                                                  "⚠️ RouteRequestModel not built: one of the coordinates is null",
                                                );
                                              }
                                            },
                                          );
                                        },
                                      ),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  role == "PASSENGER"
                                      ? BlocBuilder<HomeBloc, HomeState>(
                                          builder: (context, state) =>
                                              CustomButton(
                                                backgroundColor:
                                                    (!state.visible!)
                                                    ? primary
                                                    : neutral,
                                                onPressed: () {
                                                  context.read<HomeBloc>().add(
                                                    ToggleVisibilityEvent(),
                                                  );
                                                },
                                                btnName: (!state.visible!)
                                                    ? "Reserve"
                                                    : "Wait",
                                                width:
                                                    MediaQuery.of(
                                                      context,
                                                    ).size.width *
                                                    0.3,
                                                height: 60,
                                              ),
                                        )
                                      : SizedBox(),
                                  const Spacer(),
                                  BlocConsumer<HomeBloc, HomeState>(
                                    builder: (context, state) => !state.visible!
                                        ? CustomButton(
                                            onPressed: () {
                                              context.read<HomeBloc>().add(
                                                UserActiveStatusEvent(),
                                              );
                                              Navigator.pop(context);
                                            },
                                            btnName: !state.isActive!
                                                ? "Go Online"
                                                : "Go Offline",
                                            width:
                                                MediaQuery.of(
                                                  context,
                                                ).size.width *
                                                0.3,
                                            height: 60,
                                            backgroundColor: state.isActive!
                                                ? neutral
                                                : Colors.greenAccent,
                                            textColor: state.isActive!
                                                ? white
                                                : neutral,
                                          )
                                        : CustomButton(
                                            onPressed: () {
                                              context.read<HomeBloc>().add(
                                                RequestRide(
                                                  routeRequestModel:
                                                      RouteRequestModel(
                                                        pickup: Rider(
                                                          lat: locationResponse!
                                                              .latitude,
                                                          lng: locationResponse!
                                                              .latitude,
                                                        ),
                                                        destination:
                                                            destination!,
                                                        price: int.tryParse(
                                                          priceConteroller.text,
                                                        ),
                                                      ),
                                                ),
                                              );
                                            },
                                            btnName: "Offer",
                                            width:
                                                MediaQuery.of(
                                                  context,
                                                ).size.width *
                                                0.3,
                                            height: 60,
                                          ),
                                    listener:
                                        (
                                          BuildContext context,
                                          HomeState state,
                                        ) {
                                          if (state.isActive!) {
                                            displaySnackBar(
                                              "You're Online.",
                                              context,
                                            );
                                          } else {
                                            displayErrorSnackBar(
                                              "You're offline.",
                                              context,
                                            );
                                          }
                                        },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
        child: const Icon(Icons.keyboard_arrow_up),
      ),
      bottomNavigationBar: BottomNavbar(context, 0),
    );
  }
}
