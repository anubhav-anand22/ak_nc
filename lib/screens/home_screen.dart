import 'package:ak_nc/utils/models/scrapper_basic_obj.dart';
import 'package:flutter/material.dart';
import '../utils/scrappers/manga/manga_park/main.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Home')),
      body: Center(
        child: ElevatedButton(
          onPressed:() async {
            // Action when button is pressed
            print('Button Pressed!');
            List<Scrapper_basic_obj> list = await CN_Class().search("isekai");

            for (var item in list ) {
              print(item.name);
              print(item.scrapperId);
              print(item.scrapperNCType);
              print(item.thumbnail);
              print(item.link);
              print("\n\n");
            }

            // You can also use Navigator.push() here
          },
          child: Text('Click Me'),
        ),
      ),
    );
  }
}
