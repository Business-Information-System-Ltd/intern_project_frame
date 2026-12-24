
import 'package:flutter/material.dart';

import '../../data/dto/merchant_dto.dart';
import '../../data/repository/merchant_repository.dart';
import '../../domain/model/merchant.dart';

class MerchantLoginController extends ChangeNotifier {
  final MerchantRepository repository;

  MerchantLoginController({
    required this.repository,
  });

  bool isLoading = false;
  String? errorMessage;
  Merchant? merchant;

  Future<Merchant?> login({
    required String email,
    required String password,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      merchant = await repository.login(
        MerchantLoginDto(
          email: email,
          password: password,
        ),
      );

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
