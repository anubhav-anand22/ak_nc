import 'package:ak_nc/utils/models/scrapper_basic_obj.dart';
import 'package:flutter/material.dart';
import 'package:ak_nc/utils/scrappers/main.dart';

class InfoScreen extends StatefulWidget {
  final Scrapper_basic_obj simpleInitData;

  const InfoScreen({super.key, required this.simpleInitData});

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Text("info"),
          Hero(
            tag: widget.simpleInitData.thumbnail,
            child: Image.network(
              widget.simpleInitData.thumbnail,
              fit: BoxFit.cover,
              width: 300,
            ),
          ),
          IconButton(
            icon: Icon(Icons.close),
            onPressed: () {
              scrappers[widget.simpleInitData.scrapperNCType]![widget
                      .simpleInitData
                      .scrapperId]
                  ?.getInfoPageData(widget.simpleInitData.link);
            },
          ),
        ],
      ),
    );
  }
}
