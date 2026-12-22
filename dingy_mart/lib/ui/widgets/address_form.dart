import 'package:material_ui/material_ui.dart';

import '../../models/order.dart';

class AddressForm extends StatefulWidget {
  const AddressForm({super.key, this.initial});

  final DeliveryAddress? initial;

  @override
  State<AddressForm> createState() => AddressFormState();
}

class AddressFormState extends State<AddressForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _phone = TextEditingController(text: widget.initial?.phone);
  late final _street = TextEditingController(text: widget.initial?.street);
  late final _city = TextEditingController(
    text: widget.initial?.city ?? 'Addis Ababa',
  );

  /// Returns the address, or null after pointing out what is missing.
  DeliveryAddress? submit() {
    if (!_form.currentState!.validate()) return null;
    return DeliveryAddress(
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      street: _street.text.trim(),
      city: _city.text.trim(),
    );
  }

  @override
  void dispose() {
    for (final controller in [_name, _phone, _street, _city]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget field(
      TextEditingController controller,
      String label,
      String hint, {
      String? Function(String value)? check,
      TextInputType? keyboard,
    }) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: controller,
          keyboardType: keyboard,
          autofillHints: [hint],
          autovalidateMode: AutovalidateMode.onUserInteraction,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: label),
          validator: (value) {
            final text = value?.trim() ?? '';
            if (text.isEmpty) return 'Enter your ${label.toLowerCase()}';
            return check?.call(text);
          },
        ),
      );
    }

    return Form(
      key: _form,
      child: Column(
        children: [
          field(_name, 'Full name', AutofillHints.name),
          field(
            _phone,
            'Phone number',
            AutofillHints.telephoneNumber,
            keyboard: TextInputType.phone,
            check: (text) => RegExp(r'^\+?[\d\s-]{7,20}$').hasMatch(text)
                ? null
                : 'Enter a valid phone number',
          ),
          field(_street, 'Street or area', AutofillHints.streetAddressLine1),
          field(_city, 'City', AutofillHints.addressCity),
        ],
      ),
    );
  }
}
