import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/text_overlay.dart';

class DraggableTextWidget extends StatefulWidget {
  final TextOverlay overlay;
  final Function(TextOverlay) onUpdate;
  final VoidCallback onDelete;

  const DraggableTextWidget({
    super.key,
    required this.overlay,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<DraggableTextWidget> createState() => _DraggableTextWidgetState();
}

class _DraggableTextWidgetState extends State<DraggableTextWidget> {
  late Offset _position;
  bool _isSelected = false;

  @override
  void initState() {
    super.initState();
    _position = widget.overlay.position;
  }

  TextStyle _getTextStyle() {
    try {
      return GoogleFonts.getFont(
        widget.overlay.fontFamily,
        fontSize: widget.overlay.fontSize,
        color: widget.overlay.color,
        fontWeight: widget.overlay.fontWeight,
        fontStyle:
            widget.overlay.isItalic ? FontStyle.italic : FontStyle.normal,
      );
    } catch (e) {
      return TextStyle(
        fontSize: widget.overlay.fontSize,
        color: widget.overlay.color,
        fontWeight: widget.overlay.fontWeight,
        fontStyle:
            widget.overlay.isItalic ? FontStyle.italic : FontStyle.normal,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _position.dx,
      top: _position.dy,
      child: GestureDetector(
        onTap: () {
          setState(() => _isSelected = !_isSelected);
        },
        onPanUpdate: (details) {
          setState(() {
            _position = Offset(
              _position.dx + details.delta.dx,
              _position.dy + details.delta.dy,
            );
          });
          widget.onUpdate(widget.overlay.copyWith(position: _position));
        },
        child: Container(
          decoration: BoxDecoration(
            border:
                _isSelected ? Border.all(color: Colors.blue, width: 1) : null,
          ),
          child: Stack(
            children: [
              Text(
                widget.overlay.text,
                style: _getTextStyle(),
              ),
              if (_isSelected)
                Positioned(
                  top: -8,
                  right: -8,
                  child: GestureDetector(
                    onTap: widget.onDelete,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
