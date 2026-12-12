
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_ui.dart';

// COLORS
const Color bgColor = Color(0xFFDDEDF8);
const Color blueColor = Color(0xFF4C6C83);

// SUBJECT MODEL
class AdminSubject {
  final String name;
  final String code;
  final String category;

  AdminSubject({
    required this.name,
    required this.code,
    required this.category,
  });

  factory AdminSubject.fromJson(Map<String, dynamic> json) {
    return AdminSubject(
      name: json['subjectName'].toString(),
      code: json['subjectCode'].toString(),
      category: json['category'].toString(),
    );
  }
}

// ADMIN SUBJECT PAGE
class AdminSubjectPage extends StatefulWidget {
  final int adminID;
  final String adminName;

  const AdminSubjectPage({
    super.key,
    required this.adminID,
    required this.adminName,
  });

  @override
  State<AdminSubjectPage> createState() => _AdminSubjectPageState();
}

class _AdminSubjectPageState extends State<AdminSubjectPage> {
  final searchController = TextEditingController();

  String searchQuery = '';
  String selectedCategory = 'All';

  List<AdminSubject> subjects = [];

  bool isLoading = true;
  String? loadError;

  final List<String> categories = [
    'All',
    'Form 1',
    'Form 2',
    'Form 3',
    'Form 4',
    'Form 5',
  ];

  @override
  void initState() {
    super.initState();
    loadSubjects();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // GET SUBJECTS FROM DATABASE
  Future<void> loadSubjects() async {
    setState(() {
      isLoading = true;
      loadError = null;
    });

    try {
      final result = await ApiService.getAdminSubjects();

      if (!mounted) return;

      setState(() {
        subjects = result
            .map((json) => AdminSubject.fromJson(json))
            .toList();
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadError = error.toString();
      });
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: subjectPage(),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryPurple,
        onPressed: isLoading ? null : addSubject,
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
    );
  }

  // SUBJECT LIST
  Widget subjectPage() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 50,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            const Text('Failed to load subjects.'),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: loadSubjects,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final filteredSubjects = subjects.where((subject) {
      final query = searchQuery.toLowerCase();

      final matchesSearch =
          subject.name.toLowerCase().contains(query) ||
          subject.code.toLowerCase().contains(query);

      final matchesCategory = selectedCategory == 'All' ||
          subject.category == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // SEARCH
          TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() => searchQuery = value);
            },
            decoration: AppStyles.inputDecoration('Search').copyWith(
              prefixIcon: const Icon(Icons.search),
            ),
          ),

          const SizedBox(height: 10),

