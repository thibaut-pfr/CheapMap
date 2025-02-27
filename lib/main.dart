import 'package:cheap_map/third_page.dart';
import 'package:flutter/material.dart';
import 'home_page.dart';
import 'map.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(

        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(),
        '/second' : (context) => const SecondPage(),
        '/third' : (context) => const ThirdPage(),
      },
      //home: const HomePage(/*title: 'Flutter Demo Home Page'*/),
    );
  }
}