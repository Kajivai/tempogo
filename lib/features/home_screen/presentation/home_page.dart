import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:tempogo/core/network/websocket.dart';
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
import 'package:tempogo/shared_widgets/custom_textformfield.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MapController _mapController = MapController();
  final TextEditingController searchConteroller = TextEditingController();

  // @override
  // void initState() {
  //   super.initState();
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     context.read<HomeBloc>().add(LiveLocationEvent());
  //   });
  // }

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

                      CurrentLocationLayer(
                        alignPositionOnUpdate: AlignOnUpdate.always,
                        alignDirectionOnUpdate: AlignOnUpdate.never,

                        style: LocationMarkerStyle(
                          marker: const DefaultLocationMarker(
                            child: Icon(Icons.person, color: Colors.white),
                          ),
                          markerSize: const Size(40, 40),
                          markerDirection: MarkerDirection.heading,
                        ),
                      ),
                      BlocBuilder<HomeBloc, HomeState>(
                        builder: (context, state) {
                          if (state.routeRespondModel?.polyline?.isNotEmpty ??
                              false) {
                            print(state.routeRespondModel!.polyline);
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
                    ],
                  ),
                  state.status == StatusUtil.loading
                      ? backdropfilter(
                          context,
                          MediaQuery.of(context).size.height,
                        )
                      : const SizedBox(),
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
                        child: Column(
                          children: [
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
                            BlocBuilder<HomeBloc, HomeState>(
                              builder: (context, state) {
                                if (state.searchResult != null &&
                                    state.searchResult!.isNotEmpty) {
                                  return Container(
                                    color: white,
                                    height: 100,
                                    child: ListView.builder(
                                      itemCount: state.searchResult!.length,
                                      itemBuilder: (context, index) {
                                        final result =
                                            state.searchResult![index];
                                        return ListTile(
                                          title: Text(result.name ?? ""),
                                          onTap: () {
                                            final double? endLat =
                                                double.tryParse(
                                                  result.lat?.toString() ?? "",
                                                );
                                            final double? endLon =
                                                double.tryParse(
                                                  result.lon?.toString() ?? "",
                                                );
                                            if (state.currentPosition != null &&
                                                endLat != null &&
                                                endLon != null) {
                                              context.read<HomeBloc>().add(
                                                GenerateRouteEvent(
                                                  point: RouteRequestModel(
                                                    start: Start(
                                                      lat: state
                                                          .currentPosition!
                                                          .latitude,
                                                      lng: state
                                                          .currentPosition!
                                                          .longitude,
                                                    ),
                                                    end: End(
                                                      lat: endLat,
                                                      lng: endLon,
                                                    ),
                                                  ),
                                                ),
                                              );
                                              Navigator.pop(context);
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
                                CustomButton(
                                  onPressed: () {},
                                  btnName: "Reserve",
                                  width:
                                      MediaQuery.of(context).size.width * 0.3,
                                  height: 60,
                                ),
                                const Spacer(),
                                BlocConsumer<HomeBloc, HomeState>(
                                  builder: (context, state) => CustomButton(
                                    onPressed: () {
                                      context.read<HomeBloc>().add(
                                        LiveLocationEvent(
                                          isActive: state.isActive!
                                              ? false
                                              : true,
                                        ),
                                      );
                                      Navigator.pop(context);
                                    },
                                    btnName: state.isActive!
                                        ? "Go Offline"
                                        : "Go Active",
                                    width:
                                        MediaQuery.of(context).size.width * 0.3,
                                    height: 60,
                                    backgroundColor: state.isActive!
                                        ? neutral
                                        : Colors.greenAccent,
                                    textColor: state.isActive!
                                        ? white
                                        : neutral,
                                  ),
                                  listener:
                                      (BuildContext context, HomeState state) {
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
                    );
                  },
                ),
              );
            },
          );
        },
        child: const Icon(Icons.keyboard_arrow_up),
      ),
    );
  }
}
