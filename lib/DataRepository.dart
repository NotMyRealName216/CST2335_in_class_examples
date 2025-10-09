
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'DataRepository.dart';

//StatefulWidget has variables, things can change
class OtherPage extends StatefulWidget //is an entire page
    {
  @override   //abstract from parent:
  OtherPageState createState()  => OtherPageState();
}


//declare what the state of the class is: setState()
class OtherPageState extends State<OtherPage>
{

  @override
  void initState() {
    super.initState();

  }


  //build function which draws our GUI
  @override
  Widget build(BuildContext context) {

    return Scaffold(
        appBar: AppBar(title: Text("Other Page")),
        body: Center( child:
        Column(mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Welcome ${DataRepository.firstName} to other page"),
              FilledButton(onPressed: () {

                Navigator.pop(context); //removed this page

              }, child: Text("Go back to first page")),

              ElevatedButton(onPressed: () async{
                //async, takes time to verify
                var itCan =  await canLaunch("http://www.algonquincollege.com");
                if(itCan)
                  launch("http://www.algonquincollege.com");
                else
                  showDialog(context: context,
                      builder: (context) => AlertDialog(
                          title:Text("can't launch http")));

              } , child:Text("Launch web page") ),





              ElevatedButton(onPressed: () async {
                //can throw parsing exception
                var URI = Uri.parse("tel://613-727-4723");

                launchUrl(URI);

              } , child:Text("Launch phone dialer") ),






              ElevatedButton(onPressed: () {
                launch("mailto://help@algonquincollege.com");
              } , child:Text("Launch email program") ),






              ElevatedButton(onPressed: () {
                launch("sms://613-727-4723");
              } , child:Text("Launch sms") )
            ])
        )

    );
  }
}