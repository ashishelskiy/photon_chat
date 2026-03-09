import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import './transport.dart';

final STORAGE = const FlutterSecureStorage();

class Config
{
 static final Config instance = Config._internal();

 // passes the instantiation to the instance object
 factory Config() => instance;

 //initialize variables in here
 Config._internal()
 {
 }

 // //short getter for my variable
 // String get ServAddr => m_servaddr;
 //
 // //short setter for my variable
 // set ServAddr( String SRC ) => m_servaddr = SRC;

} /* class Config */

class ScreenConfig extends StatefulWidget
{
  @override
  _ScreenConfigState createState() => _ScreenConfigState();
}

class _ScreenConfigState extends State<ScreenConfig>
{
  @override
  Widget build(BuildContext context)
  {
    return Scaffold
    (
      appBar: AppBar
      (
        title: const Text( 'Конфигурация' )
      , backgroundColor: Colors.blueAccent)
      , body: Center
        (
         child:
          Column
          (
            mainAxisAlignment: MainAxisAlignment.center
          , children:
            [
              Row
              (
               children:
               [
                 Padding
                 (
                   padding: const EdgeInsets.all(1.0)
                 , child:   Image.asset( "assets/images/server.png" )
                 )
               , const Text
                 (
                  'Сервер:'
                 )
               , TextField
                 (
     //               initialValue : '192.167.2.210:12345'
                    controller   : IPCONTROLLER
                 ,  keyboardType : TextInputType.number
                 ,  decoration   : InputDecoration
                    (
                      border  : OutlineInputBorder()
                    , hintText: 'Адрес хоста'
                    )
                 ,  onSubmitted   : (value)
                    {
                     Future( (){ STORAGE.write( key: "photonaddr", value: "$value");} );
                     startSocketCommunication();
                    }
                 )
               , TextButton
                 (
                   style: TextButton.styleFrom
                   (
                     foregroundColor : Colors.blueAccent
                   , padding         : const EdgeInsets.all(16.0)
                   , textStyle       : const TextStyle(fontSize: 20)
                   )
                 , onPressed: ()
                   {
//                    Navigator.of( context ).push( MaterialPageRoute(builder: (context)=>ScreenChat()) );
                    startSocketCommunication();
                   }
                 , child: Text( 'Переподключиться' )
                 )
               ]
              ) // Row
            ]
          )
        )
    );
  }
}

/* Local variables: */
/*  coding: utf-8   */
/* end:             */
