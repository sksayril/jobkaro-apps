import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/resume_model.dart';
import 'resume_builder_screen.dart';
import 'resume_preview_screen.dart';

class ResumeEditorScreen extends StatefulWidget {
  final TemplateInfo template;

  const ResumeEditorScreen({super.key, required this.template});

  @override
  State<ResumeEditorScreen> createState() => _ResumeEditorScreenState();
}

class _ResumeEditorScreenState extends State<ResumeEditorScreen> {
  int _currentStep = 0;
  ResumeData _resumeData = ResumeData();
  final ImagePicker _picker = ImagePicker();

  final List<String> _steps = [
    'Personal Info',
    'Experience',
    'Education',
    'Skills',
    'Projects',
    'References',
  ];

  @override
  void initState() {
    super.initState();
    // Initialize with some dummy data for easier testing if needed
    // or keep it empty as per requirements.
  }

  void _nextStep() {
    if (_currentStep < _steps.length - 1) {
      setState(() {
        _currentStep++;
      });
    } else {
      _finish();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    } else {
      Navigator.pop(context);
    }
  }

  void _finish() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResumePreviewScreen(
          resumeData: _resumeData,
          template: widget.template,
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _resumeData.profileImage = File(image.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, dynamic result) {
          if (didPop) return;
          _previousStep();
        },
        child: Stack(
          children: [
            // Background Gradient
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 220,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      widget.template.accentColor,
                      widget.template.accentColor.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                ),
              ),
            ),
            
