import 'package:dash/PendingUsersPage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AdminPanel extends StatelessWidget {
  final GlobalKey<NavigatorState> navigatorKey=GlobalKey<NavigatorState>();
   AdminPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 200,
            color: Colors.pink.shade100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Admin Panel",style: TextStyle(fontWeight: FontWeight.bold,fontSize:30,color: Colors.black),),
                Container(height: 20),

                TextButton(onPressed: () {
                }, child: Text("Pending Apartments",style: TextStyle(color: Colors.black),)
                ),
              ],
            ),
          ),
          Expanded(child: Navigator(
            key: navigatorKey,
            onGenerateRoute: (settings){
              return MaterialPageRoute(builder: (_)=>PendingUsersPage());
            },
          ))
        ],
      ),
    );
  }
}