          // CATEGORY FILTER
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: categories.map((category) {
                final isSelected = selectedCategory == category;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? blueColor : Colors.white,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Text(
                        category,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : blueColor,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 10),

          // SUBJECT CARDS
          Expanded(
            child: RefreshIndicator(
              onRefresh: loadSubjects,
              child: filteredSubjects.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 150),
                        Center(
                          child: Text('No subjects found'),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: filteredSubjects.length,
                      itemBuilder: (context, index) {
                        final subject = filteredSubjects[index];

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: CustomCard(
                            color: Colors.white,
                            radius: 16,
                            padding: const EdgeInsets.all(15),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        subject.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 7),
                                      Text(
                                        'Code: ${subject.code}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: blueColor,
                                        ),
                                      ),
                                      const SizedBox(height: 7),
                                      categoryBadge(subject.category),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () => updateSubject(subject),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => deleteSubject(subject),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // CATEGORY BADGE
  Widget categoryBadge(String category) {
    final color = switch (category) {
      'Form 1' => Colors.pink,
      'Form 2' => Colors.orange,
      'Form 3' => Colors.lime.shade700,
      'Form 4' => Colors.green,
      'Form 5' => Colors.blue,
      _ => Colors.purple,
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        category,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  // ADD SUBJECT
  Future<void> addSubject() async {
    final result = await Navigator.push<AdminSubject>(
      context,
      MaterialPageRoute(
        builder: (_) => SubjectFormPage(
          existingSubjects: subjects,
        ),
      ),
    );

    if (!mounted || result == null) return;

    try {
      await ApiService.addSubject(
        subjectCode: result.code,
        subjectName: result.name,
        category: result.category,
      );

      await loadSubjects();

      if (!mounted) return;

      setState(() {
        searchQuery = '';
        searchController.clear();
        selectedCategory = 'All';
      });

      showMessage('Subject successfully added.');
    } catch (error) {
      if (!mounted) return;
      showMessage(error.toString());
    }
  }

  // UPDATE SUBJECT
  Future<void> updateSubject(AdminSubject subject) async {
    final result = await Navigator.push<AdminSubject>(
      context,
      MaterialPageRoute(
        builder: (_) => SubjectFormPage(
          subject: subject,
          existingSubjects: subjects,
        ),
      ),
    );

    if (!mounted || result == null) return;

    try {
      await ApiService.updateSubject(
        subjectCode: subject.code,
        subjectName: result.name,
        category: result.category,
      );

      await loadSubjects();

      if (!mounted) return;
      showMessage('Subject successfully updated.');
    } catch (error) {
      if (!mounted) return;
      showMessage(error.toString());
    }
  }

  // DELETE SUBJECT
  Future<void> deleteSubject(AdminSubject subject) async {
    final confirmed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DeleteSubjectPage(subject: subject),
      ),
    );

    if (!mounted || confirmed != true) return;

    try {
      await ApiService.deleteSubject(subject.code);

      await loadSubjects();

      if (!mounted) return;
      showMessage('Subject successfully deleted.');
    } catch (error) {
      if (!mounted) return;
      showMessage(error.toString());
    }
  }
}

// SUBJECT FORM PAGE
class SubjectFormPage extends StatefulWidget {
  final AdminSubject? subject;
  final List<AdminSubject> existingSubjects;

  const SubjectFormPage({
    super.key,
    this.subject,
    required this.existingSubjects,
  });

  @override
  State<SubjectFormPage> createState() => _SubjectFormPageState();
}

class _SubjectFormPageState extends State<SubjectFormPage> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController codeController;

  String? category;

  final List<String> categories = [
    'Form 1',
    'Form 2',
    'Form 3',
    'Form 4',
    'Form 5',
  ];

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.subject?.name ?? '',
    );

    codeController = TextEditingController(
      text: widget.subject?.code ?? '',
    );

    category = widget.subject?.category;
  }

  @override
  void dispose() {
    nameController.dispose();
    codeController.dispose();
    super.dispose();
  }

  // RESET FORM
  void resetForm() {
    formKey.currentState?.reset();

    setState(() {
      nameController.clear();
      codeController.clear();
      category = null;
    });
  }

  // SAVE SUBJECT
  void saveSubject() {
    if (!formKey.currentState!.validate()) return;

    if (category == null) return;

    Navigator.pop(
      context,
      AdminSubject(
        name: nameController.text.trim(),
        code: codeController.text.trim(),
        category: category!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.subject != null;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Form(
            key: formKey,
            child: Column(
              children: [
                Text(
                  isEditing ? 'Update Subject' : 'Add New Subject',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 30),

                isEditing
                    ? Image.asset(
                        'assets/images/update.png',
                        width: 180,
                        height: 180,
                        fit: BoxFit.contain,
                      )
                    : Image.asset(
                        'assets/images/newSub.png',
                        width: 220,
                        height: 220,
                        fit: BoxFit.contain,
                      ),

                const SizedBox(height: 12),

                // FORM CARD
                CustomCard(
                  color: blueColor,
                  radius: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CustomFieldLabel('Subject Name'),
                      CustomFormField(
                        hint: 'e.g. English',
                        controller: nameController,
                      ),

                      const SizedBox(height: 15),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomFieldLabel('Subject Code'),
                                CustomFormField(
                                  hint: 'e.g. 101',
                                  controller: codeController,
                                  readOnly: isEditing,
                                  validator: (value) {
                                    if (value == null ||
                                        value.trim().isEmpty) {
                                      return 'Required';
                                    }

                                    if (int.tryParse(value.trim()) == null) {
                                      return 'Numbers only';
                                    }

                                    final duplicate =
                                        widget.existingSubjects.any(
                                      (subject) =>
                                          subject.code == value.trim() &&
                                          subject.code !=
                                              widget.subject?.code,
                                    );

                                    if (duplicate) return 'Code exists';

                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: CustomDropdown(
                              label: 'Category',
                              hint: '-select-',
                              items: categories,
                              value: category,
                              onChanged: (value) {
                                setState(() => category = value);
                              },
                              validator: (value) {
                                if (value == null) return 'Required';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // FORM BUTTONS
                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        text: 'RESET',
                        onPressed: resetForm,
                        textColor: Colors.black54,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: PrimaryPurpleButton(
                        text: isEditing ? 'UPDATE' : 'ADD SUBJECT',
                        onPressed: saveSubject,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// DELETE SUBJECT PAGE
class DeleteSubjectPage extends StatelessWidget {
  final AdminSubject subject;

  const DeleteSubjectPage({
    super.key,
    required this.subject,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Text(
                'Delete Subject',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              Image.asset(
                'assets/images/delete.png',
                width: 180,
                height: 180,
                fit: BoxFit.contain,
              ),

              const SizedBox(height: 20),

              // DELETE CONFIRMATION CARD
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F5F7),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Delete ${subject.name}?',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      "Are you sure you want to delete subject '${subject.name}'? You can't undo this action.",
                      style: const TextStyle(fontSize: 15),
                    ),

                    const SizedBox(height: 20),

                    SecondaryButton(
                      text: 'Delete',
                      onPressed: () => Navigator.pop(context, true),
                      backgroundColor: const Color(0xFFD9DEE1),
                      textColor: Colors.red,
                    ),

                    const SizedBox(height: 10),

                    SecondaryButton(
                      text: 'Cancel',
                      onPressed: () => Navigator.pop(context, false),
                      backgroundColor: const Color(0xFFD9DEE1),
                      textColor: Colors.black,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
