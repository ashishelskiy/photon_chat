import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:convert';

Socket?   PHOTONSOCK;
Function? ONDATAINCOME;
Function? ONDATAERROR;
final     IPCONTROLLER = TextEditingController( text:'192.168.2.210:12340');

//  startSocketCommunication( {required OnData( String DATA )} ) async
void
startSocketCommunication() async
{
  try
  {
    // Connect to the server on a specific IP address and port
    List<String> list = IPCONTROLLER.text.split( ':' );
    String host = list.length > 0 ?            list[0]   : '192.168.2.210';
    int    port = list.length > 1 ? int.parse( list[1] ) : 12345;

    print('Connecting to: $host:$port');

    if ( PHOTONSOCK != null ) PHOTONSOCK!.destroy();

    Socket socket = await Socket.connect( host,port );

    PHOTONSOCK = socket;
    print( 'Connected to: ${socket.remoteAddress.address}:${socket.remotePort}' );

    socket.listen
    (
      ( List<int> data )
      {
       String response = "";
       try
       {
        response = utf8.decode( data,allowMalformed:true );
       }
       catch ( e )
       {
         print( 'utf8 exception: $e' );
         return;
       }

       print( 'Received: $response' );
       if ( ONDATAINCOME != null ) Function.apply( ONDATAINCOME!, [response] );
      }

    , onDone        : () { if ( ONDATAERROR != null ) Function.apply( ONDATAERROR!,['Сервер закрыл соединение'] );socket.destroy(); }
    , onError       : (e){ if ( ONDATAERROR != null ) Function.apply( ONDATAERROR!,['$e'] ); }
    , cancelOnError : false

    );

  }
  catch ( e )
  {
   if ( ONDATAERROR != null ) Function.apply( ONDATAERROR!,['$e'] );
  }
}

/* Local variables: */
/*  coding: utf-8   */
/* end:             */
