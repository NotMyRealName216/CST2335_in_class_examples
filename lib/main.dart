import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, //this hides the debug banner
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;
  var isChecked = false;
  var myFontSize = 0.0;
  late TextEditingController _controller; //late means promise to initialize it later

  //you're visible
  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(); //doing your promise to initialize
  }

  //you are being removed
  @override
  void dispose() {
    super.dispose();
    //free memory:
    _controller.dispose();
  }


  void _incrementCounter() {
    setState(() {
      // This call to setState tells the Flutter framework that something has
      // changed in this State, which causes it to rerun the build method below
      // so that the display can reflect the updated values. If we changed
      // _counter without calling setState(), then the build method would not be
      // called again, and so nothing would appear to happen.
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
   // return Scaffold(   //for the whole page
     //   bottomNavigationBar: BottomNavigationBar(
       //     onTap: (itemIndex){
         //     if(itemIndex == 0)
           //   {
                //you clicked "Camera"
             // }
             // if(itemIndex == 1)
             // {
                //you clicked "Phone"
             // }
           // },
           // items: [
            //  BottomNavigationBarItem( icon: Icon(Icons.camera), label: 'Camera'  ),
             // BottomNavigationBarItem( icon: Icon(Icons.add_a_photo  ), label: 'Phone' ),
           // ]),


        drawer:Column(

            children:[
              Text("page 1", style: TextStyle(backgroundColor: Colors.white),),
              Text("Page 2", style: TextStyle(backgroundColor: Colors.white),)
            ]),

        appBar: AppBar(
          actions: [
            OutlinedButton(onPressed: (){  }, child: Image.asset("images/algonquin.jpg")),
            OutlinedButton(onPressed: (){  }, child: Text("Exit")) ],

          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          // Here we take the value from the MyHomePage object that was created by
          // the App.build method, and use it to set our appbar title.
          title: Text("Put anything here"),
        ),
        body: Center(
          child:
          Padding(padding: EdgeInsets.fromLTRB(100, 0, 100, 0),
              child:
              Column(
                  crossAxisAlignment:CrossAxisAlignment.start,

                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: <Widget>[


                    Text("BROWSE CATEGORIES", style: TextStyle(fontSize: 50.0, color: Colors.deepOrange ),),
                    Text("Ingredient list"),
                    Spacer(),
                    Row(mainAxisAlignment: MainAxisAlignment.start,
                      children: [Icon(Icons.ac_unit_sharp), Text("one stick of butter"),],),

                    Row(mainAxisAlignment: MainAxisAlignment.start,
                      children: [Icon(Icons.ac_unit_sharp), Text("sugar"),],),


                    Row(mainAxisAlignment: MainAxisAlignment.start,
                      children: [Icon(Icons.ac_unit_sharp), Text("flour"),],),


                    Row(mainAxisAlignment: MainAxisAlignment.start,
                      children: [Icon(Icons.ac_unit_sharp), Text("choicolate"),],),
                    Spacer(),
                    CircleAvatar(
                        backgroundImage: AssetImage('images/algonquin.jpg'),
                        radius:20
                    )
                  ])

          ),
        )
    );
  }

  void buttonClicked()
  {

  }
}