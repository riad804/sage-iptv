
import 'activity.dart';

class ActivityResponse {
  final Activity activity;
  final String error;

  ActivityResponse(this.activity, this.error);

  ActivityResponse.fromJson(Map<String, dynamic> json)
      : activity = new Activity.fromJson(json),
        error = "";

  ActivityResponse.withError(String errorValue)
      : activity = Activity(),
        error = errorValue;
}
