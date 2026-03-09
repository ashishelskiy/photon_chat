import 'package:flutter/material.dart';
import 'dart:io';
import 'package:list_controller/list_controller.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:audioplayers/audioplayers.dart';
import './config.dart';
import './transport.dart';

List<String> CHATLINES = [];//List<String>.generate(10, (i) => 'Начало $i');

enum EAppAction { ABOUT, CONFIG, PROTECTIONSTATUS }

void main()
{
  runApp(const ChatApp());
}

class ChatApp extends StatelessWidget
{
  const ChatApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context)
  {
    return MaterialApp
     (
       title: 'Фотон чат'
     , theme: ThemeData
       (
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
       )
     , home: ScreenChat()
     );
  }
}

class ScreenChat extends StatefulWidget
{
  @override
  State<ScreenChat> createState() { return _ScreenChatState.instance; }
}

class _ScreenChatState extends State<ScreenChat>
{
 static final _ScreenChatState instance = _ScreenChatState._internal();

 final PostController     = TextEditingController();
 final m_focusNode        = FocusNode();
 final m_scrollController = ScrollController();

 //initialize variables in here
 _ScreenChatState._internal()
 {
 }

  @override
  void initState()
  {
   super.initState();
   _readStorage();

   ONDATAINCOME
   =
   ( String __data )
   {
    setState
    (
      ()
      {
       CHATLINES.add( __data );
       ScrollToBottom();
      }
    );

    if ( '${__data[0]}' == '>' ) AudioPlayer().play( AssetSource( 'audio/income.m4a' ) );
   };

   ONDATAERROR = ( String str ){ ErrorPopup( str ); };
  }

  Row TextWithIcon( IconData __idata,String __str )
  {
   return
    Row.new
    (
      children: <Widget>
      [
        Icon( __idata )
      , Text( __str )
      ]
    );
  }
  Future<void> AboutScreen() async
  {
    showAboutDialog
    (
      context            : context
    , applicationName    : 'Фотон-Чат'
    , applicationIcon    : Image.asset( "assets/images/icon.png" )
    , applicationVersion : '0.1'
    , children           :
      [
        Text
        (
          'Простейший клиент для обмена сообщениями.\n'
          'Разрабатывается в рамках проекта Фотон-А.'
        )
      ]
   );
  }

  Future<void> ConfigScreen() async
  {
   Navigator.of( context ).push( MaterialPageRoute(builder: (context)=>ScreenConfig()) );
  }

  Future<void> StatusPopup() async
  {
    final ScaffoldMessengerState scaffold = ScaffoldMessenger.of(context);
    final bool? result = await STORAGE.isCupertinoProtectedDataAvailable();

    scaffold.showSnackBar
    (
      SnackBar
      (
        content        : Text( 'Защита настроек: ' + (result != null && result ? 'в наличии' : 'ОТСУТСТВУЕТ') ),
        backgroundColor: result != null && result ? Colors.green : Colors.red,
      ),
    );
  }

  Future<void> ErrorPopup( String __ ) async
  {
   final scaffold = ScaffoldMessenger.of( context );

   print( 'Error: "$__"' );

   scaffold.showSnackBar
   (
    SnackBar
    (
      content        : Text( 'Ошибка: "$__"' ),
      backgroundColor: Colors.red,
    )
   );
  }

  String GetIconForDir( String __cur,String? __prev )
  {
   String dircur  = '${__cur[0]}';
   String dirprev = __prev != null ? '${__prev[0]}' : '?';
   if ( dirprev == dircur ) return "assets/images/unkdir.png";
   if ( dircur == '>' )     return "assets/images/income.png";
   if ( dircur == '<' )     return "assets/images/outcome.png";
   return                          "assets/images/unkdir.png";
  }

  Color GetColorForDir( String __ )
  {
   Color color;
   if ( '${__[0]}' == '>' )  color = Color(0xffbafeff);
    else
    if ( '${__[0]}' == '<' ) color = Color(0xff87deaa);
    else                     color = Color(0xfff2f2f2);

   return color;
  }

  Future<void> _readStorage() async
  {
   String addr = await STORAGE.read( key: "photonaddr" ) ?? "";
   if ( !addr.isEmpty ) print('storage addr: $addr');
   else
   {
    addr = "91.184.247.249:12340";
    print('storage addr: {N/A}, set: "$addr"');

    await STORAGE.write( key: "photonaddr", value: "$addr");
   }

  IPCONTROLLER.text = addr;
//   startSocketCommunication( OnData:(String __data){ OnDataCallback(__data); } );
  startSocketCommunication();
 }

