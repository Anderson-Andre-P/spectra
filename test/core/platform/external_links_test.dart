import 'package:flutter_test/flutter_test.dart';
import 'package:spectra/core/constants/contact.dart';
import 'package:spectra/core/platform/external_links.dart';

void main() {
  late List<Uri> launched;

  UrlLauncherLinks linksReturning(bool result) => UrlLauncherLinks(
    launch: (uri) async {
      launched.add(uri);
      return result;
    },
  );

  setUp(() => launched = []);

  test('email builds a mailto uri with the subject', () async {
    final ok = await linksReturning(true)
        .email(Contact.email, subject: Contact.emailSubject);

    expect(ok, isTrue);
    expect(
      launched.single.toString(),
      'mailto:eleu.ander@gmail.com?subject=Spectra',
    );
  });

  test('email without a subject has no query', () async {
    await linksReturning(true).email(Contact.email);

    expect(launched.single.toString(), 'mailto:eleu.ander@gmail.com');
  });

  test('email encodes spaces in the subject', () async {
    await linksReturning(true).email('a@b.c', subject: 'Hello world');

    expect(launched.single.toString(), 'mailto:a@b.c?subject=Hello%20world');
  });

  test('open passes the uri through', () async {
    final ok = await linksReturning(true).open(Contact.site);

    expect(ok, isTrue);
    expect(launched.single, Contact.site);
  });

  test('a launch that returns false yields false', () async {
    expect(await linksReturning(false).open(Contact.site), isFalse);
  });

  test('a launch that throws yields false', () async {
    final links = UrlLauncherLinks(launch: (_) async => throw Exception('x'));

    expect(await links.open(Contact.site), isFalse);
    expect(await links.email(Contact.email), isFalse);
  });
}
