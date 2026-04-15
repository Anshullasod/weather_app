import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:weather_app/Secrets.dart';
class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  Future<Map<String, dynamic>> getCurrentWeather() async {
    try {
      String CityName = 'London';
      final result = await http.get(
        Uri.parse(
          'https://api.openweathermap.org/data/2.5/forecast?q=$CityName&APPID=$openWeatherAPIKey',
        ),
      );
      final data = jsonDecode(result.body);
      if (data['cod'] != '200') {
        throw 'An unexpected error occurred';
      }
      return data;
    } catch (e) {
      throw e.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text('Weather App')),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              setState(() {});
            },
          ),
        ],
      ),
      body: FutureBuilder(
        future: getCurrentWeather(),
        builder: (context, asyncSnapshot) {
          if (asyncSnapshot.connectionState == ConnectionState.waiting) {
            return Center(child: const CircularProgressIndicator.adaptive());
          }
          if (asyncSnapshot.hasError) {
            return Center(child: Text(asyncSnapshot.error.toString()));
          }
          final data = asyncSnapshot.data!;
          final currenttemp = data['list'][0]['main']['temp'];
          final currentSky = data['list'][0]['weather'][0]['main'];
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            Text(
                              '$currenttemp K',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 30,
                              ),
                            ),
                            Icon(
                              currentSky == 'Clouds' || currentSky == 'Rain'
                                  ? Icons.cloud
                                  : Icons.sunny,
                              size: 36,
                            ),
                            Text(
                              '$currentSky',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Text(
                    'Weather Forecast',
                    style: TextStyle(fontSize: 24, color: Colors.white),
                  ),
                  HourlyForecast(data:data['list']),
                  Text(
                    'Additional Information',
                    style: TextStyle(fontSize: 24, color: Colors.white),
                  ),
                  Additionalinfo(data: data['list'][0]),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class HourlyForecast extends StatelessWidget {
  final List<dynamic> data;
  const HourlyForecast({super.key,required this.data});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140,
      child: Container(
        width: double.infinity,
        color: Colors.white12,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemBuilder: (context, index) {
            final hourlydata=data[index];
            final hourlytime=hourlydata['dt_txt'];
            final hourlytemp=hourlydata['main']['temp'];
            final hourlyweather=hourlydata['weather'][0]['main'];
            return SizedBox(
              width: 90,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      Text(
                        '$hourlytime ',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Icon( hourlyweather == 'Clouds' || hourlyweather == 'Rain'
                          ? Icons.cloud
                          : Icons.sunny, size: 15),
                      Text(
                       '$hourlytemp ',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
          itemCount: data.length,
        ),
      ),
    );
  }
}

class Additionalinfo extends StatelessWidget {
  final Map<String, dynamic> data;
  const Additionalinfo({super.key, required this.data});
  @override
  Widget build(BuildContext context) {
    final windspeed = data['wind']['speed'];
    final humidity = data['main']['humidity'];
    final pressure = data['main']['pressure'];
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            child: Column(
              children: [
                Icon(Icons.water_drop, size: 36),
                Text(
                  'Humidity',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
                Text(
                  '$humidity',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: SizedBox(
            child: Column(
              children: [
                Icon(Icons.wind_power, size: 36),
                Text(
                  'Wind Speed',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
                Text(
                  '$windspeed',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: SizedBox(
            child: Column(
              children: [
                Icon(Icons.beach_access, size: 36),
                Text(
                  'Pressure',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
                Text(
                  '$pressure',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
