class PastPaper {
  final String id;
  final String course;
  final int year;
  final String semester;
  final String paperType;
  final String location;
  final bool hasAnswer;
  final bool isFavourite;
  final String? filePath;

  const PastPaper(
    this.id,
    this.course,
    this.year,
    this.semester,
    this.paperType,
    this.location, {
    this.hasAnswer = false,
    this.isFavourite = false,
    this.filePath,
  });

  PastPaper copyWith({
    String? course,
    int? year,
    String? semester,
    String? paperType,
    String? location,
    bool? hasAnswer,
    bool? isFavourite,
    String? filePath,
    bool removeFile = false,
  }) => PastPaper(
    id,
    course ?? this.course,
    year ?? this.year,
    semester ?? this.semester,
    paperType ?? this.paperType,
    location ?? this.location,
    hasAnswer: hasAnswer ?? this.hasAnswer,
    isFavourite: isFavourite ?? this.isFavourite,
    filePath: removeFile ? null : (filePath ?? this.filePath),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'course': course,
    'year': year,
    'semester': semester,
    'paperType': paperType,
    'location': location,
    'hasAnswer': hasAnswer,
    'isFavourite': isFavourite,
    'filePath': filePath,
  };

  factory PastPaper.fromJson(Map<String, dynamic> j) => PastPaper(
    j['id'],
    j['course'],
    j['year'],
    j['semester'],
    j['paperType'],
    j['location'],
    hasAnswer: j['hasAnswer'] ?? false,
    isFavourite: j['isFavourite'] ?? false,
    filePath: j['filePath'] as String?,
  );
}
