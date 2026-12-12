import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFFE3EBFA);
  static const primaryPurple = Color(0xFF4B39EF);
  static const slateCard = Color(0xFF536D82);
  static const inputFill = Colors.white;
  static const resetButton = Color(0xFFD9D9D9);
  static const labelGrey = Colors.grey;
}

class AppStyles {
  static const label = TextStyle(fontSize: 13, fontWeight: FontWeight.w600);
  static const hint = TextStyle(color: Colors.grey, fontSize: 12);

  static InputDecoration inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: AppStyles.hint,
    filled: true,
    fillColor: AppColors.inputFill,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
  );

  static ButtonStyle button(Color color) => ElevatedButton.styleFrom(
    backgroundColor: color,
    foregroundColor: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  );
}

// LABEL + TEXT FIELD

class CustomTextField extends StatelessWidget {
  final String label, hint;
  final TextEditingController controller;
  final bool isPassword;
  final bool readOnly;
  final Color labelColor;
  final TextInputType keyboardType;

  const CustomTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.isPassword = false,
    this.readOnly = false,
    this.labelColor = Colors.black87,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label.isNotEmpty) ...[
        Text(label, style: AppStyles.label.copyWith(color: labelColor)),
        const SizedBox(height: 6),
      ],
      TextField(
        controller: controller,
        obscureText: isPassword,
        readOnly: readOnly,
        keyboardType: keyboardType,
        decoration: AppStyles.inputDecoration(hint),
      ),
      const SizedBox(height: 14),
    ],
  );
}

// DROPDOWN

class CustomDropdown extends StatelessWidget {
  final String label, hint;
  final List<String> items;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? Function(String?)? validator;

  const CustomDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.items,
    required this.value,
    required this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppStyles.label.copyWith(color: Colors.white)),
      const SizedBox(height: 6),
      DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        decoration: AppStyles.inputDecoration(hint),
        items: items.map((item) => DropdownMenuItem(
          value: item,
          child: Text(item, style: const TextStyle(fontSize: 13)),
        )).toList(),
        onChanged: onChanged,
        validator: validator,
      ),
    ],
  );
}

// CARD

class CustomCard extends StatelessWidget {
  final Widget child;
  final Color color;
  final double radius;
  final EdgeInsets padding;

  const CustomCard({
    super.key,
    required this.child,
    this.color = AppColors.slateCard,
    this.radius = 22,
    this.padding = const EdgeInsets.all(18),
  });

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius)),
    child: child,
  );
}

// SECTION TITLE

class CustomSectionTitle extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;

  const CustomSectionTitle({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle = '',
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(children: [
        Icon(icon, color: Colors.white, size: 21),
        const SizedBox(width: 7),
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ]),
      if (subtitle.isNotEmpty)
        Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 11)),
    ],
  );
}

// FIELD LABEL

class CustomFieldLabel extends StatelessWidget {
  final String text;
  const CustomFieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Text(text, style: AppStyles.label.copyWith(color: Colors.white, fontSize: 11)),
  );
}

// VALIDATED FORM FIELD

class CustomFormField extends StatelessWidget {
  final String hint;
  final TextEditingController controller;
  final bool readOnly;
  final String? Function(String?)? validator;

  const CustomFormField({
    super.key,
    required this.hint,
    required this.controller,
    this.readOnly = false,
    this.validator,
  });

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    readOnly: readOnly,
    style: const TextStyle(fontSize: 12),
    decoration: AppStyles.inputDecoration(hint),
    validator: readOnly ? null : (validator ?? (v) => v == null || v.trim().isEmpty ? 'Required field' : null),
  );
}

// UPLOAD FIELD

class CustomUploadField extends StatelessWidget {
  final String label;
  final String? fileName;
  final VoidCallback onUpload;

  const CustomUploadField({
    super.key,
    required this.label,
    required this.fileName,
    required this.onUpload,
  });

  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(color: AppColors.inputFill, borderRadius: BorderRadius.circular(9)),
        child: Text(
          fileName ?? label,
          overflow: TextOverflow.ellipsis,
          style: AppStyles.hint.copyWith(fontSize: 10),
        ),
      ),
    ),
    const SizedBox(width: 9),
    SizedBox(
      height: 40,
      child: ElevatedButton.icon(
        onPressed: onUpload,
        icon: const Icon(Icons.upload, size: 15),
        label: const Text('Upload', style: TextStyle(fontSize: 10)),
        style: AppStyles.button(AppColors.resetButton).copyWith(
          foregroundColor: const WidgetStatePropertyAll(Colors.black),
        ),
      ),
    ),
  ]);
}

// UPLOAD NOTE

class CustomUploadNote extends StatelessWidget {
  const CustomUploadNote({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: 5, bottom: 15),
    child: Text(
      'JPG, JPEG, PNG, WEBP and PDF',
      style: TextStyle(color: Colors.white60, fontSize: 9),
    ),
  );
}

// BUTTONS

class PrimaryPurpleButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;

  const PrimaryPurpleButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 50,
    child: ElevatedButton(
      style: AppStyles.button(AppColors.primaryPurple),
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
            )
          : Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
    ),
  );
}

class SecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color backgroundColor, textColor;

  const SecondaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.backgroundColor = AppColors.resetButton,
    this.textColor = Colors.grey,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 50,
    width: double.infinity,
    child: ElevatedButton(
      style: AppStyles.button(backgroundColor).copyWith(
        foregroundColor: WidgetStatePropertyAll(textColor),
      ),
      onPressed: onPressed,
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
    ),
  );
}


class RoleDropdown extends StatelessWidget {
  final String? value;
  final bool isLoading;
  final ValueChanged<String?> onChanged;

  const RoleDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Register as', style: AppStyles.label),
      const SizedBox(height: 6),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            hint: const Text(
              'Choose your role',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            items: ['Student', 'Tutor']
                .map((role) => DropdownMenuItem(
                      value: role,
                      child: Text(role),
                    ))
                .toList(),
            onChanged: isLoading ? null : onChanged,
          ),
        ),
      ),
    ],
  );
}

class SocialIconButton extends StatelessWidget {
  final IconData icon;

  const SocialIconButton({super.key, required this.icon});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () {},
    child: CircleAvatar(
      radius: 26,
      backgroundColor: Colors.white,
      child: Icon(icon, size: 30, color: Colors.black87),
    ),
  );
}
