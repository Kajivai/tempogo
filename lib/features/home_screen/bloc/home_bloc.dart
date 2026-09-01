import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tempogo/features/home_screen/bloc/home_event.dart';
import 'package:tempogo/features/home_screen/bloc/home_state.dart';
import 'package:tempogo/features/home_screen/service/home_service.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeService homeService;
  HomeBloc(this.homeService) : super(HomeState()) {}
}
