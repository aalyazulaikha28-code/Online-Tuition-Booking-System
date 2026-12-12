
import 'package:flutter/material.dart';

const Color bgColor = Color(0xFFDDEDF8);
const Color blueColor = Color(0xFF4C6C83);
const Color purpleColor = Color(0xFF5041E8);

// SUBJECT MODEL
class AdminSubject {
  String name;
  String code;
  String category;

  AdminSubject({
    required this.name,
    required this.code,
    required this.category,
  });
}

// ADMIN MODULE
class AdminModule extends StatefulWidget {
  final Widget? usersPage;
  final Widget? paymentPage;

  const AdminModule({
    super.key,
    this.usersPage,
    this.paymentPage,
  });

  @override
  State<AdminModule> createState() => _AdminModuleState();
}

class _AdminModuleState extends State<AdminModule> {
  int selectedIndex = 0;

  String searchQuery = '';
  String selectedCategory = 'All';

  String adminName = 'ADMIN NAME';
  String adminEmail = 'admin@domain.com';
  String adminPhone = '012-3456789';

  final searchController = TextEditingController();

  final List<String> categories = [
    'All',
    'Form 1',
    'Form 2',
    'Form 3',
    'Form 4',
    'Form 5',
    'SPM',
  ];

  // TEMPORARY SUBJECT DATA
  final List<AdminSubject> subjects = [
    AdminSubject(
      name: 'Additional Mathematics',
      code: 'M001',
      category: 'SPM',
    ),
    AdminSubject(
      name: 'Asas Sains Komputer',
      code: 'C001',
      category: 'Form 1',
    ),
    AdminSubject(
      name: 'Bahasa Melayu',
      code: 'B001',
      category: 'Form 2',
    ),
    AdminSubject(
      name: 'Mathematics',
      code: 'M0012',
      category: 'Form 4',
    ),
    AdminSubject(
      name: 'Physics',
      code: 'P001',
      category: 'SPM',
    ),
    AdminSubject(
      name: 'Chemistry',
      code: 'C002',
      category: 'SPM',
    ),
    AdminSubject(
      name: 'History',
      code: 'H001',
      category: 'Form 3',
    ),
    AdminSubject(
      name: 'Bahasa Arab',
      code: 'A001',
      category: 'Form 3',
    ),
  ];

