import 'package:flutter/material.dart';
import 'package:sonic/features/fretboard/domain/fret_cell.dart';
import 'package:sonic/features/fretboard/domain/fretboard_engine.dart';

class FretboardWidget extends StatelessWidget {
  final Map<int, List<FretCell>> fretboard;
  final Function(FretCell)? onNoteTap;
  final Set<int>? highlightedNoteIndices;

  const FretboardWidget({
    super.key,
    required this.fretboard,
    this.onNoteTap,
    this.highlightedNoteIndices,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              for (int stringNum = 1; stringNum <= 6; stringNum++)
                _buildStringRow(stringNum, fretboard[stringNum]!),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStringRow(int stringNum, List<FretCell> frets) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // String line
        Container(
          height: 2.0 * (7 - stringNum) / 2, // Thicker strings for lower notes
          width: frets.length * 60.0,
          color: Colors.grey.withOpacity(0.3),
        ),
        Row(
          children: frets.map((cell) => _buildFretCell(cell)).toList(),
        ),
      ],
    );
  }

  Widget _buildFretCell(FretCell cell) {
    final isHighlighted = highlightedNoteIndices?.contains(cell.noteIndex) ?? false;
    
    return GestureDetector(
      onTap: () => onNoteTap?.call(cell),
      child: Container(
        width: 60,
        height: 40,
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(
              color: Colors.grey.withOpacity(0.5),
              width: 2,
            ),
          ),
        ),
        child: Center(
          child: isHighlighted
              ? Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyan.withOpacity(0.5),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                    color: Colors.cyan,
                  ),
                  child: Center(
                    child: Text(
                      cell.note,
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
