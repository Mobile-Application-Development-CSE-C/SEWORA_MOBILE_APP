import 'package:flutter_test/flutter_test.dart';
import 'package:sewora/main.dart';

void main() {
  testWidgets('Landing page renders SEWORA branding and navigates to Login',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SeworaApp());
    await tester.pumpAndSettle();

    expect(find.text('SEWORA'), findsWidgets);
    expect(find.text('Your Style, Our Stitch.'), findsWidgets);
    expect(find.text('Popular Services'), findsOneWidget);
    expect(find.text('Blouse Stitching'), findsOneWidget);
    expect(find.text('Why Choose SEWORA?'), findsOneWidget);

    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);

    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    expect(
      find.text('Enter your registered email address to reset your password.'),
      findsOneWidget,
    );
  });

  testWidgets('Register page validates required fields and role selection',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SeworaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Register').first);
    await tester.pumpAndSettle();

    expect(find.text('Create Your SEWORA Account'), findsOneWidget);
    expect(find.text('CUSTOMER'), findsOneWidget);
    expect(find.text('TAILOR'), findsOneWidget);

    final createAccountFinder = find.text('Create Account').last;
    await tester.ensureVisible(createAccountFinder);
    await tester.tap(createAccountFinder);
    await tester.pumpAndSettle();

    expect(find.text('Full name is required.'), findsOneWidget);
    expect(find.text('Email address is required.'), findsOneWidget);
    expect(find.text('Mobile number is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
  });
}
