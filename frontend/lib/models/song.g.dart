// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'song.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Song _$SongFromJson(Map<String, dynamic> json) => Song(
      id: json['id'] as int? ?? 1,
      artist: json['artist'] as String? ?? '',
      title: json['title'] as String? ?? '',
      year: json['year'] as int? ?? 1900,
      imageUrl: json['imageUrl'] as String? ?? '',
    );

Map<String, dynamic> _$SongToJson(Song instance) => <String, dynamic>{
      'id': instance.id,
      'artist': instance.artist,
      'title': instance.title,
      'year': instance.year,
      'imageUrl': instance.imageUrl,
    };