  void
  ScrollToBottom()
  {
   m_scrollController.jumpTo( m_scrollController.position.maxScrollExtent );
  }

  @override
  Widget build(BuildContext context)
  {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold
    (
      appBar: AppBar
      (
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary
        // Here we take the value from the ScreenChat object that was created by
        // the App.build method, and use it to set our appbar title.
      , title: const Text( 'Фотон чат' )
      , leading: Padding(
                          padding: const EdgeInsets.all(8.0)
                        , child:   Image.asset( "assets/images/icon.png" )
                        )
      , actions: <Widget>
        [
         PopupMenuButton<EAppAction>
         (
           key: const Key('popup_menu')
         , onSelected: (action)
           {
             switch (action)
             {
              case EAppAction.ABOUT            : AboutScreen();
              case EAppAction.CONFIG           : ConfigScreen();
              case EAppAction.PROTECTIONSTATUS : StatusPopup();
             }
           }
         , itemBuilder: (BuildContext context) => <PopupMenuEntry<EAppAction>>
           [
             PopupMenuItem
             (
               key   : Key( 'config')
             , value : EAppAction.CONFIG
             , child : TextWithIcon( Icons.settings,'Конфигурация' )
             )
           , PopupMenuItem
             (
               key   : Key( 'about')
             , value : EAppAction.ABOUT
             , child : TextWithIcon( Icons.android,'О программе' )
             )
           , PopupMenuItem
             (
               key   : Key('is_protected_data_available')
             , value : EAppAction.PROTECTIONSTATUS
             , child : Text('Проверка защиты настоек')
             )
           ]
         )
        ]
      )
    , body: Center
      (
        // Center is a layout widget. It takes a single child and positions it
        // in the middle of the parent.
        child: Column
        (
          // Column is also a layout widget. It takes a list of children and
          // arranges them vertically. By default, it sizes itself to fit its
          // children horizontally, and tries to be as tall as its parent.
          //
          // Column has various properties to control how it sizes itself and
          // how it positions its children. Here we use mainAxisAlignment to
          // center the children vertically; the main axis here is the vertical
          // axis because Columns are vertical (the cross axis would be
          // horizontal).
          //
          // TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
          // action in the IDE, or press "p" in the console), to see the
          // wireframe for each widget.
          mainAxisAlignment: MainAxisAlignment.center
        , children:
          [
            Expanded
            (
             child:
                ListView.builder
                (
                  controller : m_scrollController
                , itemBuilder: ( context,index )
                  {
                   if (index >= CHATLINES.length ) return null;

                   return
                    ColoredBox
                    (
                      color: GetColorForDir( CHATLINES[index] )
                    , child:
                       Row
                       (
                         crossAxisAlignment : CrossAxisAlignment.center
                       , mainAxisAlignment  : MainAxisAlignment.start
                       , children           : <Widget>
                         [
                           Image.asset( GetIconForDir( CHATLINES[index],index > 0 ? CHATLINES[index - 1] : null ) )
                         , Text( CHATLINES[index].substring( 1 ) )
                         ]
                       )
                    );
                  }
                ) // listview.builder
            ) // Expanded
          , TextField
            (
//               maxLines  : 2
              controller: PostController
            , decoration: InputDecoration
              (
                border  : OutlineInputBorder()
              , hintText: 'Ввод текста'
              )
            , keyboardType : TextInputType.text
            , focusNode    : m_focusNode
            , onSubmitted  : (value)
              {
               if ( PHOTONSOCK != null )
               {
                PHOTONSOCK?.write( value + '\n' );
               }

               PostController.text = '';
               print('onSubmitted: $value');
             }
            , autofocus         : true
            , onEditingComplete : (() => m_focusNode.requestFocus())
            , onChanged         : (value)
              {
//                print('onChanged');
              }
            )
           ]
        )
      )
      // floatingActionButton : FloatingActionButton
      // (
      //   onPressed : _incrementCounter
      // , tooltip   : 'Increment'
      // , child     : const Icon(Icons.add)
      // ) // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}

/* Local variables: */
/*  coding: utf-8   */
/* end:             */
