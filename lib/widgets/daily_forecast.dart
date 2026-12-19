import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/weather_model.dart';
import '../utils/weather_icons.dart';

class DailyForecast extends StatelessWidget {
  final List<ForecastDaily> daily;

  const DailyForecast({super.key, required this.daily});

  @override
  Widget build(BuildContext context) {
    if (daily.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'التوقعات الأسبوعية',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 10),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: daily.length,
          itemBuilder: (context, index) {
            final d = daily[index];
            final isToday = index == 0;
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              child: ListTile(
                leading: Icon(
                  weatherIcon(d.icon),
                  color: d.icon.endsWith('n') ? Colors.white70 : Colors.amberAccent,
                  size: 28,
                ),
                title: Text(
                  isToday ? 'اليوم' : DateFormat.EEEE('ar_SA').format(d.date),
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
                subtitle: Text(
                  '${d.tempMin.toStringAsFixed(0)}° / ${d.tempMax.toStringAsFixed(0)}°',
                  style: const TextStyle(color: Colors.white54, fontSize: 13),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${d.tempMax.toStringAsFixed(0)}°',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (d.pop > 0.2)
                      Text(
                        '${(d.pop * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: Colors.lightBlueAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}