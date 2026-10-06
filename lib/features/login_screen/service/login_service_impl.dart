import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:tempogo/core/network/dio_http.dart';
import 'package:tempogo/core/response/api_response.dart';
import 'package:tempogo/core/utils/api_const.dart';
import 'package:tempogo/features/login_screen/model/login_request_model.dart';
import 'package:tempogo/features/login_screen/model/login_respond_model.dart';
import 'package:tempogo/features/login_screen/service/login_service.dart';

class LoginServiceImpl extends LoginService {
  final DioHttp dioHttp;
  LoginServiceImpl(this.dioHttp);
  @override
  Future<ApiResponse<LoginRespondModel>> login(
    LoginRequestModel loginData,
  ) async {
    final response = await dioHttp.post(
      url: ApiConst.login,
      data: loginData.toJson(),
    );
    return ApiResponse<LoginRespondModel>(
      success: response.success,
      message: response.message,
      type: response.type,
      data: response.data != null
          ? LoginRespondModel.fromJson(response.data)
          : null,
    );
  }

  @override
  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount googleUser = await GoogleSignIn.instance
          .authenticate();

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await FirebaseAuth.instance
          .signInWithCredential(credential);

      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Error: ${e.code}');
      print(e.message);
      return null;
    } on GoogleSignInException catch (e) {
      print('Google Sign-In Error: ${e.code}');
      print(e.description);
      return null;
    } catch (e) {
      print('Error: $e');
      return null;
    }
  }
}
