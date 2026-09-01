import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tempogo/core/utils/color.dart';
import 'package:tempogo/core/utils/helper.dart';
import 'package:tempogo/core/utils/status_util.dart';
import 'package:tempogo/features/home_screen/bloc/home_bloc.dart';
import 'package:tempogo/features/home_screen/bloc/home_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          color: white,
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          child: BlocConsumer<HomeBloc, HomeState>(
            builder: (context, state) {
              return Stack(
                children: [
                  state.status == StatusUtil.loading
                      ? backdropfilter(context)
                      : const SizedBox(),
                ],
              );
            },
            listener: (context, state) {},
          ),
        ),
      ),
    );
  }
}
