enum JobType { protect, unlock }

class PasswordJob {
  final String id;
  final JobType type;
  final String fileName;
  final String outputPath;
  final DateTime createdAt;

  const PasswordJob({
    required this.id,
    required this.type,
    required this.fileName,
    required this.outputPath,
    required this.createdAt,
  });

  factory PasswordJob.fromMap(Map<String, dynamic> m) => PasswordJob(
        id: m['id'] as String,
        type: m['type'] == 'protect' ? JobType.protect : JobType.unlock,
        fileName: m['file_name'] as String,
        outputPath: m['output_path'] as String,
        createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type == JobType.protect ? 'protect' : 'unlock',
        'file_name': fileName,
        'output_path': outputPath,
        'created_at': createdAt.millisecondsSinceEpoch,
      };
}
