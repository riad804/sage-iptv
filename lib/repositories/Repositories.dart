import 'package:dio/dio.dart';
import 'package:mobile/models/activity/activity_response.dart';
import 'package:mobile/models/categories/category_response.dart';
import 'package:mobile/models/channels/channel_response.dart';
import 'package:mobile/models/favourites/check_favourite_response.dart';
import 'package:mobile/models/favourites/status_response.dart';
import 'package:mobile/models/login/login_response.dart';
import 'package:mobile/models/playlist/playlist_response.dart';
import 'package:mobile/models/playlist/update_response.dart';
import 'package:mobile/models/register/register_response.dart';

class Repositories {
  final String apiKey =
      "TUxrbTF1NWRNWGoxdnQ4V1htWHFWcTRYTC93d1puQVhYS1VYcmhxUnBaTEk0UDRKZnpsTWh5QzQ0dElwTWxUZE5td1hBd0ZzQ3JqeVB3RVRDVjUrVjNacE1JYTlKRTJDSGo3NHNSSTUxaFE9";

  static String baseUrl = "https://www.sageiptv.co";

  final Dio _dio = Dio();

  //urls
  var loginUrl = "$baseUrl/checkLogin";
  var registerUrl = "$baseUrl/apiRegisterUser";
  var categoriesUrl = "$baseUrl/categories";
  var channelsUrl = "$baseUrl/channels";
  var searchUrl = "$baseUrl/search";
  var activityUrl = "$baseUrl/isActivated";

  //playlists
  var playListViewUrl = "$baseUrl/apilists/view";
  var playListAddUrl = "$baseUrl/apilists/add";
  var playListEditUrl = "$baseUrl/apilists/edit";
  var playListDeleteUrl = "$baseUrl/apilists/delete";
  var playListRefreshUrl = "$baseUrl/apilists/refresh";

  var isFavouriteUrl = "$baseUrl/checkIfChannelIsInFavorites";
  var addFavouriteUrl = "$baseUrl/addToFavorites";
  var removeFavouriteUrl = "$baseUrl/removeFromFavorites";

  // app purchase status
  var appPurchaseStatusUrl = "$baseUrl/transactionStatus";

  Future<LoginResponse> login(email, password) async {
    try {
      Response response = await _dio.get("$loginUrl/$email/$password/$apiKey");
      return LoginResponse.fromJson(response.data);
    } catch (error, stacktrace) {
      print(error);
      return LoginResponse.withError("$error");
    }
  }

  Future<RegisterResponse> register(email, password, platform) async {
    try {
      Response response =
          await _dio.get("$registerUrl/$email/$password/$apiKey/$platform");
      return RegisterResponse.fromJson(response.data);
    } catch (error, stacktrace) {
      return RegisterResponse.withError("$error");
    }
  }

  Future<CategoryResponse> getCategories(token) async {
    try {
      Response response = await _dio.get("$categoriesUrl/$token/$apiKey");
      return CategoryResponse.fromJson(response.data);
    } catch (error, stacktrace) {
      return CategoryResponse.withError("$error");
    }
  }

  Future<ChannelResponse> getChannels(token, catId) async {
    try {
      Response response = await _dio.get("$channelsUrl/$token/$apiKey/$catId");
      return ChannelResponse.fromJson(response.data);
    } catch (error, stacktrace) {
      return ChannelResponse.withError("$error");
    }
  }

  Future<ChannelResponse> getChannelsBySearch(token, keyword) async {
    var url = Uri.encodeComponent(keyword);
    print(url);
    try {
      Response response = await _dio.get("$searchUrl/$token/$apiKey/$url");
      return ChannelResponse.fromJson(response.data);
    } catch (error, stacktrace) {
      return ChannelResponse.withError("$error");
    }
  }

  //subcription check
  Future<ActivityResponse> getActivity(token) async {
    try {
      Response response = await _dio.get("$activityUrl/$token/$apiKey");
      return ActivityResponse.fromJson(response.data);
    } catch (error, stacktrace) {
      return ActivityResponse.withError("$error");
    }
  }

  //playlists
  Future<PlayListResponse> getPlaylist(token) async {
    try {
      Response response = await _dio.get("$playListViewUrl/$token/$apiKey");
      return PlayListResponse.fromJson(response.data);
    } catch (error, stacktrace) {
      return PlayListResponse.withError("$error");
    }
  }

  Future<UpdateResponse> getPlaylistAdd(token, name, url) async {
    var nameEn = Uri.encodeComponent(name);
    try {
      Response response = await _dio.get(
        "$playListAddUrl/$token/$apiKey/$nameEn",
        queryParameters: {
          'url': url,
        },
      );
      return UpdateResponse.fromJson(response.data);
    } catch (error, stacktrace) {
      return UpdateResponse.withError("$error");
    }
  }

  Future<UpdateResponse> getPlaylistEdit(token, id, name, url) async {
    var nameEn = Uri.encodeComponent(name);
    try {
      Response response = await _dio.get(
        "$playListEditUrl/$token/$apiKey/$id/$nameEn",
        queryParameters: {
          'url': url,
        },
      );
      return UpdateResponse.fromJson(response.data);
    } catch (error, stacktrace) {
      return UpdateResponse.withError("$error");
    }
  }

  Future<UpdateResponse> getPlaylistDelete(token, id) async {
    try {
      Response response =
          await _dio.get("$playListDeleteUrl/$token/$apiKey/$id");
      return UpdateResponse.fromJson(response.data);
    } catch (error, stacktrace) {
      return UpdateResponse.withError("$error");
    }
  }

  Future<UpdateResponse> getPlaylistRefresh(token, id) async {
    BaseOptions options = new BaseOptions(
      connectTimeout: 300000,
      receiveTimeout: 300000,
    );
    Dio _dio = Dio(options);
    try {
      Response response =
      await _dio.get("$playListRefreshUrl/$token/$apiKey/$id");
      print(response);
      return UpdateResponse.fromJson(response.data);
    } catch (error, stacktrace) {
      print(error);
      return UpdateResponse.withError("$error");
    }
  }

  //favourites
  Future<CheckFavouriteResponse> checkFavourite(token, title) async {
    var titleEn = Uri.encodeComponent(title);
    try {
      Response response = await _dio.get("$isFavouriteUrl/$token/$apiKey/$titleEn");
      return CheckFavouriteResponse.fromJson(response.data);
    } catch (error, stacktrace) {
      return CheckFavouriteResponse.withError("$error");
    }
  }

  Future<StatusResponse> addFavourite(token, title) async {
    var titleEn = Uri.encodeComponent(title);
    try {
      Response response = await _dio.get("$addFavouriteUrl/$token/$apiKey/$titleEn");
      return StatusResponse.fromJson(response.data);
    } catch (error, stacktrace) {
      return StatusResponse.withError("$error");
    }
  }

  Future<StatusResponse> removeFavourite(token, title) async {
    var titleEn = Uri.encodeComponent(title);
    try {
      Response response = await _dio.get("$removeFavouriteUrl/$token/$apiKey/$titleEn");
      return StatusResponse.fromJson(response.data);
    } catch (error, stacktrace) {
      return StatusResponse.withError("$error");
    }
  }

  // app purchase status
  Future<StatusResponse> appPurchaseStatus(token) async {
    try {
      _dio.options.headers["apiKey"] = apiKey;
      _dio.options.headers["token"] = token;
      Response response = await _dio.post("$appPurchaseStatusUrl");
      return StatusResponse.fromJson(response.data);
    } catch (error, stacktrace) {
      return StatusResponse.withError("$error");
    }
  }
}
