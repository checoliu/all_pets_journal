import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pet_photo_picker.dart';

final petPhotoPickerProvider = Provider<PetPhotoPicker>((ref) {
  return ImagePickerPetPhotoPicker();
});
