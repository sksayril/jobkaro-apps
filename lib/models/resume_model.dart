import 'dart:io';

class ResumeData {
  String name;
  String email;
  String phone;
  String address;
  String city;
  String state;
  String zipCode;
  String summary;
  File? profileImage;
  List<Experience> experience;
  List<Education> education;
  List<String> skills;
  List<String> languages;
  List<String> interests;
  List<Reference> references;
  List<Project> projects;
  List<Publication> publications;

  ResumeData({
    this.name = '',
    this.email = '',
    this.phone = '',
    this.address = '',
    this.city = '',
    this.state = '',
    this.zipCode = '',
    this.summary = '',
    this.profileImage,
    List<Experience>? experience,
    List<Education>? education,
    List<String>? skills,
    List<String>? languages,
    List<String>? interests,
    List<Reference>? references,
    List<Project>? projects,
    List<Publication>? publications,
  })  : experience = experience ?? [],
        education = education ?? [],
        skills = skills ?? [],
        languages = languages ?? [],
        interests = interests ?? [],
        references = references ?? [],
        projects = projects ?? [],
        publications = publications ?? [];

  ResumeData copyWith({
    String? name,
    String? email,
    String? phone,
    String? address,
    String? city,
    String? state,
    String? zipCode,
    String? summary,
    File? profileImage,
    List<Experience>? experience,
    List<Education>? education,
    List<String>? skills,
    List<String>? languages,
    List<String>? interests,
    List<Reference>? references,
    List<Project>? projects,
    List<Publication>? publications,
  }) {
    return ResumeData(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      zipCode: zipCode ?? this.zipCode,
      summary: summary ?? this.summary,
      profileImage: profileImage ?? this.profileImage,
      experience: experience ?? List.from(this.experience),
      education: education ?? List.from(this.education),
      skills: skills ?? List.from(this.skills),
      languages: languages ?? List.from(this.languages),
      interests: interests ?? List.from(this.interests),
      references: references ?? List.from(this.references),
      projects: projects ?? List.from(this.projects),
      publications: publications ?? List.from(this.publications),
    );
  }
}

class Experience {
  String jobTitle;
  String company;
  String location;
  String startDate;
  String endDate;
  bool isCurrentJob;
  String description;

  Experience({
    this.jobTitle = '',
    this.company = '',
    this.location = '',
    this.startDate = '',
    this.endDate = '',
    this.isCurrentJob = false,
    this.description = '',
  });
}

class Education {
  String degree;
  String institution;
  String location;
  String startDate;
  String endDate;
  String fieldOfStudy;

  Education({
    this.degree = '',
    this.institution = '',
    this.location = '',
    this.startDate = '',
    this.endDate = '',
    this.fieldOfStudy = '',
  });
}

class Reference {
  String name;
  String title;
  String company;
  String phone;
  String email;

  Reference({
    this.name = '',
    this.title = '',
    this.company = '',
    this.phone = '',
    this.email = '',
  });
}

class Project {
  String name;
  String description;
  String url;

  Project({
    this.name = '',
    this.description = '',
    this.url = '',
  });
}

class Publication {
  String title;
  String date;
  String description;

  Publication({
    this.title = '',
    this.date = '',
    this.description = '',
  });
}
