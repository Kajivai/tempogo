import 'package:easy_stepper/easy_stepper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tempogo/core/utils/color.dart';
import 'package:tempogo/core/utils/helper.dart';
import 'package:tempogo/core/utils/path.dart';
import 'package:tempogo/core/utils/string.dart';
import 'package:tempogo/features/notification_screen/bloc/notification_bloc.dart';
import 'package:tempogo/features/notification_screen/bloc/notification_event.dart';
import 'package:tempogo/features/notification_screen/bloc/notification_state.dart';
import 'package:tempogo/shared_widgets/custom_button.dart';
import 'package:tempogo/shared_widgets/custom_text.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  late final Stream<int> timerStream;
  List<IconWithText> iconList = [
    IconWithText(icon: Icons.local_taxi_outlined, text: "Vehicle"),
    IconWithText(icon: Icons.route_outlined, text: "Distance"),
    IconWithText(icon: Icons.schedule_outlined, text: "Estimated"),
  ];

  @override
  void initState() {
    super.initState();

    /// ✅ ONE global timer for whole screen
    timerStream = Stream.periodic(
      const Duration(seconds: 1),
      (_) => DateTime.now().millisecondsSinceEpoch,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_outlined),
        ),
        title: Image.asset(
          introImg,
          fit: BoxFit.contain,
          height: 100,
          width: 100,
        ),
      ),
      body: Container(
        color: white,
        child: BlocBuilder<NotificationBloc, NotificationState>(
          builder: (context, state) {
            if (state.rideRequestList.isEmpty) {
              return const Center(
                child: CustomText(
                  text: "No ride requests found",
                  color: Colors.grey,
                  fontSize: 18,
                ),
              );
            }

            /// ✅ Only ONE StreamBuilder for entire list
            return StreamBuilder<int>(
              stream: timerStream,
              builder: (context, snapshot) {
                return ListView.builder(
                  itemCount: state.rideRequestList.length,
                  itemBuilder: (context, index) {
                    final request = state.rideRequestList[index];
                    final initials = state.passengerInitialsList[index];

                    final expiresAt = request.expiresAt;
                    int seconds = 0;

                    if (expiresAt != null) {
                      seconds = expiresAt.difference(DateTime.now()).inSeconds;
                    }

                    /// ✅ Auto expire (ONLY ONCE)
                    // if (seconds <= 0 && request.requestId != null) {
                    //   Future.microtask(() {
                    //     context.read<NotificationBloc>().add(
                    //       RideRequestExpiredEvent(request.requestId!),
                    //     );
                    //   });
                    // }

                    return Padding(
                      padding: const EdgeInsets.all(10),
                      child: Container(
                        decoration: BoxDecoration(
                          color: bgColorForContainers,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                /// Avatar
                                CircleAvatar(
                                  radius: 24,
                                  child: CustomText(
                                    text: initials,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 24,
                                    color: primary,
                                    fontFamily: head,
                                  ),
                                ),

                                const SizedBox(width: 15),

                                /// Name + pickup
                                SizedBox(
                                  width: state.isVisible == false
                                      ? MediaQuery.of(context).size.width * 0.24
                                      : MediaQuery.of(context).size.width * 0.7,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        text:
                                            request.passengerName ??
                                            "User$index",
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      state.isVisible == false
                                          ? CustomText(
                                              text:
                                                  request.pickupName ??
                                                  "Unknown",
                                              color: primary,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: para,
                                              overflow: TextOverflow.ellipsis,
                                            )
                                          : SizedBox.shrink(),
                                    ],
                                  ),
                                ),

                                state.isVisible == false
                                    ? const SizedBox(width: 15)
                                    : SizedBox.shrink(),

                                /// Distance + price
                                state.isVisible == false
                                    ? Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          CustomText(
                                            text:
                                                "${request.distanceToPickupKm ?? 0} km",
                                            color: primary,
                                            fontWeight: FontWeight.bold,
                                            fontFamily: para,
                                          ),
                                          CustomText(
                                            text: "NPR ${request.price ?? 0}",
                                            color: Colors.green,
                                            fontWeight: FontWeight.bold,
                                            fontFamily: head,
                                          ),
                                        ],
                                      )
                                    : SizedBox.shrink(),

                                state.isVisible == false
                                    ? const SizedBox(width: 10)
                                    : SizedBox.shrink(),

                                /// Timer + button
                                state.isVisible == false
                                    ? Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          _buildTimer(seconds),
                                          const SizedBox(height: 5),
                                          CustomButton(
                                            onPressed: () {
                                              context
                                                  .read<NotificationBloc>()
                                                  .add(
                                                    ToggleInfoVisibility(
                                                      selectedIndex: index,
                                                    ),
                                                  );
                                            },
                                            btnName: "View",
                                            width: 100,
                                            height: 40,
                                          ),
                                        ],
                                      )
                                    : SizedBox.shrink(),
                              ],
                            ),
                            Visibility(
                              visible: state.isVisible ?? false,
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(20.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            CustomText(
                                              text:
                                                  "Pickup • " +
                                                  request.distanceToPickupKm
                                                      .toString() +
                                                  " km away",
                                              color: primary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Spacer(),
                                            CustomText(
                                              text:
                                                  "~" +
                                                  request.etaToPickupMin
                                                      .toString() +
                                                  " mins",
                                              color: secondary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              overflow: TextOverflow.ellipsis,
                                              wordSpacing: 1,
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 10),
                                        CustomText(
                                          text: request.pickupName ?? "Unknown",
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: para,
                                          overflow: TextOverflow.visible,
                                          wordSpacing: 2,
                                        ),
                                        SizedBox(height: 15),
                                        Row(
                                          children: [
                                            CustomText(
                                              text:
                                                  "Dropoff • " +
                                                  request.tripDistanceKm
                                                      .toString() +
                                                  " km trip",
                                              color: primary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Spacer(),
                                            CustomText(
                                              text:
                                                  "~" +
                                                  request.tripDurationMin
                                                      .toString() +
                                                  " mins",
                                              color: secondary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              overflow: TextOverflow.ellipsis,
                                              wordSpacing: 1,
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 10),
                                        CustomText(
                                          text: request.pickupName ?? "Unknown",
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: para,
                                          overflow: TextOverflow.visible,
                                          wordSpacing: 2,
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 20),
                                  SizedBox(
                                    height: 80,
                                    child: Center(
                                      child: ListView.builder(
                                        shrinkWrap: true,
                                        scrollDirection: Axis.horizontal,
                                        itemCount: 3,
                                        itemBuilder: (context, index) => Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8.0,
                                          ),
                                          child: Container(
                                            width: 100,
                                            decoration: BoxDecoration(
                                              color: bgColorForContainers,
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  iconList[index].icon,
                                                  color: primary,
                                                  size: 25,
                                                ),
                                                const SizedBox(height: 5),
                                                CustomText(
                                                  text: iconList[index].text!,
                                                  color: secondary,
                                                  fontSize: 14,
                                                ),
                                                const SizedBox(height: 5),
                                                CustomText(
                                                  text: index == 0
                                                      ? "E-Tempo"
                                                      : index == 1
                                                      ? "${(state.rideRequestList[state.selectedIndex!].tripDistanceKm ?? 0) + (state.rideRequestList[state.selectedIndex!].distanceToPickupKm ?? 0)} km"
                                                      : "${(state.rideRequestList[state.selectedIndex!].etaToPickupMin ?? 0) + (state.rideRequestList[state.selectedIndex!].tripDurationMin ?? 0)} min",
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 20),
                                  Row(
                                    children: [
                                      CustomButton(
                                        onPressed: () {
                                          context.read<NotificationBloc>().add(
                                            RideRequestExpiredEvent(
                                              state
                                                  .rideRequestList[state
                                                      .selectedIndex!]
                                                  .requestId!,
                                            ),
                                          );
                                        },
                                        btnName: "Decline",
                                        width:
                                            MediaQuery.of(context).size.width *
                                            0.3,
                                        height: 60,
                                        radius: 50,
                                      ),
                                      Spacer(),
                                      CustomButton(
                                        onPressed: () {},
                                        btnName: "Accept",
                                        width:
                                            MediaQuery.of(context).size.width *
                                            0.3,
                                        height: 60,
                                        radius: 50,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavbar(context, 1),
    );
  }

  /// ✅ Clean timer UI
  Widget _buildTimer(int seconds) {
    if (seconds <= 0) {
      return const CustomText(
        text: "Expired",
        color: Colors.red,
        fontWeight: FontWeight.bold,
      );
    }

    final min = seconds ~/ 60;
    final sec = seconds % 60;

    /// 🔥 last 10 seconds = red warning
    if (seconds < 10) {
      return Text(
        "$min:${sec.toString().padLeft(2, '0')}",
        style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
      );
    }

    return CustomText(
      text:
          "${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}",
      color: Colors.green,
      fontWeight: FontWeight.bold,
      fontFamily: head,
    );
  }
}

class IconWithText {
  final IconData? icon;
  final String? text;

  const IconWithText({this.icon, this.text});
}
