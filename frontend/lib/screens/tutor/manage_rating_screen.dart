import 'package:flutter/material.dart';
import '../../widgets/custom_ui.dart';
import '../../services/api_service.dart';

class ManageRatingsScreen extends StatefulWidget {
  final int tutorID;
  const ManageRatingsScreen({super.key, required this.tutorID});

  @override
  State<ManageRatingsScreen> createState() => _ManageRatingsScreenState();
}

class _ManageRatingsScreenState extends State<ManageRatingsScreen> {
  final Color primaryColor = const Color(0xFF1B625F);
  
  List<dynamic> ratings = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchRatings();
  }

  Future<void> _fetchRatings() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await ApiService.getTutorRatings(widget.tutorID);
      if (!mounted) return;
      
      setState(() {
        ratings = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  String formatDate(dynamic value) {
    if (value == null) return 'Date unavailable';
    final date = DateTime.tryParse(value.toString());
    if (date == null) return value.toString();
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Widget buildStarRating(double score) {
    int roundedScore = score.round();
    return Row(
      children: List.generate(5, (index) {
        return Icon(
          index < roundedScore ? Icons.star : Icons.star_border,
          color: Colors.amber,
          size: 20,
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Ratings', style: TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : errorMessage != null
                  ? Center(child: Text('Error: $errorMessage', style: const TextStyle(color: Colors.red)))
                  : ratings.isEmpty
                      ? const Center(
                          child: Text(
                            'No ratings yet.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: ratings.length,
                          itemBuilder: (context, index) {
                            final rating = ratings[index];
                            final score = double.tryParse(rating['score']?.toString() ?? '0') ?? 0.0;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: CustomCard(
                                color: Colors.white,
                                radius: 15,
                                padding: const EdgeInsets.all(15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          rating['studentName']?.toString() ?? 'Unknown Student',
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                        Text(
                                          formatDate(rating['ratingDate']),
                                          style: TextStyle(color: Colors.grey[500], fontSize: 11),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      'Subject: ${rating['subjectName'] ?? 'Unknown'}',
                                      style: TextStyle(color: Colors.grey[700], fontSize: 13),
                                    ),
                                    const SizedBox(height: 8),
                                    buildStarRating(score),
                                    const SizedBox(height: 8),
                                    Text(
                                      rating['comment']?.toString() ?? 'No comment',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
        ),
      ),
    );
  }
}