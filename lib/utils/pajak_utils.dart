import 'package:flutter/material.dart';

enum StatusPajak {
  aman,
  warning,
  telat,
}

Color warnaStatusPajak(StatusPajak status) {
  switch (status) {
    case StatusPajak.aman:
      return Colors.green;
    case StatusPajak.warning:
      return Colors.orange;
    case StatusPajak.telat:
      return Colors.red;
  }
}

String labelStatusPajak(StatusPajak status) {
  switch (status) {
    case StatusPajak.aman:
      return "AMAN";
    case StatusPajak.warning:
      return "WARNING";
    case StatusPajak.telat:
      return "TELAT";
  }
}
