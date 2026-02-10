import 'package:flutter/material.dart';
import '../../services/database_service.dart';

class AddContentScreen extends StatefulWidget {
  @override
  _AddContentScreenState createState() => _AddContentScreenState();
}

class _AddContentScreenState extends State<AddContentScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _urlController = TextEditingController();

  bool _isLoading = false; // දත්ත සුරැකෙන බව හඳුනා ගැනීමට

  String _selectedGrade = '1 ශ්‍රේණිය';
  String _selectedMedium = 'සිංහල';
  String _selectedSubject = 'මව්බස - ඇගයීම්';
  String _selectedCriteria = 'පොදු';
  String _type = 'pdf';

  final List<String> _grades = ['1 ශ්‍රේණිය', '2 ශ්‍රේණිය', '3 ශ්‍රේණිය', '4 ශ්‍රේණිය', '5 ශ්‍රේණිය', '6 ශ්‍රේණිය', '7 ශ්‍රේණිය', '8 ශ්‍රේණිය', '9 ශ්‍රේණිය', 'සාමාන්‍ය පෙළ', 'උසස් පෙළ'];
  final List<String> _subjects = ['මව්බස - ඇගයීම්', 'මව්බස - අන්තර්ක්‍රියාකාරී පාඩම්', 'ගණිතය', 'විද්‍යාව', 'ඉංග්‍රීසි', 'ඉතිහාසය', 'තොරතුරු තාක්ෂණය'];

  // නිර්ණායක සිංහලට පරිවර්තනය කරන ලදී
  final List<String> _criteriaList = ['පොදු', 'ඒකක', 'පසුගිය ප්‍රශ්න පත්‍ර', 'ප්‍රශ්නාවලි'];

  List<String> _getAvailableMediums() {
    List<String> lowGrades = ['1 ශ්‍රේණිය', '2 ශ්‍රේණිය', '3 ශ්‍රේණිය', '4 ශ්‍රේණිය', '5 ශ්‍රේණිය'];
    if (lowGrades.contains(_selectedGrade)) return ['සිංහල'];
    return ['සිංහල', 'ඉංග්‍රීසි', 'දෙමළ'];
  }

  String _convertToDirectLink(String url) {
    if (url.contains('drive.google.com')) {
      final regExp = RegExp(r"/d/(.+?)/");
      final match = regExp.firstMatch(url);
      if (match != null) return "https://drive.google.com/uc?export=download&id=${match.group(1)}";
    }
    return url;
  }

  // දත්ත සුරැකීමේ function එක
  void _saveData() async {
    if (_titleController.text.isEmpty || _urlController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("කරුණාකර මාතෘකාව සහ සබැඳිය ඇතුළත් කරන්න")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      // මෙහි 'await' භාවිතා කිරීම අනිවාර්ය වේ
      await DatabaseService().addContentDetailed(
        title: _titleController.text,
        desc: _descController.text,
        type: _type,
        url: _convertToDirectLink(_urlController.text),
        grade: _selectedGrade,
        medium: _selectedMedium,
        subject: _selectedSubject,
        criteria: _selectedCriteria,
      );

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("දත්ත සාර්ථකව ඇතුළත් කරන ලදී!")));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("දෝෂයක් සිදු විය: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    List<String> currentMediums = _getAvailableMediums();
    if (!currentMediums.contains(_selectedMedium)) _selectedMedium = currentMediums.first;

    return Scaffold(
      appBar: AppBar(title: Text("නව තොරතුරු ඇතුළත් කරන්න"), backgroundColor: Colors.teal, foregroundColor: Colors.white),
      body: _isLoading
          ? Center(child: CircularProgressIndicator()) // දත්ත සුරැකෙන අතරතුර පෙන්වයි
          : SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(controller: _titleController, decoration: InputDecoration(labelText: "මාතෘකාව")),
              TextField(controller: _descController, decoration: InputDecoration(labelText: "විස්තරය")),
              TextField(controller: _urlController, decoration: InputDecoration(labelText: "ගූගල් ඩ්‍රයිව් සබැඳිය")),
              SizedBox(height: 20),
              _buildDropdown("ශ්‍රේණිය තෝරන්න", _selectedGrade, _grades, (val) => setState(() => _selectedGrade = val!)),
              _buildDropdown("මාධ්‍යය තෝරන්න", _selectedMedium, currentMediums, (val) => setState(() => _selectedMedium = val!)),
              _buildDropdown("විෂය තෝරන්න", _selectedSubject, _subjects, (val) => setState(() => _selectedSubject = val!)),
              _buildDropdown("වර්ගීකරණය තෝරන්න", _selectedCriteria, _criteriaList, (val) => setState(() => _selectedCriteria = val!)),
              _buildDropdown("ගොනු වර්ගය", _type, ['pdf', 'video'], (val) => setState(() => _type = val!)),
              SizedBox(height: 30),
              ElevatedButton(
                onPressed: _saveData, // නව function එකට සම්බන්ධ කරන ලදී
                style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, 50),
                    backgroundColor: Colors.teal,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: Text("Firebase වෙත දත්ත ඇතුළත් කරන්න", style: TextStyle(color: Colors.white, fontSize: 16)),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey)),
        DropdownButton<String>(
          isExpanded: true,
          value: value,
          items: items.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
          onChanged: onChanged,
        ),
        SizedBox(height: 10),
      ],
    );
  }
}