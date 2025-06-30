import 'package:flutter/material.dart';

// class ExpandableText extends StatefulWidget {
//   final String text;
//   final TextStyle? style;
//   final TextAlign? textAlign;
//   final Duration animationDuration;
//   final Curve animationCurve;

//   const ExpandableText({
//     required this.text,
//     this.style,
//     this.textAlign,
//     this.animationDuration = const Duration(milliseconds: 300),
//     this.animationCurve = Curves.easeInOut, // Default collapsed height
//     Key? key,
//   }) : super(key: key);

//   @override
//   State<ExpandableText> createState() => _ExpandableTextState();
// }

class ExpandableText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final TextStyle? btnTxtstyle;
  final int? minLine;
  final String expandText;
  final String collapseText;

  const ExpandableText({
    super.key,
    required this.text,
    this.style,
    this.btnTxtstyle = const TextStyle(color: Colors.blue),
    this.minLine = 3,
    this.expandText = 'Show more',
    this.collapseText = 'Show less',
  });

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText>
    with SingleTickerProviderStateMixin {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              isExpanded = !isExpanded;
            });
          },
          child: Text(
            widget.text,
            maxLines: isExpanded ? 1000 : widget.minLine,
            style: widget.style,
            softWrap: true,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          isExpanded ? widget.collapseText : widget.expandText,
          style: widget.btnTxtstyle,
        ),
      ],
    );
  }
}


// class _ExpandableTextState extends State<ExpandableText> {
//   double? fullHeight;
//   double? threeLineHeight;

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) => _calculateHeights());
//   }

//   void _calculateHeights() {
//     final textSpan = TextSpan(
//       text: widget.text,
//       style: widget.style ?? DefaultTextStyle.of(context).style,
//     );

//     final constraints = MediaQuery.of(context).size.width;

//     final painter = TextPainter(
//       text: textSpan,
//       textAlign: widget.textAlign ?? TextAlign.start,
//       textDirection: TextDirection.ltr,
//       maxLines: null,
//     )..layout(maxWidth: constraints);

//     final full = painter.size.height;

//     final painter3 = TextPainter(
//       text: textSpan,
//       textAlign: widget.textAlign ?? TextAlign.start,
//       textDirection: TextDirection.ltr,
//       maxLines: 3,
//     )..layout(maxWidth: constraints);

//     final three = painter3.size.height;

