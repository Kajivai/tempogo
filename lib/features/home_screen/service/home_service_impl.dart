import 'package:tempogo/core/network/dio_http.dart';
import 'package:tempogo/features/home_screen/service/home_service.dart';

class HomeServiceImpl extends HomeService {
  final DioHttp dioHttp;
  HomeServiceImpl(this.dioHttp);
}
