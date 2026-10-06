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
import 'package:tempogo/core/utils/ride_status.dart';
import 'package:tempogo/core/utils/status_util.dart';
import 'package:tempogo/core/utils/string.dart';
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
              return LiveMap(state);
            },
            listener: (context, state) {
              if (state.isCentered == true && state.currentPosition != null) {
                _mapController.move(
                  LatLng(
                    state.currentPosition!.latitude,
                    state.currentPosition!.longitude,
                  ),
                  18,
                );

                // optional: reset after one move
                context.read<HomeBloc>().add(CenterPositionEvent(false));
              }
            },
          ),
        ),
      ),
      floatingActionButton: FAB(),
      bottomNavigationBar: BottomNavbar(context, 0),
    );
  }

  Widget LiveMap(HomeState state) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            onMapEvent: (event) {
              if (event is MapEventMove) {
                if (state.isCentered == true) {
                  context.read<HomeBloc>().add(CenterPositionEvent(false));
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
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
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
                // If the bloc has a trimmed activePolyline (updated as the
                // user moves), render that so the line shrinks as they travel.
                // Fall back to the full static legs only before movement begins
                // (activePolyline is null until the first position update).
                if (state.activePolyline != null &&
                    state.activePolyline!.isNotEmpty) {
                  return PolylineLayer(
                    polylines: [
                      Polyline(
                        points: state.activePolyline!,
                        color: primary,
                        strokeWidth: 5,
                      ),
                    ],
                  );
                }

                final legs = state.routeRespondModel?.legs;
                if (legs == null) return const SizedBox.shrink();

                final polylines = <Polyline>[];

                final riderLeg = legs.riderToPickup?.polyline;
                if (riderLeg != null && riderLeg.isNotEmpty) {
                  polylines.add(
                    Polyline(
                      points: riderLeg
                          .map(
                            (coord) => LatLng(coord[1], coord[0]),
                          ) // [lng, lat] -> LatLng
                          .toList(),
                      color: primary, // rider -> pickup
                      strokeWidth: 5,
                    ),
                  );
                }

                final tripLeg = legs.pickupToDestination?.polyline;
                if (tripLeg != null && tripLeg.isNotEmpty) {
                  polylines.add(
                    Polyline(
                      points: tripLeg
                          .map((coord) => LatLng(coord[1], coord[0]))
                          .toList(),
                      color: tertiary, // pickup -> destination
                      strokeWidth: 5,
                    ),
                  );
                }

                if (polylines.isEmpty) return const SizedBox.shrink();

                return PolylineLayer(polylines: polylines);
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
                            Icon(Icons.local_taxi_outlined, color: Colors.blue),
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
                    // 👇 ADD THIS BELOW your existing markers
                    if (state.rideRequestStatus == RideStatus.accepted &&
                        state.peerLocation != null)
                      Marker(
                        point:
                            state.animatedPeerLocation ?? state.peerLocation!,
                        width: 50,
                        height: 50,
                        child: Column(
                          children: [
                            Icon(
                              role == "RIDER" ? Icons.person : Icons.local_taxi,
                              color: Colors.green,
                            ),
                            if (state.peerLabel != null)
                              Text(
                                state.peerLabel!,
                                style: TextStyle(fontSize: 10),
                              ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
        state.status == StatusUtil.loading
            ? backdropfilter(context, MediaQuery.of(context).size.height)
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
  }

  Widget FAB() {
    return FloatingActionButton(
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
              child: BlocBuilder<HomeBloc, HomeState>(
                builder: (context, state) => DraggableScrollableSheet(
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
                      child: state.rideRequestStatus == RideStatus.pending
                          ? SearchingRide(state)
                          : SingleChildScrollView(
                              controller: controller,
                              child: BlocBuilder<HomeBloc, HomeState>(
                                builder: (context, state) => Column(
                                  children: [
                                    SizedBox(height: 10),
                                    Visibility(
                                      visible: state.visible!,
                                      child: Container(
                                        padding: EdgeInsets.all(10),
                                        width: MediaQuery.of(
                                          context,
                                        ).size.width,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: Colors.black,
                                            width: 1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.location_on,
                                              color: primary,
                                            ),
                                            CustomText(
                                              text: "Your Current Location",
                                            ),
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
                                          int count =
                                              state.searchResult!.length;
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
                                                  title: Text(
                                                    result.name ?? "",
                                                  ),
                                                  onTap: () {
                                                    final double?
                                                    endLat = double.tryParse(
                                                      result.lat?.toString() ??
                                                          "",
                                                    );
                                                    final double?
                                                    endLon = double.tryParse(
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
                                                      if (!state.visible!) {
                                                        context.read<HomeBloc>().add(
                                                          GenerateRouteEvent(
                                                            point: RouteRequestModel(
                                                              pickup: Rider(
                                                                lat:
                                                                    state
                                                                        .currentPosition
                                                                        ?.latitude ??
                                                                    locationResponse!
                                                                        .latitude,
                                                                lng:
                                                                    state
                                                                        .currentPosition
                                                                        ?.longitude ??
                                                                    locationResponse!
                                                                        .longitude,
                                                              ),
                                                              destination:
                                                                  Rider(
                                                                    lat: endLat,
                                                                    lng: endLon,
                                                                  ),
                                                            ),
                                                          ),
                                                        );
                                                      }
                                                      context
                                                          .read<HomeBloc>()
                                                          .add(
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
                                                        context
                                                            .read<HomeBloc>()
                                                            .add(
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
                                          builder: (context, state) =>
                                              !state.visible!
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
                                                  backgroundColor:
                                                      state.isActive!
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
                                                                    .longitude,
                                                              ),
                                                              destination:
                                                                  destination!,
                                                              price: int.tryParse(
                                                                priceConteroller
                                                                    .text,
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
                                          listenWhen: (previous, current) {
                                            final activeChanged =
                                                previous.isActive !=
                                                current.isActive;
                                            final legsChanged =
                                                previous
                                                    .routeRespondModel
                                                    ?.legs !=
                                                current.routeRespondModel?.legs;
                                            return activeChanged || legsChanged;
                                          },
                                          listener:
                                              (
                                                BuildContext context,
                                                HomeState state,
                                              ) {
                                                if (state
                                                            .routeRespondModel
                                                            ?.legs !=
                                                        null &&
                                                    state
                                                            .routeRespondModel!
                                                            .legs !=
                                                        null) {
                                                  Navigator.pop(context);
                                                }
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
              ),
            );
          },
        );
      },
      child: const Icon(Icons.keyboard_arrow_up),
    );
  }

  Widget SearchingRide(HomeState state) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RippleAvatar(),
          SizedBox(height: 30),
          CustomText(
            text: "Finding the best nearby driver..",
            fontFamily: head,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
            color: Colors.black,
          ),
          SizedBox(height: 10),

          CustomText(
            text:
                "Locating the nearest available vehicle for your reservation.",
            fontFamily: para,
            fontSize: 16,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.5,
            color: Colors.black,
            textAlign: TextAlign.center,
            wordSpacing: 2,
          ),
          SizedBox(height: 20),
          CustomButton(
            onPressed: () {
              context.read<HomeBloc>().add(
                CancelRideRequest(state.requestResponseModel!.requestId),
              );
            },
            btnName: "Cancel Request",
            width: MediaQuery.of(context).size.width * 0.6,
            height: 60,
            radius: 50,
            backgroundColor: Colors.red,
          ),
        ],
      ),
    );
  }
}

class RippleAvatar extends StatefulWidget {
  const RippleAvatar({super.key});

  @override
  State<RippleAvatar> createState() => _RippleAvatarState();
}

class _RippleAvatarState extends State<RippleAvatar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final value = _controller.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 60 + (value * 60),
                height: 60 + (value * 60),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.blue.withOpacity(1 - value),
                ),
              ),
              const CircleAvatar(
                radius: 30,
                backgroundColor: Colors.blue,
                child: Icon(Icons.person, color: Colors.white, size: 30),
              ),
            ],
          );
        },
      ),
    );
  }
}
