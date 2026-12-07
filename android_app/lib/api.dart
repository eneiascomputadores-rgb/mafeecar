import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'config.dart';

class Api {
  static Future<String?> token() async => (await SharedPreferences.getInstance()).getString('token');
  static Future<void> saveToken(String token) async => (await SharedPreferences.getInstance()).setString('token', token);
  static Future<void> clearToken() async => (await SharedPreferences.getInstance()).remove('token');

  static Future<Map<String,dynamic>> request(String path, {String method='GET', Map<String,dynamic>? data, bool auth=true}) async {
    final uri=Uri.parse('${AppConfig.apiBaseUrl}$path');
    final headers=<String,String>{'Content-Type':'application/json','Accept':'application/json'};
    if (auth) {
      final t=await token();
      if (t!=null) headers['Authorization']='Bearer $t';
    }
    late http.Response response;
    if (method=='POST') {
      response=await http.post(uri,headers:headers,body:jsonEncode(data??{})).timeout(const Duration(seconds:20));
    } else {
      response=await http.get(uri,headers:headers).timeout(const Duration(seconds:20));
    }
    Map<String,dynamic> body;
    try { body=jsonDecode(response.body) as Map<String,dynamic>; } catch (_) { body={'error':'Resposta inválida do servidor.'}; }
    if (response.statusCode<200 || response.statusCode>=300) throw Exception(body['error']??'Erro HTTP ${response.statusCode}');
    return body;
  }
}
