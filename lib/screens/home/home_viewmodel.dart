import 'dart:convert';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:nclima_fixed/helper/getx_helper.dart';
import 'package:nclima_fixed/helper/global_variables.dart';
import 'package:nclima_fixed/screens/home/weather_model.dart';
import 'package:http/http.dart' as http;

class HomeViewModel extends GetxController{
  Rx<WeatherModel> weatherModel = WeatherModel().obs;
  RxString location = 'Islamabad, Pakistan'.obs;

  @override
  void onReady(){
    getLastLocationAndUpdate();
    super.onReady();
  }

  getLastLocationAndUpdate(){
    location.value = GetStorage().read('lastLocation') ?? 'Islamabad, Pakistan';

    var data = GetStorage().read(location.value) ?? <String,dynamic>{};
    weatherModel.value = WeatherModel.fromJson(data);

    getWeatherUpdate();
  }

  getWeatherUpdate() async {
    try{
      Map<String, String> header = {
        'Contect-Type': 'application/json',
        'Accept':'application/json',
      };

      //Url
      String url = 'https://api.openweathermap.org/data/2.5/weather';
      Map<String,String> params = {
        'appid' : 'e49da1e7ff27e5b66305d0eebb2e562c',
        'q' : location.value,
        'units' : 'metric'
      };

      Uri uriValue = Uri.parse(url).replace(queryParameters: params);

      GlobalVariables.showLoader.value = true;
      http.Response response = await http.get(uriValue,headers: header);
      Map<String,dynamic> parsedJson = jsonDecode(response.body);
      GlobalVariables.showLoader.value = false;

      if(parsedJson['cod'] == 200){
        weatherModel.value = WeatherModel.fromJson(parsedJson);
        GetStorage().write(location.value, parsedJson);
        GetXHelper.showSnackbar(message: 'Weather update successfully.');
      }
      else{
        GetXHelper.showSnackbar(message: 'Something went wrong.');
      }

    }catch(e){
      GetXHelper.showSnackbar(message: e.toString());
    }
  }

  String getCurrentDate(){
    String date = '';
    DateTime dateTime = DateTime.now();
    date = DateFormat("EEEE | MMM dd").format(dateTime);

    return date;
  }
}