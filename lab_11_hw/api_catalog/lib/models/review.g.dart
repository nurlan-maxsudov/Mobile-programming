// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Review _$ReviewFromJson(Map<String, dynamic> json) => Review(
  rating: (json['rating'] as num).toInt(),
  comment: json['comment'] as String,
  reviewerName: json['reviewerName'] as String,
  date: DateTime.parse(json['date'] as String),
);

Map<String, dynamic> _$ReviewToJson(Review instance) => <String, dynamic>{
  'rating': instance.rating,
  'comment': instance.comment,
  'reviewerName': instance.reviewerName,
  'date': instance.date.toIso8601String(),
};
