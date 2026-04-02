import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/api/api_client.dart';
import '../data/models/user_model.dart'; 

class AuthProvider with ChangeNotifier {

  final formKey = GlobalKey<FormBuilderState>();
  

  final ApiClient _apiClient = ApiClient();

 
  UserModel? userModel;
  bool isLoading = false;


  AuthProvider() {
    loadData();
  }


  Future<void> loadData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString("userData");
    
    if (data != null) {
     
      dynamic decodedData = jsonDecode(data);
      userModel = UserModel.fromJson(decodedData);
      notifyListeners();
    } else {
      userModel = null;
    }
  }

  
  Future<bool> login() async {
   
    if (formKey.currentState?.saveAndValidate() ?? false) {
      isLoading = true;
      notifyListeners();

    
      final formData = formKey.currentState!.value;
      final username = formData['username'];
      final password = formData['password'];

   
      final response = await _apiClient.postData('/auth/login', {
        'username': username,
        'password': password,
      });

      isLoading = false;

    
      if (response.statusCode == 200 && response.data != null) {
   
        userModel = UserModel.fromJson(response.data);

        
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString("userData", jsonEncode(response.data));

        notifyListeners();
        return true; 
      } else {
        notifyListeners();
        return false; 
      }
    }
    return false; 
  }

  

  Future<void> logout() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove("userData"); 
    userModel = null;
    notifyListeners();
  }
}