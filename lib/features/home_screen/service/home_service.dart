import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/features/home_screen/bloc/home_event.dart';
import 'package:tempogo/features/home_screen/model/location_search_model.dart';
import 'package:tempogo/features/home_screen/model/ride_request_response_model.dart';
import 'package:tempogo/features/home_screen/model/route_request_model.dart';
import 'package:tempogo/features/home_screen/model/route_respond_model.dart';

abstract class HomeService {
  Future<ApiResponse<List<LocationSearchModel>>> getPlaceName(
    String locationName,
  );
  Future<ApiResponse<RouteRespondModel>> getCoordinates(
    RouteRequestModel points,
  );
  Future<ApiResponse<RideRequestResponseModel>> requestRide(
    RouteRequestModel requestInfo,
  );
  Future<ApiResponse<String>> cancelRide(String reqId);
}
