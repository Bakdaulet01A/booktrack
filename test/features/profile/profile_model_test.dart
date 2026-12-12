import 'package:booktrack/core/api/api_exception.dart';
import 'package:booktrack/core/storage/photo_store.dart';
import 'package:booktrack/features/auth/fake_auth_repository.dart';
import 'package:booktrack/features/profile/photo_source.dart';
import 'package:booktrack/features/profile/profile_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_photo_source.dart';

class FakePhotoStore implements PhotoStore {
  @override
  Future<String> keep(String pickedPath) async => '/documents/kept.jpg';
}

void main() {
  late SharedPreferences prefs;
  late FakePhotoSource photos;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    photos = FakePhotoSource();
  });

  ProfileModel build({FakeAuthRepository? auth}) => ProfileModel(
    auth ?? FakeAuthRepository(),
    photos,
    FakePhotoStore(),
    prefs,
  );

  test('load reads the user from /auth/me', () async {
    final model = build();

    await model.load();

    expect(model.user?.fullName, 'Emily Johnson');
    expect(model.isLoading, isFalse);
  });

  test('a 401 on load is kept for the screen', () async {
    final model = build(
      auth: FakeAuthRepository(failWith: const UnauthorizedException()),
    );

    await model.load();

    expect(model.error, isA<UnauthorizedException>());
  });

  test('a picked photo is copied and its path survives a restart', () async {
    photos.next = const PhotoPicked('/tmp/picked.jpg');
    final model = build();

    final result = await model.changePhoto(PhotoOrigin.camera);

    expect(result, isA<PhotoPicked>());
    expect(model.photoPath, '/documents/kept.jpg');
    expect(build().photoPath, '/documents/kept.jpg');
  });

  test('cancel, denial and a blocked camera keep the old photo', () async {
    final model = build();
    for (final result in const [
      PhotoCancelled(),
      PhotoDenied(),
      PhotoBlocked(),
    ]) {
      photos.next = result;
      expect(await model.changePhoto(PhotoOrigin.camera), result);
    }

    expect(model.photoPath, isNull);
  });
}
