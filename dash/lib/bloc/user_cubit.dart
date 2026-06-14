import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../Repository/user_repository.dart';
import 'user_state.dart';

class UserCubit extends Cubit<UserState> {
  final UserRepository repository;

  UserCubit(this.repository) : super(UserInitial());

  Future<void> fetchPendingUsers() async {
    emit(UserLoading());
    try {
      final users = await repository.fetchPendingUsers();
      emit(UserLoaded(users));
    } catch (e) {
      emit(UserError(e.toString())); //'something wrong'));
    }
  }

  Future<void> approveUser(String id) async {
    if (state is UserLoaded) {
      try {
        await repository.approveUser(id);
        final updated = (state as UserLoaded)
            .users
            .where((user) => user.id != id)
            .toList();
        emit(UserLoaded(updated));
      } catch (e) {
        emit(UserError('Admission Failure'));
      }
    }
  }

  Future<void> rejectUser(String id) async {
    if (state is UserLoaded) {
      try {
        await repository.rejectUser(id);
        final updated = (state as UserLoaded)
            .users
            .where((user) => user.id != id)
            .toList();
        emit(UserLoaded(updated));
      } catch (e) {
        emit(UserError('Failure rejection'));
      }
    }
  }

  Future<void> deleteUser(String id) async {
    if (state is UserLoaded) {
      try {
        await repository.deleteUser(id);
        final updated = (state as UserLoaded)
            .users
            .where((user) => user.id != id)
            .toList();
        emit(UserLoaded(updated));
      } catch (e) {
        emit(UserError('Failure deletion'));
      }
    }
  }
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? "";
      if(token.isEmpty){
        emit(UserError('token is missing'));
        return;
      }
      print('token:$token');
      await repository.logoutUser(token);
      print('lougout request sent');
      await prefs.remove('token');
      print('shared preferences cleared');
      emit(UserLoggedOut());
    } catch (e) {
  print('Failure logout:$e');
    emit(UserError(e.toString()));

    }
  }
    }


