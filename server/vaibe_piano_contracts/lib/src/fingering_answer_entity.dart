import 'token_usage_entity.dart';

class FingeringAnswerEntity {
  const FingeringAnswerEntity({required this.answer, required this.usage});

  factory FingeringAnswerEntity.fromJson(Map<String, dynamic> json) =>
      FingeringAnswerEntity(
        answer: json['answer'] as String,
        usage: TokenUsageEntity.fromJson(
          json['usage'] as Map<String, dynamic>,
        ),
      );

  final String answer;
  final TokenUsageEntity usage;

  Map<String, dynamic> toJson() => {
    'answer': answer,
    'usage': usage.toJson(),
  };
}