            SafeArea(
              child: Column(
                children: [
                  // Custom App Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
                    child: Row(
                      children: [
                        IconButton(
                          iconSize: 28,
                          padding: const EdgeInsets.all(12),
                          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                          onPressed: _previousStep,
                        ),
                        Expanded(
                          child: Text(
                            _steps[_currentStep],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: TextButton(
                            onPressed: _finish,
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text(
                              'PREVIEW',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 10),
                  _buildProgressBar(),
                  const SizedBox(height: 20),
                  
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.all(25),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: KeyedSubtree(
                              key: ValueKey<int>(_currentStep),
                              child: _buildCurrentStepForm(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Step ${_currentStep + 1} of ${_steps.length}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${((_currentStep + 1) / _steps.length * 100).toInt()}%',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (_currentStep + 1) / _steps.length,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStepForm() {
    switch (_currentStep) {
      case 0:
        return _buildPersonalInfoForm();
      case 1:
        return _buildExperienceForm();
      case 2:
        return _buildEducationForm();
      case 3:
        return _buildSkillsForm();
      case 4:
        return _buildProjectsForm();
      case 5:
        return _buildReferencesForm();
      default:
        return Container();
    }
  }

  Widget _buildPersonalInfoForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: widget.template.accentColor.withOpacity(0.2), width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: widget.template.accentColor.withOpacity(0.1),
                      blurRadius: 15,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: const Color(0xFFF0F4FF),
                  backgroundImage: _resumeData.profileImage != null
                      ? FileImage(_resumeData.profileImage!)
                      : null,
                  child: _resumeData.profileImage == null
                      ? Icon(Icons.person_outline, size: 50, color: widget.template.accentColor)
                      : null,
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: widget.template.accentColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        const Text('Contact Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 15),
        _buildTextField('Full Name', (val) => _resumeData.name = val, initialValue: _resumeData.name, icon: Icons.person),
        _buildTextField('Email', (val) => _resumeData.email = val, initialValue: _resumeData.email, icon: Icons.email, keyboardType: TextInputType.emailAddress),
        _buildTextField('Phone', (val) => _resumeData.phone = val, initialValue: _resumeData.phone, icon: Icons.phone, keyboardType: TextInputType.phone),
        _buildTextField('Address', (val) => _resumeData.address = val, initialValue: _resumeData.address, icon: Icons.location_on),
        const SizedBox(height: 10),
        const Text('Professional Summary', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        _buildTextField('Summary', (val) => _resumeData.summary = val, initialValue: _resumeData.summary, maxLines: 4),
      ],
    );
  }

  Widget _buildExperienceForm() {
    return Column(
      children: [
        ..._resumeData.experience.asMap().entries.map((entry) {
          int index = entry.key;
          Experience exp = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Experience #${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => setState(() => _resumeData.experience.removeAt(index)),
                      ),
                    ],
                  ),
                  _buildTextField('Job Title', (val) => exp.jobTitle = val, initialValue: exp.jobTitle),
                  _buildTextField('Company', (val) => exp.company = val, initialValue: exp.company),
                  _buildTextField('Duration (e.g. 2020 - 2023)', (val) => exp.startDate = val, initialValue: exp.startDate),
                  _buildTextField('Description', (val) => exp.description = val, initialValue: exp.description, maxLines: 2),
                ],
              ),
            ),
          );
        }),
        ElevatedButton.icon(
          onPressed: () => setState(() => _resumeData.experience.add(Experience())),
          icon: const Icon(Icons.add),
          label: const Text('Add Experience'),
        ),
      ],
    );
  }

  Widget _buildEducationForm() {
    return Column(
      children: [
        ..._resumeData.education.asMap().entries.map((entry) {
          int index = entry.key;
          Education edu = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Education #${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => setState(() => _resumeData.education.removeAt(index)),
                      ),
                    ],
                  ),
                  _buildTextField('Degree', (val) => edu.degree = val, initialValue: edu.degree),
                  _buildTextField('Institution', (val) => edu.institution = val, initialValue: edu.institution),
                  _buildTextField('Duration', (val) => edu.startDate = val, initialValue: edu.startDate),
                ],
              ),
            ),
          );
        }),
        ElevatedButton.icon(
          onPressed: () => setState(() => _resumeData.education.add(Education())),
          icon: const Icon(Icons.add),
          label: const Text('Add Education'),
        ),
      ],
    );
  }

  Widget _buildSkillsForm() {
    TextEditingController skillCtrl = TextEditingController();
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildTextField('Add Skill', (val) {}, controller: skillCtrl),
            ),
            IconButton(
              icon: Icon(Icons.add_circle, color: widget.template.accentColor),
              onPressed: () {
                if (skillCtrl.text.isNotEmpty) {
                  setState(() => _resumeData.skills.add(skillCtrl.text));
                  skillCtrl.clear();
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: _resumeData.skills.asMap().entries.map((entry) {
            return Chip(
              label: Text(entry.value),
              onDeleted: () => setState(() => _resumeData.skills.removeAt(entry.key)),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildProjectsForm() {
    return Column(
      children: [
        ..._resumeData.projects.asMap().entries.map((entry) {
          int index = entry.key;
          Project proj = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Project #${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => setState(() => _resumeData.projects.removeAt(index)),
                      ),
                    ],
                  ),
                  _buildTextField('Project Name', (val) => proj.name = val, initialValue: proj.name),
                  _buildTextField('Description', (val) => proj.description = val, initialValue: proj.description, maxLines: 2),
                ],
              ),
            ),
          );
        }),
        ElevatedButton.icon(
          onPressed: () => setState(() => _resumeData.projects.add(Project())),
          icon: const Icon(Icons.add),
          label: const Text('Add Project'),
        ),
      ],
    );
  }

  Widget _buildReferencesForm() {
     return Column(
      children: [
        ..._resumeData.references.asMap().entries.map((entry) {
          int index = entry.key;
          Reference ref = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Reference #${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => setState(() => _resumeData.references.removeAt(index)),
                      ),
                    ],
                  ),
                  _buildTextField('Name', (val) => ref.name = val, initialValue: ref.name),
                  _buildTextField('Contact info', (val) => ref.phone = val, initialValue: ref.phone),
                ],
              ),
            ),
          );
        }),
        ElevatedButton.icon(
          onPressed: () => setState(() => _resumeData.references.add(Reference())),
          icon: const Icon(Icons.add),
          label: const Text('Add Reference'),
        ),
      ],
    );
  }

  Widget _buildTextField(String label, Function(String) onChanged, {String? initialValue, int maxLines = 1, TextEditingController? controller, IconData? icon, TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller ?? (initialValue != null ? TextEditingController(text: initialValue) : null),
            keyboardType: keyboardType,
            decoration: InputDecoration(
              prefixIcon: icon != null ? Icon(icon, color: widget.template.accentColor, size: 20) : null,
              hintText: 'Enter $label',
              hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
              filled: true,
              fillColor: const Color(0xFFF9FAFF),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(color: widget.template.accentColor, width: 1.5),
              ),
            ),
            maxLines: maxLines,
            onChanged: onChanged,
            style: const TextStyle(fontSize: 15, color: Color(0xFF1E232C)),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _previousStep,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  side: BorderSide(color: widget.template.accentColor.withOpacity(0.3)),
                ),
                child: Text(
                  'BACK',
                  style: TextStyle(
                    color: widget.template.accentColor,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            )
          else
            const Spacer(),
          
          const SizedBox(width: 20),
          
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _nextStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.template.accentColor,
                elevation: 5,
                shadowColor: widget.template.accentColor.withOpacity(0.5),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _currentStep == _steps.length - 1 ? 'FINISH' : 'NEXT',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _currentStep == _steps.length - 1 ? Icons.check_circle : Icons.arrow_forward,
                    color: Colors.white,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
