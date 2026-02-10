import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../widgets/category_button.dart';
import '../../services/database_service.dart';
import '../../models/content_model.dart';

// බාගත කිරීමේ සහායක ශ්‍රිතය
Future<void> _launchDownloadUrl(String url, BuildContext context) async {
  final Uri uri = Uri.parse(url);
  try {
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('සබැඳිය විවෘත කිරීමට නොහැක');
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("බාගත කිරීමේ දෝෂයක්: $e")));
  }
}

// 1. මුල් තිරය (Home Screen) - Eye-catching Grade Cards
class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final List<Map<String, dynamic>> categories = [
    {"label": "1 ශ්‍රේණිය", "icon": Icons.looks_one, "color": Colors.blue},
    {"label": "2 ශ්‍රේණිය", "icon": Icons.looks_two, "color": Colors.green},
    {"label": "3 ශ්‍රේණිය", "icon": Icons.looks_3, "color": Colors.orange},
    {"label": "4 ශ්‍රේණිය", "icon": Icons.looks_4, "color": Colors.red},
    {"label": "5 ශ්‍රේණිය", "icon": Icons.looks_5, "color": Colors.purple},
    {"label": "6 ශ්‍රේණිය", "icon": Icons.looks_6, "color": Colors.teal},
    {"label": "7 ශ්‍රේණිය", "icon": Icons.filter_7, "color": Colors.indigo},
    {"label": "8 ශ්‍රේණිය", "icon": Icons.filter_8, "color": Colors.pink},
    {"label": "9 ශ්‍රේණිය", "icon": Icons.filter_9, "color": Colors.amber},
    {"label": "සාමාන්‍ය පෙළ", "icon": Icons.school, "color": Colors.cyan},
    {"label": "උසස් පෙළ", "icon": Icons.auto_stories, "color": Colors.deepOrange},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          _buildHeader(),

          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                childAspectRatio: 0.95, // කාඩ්පත් වඩාත් විශාලව පෙන්වීමට
              ),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final Color baseColor = category['color'];

                return InkWell(
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => CategoryDetailScreen(categoryName: category['label'])
                        )
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      // වඩාත් ආකර්ෂණීය Gradient එකක්
                      gradient: LinearGradient(
                        colors: [baseColor.withOpacity(0.7), baseColor],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: baseColor.withOpacity(0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Icon එක සඳහා සුදු පැහැති පසුබිමක්
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(category['icon'], color: Colors.white, size: 45),
                        ),
                        const SizedBox(height: 15),
                        Text(
                          category['label'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          "පාඩම් නරඹන්න",
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 30),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Colors.teal, Colors.greenAccent]),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person)),
              IconButton(onPressed: () {}, icon: const Icon(Icons.notifications, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 20),
          const Text("Stavion Academy", style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          TextField(
            decoration: InputDecoration(
              filled: true, fillColor: Colors.white, hintText: "විෂයන් සොයන්න...",
              prefixIcon: const Icon(Icons.search, color: Colors.teal),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
    );
  }
}

// 2. මාධ්‍ය තේරීමේ තිරය
class CategoryDetailScreen extends StatelessWidget {
  final String categoryName;
  CategoryDetailScreen({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    final List<String> lowGrades = ['1 ශ්‍රේණිය', '2 ශ්‍රේණිය', '3 ශ්‍රේණිය', '4 ශ්‍රේණිය', '5 ශ්‍රේණිය'];
    final List<String> mediums = lowGrades.contains(categoryName) ? ["සිංහල මාධ්‍යය"] : ["සිංහල මාධ්‍යය", "ඉංග්‍රීසි මාධ්‍යය", "දෙමළ මාධ්‍යය"];

    return Scaffold(
      appBar: AppBar(title: Text(categoryName), backgroundColor: Colors.teal, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("ඔබේ මාධ්‍යය තෝරන්න", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.separated(
                itemCount: mediums.length,
                separatorBuilder: (context, index) => const SizedBox(height: 15),
                itemBuilder: (context, index) {
                  return ListTile(
                    tileColor: Colors.teal.shade50, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    leading: const Icon(Icons.language, color: Colors.teal),
                    title: Text(mediums[index], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => SubjectScreen(grade: categoryName, medium: mediums[index].split(' ')[0])));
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
}

// 3. විෂය තේරීමේ තිරය
class SubjectScreen extends StatelessWidget {
  final String grade;
  final String medium;
  SubjectScreen({super.key, required this.grade, required this.medium});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("$grade - $medium"), backgroundColor: Colors.teal, foregroundColor: Colors.white, elevation: 0),
      body: StreamBuilder<List<String>>(
        stream: DatabaseService().getAvailableSubjects(grade, medium),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("විෂයන් හමු නොවීය."));

          final subjects = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: subjects.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: InkWell(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => CriteriaScreen(grade: grade, medium: medium, subject: subjects[index])));
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.teal.shade400, Colors.teal.shade700],
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.teal.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5)),
                      ],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.white.withOpacity(0.2),
                          radius: 30,
                          child: const Icon(Icons.menu_book, color: Colors.white, size: 30),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(subjects[index], style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                              const Text("පාඩම් මාලාවන් නරඹන්න", style: TextStyle(color: Colors.white70, fontSize: 13)),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 18),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// 4. නිර්ණායක තේරීමේ තිරය
class CriteriaScreen extends StatelessWidget {
  final String grade;
  final String medium;
  final String subject;
  CriteriaScreen({super.key, required this.grade, required this.medium, required this.subject});

  final List<Map<String, dynamic>> criteria = [
    {"label": "පොදු", "id": "පොදු", "icon": Icons.dashboard, "color": Colors.orange},
    {"label": "ඒකක", "id": "ඒකක", "icon": Icons.list_alt, "color": Colors.blue},
    {"label": "පසුගිය ප්‍රශ්න පත්‍ර", "id": "පසුගිය ප්‍රශ්න පත්‍ර", "icon": Icons.history_edu, "color": Colors.red},
    {"label": "ප්‍රශ්නාවලි", "id": "ප්‍රශ්නාවලි", "icon": Icons.quiz, "color": Colors.purple},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(subject), backgroundColor: Colors.teal, foregroundColor: Colors.white),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 15, mainAxisSpacing: 15),
        itemCount: criteria.length,
        itemBuilder: (context, index) {
          return InkWell(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => ContentListScreen(grade: grade, medium: medium, subject: subject, criteria: criteria[index]['id'])));
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, spreadRadius: 2)],
                border: Border.all(color: Colors.teal.shade50),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(criteria[index]['icon'], size: 45, color: criteria[index]['color']),
                  const SizedBox(height: 12),
                  Text(criteria[index]['label'], textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// 5. අන්තර්ගත ලැයිස්තු තිරය
class ContentListScreen extends StatelessWidget {
  final String grade;
  final String medium;
  final String subject;
  final String criteria;

  ContentListScreen({super.key, required this.grade, required this.medium, required this.subject, required this.criteria});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(criteria), backgroundColor: Colors.teal, foregroundColor: Colors.white),
      body: StreamBuilder<List<ContentModel>>(
        stream: DatabaseService().getFilteredContents(grade: grade, medium: medium, subject: subject, criteria: criteria),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("දත්ත හමු නොවීය."));

          final docs = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final item = docs[index];
              return Card(
                elevation: 2, margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  leading: Icon(item.type == 'pdf' ? Icons.picture_as_pdf : Icons.play_circle, color: item.type == 'pdf' ? Colors.red : Colors.blue, size: 35),
                  title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(item.description),
                  trailing: IconButton(icon: const Icon(Icons.download_for_offline, color: Colors.teal, size: 28), onPressed: () => _launchDownloadUrl(item.url, context)),
                  onTap: () {
                    if (item.type == 'pdf') _launchDownloadUrl(item.url, context);
                    else if (item.type == 'video') Navigator.push(context, MaterialPageRoute(builder: (context) => VideoViewerScreen(url: item.url, title: item.title)));
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// 6. Video Viewer
class VideoViewerScreen extends StatefulWidget {
  final String url; final String title;
  const VideoViewerScreen({super.key, required this.url, required this.title});
  @override _VideoViewerScreenState createState() => _VideoViewerScreenState();
}

class _VideoViewerScreenState extends State<VideoViewerScreen> {
  late VideoPlayerController _vc; ChewieController? _cc;
  @override void initState() {
    super.initState();
    _vc = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _vc.initialize().then((_) => setState(() => _cc = ChewieController(videoPlayerController: _vc, autoPlay: true, aspectRatio: _vc.value.aspectRatio)));
  }
  @override void dispose() { _vc.dispose(); _cc?.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), backgroundColor: Colors.teal, actions: [IconButton(icon: const Icon(Icons.download), onPressed: () => _launchDownloadUrl(widget.url, context))]),
      backgroundColor: Colors.black, body: Center(child: _cc != null && _cc!.videoPlayerController.value.isInitialized ? Chewie(controller: _cc!) : const CircularProgressIndicator()),
    );
  }
}