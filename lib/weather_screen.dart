import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/model.dart';
import 'package:weather_app/theme.dart';
import 'package:http/http.dart' as http;

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  String cityName = "Kannur";
  String countryName = "India";
  String apiKey = "807212343cd345063b56be4ab3132595";

  late Future<WeatherForecast> futureWeatherData;

  // late WeatherForecast weatherData;
  Future<WeatherForecast> watherApiCall() async {
    final url = Uri.parse(
      "https://api.openweathermap.org/data/2.5/forecast?q=$cityName,$countryName&appid=$apiKey",
    );

    try {
      final response = await http
          .get(url)
          .timeout(
            const Duration(seconds: 10), // prevent infinite wait
            onTimeout: () {
              throw Exception("Request to weather API timed out");
            },
          );

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> jsonData = jsonDecode(response.body);
          return WeatherForecast.fromJson(jsonData);
        } catch (e) {
          throw Exception("Failed to parse weather data: $e");
        }
      } else if (response.statusCode == 401) {
        throw Exception("Invalid API key. Please check your credentials.");
      } else if (response.statusCode == 404) {
        throw Exception("City not found: $cityName, $countryName");
      } else {
        throw Exception(
          "Weather API error: ${response.statusCode} → ${response.reasonPhrase ?? 'Unknown error'}",
        );
      }
    } on http.ClientException catch (e) {
      throw Exception("Network error: $e");
    } on FormatException catch (e) {
      throw Exception("Invalid JSON format: $e");
    } on Exception {
      rethrow; // Pass already thrown exceptions upward
    }
  }

  @override
  void initState() {
    super.initState();
    futureWeatherData = watherApiCall();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<CustomTheme>(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            // Toggle theme
            themeProvider.isLightTheme = !themeProvider.isLightTheme;
          },
          icon: Icon(
            themeProvider.isLightTheme
                ? Icons.dark_mode_outlined
                : Icons.light_mode_outlined,
          ),
        ),
        title: const Text(
          "Weather App",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                futureWeatherData = watherApiCall();
              });
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder(
        future: futureWeatherData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child:
                  CircularProgressIndicator.adaptive(), // adapthing with operating system android/ios
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text("No data available"));
          }
          WeatherForecast weatherData = snapshot.data!;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                mainCard(weatherData),
                const SizedBox(height: 20),
                weatherForcastWidget(weatherData),
                const SizedBox(height: 20),
                additionalInformation(weatherData),
              ],
            ),
          );
        },
      ),
    );
  }

  Column additionalInformation(WeatherForecast weatherData) {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            "Additional Information",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(height: 16),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              children: [
                Icon(Icons.water_drop),
                SizedBox(height: 8),
                Text("Humidity"),
                SizedBox(height: 8),
                Text("${weatherData.list[0].main.humidity}"),
              ],
            ),
            Column(
              children: [
                Icon(Icons.air),
                SizedBox(height: 8),
                Text("Wind Speed"),
                SizedBox(height: 8),
                Text("${weatherData.list[0].wind.speed}"),
              ],
            ),
            Column(
              children: [
                Icon(Icons.beach_access),
                SizedBox(height: 8),
                Text("Pressure"),
                SizedBox(height: 8),
                Text("${weatherData.list[0].main.pressure}"),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget weatherForcastWidget(WeatherForecast weatherData) {
    return Column(
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            "Hourly Forcast",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            shrinkWrap: true,
            itemBuilder: (context, index) {
              final date = DateTime.parse(weatherData.list[index + 1].dtTxt);
              return Card(
                elevation: 6,
                child: Container(
                  width: 100,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          DateFormat('j').format(date).toString(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Icon(
                        weatherData.list[index + 1].weather[0].main ==
                                    "Clouds" ||
                                weatherData.list[index + 1].weather[0].main ==
                                    "Rain"
                            ? Icons.cloud
                            : Icons.sunny,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text("${weatherData.list[index + 1].main.temp}"),
                    ],
                  ),
                ),
              );
            },
            separatorBuilder: (context, index) => const SizedBox(width: 5),
            itemCount: weatherData.list.length - 1,
          ),
        ),
      ],
    );
  }

  Widget mainCard(WeatherForecast weatherData) {
    return Row(
      children: [
        Expanded(
          child: Card(
            //color: const Color.fromARGB(255, 85, 70, 88).withOpacity(0.3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 10,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        "${weatherData.list[0].main.temp}K",
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(
                        weatherData.list[0].weather[0].main == "Clouds" ||
                                weatherData.list[0].weather[0].main == "Rain"
                            ? Icons.cloud
                            : Icons.sunny,
                        size: 64,
                      ),
                      Text(
                        weatherData.list[0].weather[0].main,
                        style: const TextStyle(fontSize: 20),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
