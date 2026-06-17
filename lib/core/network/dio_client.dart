import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:web2/core/services/shared_pref.dart';
//هذا الملف هو اللي يجهز لنا مكتبة Dio (المسؤولة عن الاتصالات بالسيرفر).
// بدل ما كل مرة نكتب الرابط الأساسي للسيرفر والوقت، نجهز المندوب هنا بمواصفات ثابتة يطبقها على كل الطلبات.

class DioClient {
  late Dio dio;

  DioClient() {
    dio = Dio(
      BaseOptions(
        baseUrl:
            'https://medicalhouse-ye.net/api/', //هذا الرابط الأساسي (السيرفر) اللي كل الطلبات بتروح له تلقائياً
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        headers: {'Accept': 'application/json'},
      ),
    );
    // لملف زي الحارس يتحقق من اي طلب يروح للسيرفر هل هو مصرح او لا وكمان يضيف التوكن في الهيدراذا الطلب يحتاج توكن
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.extra['no-auth'] == true) {
            return handler.next(options);
          }

          final String? token = await SharedPrefsService.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (e, handler) async {
          return handler.next(e);
        },
      ),
    );
  }
}
