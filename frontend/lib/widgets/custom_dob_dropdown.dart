import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class CustomDOBDropdown extends StatefulWidget {
  final void Function(String dob)? onChanged;

  const CustomDOBDropdown({super.key, this.onChanged});

  @override
  State<CustomDOBDropdown> createState() => _CustomDOBDropdownState();
}

class _CustomDOBDropdownState extends State<CustomDOBDropdown> {
  String? selectedDay;
  String? selectedMonth;

  final List<String> days =
      List.generate(31, (index) => (index + 1).toString().padLeft(2, '0'));
  final List<String> months = [
    '01', '02', '03', '04', '05', '06',
    '07', '08', '09', '10', '11', '12'
  ];

  void _notifyChange() {
    if (selectedDay != null && selectedMonth != null) {
      final dob = "$selectedMonth-$selectedDay";
      if (widget.onChanged != null) {
        widget.onChanged!(dob);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 60, 
                child: DropdownButtonFormField<String>(
                  value: selectedDay,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: 'day'.tr(),
                    hintStyle: TextStyle(
                      color: Colors.black.withOpacity(0.3),
                      fontSize: 15,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  dropdownColor: Colors.white,
                  style: TextStyle(color: Colors.black),
                  isExpanded: true,
                  items: days
                      .map((day) => DropdownMenuItem(
                            value: day,
                            child: SizedBox(
                              height: 40,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(day),
                              ),
                            ),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedDay = value;
                    });
                    _notifyChange();
                  },
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 60,
                child: DropdownButtonFormField<String>(
                  value: selectedMonth,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: 'month'.tr(),
                    hintStyle: TextStyle(
                      color: Colors.black.withOpacity(0.3),
                      fontSize: 15,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  dropdownColor: Colors.white,
                  style: TextStyle(color: Colors.black),
                  isExpanded: true,
                  items: months
                      .map((month) => DropdownMenuItem(
                            value: month,
                            child: SizedBox(
                              height: 40,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(month),
                              ),
                            ),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedMonth = value;
                    });
                    _notifyChange();
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
