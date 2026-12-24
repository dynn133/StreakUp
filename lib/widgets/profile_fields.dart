import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/validators.dart';

/// Isian nama, username, dan umur. Dipakai di halaman Daftar dan saat mengubah
/// profil, jadi aturannya selalu sama.
class ProfileFields extends StatelessWidget {
  const ProfileFields({
    super.key,
    required this.name,
    required this.username,
    required this.age,
  });

  final TextEditingController name;
  final TextEditingController username;
  final TextEditingController age;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 16,
      children: [
        TextFormField(
          controller: name,
          textCapitalization: TextCapitalization.words,
          inputFormatters: [LengthLimitingTextInputFormatter(40)],
          validator: validateName,
          decoration: const InputDecoration(
            labelText: 'Nama',
            prefixIcon: Icon(Icons.person_outline_rounded),
          ),
        ),
        TextFormField(
          controller: username,
          autocorrect: false,
          inputFormatters: [LengthLimitingTextInputFormatter(20)],
          validator: validateUsername,
          decoration: const InputDecoration(
            labelText: 'Username',
            prefixIcon: Icon(Icons.alternate_email_rounded),
            errorMaxLines: 3,
          ),
        ),
        TextFormField(
          controller: age,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
          validator: validateAge,
          decoration: const InputDecoration(
            labelText: 'Umur',
            suffixText: 'tahun',
            prefixIcon: Icon(Icons.cake_outlined),
            errorMaxLines: 3,
          ),
        ),
      ],
    );
  }
}
