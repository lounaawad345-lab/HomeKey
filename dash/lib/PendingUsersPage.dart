import 'package:dash/AdminPanel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/user_cubit.dart';
import 'bloc/user_state.dart';

class PendingUsersPage extends StatefulWidget {
  @override
  _PendingUsersPageState createState() => _PendingUsersPageState();
}

class _PendingUsersPageState extends State<PendingUsersPage> {
  @override
  void initState() {
    super.initState();

      context.read<UserCubit>().fetchPendingUsers();

  }
  @override
  Widget build(BuildContext context) {
   return BlocListener<UserCubit,UserState>(
      listener: (context,state) {
        print("Current State: $state");
        if (state is UserLoggedOut) {
          // هذا الكود يضمن مسح كل الصفحات السابقة والذهاب للـ login
          Navigator.of(context).pushNamedAndRemoveUntil(
              'login', (route) => false);
        }
      },
    child:  Scaffold(
      appBar: AppBar(
        title: Text('New Registration Requests'),
        actions: [
         /* IconButton(
          icon: Icon(Icons.logout),
            onPressed: () {
              final userCubit = context.read<UserCubit>();

              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text("Confirm"),
                  content: Text("Are you sure you want to logout?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text("Cancel"),
                    ),
              TextButton(
              onPressed: () {
              // إغلاق الدايلوج
              Navigator.pop(context);
              userCubit.logout();
              // استدعاء الخروج
              BlocProvider.of<UserCubit>(context).logout();
              },
              child: Text("Logout"),
              ),
                  ],
                ),
              );
            },
          ),*/
        ],
      ),
      body: BlocBuilder<UserCubit, UserState>(
        builder: (context, state) {
          if (state is UserLoading) {
            return Center(child: CircularProgressIndicator());
          } else if (state is UserLoaded) {
            final users = state.users;
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('First Name')),
                  DataColumn(label: Text('Second Name')),
                  DataColumn(label: Text('Phone')),
                  DataColumn(label: Text('Password')),
                  DataColumn(label: Text('Accept')),
                  DataColumn(label: Text('Reject')),
                  DataColumn(label: Text('Delete')),
                ],
                rows: users.isEmpty?[DataRow(cells:[
                  DataCell(Text('-')),
                  DataCell(Text('-')),
                  DataCell(Text('-')),
                  DataCell(Text('-')),
                  DataCell(IconButton(
                    icon: Icon(Icons.check,color: Colors.green),
                    onPressed: (){
                    //  print("check");
                    },
                  )),
                DataCell(IconButton(
                    icon: Icon(Icons.cancel,color: Colors.orange),
                    onPressed: () {
                     // print("cancel");
                    }
                )),
                DataCell(IconButton(
                    icon: Icon(Icons.delete,color: Colors.red),
                    onPressed: () {
                    //  print("delete");
                    },
                )),
                  ])
              ]

                 : users.map((user) {
                  return DataRow(cells: [
                    DataCell(Text(user.first_name)),
                    DataCell(Text(user.last_name)),
                    DataCell(Text(user.phone)),
                    DataCell(Text(user.password)),
                    DataCell(IconButton(
                      icon: Icon(Icons.check, color: Colors.green),
                      onPressed: () {
                        print("تم الضغط على زر القبول");
                        context.read<UserCubit>().approveUser(user.id);
                      },
                    )),
                    DataCell(IconButton(
                      icon: Icon(Icons.cancel, color: Colors.orange),
                      onPressed: () {
                        print("تم الضغط على زر الرفض");
                        context.read<UserCubit>().rejectUser(user.id);
                      },
                    )),
                    DataCell(IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        print("تم الضغط على زر الحذف");
                        context.read<UserCubit>().deleteUser(user.id);
                      },
                    )),
                  ]);
                }).toList(),
              ),
            );
          } else if (state is UserError) {
            return Center(child: Text(state.message));
          } else {
            return Center(child: Text('No data available'));
          }
        },
      ) ),
    );

  }
}