//     setState(() {
//       fullHeight = full;
//       threeLineHeight = three;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final heightToUse = fullHeight;

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         GestureDetector(
//           onTap: () {},
//           child: AnimatedContainer(
//             duration: widget.animationDuration,
//             curve: widget.animationCurve,
//             height: heightToUse,
            
//             child: Text(
//               widget.text,
//               style: widget.style,
//               textAlign: widget.textAlign,
//               overflow: TextOverflow.clip,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }


// class _ExpandableTextState extends State<ExpandableText> {
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         GestureDetector(
//           onTap: () {},
//           child: AnimatedContainer(
//             duration: widget.animationDuration,
//             curve: widget.animationCurve,
//             height: 0,
//             child: Text(
//               widget.text,
//               style: widget.style,
//               textAlign: widget.textAlign,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// import 'package:flutter/material.dart';

// class ExpandableText extends StatefulWidget {
//   final String text;
//   final int maxLinesCollapsed;
//   final TextStyle? style;
//   final TextAlign? textAlign;
//   final Duration animationDuration;
//   final Curve animationCurve;
//   final String expandText;
//   final String collapseText;
//   final TextStyle? toggleStyle;
//   final Color? toggleColor;

//   const ExpandableText({
//     required this.text,
//     this.maxLinesCollapsed = 3,
//     this.style,
//     this.textAlign,
//     this.animationDuration = const Duration(milliseconds: 300),
//     this.animationCurve = Curves.easeInOut,
//     this.expandText = 'Show more',
//     this.collapseText = 'Show less',
//     this.toggleStyle,
//     this.toggleColor,
//     Key? key,
//   }) : super(key: key);

//   @override
//   State<ExpandableText> createState() => _ExpandableTextState();
// }

// class _ExpandableTextState extends State<ExpandableText> {
//   bool _isExpanded = false;
//   bool _needsToggle = false;
//   double? _fullHeight;
//   double? _collapsedHeight;
//   final GlobalKey _textKey = GlobalKey();

//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         // Build the text widget to measure heights
//         final textWidget = Text(
//           widget.text,
//           key: _textKey,
//           style: widget.style,
//           textAlign: widget.textAlign,
//           maxLines: _isExpanded ? null : widget.maxLinesCollapsed,
//           overflow: _isExpanded ? null : TextOverflow.ellipsis,
//         );

//         // Calculate heights after layout
//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           if (_textKey.currentContext != null) {
//             final textBox = _textKey.currentContext!.findRenderObject() as RenderBox;
//             final newFullHeight = textBox.size.height;

//             final textPainter = TextPainter(
//               text: TextSpan(text: widget.text, style: widget.style),
//               maxLines: widget.maxLinesCollapsed,
//               textDirection: TextDirection.ltr,
//             )..layout(maxWidth: constraints.maxWidth);

//             final newCollapsedHeight = textPainter.preferredLineHeight * widget.maxLinesCollapsed;
//             final newNeedsToggle = textPainter.didExceedMaxLines;

//             if (newFullHeight != _fullHeight || 
//                 newCollapsedHeight != _collapsedHeight || 
//                 newNeedsToggle != _needsToggle) {
//               setState(() {
//                 _fullHeight = newFullHeight;
//                 _collapsedHeight = newCollapsedHeight;
//                 _needsToggle = newNeedsToggle;
//               });
//             }
//           }
//         });

//         // If we haven't measured yet, show unanimated text
//         if (_fullHeight == null || _collapsedHeight == null) {
//           return Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               textWidget,
//               if (_needsToggle && !_isExpanded)
//                 _buildToggleButton(context),
//             ],
//           );
//         }

//         // Animated version
//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             GestureDetector(
//               onTap: _needsToggle ? _toggleExpand : null,
//               child: AnimatedContainer(
//                 duration: widget.animationDuration,
//                 curve: widget.animationCurve,
//                 height: _isExpanded ? _fullHeight : _collapsedHeight,
//                 child: SingleChildScrollView(
//                   physics: const NeverScrollableScrollPhysics(),
//                   child: textWidget,
//                 ),
//               ),
//             ),
//             if (_needsToggle) _buildToggleButton(context),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildToggleButton(BuildContext context) {
//     return GestureDetector(
//       onTap: _toggleExpand,
//       child: Padding(
//         padding: const EdgeInsets.only(top: 4.0),
//         child: Text(
//           _isExpanded ? widget.collapseText : widget.expandText,
//           style: widget.toggleStyle ?? Theme.of(context).textTheme.bodySmall?.copyWith(
//             color: widget.toggleColor ?? Colors.blue,
//           ),
//         ),
//       ),
//     );
//   }

//   void _toggleExpand() {
//     setState(() {
//       _isExpanded = !_isExpanded;
//     });
//   }
// }


// // import 'package:flutter/material.dart';

// // class ExpandableText extends StatefulWidget {
// //   final String text;
// //   final int maxLinesCollapsed;
// //   final TextStyle? style;
// //   final TextAlign? textAlign;
// //   final Duration animationDuration;
// //   final Curve animationCurve;
// //   final String showMoreText;
// //   final String showLessText;
// //   final TextStyle? toggleStyle;

// //   const ExpandableText({
// //     required this.text,
// //     this.maxLinesCollapsed = 3,
// //     this.style,
// //     this.textAlign,
// //     this.animationDuration = const Duration(milliseconds: 200),
// //     this.animationCurve = Curves.fastOutSlowIn,
// //     this.showMoreText = 'Show more',
// //     this.showLessText = 'Show less',
// //     this.toggleStyle,
// //     Key? key,
// //   }) : super(key: key);

// //   @override
// //   _ExpandableTextState createState() => _ExpandableTextState();
// // }

// // class _ExpandableTextState extends State<ExpandableText> with SingleTickerProviderStateMixin {
// //   late AnimationController _animationController;
// //   late Animation<double> _animation;
// //   bool _isExpanded = false;
// //   bool _needsToggle = false;
// //   double _fullHeight = 0;
// //   double _collapsedHeight = 0;
// //   final GlobalKey _textKey = GlobalKey();

// //   @override
// //   void initState() {
// //     super.initState();
// //     _animationController = AnimationController(
// //       vsync: this,
// //       duration: widget.animationDuration,
// //     );
// //     _animation = CurvedAnimation(
// //       parent: _animationController,
// //       curve: widget.animationCurve,
// //     );
// //   }

// //   @override
// //   void dispose() {
// //     _animationController.dispose();
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return GestureDetector(
// //       onTap: _toggleExpand,
// //       child: AnimatedSize(
// //         duration: widget.animationDuration,
// //         curve: widget.animationCurve,
// //         alignment: Alignment.topLeft,
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             _buildTextWidget(),
// //             if (_needsToggle)
// //               Text(
// //                 _isExpanded ? widget.showLessText : widget.showMoreText,
// //                 style: widget.toggleStyle ?? Theme.of(context)
// //                     .textTheme
// //                     .bodySmall
// //                     ?.copyWith(color: Colors.blue),
// //               ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildTextWidget() {
// //     return LayoutBuilder(
// //       builder: (context, constraints) {
// //         final textWidget = Text(
// //           widget.text,
// //           key: _textKey,
// //           style: widget.style,
// //           textAlign: widget.textAlign,
// //           maxLines: _isExpanded ? null : widget.maxLinesCollapsed,
// //           overflow: _isExpanded ? null : TextOverflow.ellipsis,
// //         );

// //         // Calculate heights after first build
// //         WidgetsBinding.instance.addPostFrameCallback((_) {
// //           if (_textKey.currentContext != null) {
// //             final RenderBox textBox = _textKey.currentContext!.findRenderObject() as RenderBox;
// //             final newFullHeight = textBox.size.height;
            
// //             // Calculate collapsed height by creating a text painter
// //             final textPainter = TextPainter(
// //               text: TextSpan(text: widget.text, style: widget.style),
// //               maxLines: widget.maxLinesCollapsed,
// //               textDirection: TextDirection.ltr,
// //             )..layout(maxWidth: constraints.maxWidth);
            
// //             final newCollapsedHeight = textPainter.preferredLineHeight * widget.maxLinesCollapsed;
// //             final newNeedsToggle = textPainter.didExceedMaxLines;

// //             if (newFullHeight != _fullHeight || 
// //                 newCollapsedHeight != _collapsedHeight || 
// //                 newNeedsToggle != _needsToggle) {
// //               setState(() {
// //                 _fullHeight = newFullHeight;
// //                 _collapsedHeight = newCollapsedHeight;
// //                 _needsToggle = newNeedsToggle;
// //               });
// //             }
// //           }
// //         });

// //         return textWidget;
// //       },
// //     );
// //   }

// //   void _toggleExpand() {
// //     if (_needsToggle) {
// //       setState(() {
// //         _isExpanded = !_isExpanded;
// //       });
// //     }
// //   }
// // }


// // // import 'package:flutter/material.dart';

// // // class ExpandableText extends StatefulWidget {
// // //   final String text;
// // //   final int maxLinesCollapsed;
// // //   final TextStyle? style;
// // //   final TextAlign? textAlign;

// // //   const ExpandableText({
// // //     required this.text,
// // //     this.maxLinesCollapsed = 3,
// // //     this.style,
// // //     this.textAlign,
// // //     Key? key,
// // //   }) : super(key: key);

// // //   @override
// // //   _ExpandableTextState createState() => _ExpandableTextState();
// // // }

// // // class _ExpandableTextState extends State<ExpandableText> {
// // //   bool _isExpanded = false;

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return LayoutBuilder(
// // //       builder: (context, constraints) {
// // //         return GestureDetector(
// // //           onTap: () {
// // //             setState(() {
// // //               _isExpanded = !_isExpanded;
// // //             });
// // //           },
// // //           child: Column(
// // //             crossAxisAlignment: CrossAxisAlignment.start,
// // //             children: [
// // //               Text(
// // //                 widget.text,
// // //                 style: widget.style,
// // //                 textAlign: widget.textAlign,
// // //                 maxLines: _isExpanded ? null : widget.maxLinesCollapsed,
// // //                 overflow: _isExpanded ? null : TextOverflow.ellipsis,
// // //               ),
// // //               if (!_isExpanded && _isTextOverflowing(constraints))
// // //                 Text(
// // //                   'Show more',
// // //                   style: Theme.of(context)
// // //                       .textTheme
// // //                       .bodySmall
// // //                       ?.copyWith(color: Colors.blue),
// // //                 ),
// // //               if (_isExpanded)
// // //                 Text(
// // //                   'Show less',
// // //                   style: Theme.of(context)
// // //                       .textTheme
// // //                       .bodySmall
// // //                       ?.copyWith(color: Colors.blue),
// // //                 ),
// // //             ],
// // //           ),
// // //         );
// // //       },
// // //     );
// // //   }

// // //   bool _isTextOverflowing(BoxConstraints constraints) {
// // //     final textPainter = TextPainter(
// // //       text: TextSpan(text: widget.text, style: widget.style),
// // //       maxLines: widget.maxLinesCollapsed,
// // //       textDirection: TextDirection.ltr,
// // //     )..layout(maxWidth: constraints.maxWidth);

// // //     return textPainter.didExceedMaxLines;
// // //   }
// // // }

// // // // import 'package:flutter/material.dart';

// // // // class ExpandableText extends StatefulWidget {
// // // //   final String text;
// // // //   const ExpandableText({super.key, required this.text});

// // // //   @override
// // // //   State<ExpandableText> createState() => _ExpandableTextState();
// // // // }

// // // // class _ExpandableTextState extends State<ExpandableText> {
// // // //   bool isExpanded = false;
// // // //   final _textKey = GlobalKey();
// // // //   double collapsedHeight = 0;
// // // //   double fullHeight = 0;

// // // //   @override
// // // //   void initState() {
// // // //     WidgetsBinding.instance.addPostFrameCallback((_) => _measureHeights());
// // // //     super.initState();
// // // //   }

// // // //   void _measureHeights() {
// // // //     final context = _textKey.currentContext;
// // // //     if (context == null) return;

// // // //     final renderBox = context.findRenderObject() as RenderBox?;
// // // //     if (renderBox != null) {
// // // //       setState(() {
// // // //         fullHeight = renderBox.size.height;
// // // //         collapsedHeight = _calculateCollapsedHeight(widget.text, 3, context);
// // // //       });
// // // //     }
// // // //   }

// // // //   double _calculateCollapsedHeight(String text, int maxLines, BuildContext context) {
// // // //     final span = TextSpan(
// // // //       text: text,
// // // //       style: DefaultTextStyle.of(context).style.copyWith(fontSize: 14),
// // // //     );
// // // //     final tp = TextPainter(
// // // //       maxLines: maxLines,
// // // //       text: span,
// // // //       textDirection: TextDirection.ltr,
// // // //     )..layout(maxWidth: MediaQuery.of(context).size.width);

// // // //     return tp.size.height;
// // // //   }

// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     return GestureDetector(
// // // //       onTap: () => setState(() => isExpanded = !isExpanded),
// // // //       child: AnimatedContainer(
// // // //         duration: const Duration(milliseconds: 300),
// // // //         curve: Curves.easeInOut,
// // // //         height: isExpanded ? fullHeight : collapsedHeight,
// // // //         child: Text(
// // // //           widget.text,
// // // //           key: _textKey,
// // // //           textScaler: const TextScaler.linear(0.8),
// // // //           overflow: TextOverflow.fade,
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }
// // // // }
