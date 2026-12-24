
import 'package:flutter/material.dart';

import '../../data/dto/merchant_dto.dart';
import '../../data/repository/merchant_repository.dart';
import '../../domain/model/merchant.dart';

class MerchantRegistrationController extends ChangeNotifier {
  final MerchantRepository repository;

  MerchantRegistrationController({
    required this.repository,
  });

  bool isLoading = false;
  String? errorMessage;
  Merchant? merchant;

  Future<Merchant?> register(
    MerchantRegistrationDto data,
  ) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      merchant = await repository.register(data);
      return merchant;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
