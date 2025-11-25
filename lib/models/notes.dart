import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';


class Todo {
  final int? id;
  final String title;
  final String description;
  final String createdAt;
  final int isCompleted; // 0 or 1
  final String color; // store Color.value.toString()
  final String category; // e.g. Work, Personal

  Todo({
    this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.isCompleted,
    required this.color,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'createdAt': createdAt,
      'isCompleted': isCompleted,
      'color': color,
      'category': category,
    };
  }

  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      createdAt: map['createdAt'],
      isCompleted: map['isCompleted'],
      color: map['color'],
      category: map['category'],
    );
  }
}



