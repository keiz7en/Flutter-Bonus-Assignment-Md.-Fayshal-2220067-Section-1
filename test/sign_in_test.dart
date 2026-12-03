import 'dart:async';

import 'package:aut_cse464_class_project/main.dart';
import 'package:aut_cse464_class_project/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestUser extends Fake implements User {
  @override
  String get uid => 'test-user';
}

class _UnusedFirestore extends Fake implements FirebaseFirestore {}

class _TestAuth extends Fake implements AuthService {
  final states = StreamController<User?>();
  String? submittedEmail;

  @override
  Stream<User?> get authState => states.stream;

  @override
  bool get supportsGoogle => true;

  @override
  Future<void> register(String email, String password) async {
    submittedEmail = email;
    states.add(_TestUser());
  }

  @override
  Future<void> signOut() async {
    states.add(null);
  }
}

void main() {
  testWidgets('registration unlocks the app and sign-out restores the gate', (
    tester,
  ) async {
    final auth = _TestAuth();
    addTearDown(auth.states.close);
    await tester.pumpWidget(IUBApp(firestore: _UnusedFirestore(), auth: auth));
    auth.states.add(null);
    await tester.pumpAndSettle();

    expect(find.text('Sign in with email'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Hi Everyone!'), findsNothing);
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'demo@example.com');
    await tester.enterText(fields.at(1), 'short');
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Use at least 6 characters.'), findsOneWidget);
    expect(auth.submittedEmail, isNull);

    await tester.enterText(fields.at(1), 'test-password');
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(auth.submittedEmail, 'demo@example.com');
    expect(find.text('Hi Everyone!'), findsOneWidget);

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in with email'), findsOneWidget);
    expect(find.text('Hi Everyone!'), findsNothing);
  });
}
