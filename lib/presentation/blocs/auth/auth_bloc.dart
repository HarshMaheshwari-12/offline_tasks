import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  AuthBloc() : super(AuthInitial()) {
    on<AppStarted>((e, emit) {
      final user = _auth.currentUser;
      if (user != null)
        emit(Authenticated(user.uid));
      else
        emit(Unauthenticated());
    });

    on<LoggedIn>((e, emit) {
      final user = _auth.currentUser;
      if (user != null)
        emit(Authenticated(user.uid));
      else
        emit(Unauthenticated());
    });

    on<LoggedOut>((e, emit) async {
      emit(AuthLoading());
      await _auth.signOut();
      emit(Unauthenticated());
    });
  }
}
