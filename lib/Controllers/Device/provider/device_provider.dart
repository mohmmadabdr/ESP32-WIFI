import 'package:get/get.dart';

import '../../../Core/Helper/api_helper.dart';
import '../../../Core/Resource/endpoint_management.dart';
import '../../../Features/Device/device.dart';

class DeviceProvider extends DisposableInterface {
  final ApiHelper _api = ApiHelper();

  Future<ReadingModel> getReading(String ip) async {
    final res = await _api.getRequest(host: ip, path: EndPoint.data);
    if (res is! Map) {
      throw ApiException(message: 'Unexpected reading format', statusCode: 200, rawBody: '$res');
    }
    return ReadingModel.fromJson(Map<String, dynamic>.from(res));
  }
}
