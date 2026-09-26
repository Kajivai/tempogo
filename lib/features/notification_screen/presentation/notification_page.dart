import 'package:easy_stepper/easy_stepper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tempogo/core/utils/color.dart';
import 'package:tempogo/core/utils/helper.dart';
import 'package:tempogo/core/utils/local_storage.dart';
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
  String? role;

  @override
  void initState() {
    super.initState();
    getRole();
    timerStream = Stream.periodic(
      const Duration(seconds: 1),
      (_) => DateTime.now().millisecondsSinceEpoch,
    );
  }

  void getRole() async {
    String getRole = await LocalStorage.getString(LocalStorage.role);
    setState(() {
      role = getRole;
    });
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
      body: (role == "RIDER")
          ? Container(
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

                  return StreamBuilder<int>(
                    stream: timerStream,
                    builder: (context, snapshot) {
                      return ListView.builder(
                        itemCount: state.rideRequestList.length,
                        itemBuilder: (context, index) {
                          final request = state.rideRequestList[index];
                          final initials =
                              (index < state.passengerInitialsList.length)
                              ? state.passengerInitialsList[index]
                              : '?';

                          // Safe check
                          final isVisible =
                              (state.isVisible != null &&
                                  index < state.isVisible!.length)
                              ? state.isVisible![index]
                              : false;

                          final expiresAt = request.expiresAt;
                          int seconds = 0;

                          if (expiresAt != null) {
                            seconds = expiresAt
                                .difference(DateTime.now())
                                .inSeconds;
                          }

                          ///Auto expire
                          if (seconds <= 0 && request.requestId != null) {
                            Future.microtask(() {
                              if (!mounted) return;
                              context.read<NotificationBloc>().add(
                                RideRequestExpiredEvent(request.requestId!),
                              );
                            });
                          }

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
                                        width: isVisible == false
                                            ? MediaQuery.of(
                                                    context,
                                                  ).size.width *
                                                  0.24
                                            : MediaQuery.of(
                                                    context,
                                                  ).size.width *
                                                  0.6,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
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
                                            isVisible == false
                                                ? CustomText(
                                                    text:
                                                        request.pickupName ??
                                                        "Unknown",
                                                    color: primary,
                                                    fontWeight: FontWeight.bold,
                                                    fontFamily: para,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  )
                                                : const SizedBox.shrink(),
                                          ],
                                        ),
                                      ),
                                      isVisible
                                          ? IconButton(
                                              onPressed: () {
                                                context
                                                    .read<NotificationBloc>()
                                                    .add(
                                                      ToggleInfoVisibility(
                                                        selectedIndex: index,
                                                      ),
                                                    );
                                              },
                                              icon: const Icon(
                                                Icons.close_outlined,
                                                size: 30,
                                              ),
                                            )
                                          : const SizedBox.shrink(),

                                      isVisible == false
                                          ? const SizedBox(width: 15)
                                          : const SizedBox.shrink(),

                                      /// Distance + price
                                      isVisible == false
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
                                                  text:
                                                      "NPR ${request.price ?? 0}",
                                                  color: Colors.green,
                                                  fontWeight: FontWeight.bold,
                                                  fontFamily: head,
                                                ),
                                              ],
                                            )
                                          : const SizedBox.shrink(),

                                      isVisible == false
                                          ? const SizedBox(width: 10)
                                          : const SizedBox.shrink(),

                                      /// Timer + button
                                      isVisible == false
                                          ? Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                _buildTimer(seconds),
                                                const SizedBox(height: 5),
                                                CustomButton(
                                                  onPressed: () {
                                                    context
                                                        .read<
                                                          NotificationBloc
                                                        >()
                                                        .add(
                                                          ToggleInfoVisibility(
                                                            selectedIndex:
                                                                index,
                                                          ),
                                                        );
                                                  },
                                                  btnName: "View",
                                                  width: 100,
                                                  height: 40,
                                                ),
                                              ],
                                            )
                                          : const SizedBox.shrink(),
                                    ],
                                  ),

                                  /// Detail panel — only built at all when
                                  /// expanded, instead of being built eagerly
                                  /// (and hidden) via Visibility. This avoids
                                  /// null-check crashes on fields that are
                                  /// only meaningful/available once a request
                                  /// is actually selected, and avoids
                                  /// rebuilding this whole block every tick
                                  /// of timerStream for collapsed cards.
                                  if (isVisible)
                                    Column(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(20.0),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Container(
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      border: Border.all(
                                                        color:
                                                            bgColorForContainers,
                                                        width: 4,
                                                      ),
                                                    ),
                                                    padding:
                                                        const EdgeInsets.all(2),
                                                    child: CircleAvatar(
                                                      radius: 6,
                                                      backgroundColor: primary,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Expanded(
                                                    child: CustomText(
                                                      text:
                                                          "Pickup • ${request.distanceToPickupKm ?? 0} km away",
                                                      color: primary,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  CustomText(
                                                    text:
                                                        "~${request.etaToPickupMin ?? 0} mins",
                                                    color: secondary,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    wordSpacing: 1,
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 10),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  left: 35.0,
                                                ),
                                                child: CustomText(
                                                  text:
                                                      request.pickupName ??
                                                      "Unknown",
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.bold,
                                                  fontFamily: para,
                                                  overflow:
                                                      TextOverflow.visible,
                                                  wordSpacing: 2,
                                                  textAlign: TextAlign.justify,
                                                ),
                                              ),
                                              const SizedBox(height: 15),
                                              Row(
                                                children: [
                                                  Container(
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      border: Border.all(
                                                        color:
                                                            bgColorForContainers,
                                                        width: 4,
                                                      ),
                                                    ),
                                                    padding:
                                                        const EdgeInsets.all(2),
                                                    child: CircleAvatar(
                                                      radius: 6,
                                                      backgroundColor: primary,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Expanded(
                                                    child: CustomText(
                                                      text:
                                                          "Dropoff • ${request.tripDistanceKm ?? 0} km trip",
                                                      color: primary,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  CustomText(
                                                    text:
                                                        "~${request.tripDurationMin ?? 0} mins",
                                                    color: secondary,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    wordSpacing: 1,
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 10),

                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  left: 35.0,
                                                ),
                                                child: CustomText(
                                                  text:
                                                      request.destinationName ??
                                                      "Unknown",
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.bold,
                                                  fontFamily: para,
                                                  overflow:
                                                      TextOverflow.visible,
                                                  wordSpacing: 2,
                                                  textAlign: TextAlign.justify,
                                                ),
                                              ),

                                              // fare
                                              const SizedBox(height: 15),
                                              Row(
                                                children: [
                                                  Container(
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      border: Border.all(
                                                        color:
                                                            bgColorForContainers,
                                                        width: 4,
                                                      ),
                                                    ),
                                                    padding:
                                                        const EdgeInsets.all(2),
                                                    child: CircleAvatar(
                                                      radius: 6,
                                                      backgroundColor: primary,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  CustomText(
                                                    text: "Offered Price ",
                                                    color: primary,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 10),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  left: 35.0,
                                                ),
                                                child: CustomText(
                                                  text:
                                                      "NPR ${request.price ?? 0}",
                                                  color: Colors.green,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 18,
                                                  fontFamily: para,
                                                  overflow:
                                                      TextOverflow.visible,
                                                  wordSpacing: 2,
                                                  letterSpacing: 2,
                                                  textAlign: TextAlign.justify,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        SizedBox(
                                          height: 90,
                                          child: Center(
                                            child: ListView.builder(
                                              shrinkWrap: true,
                                              scrollDirection: Axis.horizontal,
                                              itemCount: 3,
                                              itemBuilder: (context, i) => Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8.0,
                                                    ),
                                                child: Container(
                                                  width: 100,
                                                  decoration: BoxDecoration(
                                                    color: bgColorForContainers,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          16,
                                                        ),
                                                  ),
                                                  child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Icon(
                                                        iconList[i].icon,
                                                        color: primary,
                                                        size: 25,
                                                      ),
                                                      const SizedBox(height: 5),
                                                      CustomText(
                                                        text:
                                                            iconList[i].text ??
                                                            '',
                                                        color: secondary,
                                                        fontSize: 14,
                                                      ),
                                                      const SizedBox(height: 5),
                                                      CustomText(
                                                        // Uses `request` and
                                                        // the outer `index`
                                                        // directly instead of
                                                        // state.selectedIndex,
                                                        // which is only set
                                                        // once a card has
                                                        // been tapped and was
                                                        // the source of the
                                                        // null-check crash.
                                                        text: i == 0
                                                            ? "E-Tempo"
                                                            : i == 1
                                                            ? "${(request.tripDistanceKm ?? 0) + (request.distanceToPickupKm ?? 0)} km"
                                                            : "${(request.etaToPickupMin ?? 0) + (request.tripDurationMin ?? 0)} min",
                                                        color: Colors.black,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 14,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        Row(
                                          children: [
                                            CustomButton(
                                              onPressed: () {
                                                final id = request.requestId;
                                                if (id == null) return;
                                                context
                                                    .read<NotificationBloc>()
                                                    .add(
                                                      RideRequestExpiredEvent(
                                                        id,
                                                      ),
                                                    );
                                              },
                                              btnName: "Decline",
                                              width:
                                                  MediaQuery.of(
                                                    context,
                                                  ).size.width *
                                                  0.3,
                                              height: 60,
                                              radius: 50,
                                            ),
                                            const Spacer(),
                                            CustomButton(
                                              onPressed: () {
                                                final id = request.requestId;
                                                if (id == null) return;
                                                context
                                                    .read<NotificationBloc>()
                                                    .add(
                                                      AcceptRideRequestEvent(
                                                        id,
                                                      ),
                                                    );
                                              },
                                              btnName: "Accept",
                                              width:
                                                  MediaQuery.of(
                                                    context,
                                                  ).size.width *
                                                  0.3,
                                              height: 60,
                                              radius: 50,
                                            ),
                                          ],
                                        ),
                                      ],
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
            )
          : const SizedBox(),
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
