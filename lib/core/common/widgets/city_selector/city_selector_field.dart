import 'package:flutter/material.dart';
import 'package:sawa_app/core/common/widgets/textfield/basic_app_textfield.dart';

class CitySelectorField extends StatefulWidget {
  final TextEditingController? controller;
  final String? Function(String?)? validator;

  const CitySelectorField({
    super.key,
    this.controller,
    this.validator,
  });

  @override
  State<CitySelectorField> createState() => _CitySelectorFieldState();
}

class _CitySelectorFieldState extends State<CitySelectorField> {
  String? selectedCity;

  static const List<String> egyptianCities = [
    'القاهرة',
    'الجيزة',
    'الإسكندرية',
    'الأقصر',
    'أسوان',
    'بورسعيد',
    'السويس',
    'الإسماعيلية',
    'طنطا',
    'المنصورة',
    'الزقازيق',
    'شبين الكوم',
    'بنها',
    'الفيوم',
    'دمنهور',
    'أسيوط',
    'سوهاج',
    'قنا',
    'المنيا',
    'بني سويف',
    'كفر الشيخ',
    'دمياط',
    'مطروح',
    'شمال سيناء',
    'جنوب سيناء',
    'البحر الأحمر',
    'الوادي الجديد',
  ];

  void _showCityPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'اختر المدينة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: egyptianCities.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(
                      egyptianCities[index],
                      textAlign: TextAlign.right,
                    ),
                    onTap: () {
                      setState(() {
                        selectedCity = egyptianCities[index];
                        if (widget.controller != null) {
                          widget.controller!.text = selectedCity!.trim();
                        }
                      });
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _showCityPicker,
      child: AbsorbPointer(
        child: BasicAppTextfield(
          hintText: selectedCity ?? 'city',
          readOnly: true,
          controller: widget.controller,
          validator: widget.validator,
          suffixIcon: const Icon(Icons.location_on_outlined),
          prefixIcon: const Icon(Icons.keyboard_arrow_down),
        ),
      ),
    );
  }
}