  final List<String> tutorRequests = [
    'Mr. Muiz Iskandar',
    'Mrs. Aina Fatihah',
    'Dr. Hilman Ukashah',
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget customCard(
    Widget child, {
    Color color = Colors.white,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      dashboardPage(),
      manageSubjectPage(),
      widget.usersPage ??
          const Center(
            child: Text('Users Module'),
          ),
      widget.paymentPage ??
          const Center(
            child: Text('Payment Module'),
          ),
      manageProfilePage(),
    ];

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: pages[selectedIndex],
      ),

      floatingActionButton: selectedIndex == 1
          ? FloatingActionButton(
              backgroundColor: Colors.blue,
              onPressed: addSubject,
              child: const Icon(Icons.add),
            )
          : null,

      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF9F9),
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceEvenly,
            children: [
              navItem(Icons.home_outlined, 'Home', 0),
              navItem(Icons.menu_book, 'Subject', 1),
              navItem(Icons.people_outline, 'Users', 2),
              navItem(Icons.credit_card, 'Payment', 3),
              navItem(Icons.person_outline, 'Profile', 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget navItem(
    IconData icon,
    String label,
    int index,
  ) {
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            selectedIndex = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: selectedIndex == index
                ? const Color(0xFFCDD6DC)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 25),
              Text(
                label,
                style: const TextStyle(fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // P1 - ADMIN DASHBOARD
  // ==========================================

  Widget dashboardPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const CircleAvatar(
              radius: 25,
              backgroundColor: Color(0xFFE7A79D),
              child: Icon(
                Icons.person,
                size: 30,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text('Hello 👋'),
                Text(
                  adminName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 20),

        customCard(
          const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ADMIN CONTROL DESK',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Here's today's overview and report review of the system.",
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.verified_user,
                size: 75,
                color: Colors.blue,
              ),
            ],
          ),
          color: const Color(0xFF96ADBE),
        ),

        Row(
          children: [
            Expanded(
              child: statisticCard(
                'Student',
                '46',
                'Registered student account',
                const Color(0xFFF8E5EF),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: statisticCard(
                'Tutor',
                '13',
                'Registered tutor account',
                const Color(0xFFF8EFE8),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: statisticCard(
                'Subject',
                subjects.length.toString(),
                'Registered subject',
                const Color(0xFFF5E6F8),
              ),
            ),
          ],
        ),

        customCard(
          const Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                'Total Revenue',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF165A53),
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Monitor system income generated from booking payment',
                style: TextStyle(fontSize: 11),
              ),
              SizedBox(height: 15),
              Text(
                'RM 250.00',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          color: const Color(0xFFE6FAF2),
        ),

        customCard(
          Column(
            children: [
              const Text(
                'TUTOR VERIFICATION REQUEST',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 15),

              if (tutorRequests.isEmpty)
                const Text('No pending requests'),

              ...tutorRequests.map(
                (tutor) => Container(
                  margin:
                      const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAEAEA),
                    borderRadius:
                        BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              tutor,
                              style: const TextStyle(
                                fontWeight:
                                    FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (context) {
                                    return AlertDialog(
                                      title: Text(tutor),
                                      content: const Text(
                                        'Tutor verification request is pending.',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(
                                              context,
                                            );
                                          },
                                          child: const Text(
                                            'Close',
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                              child: const Text(
                                'View Details',
                                style: TextStyle(
                                  color: Colors.blue,
                                  fontSize: 11,
                                  decoration:
                                      TextDecoration
                                          .underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      IconButton(
                        icon: const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                        ),
                        onPressed: () {
                          setState(() {
                            tutorRequests.remove(tutor);
                          });
                          showMessage('Tutor approved');
                        },
                      ),

                      IconButton(
                        icon: const Icon(
                          Icons.cancel,
                          color: Colors.red,
                        ),
                        onPressed: () {
                          setState(() {
                            tutorRequests.remove(tutor);
                          });
                          showMessage('Tutor rejected');
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget statisticCard(
    String title,
    String number,
    String description,
    Color color,
  ) {
    return customCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            number,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            description,
            style: const TextStyle(fontSize: 10),
          ),
        ],
      ),
      color: color,
    );
  }

  // ==========================================
  // P2 - MANAGE SUBJECT (READ)
  // ==========================================

  Widget manageSubjectPage() {
    final filteredSubjects = subjects.where((subject) {
      final matchesSearch =
          subject.name.toLowerCase().contains(
                searchQuery.toLowerCase(),
              ) ||
              subject.code.toLowerCase().contains(
                searchQuery.toLowerCase(),
              );

      final matchesCategory =
          selectedCategory == 'All' ||
              subject.category == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 10),

          SizedBox(
            height: 45,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: categories.map((category) {
                return Padding(
                  padding:
                      const EdgeInsets.only(right: 5),
                  child: ChoiceChip(
                    label: Text(category),
                    selected:
                        selectedCategory == category,
                    selectedColor: blueColor,
                    labelStyle: TextStyle(
                      color: selectedCategory == category
                          ? Colors.white
                          : blueColor,
                    ),
                    onSelected: (value) {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: filteredSubjects.isEmpty
                ? const Center(
                    child: Text('No subjects found'),
                  )
                : ListView.builder(
                    padding:
                        const EdgeInsets.only(bottom: 80),
                    itemCount: filteredSubjects.length,
                    itemBuilder: (context, index) {
                      final subject =
                          filteredSubjects[index];

                      return customCard(
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,
                                children: [
                                  Text(
                                    subject.name,
                                    style: const TextStyle(
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  categoryBadge(
                                    subject.category,
                                  ),
                                ],
                              ),
                            ),

                            IconButton(
                              icon: const Icon(
                                Icons.edit_outlined,
                              ),
                              onPressed: () {
                                updateSubject(subject);
                              },
                            ),

                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                              ),
                              onPressed: () {
                                deleteSubject(subject);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget categoryBadge(String category) {
    Color color;

    switch (category) {
      case 'Form 1':
        color = Colors.pink;
        break;
      case 'Form 2':
        color = Colors.orange;
        break;
      case 'Form 3':
        color = Colors.lime.shade700;
        break;
      case 'Form 4':
        color = Colors.green;
        break;
      case 'Form 5':
        color = Colors.blue;
        break;
      default:
        color = Colors.purple;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        category,
        style: TextStyle(
          fontSize: 10,
          color: color,
        ),
      ),
    );
  }

  // ==========================================
  // P3 - ADD SUBJECT (CREATE)
  // ==========================================

  Future<void> addSubject() async {
    final result = await Navigator.push<AdminSubject>(
      context,
      MaterialPageRoute(
        builder: (context) => SubjectFormPage(
          existingSubjects: subjects,
        ),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      subjects.add(result);
      searchQuery = '';
      searchController.clear();
      selectedCategory = 'All';
    });

    showMessage('Subject successfully added');
  }

  // ==========================================
  // P4 - UPDATE SUBJECT (UPDATE)
  // ==========================================

  Future<void> updateSubject(
    AdminSubject subject,
  ) async {
    final result = await Navigator.push<AdminSubject>(
      context,
      MaterialPageRoute(
        builder: (context) => SubjectFormPage(
          subject: subject,
          existingSubjects: subjects,
        ),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      subject.name = result.name;
      subject.code = result.code;
      subject.category = result.category;
    });

    showMessage('Subject successfully updated');
  }

  // ==========================================
  // P5 - DELETE SUBJECT (DELETE)
  // ==========================================

  Future<void> deleteSubject(
    AdminSubject subject,
  ) async {
    final confirmed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => DeleteSubjectPage(
          subject: subject,
        ),
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      subjects.remove(subject);
    });

    showMessage('Subject successfully deleted');
  }

  // ==========================================
  // P6 - MANAGE PROFILE
  // ==========================================

  Widget manageProfilePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 35),
              child: Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: blueColor,
                  borderRadius:
                      BorderRadius.circular(25),
                ),
                child: const Icon(
                  Icons.business,
                  size: 100,
                  color: Colors.white70,
                ),
              ),
            ),
            const CircleAvatar(
              radius: 45,
              backgroundColor: Color(0xFFE7A79D),
              child: Icon(
                Icons.person,
                size: 55,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Center(
          child: Text(
            adminName,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
        ),

        Center(
          child: Text(
            adminEmail,
            style: const TextStyle(
              color: Colors.black54,
            ),
          ),
        ),

        const SizedBox(height: 25),

        const Text(
          'Personal Information',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        customCard(
          Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,
            children: [
              profileField('Full Name', adminName),
              profileField('Password', '**********'),
              profileField('Phone Number', adminPhone),

              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blueColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: updateProfile,
                  child: const Text('Update Profile'),
                ),
              ),
            ],
          ),
        ),

        customCard(
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Change Password'),
            onTap: () {
              showMessage(
                'Connect to authentication module',
              );
            },
          ),
        ),

        customCard(
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Log Out'),
            onTap: () {
              showMessage(
                'Connect to existing login module',
              );
            },
          ),
        ),
      ],
    );
  }

  Widget profileField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFD2DBE1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.blueGrey.shade200,
              ),
            ),
            child: Text(value),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // P7 - UPDATE PROFILE
  // ==========================================

  Future<void> updateProfile() async {
    final result =
        await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (context) => UpdateProfilePage(
          name: adminName,
          email: adminEmail,
          phone: adminPhone,
        ),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      adminName = result['name']!;
      adminEmail = result['email']!;
      adminPhone = result['phone']!;
    });

    showMessage('Profile successfully updated');
  }
}

// ==========================================
// P3 & P4 - SUBJECT FORM
// ==========================================

class SubjectFormPage extends StatefulWidget {
  final AdminSubject? subject;
  final List<AdminSubject> existingSubjects;

  const SubjectFormPage({
    super.key,
    this.subject,
    required this.existingSubjects,
  });

  @override
  State<SubjectFormPage> createState() =>
      _SubjectFormPageState();
}

class _SubjectFormPageState
    extends State<SubjectFormPage> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController codeController;

  String? category;

  final List<String> categories = [
    'Form 1',
    'Form 2',
    'Form 3',
    'Form 4',
    'Form 5',
    'SPM',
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

  void resetForm() {
    formKey.currentState?.reset();

    setState(() {
      nameController.text =
          widget.subject?.name ?? '';

      codeController.text =
          widget.subject?.code ?? '';

      category = widget.subject?.category;
    });
  }

  void saveSubject() {
    if (!formKey.currentState!.validate()) return;

    final subject = AdminSubject(
      name: nameController.text.trim(),
      code: codeController.text.trim(),
      category: category!,
    );

    Navigator.pop(context, subject);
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
                  isEditing
                      ? 'Update Subject'
                      : 'Add New Subject',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 30),

                Icon(
                  isEditing
                      ? Icons.system_update_alt
                      : Icons.school_outlined,
                  color: blueColor,
                  size: 140,
                ),

                const SizedBox(height: 30),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: blueColor,
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      formField(
                        'Subject Name',
                        nameController,
                        hint: 'e.g. English',
                      ),

                      const SizedBox(height: 15),

                      Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: formField(
                              'Subject Code',
                              codeController,
                              validator: (value) {
                                if (value == null ||
                                    value.trim().isEmpty) {
                                  return 'Required';
                                }

                                final duplicate = widget
                                    .existingSubjects
                                    .any(
                                  (subject) =>
                                      subject !=
                                          widget.subject &&
                                      subject.code
                                              .toLowerCase() ==
                                          value
                                              .trim()
                                              .toLowerCase(),
                                );

                                if (duplicate) {
                                  return 'Code exists';
                                }

                                return null;
                              },
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Category',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 6),

                                DropdownButtonFormField<
                                    String>(
                                  value: category,
                                  isExpanded: true,
                                  decoration:
                                      fieldDecoration(
                                    '-select-',
                                  ),
                                  items:
                                      categories.map((item) {
                                    return DropdownMenuItem(
                                      value: item,
                                      child: Text(
                                        item,
                                        style:
                                            const TextStyle(
                                          fontSize: 13,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      category = value;
                                    });
                                  },
                                  validator: (value) {
                                    if (value == null) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                formButtons(
                  resetForm,
                  saveSubject,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// P5 - DELETE SUBJECT PAGE
// ==========================================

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

              const SizedBox(height: 30),

              const Icon(
                Icons.delete_forever_outlined,
                size: 140,
                color: blueColor,
              ),

              const SizedBox(height: 30),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F5F7),
                  borderRadius:
                      BorderRadius.circular(25),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,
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

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFFD9DEE1),
                        foregroundColor: Colors.red,
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.pop(context, true);
                      },
                      child: const Text('Delete'),
                    ),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFFD9DEE1),
                        foregroundColor: Colors.black,
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.pop(context, false);
                      },
                      child: const Text('Cancel'),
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

// ==========================================
// P7 - UPDATE PROFILE PAGE
// ==========================================

class UpdateProfilePage extends StatefulWidget {
  final String name;
  final String email;
  final String phone;

  const UpdateProfilePage({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
  });

  @override
  State<UpdateProfilePage> createState() =>
      _UpdateProfilePageState();
}

class _UpdateProfilePageState
    extends State<UpdateProfilePage> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.name,
    );

    emailController = TextEditingController(
      text: widget.email,
    );

    phoneController = TextEditingController(
      text: widget.phone,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void resetProfile() {
    formKey.currentState?.reset();

    nameController.text = widget.name;
    emailController.text = widget.email;
    phoneController.text = widget.phone;
  }

  void saveProfile() {
    if (!formKey.currentState!.validate()) return;

    Navigator.pop(context, {
      'name': nameController.text.trim(),
      'email': emailController.text.trim(),
      'phone': phoneController.text.trim(),
    });
  }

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
          padding: const EdgeInsets.all(22),
          child: Form(
            key: formKey,
            child: Column(
              children: [
                const Text(
                  'Update Profile',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 30),

                const CircleAvatar(
                  radius: 65,
                  backgroundColor: Color(0xFFE7A79D),
                  child: Icon(
                    Icons.person,
                    size: 80,
                  ),
                ),

                const SizedBox(height: 30),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: blueColor,
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      formField(
                        'Full Name',
                        nameController,
                      ),

                      const SizedBox(height: 15),

                      formField(
                        'Email',
                        emailController,
                        keyboardType:
                            TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Email is required';
                          }

                          final validEmail = RegExp(
                            r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                          ).hasMatch(value.trim());

                          if (!validEmail) {
                            return 'Enter a valid email';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 15),

                      formField(
                        'Phone Number',
                        phoneController,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Phone is required';
                          }

                          final validPhone = RegExp(
                            r'^[+0-9][0-9\s-]{6,19}$',
                          ).hasMatch(value.trim());

                          if (!validPhone) {
                            return 'Invalid phone number';
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                formButtons(
                  resetProfile,
                  saveProfile,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// REUSABLE FORM WIDGETS
// ==========================================

InputDecoration fieldDecoration(String? hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 12),
    filled: true,
    fillColor: Colors.white,
    isDense: true,
    contentPadding: const EdgeInsets.all(12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide.none,
    ),
  );
}

Widget formField(
  String label,
  TextEditingController controller, {
  String? hint,
  TextInputType? keyboardType,
  String? Function(String?)? validator,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
        ),
      ),

      const SizedBox(height: 6),

      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: fieldDecoration(hint),
        validator: validator ??
            (value) {
              if (value == null ||
                  value.trim().isEmpty) {
                return 'Required';
              }

              return null;
            },
      ),
    ],
  );
}

Widget formButtons(
  VoidCallback onReset,
  VoidCallback onRegister,
) {
  return Row(
    children: [
      Expanded(
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD7D7D7),
            foregroundColor: Colors.black54,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: onReset,
          child: const Text('RESET'),
        ),
      ),

      const SizedBox(width: 10),

      Expanded(
        flex: 2,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: purpleColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: onRegister,
          child: const Text('REGISTER'),
        ),
      ),
    ],
  );
}
