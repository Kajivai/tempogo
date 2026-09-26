import 'package:tempogo/core/network/dio_http.dart';
import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/core/utils/api_const.dart';
import 'package:tempogo/core/utils/local_storage.dart';
import 'package:tempogo/features/home_screen/bloc/home_event.dart';
import 'package:tempogo/features/home_screen/model/location_search_model.dart';
import 'package:tempogo/features/home_screen/model/ride_request_response_model.dart';
import 'package:tempogo/features/home_screen/model/route_request_model.dart';
import 'package:tempogo/features/home_screen/model/route_respond_model.dart';
import 'package:tempogo/features/home_screen/service/home_service.dart';

class HomeServiceImpl extends HomeService {
  final DioHttp dioHttp;
  HomeServiceImpl(this.dioHttp);

  @override
  Future<ApiResponse<List<LocationSearchModel>>> getPlaceName(
    String locationName,
  ) async {
    final response = await dioHttp.getRouting(searchText: locationName);

    return ApiResponse<List<LocationSearchModel>>(
      success: response.success,
      message: response.message,
      type: response.type,
      data: response.data != null
          ? (response.data as List)
                .map((e) => LocationSearchModel.fromJson(e))
                .toList()
          : null,
    );
  }

  @override
  Future<ApiResponse<RouteRespondModel>> getCoordinates(
    RouteRequestModel points,
  ) async {
    final response = await dioHttp.post(
      url: "${ApiConst.getCoordinates}",
      data: points.toJson(),
    );

    return ApiResponse<RouteRespondModel>(
      success: response.success,
      message: response.message,
      type: response.type,
      data: response.data != null
          ? RouteRespondModel.fromJson(response.data)
          : null,
    );
  }

  @override
  Future<ApiResponse<RideRequestResponseModel>> requestRide(
    RouteRequestModel requestInfo,
  ) async {
    final response = await dioHttp.post(
      url: ApiConst.requestRide,
      token: await LocalStorage.getString(LocalStorage.token),
      data: requestInfo.toJson(),
    );
    return ApiResponse<RideRequestResponseModel>(
      success: response.success,
      message: response.message,
      data: response.data != null
          ? RideRequestResponseModel.fromJson(response.data)
          : null,
    );
  }

  @override
  Future<ApiResponse<String>> cancelRide(String reqId) async {
    final response = await dioHttp.post(
      url: ApiConst.cancelRide,
      token: await LocalStorage.getString(LocalStorage.token),
      data: {"request_id": reqId},
    );
    return ApiResponse<String>(
      success: response.success,
      message: response.message,
    );
  }
}
