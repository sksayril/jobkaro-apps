import 'package:flutter/material.dart';

class JobFilter {
  String? q;
  String? title;
  String? company;
  String? location;
  String? skill;

  JobFilter({
    this.q,
    this.title,
    this.company,
    this.location,
    this.skill,
  });

  bool get hasFilters {
    return (q?.isNotEmpty ?? false) ||
        (title?.isNotEmpty ?? false) ||
        (company?.isNotEmpty ?? false) ||
        (location?.isNotEmpty ?? false) ||
        (skill?.isNotEmpty ?? false);
  }

  void clear() {
    q = null;
    title = null;
    company = null;
    location = null;
    skill = null;
  }
}

class JobFilterDialog extends StatefulWidget {
  final JobFilter? initialFilter;
  final String? initialQuery;

  const JobFilterDialog({
    super.key,
    this.initialFilter,
    this.initialQuery,
  });

  @override
  State<JobFilterDialog> createState() => _JobFilterDialogState();
}

class _JobFilterDialogState extends State<JobFilterDialog> {
  late TextEditingController _generalSearchController;
  late TextEditingController _titleController;
  late TextEditingController _companyController;
  late TextEditingController _locationController;
  late TextEditingController _skillController;

  @override
  void initState() {
    super.initState();
    _generalSearchController = TextEditingController(
      text: widget.initialFilter?.q ?? widget.initialQuery ?? '',
    );
    _titleController = TextEditingController(
      text: widget.initialFilter?.title ?? '',
    );
    _companyController = TextEditingController(
      text: widget.initialFilter?.company ?? '',
    );
    _locationController = TextEditingController(
      text: widget.initialFilter?.location ?? '',
    );
    _skillController = TextEditingController(
      text: widget.initialFilter?.skill ?? '',
    );
  }

  @override
  void dispose() {
    _generalSearchController.dispose();
    _titleController.dispose();
    _companyController.dispose();
    _locationController.dispose();
    _skillController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final filter = JobFilter(
      q: _generalSearchController.text.trim().isEmpty
          ? null
          : _generalSearchController.text.trim(),
      title: _titleController.text.trim().isEmpty
          ? null
          : _titleController.text.trim(),
      company: _companyController.text.trim().isEmpty
          ? null
          : _companyController.text.trim(),
      location: _locationController.text.trim().isEmpty
          ? null
          : _locationController.text.trim(),
      skill: _skillController.text.trim().isEmpty
          ? null
          : _skillController.text.trim(),
    );
    Navigator.pop(context, filter);
  }

  void _clearFilters() {
    setState(() {
      _generalSearchController.clear();
      _titleController.clear();
      _companyController.clear();
      _locationController.clear();
      _skillController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF0091FF),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Filter Jobs',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'General Search',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF8391A1),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _generalSearchController,
                      hintText: 'Search in job title, company, location, skills...',
                      icon: Icons.search,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Specific Filters',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF8391A1),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _titleController,
                      hintText: 'Job Title (e.g., Software Developer)',
                      icon: Icons.work_outline,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _companyController,
                      hintText: 'Company Name (e.g., TechFlow Solutions)',
                      icon: Icons.business_outlined,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _locationController,
                      hintText: 'Location (e.g., Mumbai, Delhi)',
                      icon: Icons.location_on_outlined,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _skillController,
                      hintText: 'Required Skill (e.g., Flutter, React)',
                      icon: Icons.code_outlined,
                    ),
                    const SizedBox(height: 8),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Note: You can use multiple filters together. They will be combined with AND logic.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF8391A1),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Footer Buttons
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(
                    color: Colors.grey.withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _clearFilters,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: Color(0xFF0091FF)),
                      ),
                      child: const Text(
                        'Clear All',
                        style: TextStyle(
                          color: Color(0xFF0091FF),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _applyFilters,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0091FF),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Apply Filters',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8ECF4)),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(color: Color(0xFF8391A1), fontSize: 14),
          prefixIcon: Icon(icon, color: const Color(0xFF8391A1), size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        style: const TextStyle(fontSize: 14, color: Color(0xFF1E232C)),
      ),
    );
  }
}
