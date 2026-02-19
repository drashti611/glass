import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui';
import 'dart:math' as math;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'iOS Glass Effects',
      debugShowCheckedModeBanner: false,
      home: const AdaptivePlatformUI(),
    );
  }
}

class AdaptivePlatformUI extends StatefulWidget {
  const AdaptivePlatformUI({super.key});

  @override
  State<AdaptivePlatformUI> createState() => _AdaptivePlatformUIState();
}

class _AdaptivePlatformUIState extends State<AdaptivePlatformUI> {
  int _selectedIndex = 1;

  final List<NavItem> _navItems = [
    NavItem(icon: Icons.home_outlined, label: 'Components'),
    NavItem(icon: Icons.star_outline, label: 'Examples'),
    NavItem(icon: Icons.settings_outlined, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: Stack(
        children: [
          // Premium gradient background
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topLeft,
                radius: 1.8,
                colors: [
                  const Color(0xFF1a1a2e).withOpacity(0.8),
                  const Color(0xFF16213e),
                  const Color(0xFF0a0a14),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
          // Background containers
          _BackgroundContainers(),
          // Content with premium transitions
          SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOut,
                  ),
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.88, end: 1.0).animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                    child: child,
                  ),
                );
              },
              child: Center(
                key: ValueKey<int>(_selectedIndex),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _navItems[_selectedIndex].icon,
                      size: 64,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _navItems[_selectedIndex].label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Premium glass navigation bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: GlassNavigationBar(
              selectedIndex: _selectedIndex,
              navItems: _navItems,
              onItemSelected: (index) {
                HapticFeedback.selectionClick();
                setState(() => _selectedIndex = index);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class NavItem {
  final IconData icon;
  final String label;

  const NavItem({required this.icon, required this.label});
}

class GlassNavigationBar extends StatefulWidget {
  final int selectedIndex;
  final List<NavItem> navItems;
  final ValueChanged<int> onItemSelected;

  const GlassNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.navItems,
    required this.onItemSelected,
  });

  @override
  State<GlassNavigationBar> createState() => _GlassNavigationBarState();
}

class _GlassNavigationBarState extends State<GlassNavigationBar> with SingleTickerProviderStateMixin {
  static const _glassPillWidth = 94.0;
  static const _blurSigma = 40.0;
  
  late AnimationController _shimmerController;
  bool _isDragging = false;
  double? _pointerX;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  int _getTabIndexAtX(double x, double tabAreaWidth) {
    if (x < 0 || x >= tabAreaWidth) return -1;
    final tabWidth = tabAreaWidth / widget.navItems.length;
    return (x / tabWidth).floor().clamp(0, widget.navItems.length - 1);
  }

  double _getTabCenterX(int index, double tabAreaWidth) {
    final tabWidth = tabAreaWidth / widget.navItems.length;
    return tabWidth * index + tabWidth / 2;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final barWidth = constraints.maxWidth;
          final tabAreaWidth = barWidth - 56;

          double overlayCenterX;
          if (_isDragging && _pointerX != null) {
            overlayCenterX = _pointerX!.clamp(_glassPillWidth / 2, tabAreaWidth - _glassPillWidth / 2);
          } else {
            overlayCenterX = _getTabCenterX(widget.selectedIndex, tabAreaWidth);
          }

          final overlayLeft = (overlayCenterX - _glassPillWidth / 2)
              .clamp(0.0, tabAreaWidth - _glassPillWidth);

          return RepaintBoundary(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: _blurSigma, sigmaY: _blurSigma),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.transparent,
                        Colors.transparent,
                        Colors.transparent,
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.3, 0.7, 1.0],
                    ),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.12),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.transparent,
                        blurRadius: 40,
                        offset: const Offset(0, 12),
                        spreadRadius: -5,
                      ),
                    ],
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Premium glass pill overlay
                      _GlassPillOverlay(
                        left: overlayLeft,
                        isDragging: _isDragging,
                        shimmerValue: _shimmerController.value,
                      ),
                      // Tabs with ultra-smooth interactions
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onPanStart: (d) {
                          setState(() {
                            _isDragging = true;
                            _pointerX = d.localPosition.dx;
                          });
                        },
                        onPanUpdate: (d) {
                          setState(() => _pointerX = d.localPosition.dx);
                        },
                        onPanEnd: (_) {
                          final index = _getTabIndexAtX(_pointerX ?? 0, tabAreaWidth);
                          if (index >= 0) {
                            widget.onItemSelected(index);
                          }
                          setState(() {
                            _isDragging = false;
                            _pointerX = null;
                          });
                        },
                        onPanCancel: () {
                          setState(() {
                            _isDragging = false;
                            _pointerX = null;
                          });
                        },
                        child: Row(
                          children: [
                            ...List.generate(widget.navItems.length, (index) {
                              final item = widget.navItems[index];
                              final tabWidth = tabAreaWidth / widget.navItems.length;
                              final tabLeft = tabWidth * index;
                              final tabRight = tabWidth * (index + 1);
                              final overlayRight = overlayLeft + _glassPillWidth;
                              final isHighlighted = _isDragging && _pointerX != null
                                  ? overlayLeft < tabRight && overlayRight > tabLeft
                                  : index == widget.selectedIndex;

                              return Expanded(
                                child: _NavTab(
                                  icon: item.icon,
                                  label: item.label,
                                  isHighlighted: isHighlighted,
                                  onTap: () => widget.onItemSelected(index),
                                ),
                              );
                            }),
                            const _SearchButton(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GlassPillOverlay extends StatelessWidget {
  final double left;
  final bool isDragging;
  final double shimmerValue;

  const _GlassPillOverlay({
    required this.left,
    required this.isDragging,
    required this.shimmerValue,
  });

  static const _width = 94.0;

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: Duration(milliseconds: isDragging ? 0 : 380),
      curve: isDragging ? Curves.linear : Curves.easeOutCubic,
      left: left,
      top: 4,
      bottom: 4,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          duration: Duration(milliseconds: isDragging ? 0 : 380),
          tween: Tween(begin: 0.96, end: 1.0),
          curve: Curves.easeOutCubic,
          builder: (context, scale, child) {
            return Transform.scale(
              scale: scale,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: Stack(
                  children: [
                    // Premium glass base with perfect blur
                    BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 35, sigmaY: 35),
                      child: Container(
                        width: _width,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withOpacity(0.18),
                              Colors.white.withOpacity(0.12),
                              Colors.white.withOpacity(0.08),
                              Colors.white.withOpacity(0.05),
                            ],
                            stops: const [0.0, 0.35, 0.7, 1.0],
                          ),
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.25),
                            width: 1.2,
                          ),
                          boxShadow: [
                            // Top highlight - premium diamond effect
                            BoxShadow(
                              color: Colors.white.withOpacity(0.35),
                              blurRadius: 20,
                              offset: const Offset(0, -4),
                              spreadRadius: -4,
                            ),
                            // Inner glow
                            BoxShadow(
                              color: Colors.white.withOpacity(0.15),
                              blurRadius: 12,
                              offset: const Offset(0, 0),
                              spreadRadius: -3,
                            ),
                            // Bottom shadow
                            BoxShadow(
                              color: Colors.black.withOpacity(0.25),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Premium shimmer effect
                    Container(
                      width: _width,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        gradient: LinearGradient(
                          begin: Alignment(-2.5 + (shimmerValue * 5), -1.0),
                          end: Alignment(1.5 + (shimmerValue * 5), 1.0),
                          colors: [
                            Colors.transparent,
                            Colors.white.withOpacity(0.08),
                            Colors.white.withOpacity(0.2),
                            Colors.white.withOpacity(0.35),
                            Colors.white.withOpacity(0.45),
                            Colors.white.withOpacity(0.35),
                            Colors.white.withOpacity(0.2),
                            Colors.white.withOpacity(0.08),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.15, 0.3, 0.45, 0.5, 0.55, 0.7, 0.85, 1.0],
                        ),
                      ),
                    ),
                    // Light refraction overlay - diamond effect
                    Container(
                      width: _width,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        gradient: RadialGradient(
                          center: Alignment(
                            -0.6 + (shimmerValue * 1.8),
                            -0.4 + (shimmerValue * 0.8),
                          ),
                          radius: 1.3,
                          colors: [
                            Colors.white.withOpacity(0.12),
                            Colors.white.withOpacity(0.06),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                    // Additional light reflection
                    CustomPaint(
                      size: Size(_width, 60),
                      painter: _DiamondRefractionPainter(shimmerValue),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DiamondRefractionPainter extends CustomPainter {
  final double shimmerValue;

  _DiamondRefractionPainter(this.shimmerValue);

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final offset = shimmerValue * size.width * 0.4;

    // Horizontal light lines
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.25)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    for (int i = 0; i < 4; i++) {
      final y = centerY - 12 + (i * 8);
      canvas.drawLine(
        Offset(centerX - 18 + offset, y),
        Offset(centerX + 18 + offset, y),
        paint,
      );
    }

    // Diagonal refraction lines
    final diagonalPaint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..strokeWidth = 1
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);

    canvas.drawLine(
      Offset(centerX - 22, centerY - 8),
      Offset(centerX + 22, centerY + 8),
      diagonalPaint,
    );
    canvas.drawLine(
      Offset(centerX + 22, centerY - 8),
      Offset(centerX - 22, centerY + 8),
      diagonalPaint,
    );
  }

  @override
  bool shouldRepaint(_DiamondRefractionPainter oldDelegate) {
    return shimmerValue != oldDelegate.shimmerValue;
  }
}

class _NavTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isHighlighted;
  final VoidCallback onTap;

  const _NavTab({
    required this.icon,
    required this.label,
    required this.isHighlighted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const highlightColor = Color(0xFF007AFF);
    const defaultColor = Colors.white;

    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: onTap,

        child: AnimatedContainer(color: Colors.transparent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(
                    scale: Tween<double>(begin: 0.85, end: 1.0).animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                    child: FadeTransition(
                      opacity: animation,
                      child: child,
                    ),
                  );
                },
                child: Icon(
                  icon,
                  key: ValueKey('$icon-$isHighlighted'),
                  size: 22,
                  color: isHighlighted ? highlightColor : defaultColor.withOpacity(0.88),
                ),
              ),
              const SizedBox(height: 4),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isHighlighted ? FontWeight.w600 : FontWeight.w500,
                  color: isHighlighted ? highlightColor : defaultColor.withOpacity(0.88),
                  letterSpacing: isHighlighted ? 0.3 : 0.0,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchButton extends StatelessWidget {
  const _SearchButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => HapticFeedback.selectionClick(),
          borderRadius: BorderRadius.circular(22),
          splashColor: Colors.white.withOpacity(0.15),
          highlightColor: Colors.white.withOpacity(0.08),
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            child: Icon(
              Icons.search_rounded,
              size: 22,
              color: Colors.white.withOpacity(0.88),
            ),
          ),
        ),
      ),
    );
  }
}

class _BackgroundContainers extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;
        
        final containers = <Widget>[];
        final colors = [
          Colors.blue.withOpacity(0.08),
          Colors.purple.withOpacity(0.08),
          Colors.pink.withOpacity(0.08),
          Colors.cyan.withOpacity(0.08),
          Colors.orange.withOpacity(0.08),
          Colors.green.withOpacity(0.08),
        ];
        
        final containerSize = 74.0;
        final spacing = 108.0;
        final startX = 34.0;
        final startY = 88.0;
        
        int colorIndex = 0;
        for (double y = startY; y < screenHeight - 200; y += spacing) {
          for (double x = startX; x < screenWidth - containerSize; x += spacing) {
            containers.add(
              Positioned(
                left: x,
                top: y,
                child: TweenAnimationBuilder<double>(
                  duration: Duration(milliseconds: 900 + (colorIndex * 120)),
                  tween: Tween(begin: 0.0, end: 1.0),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: 0.75 + (value * 0.25),
                      child: Opacity(
                        opacity: value,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                            child: Container(
                              width: containerSize,
                              height: containerSize,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    colors[colorIndex % colors.length],
                                    colors[colorIndex % colors.length].withOpacity(0.4),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.1),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.white.withOpacity(0.06),
                                    blurRadius: 8,
                                    offset: const Offset(-2, -2),
                                  ),
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.15),
                                    blurRadius: 12,
                                    offset: const Offset(2, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
            colorIndex++;
          }
        }
        
        // Premium random containers
        containers.addAll([
          _createGlassContainer(screenWidth * 0.2, screenHeight * 0.3, 64, Colors.blue.withOpacity(0.07), 1000),
          _createGlassContainer(screenWidth * 0.8, screenHeight * 0.4, 69, Colors.purple.withOpacity(0.07), 1150),
          _createGlassContainer(screenWidth * 0.35, screenHeight * 0.65, 59, Colors.pink.withOpacity(0.07), 1300),
          _createGlassContainer(screenWidth * 0.7, screenHeight * 0.55, 74, Colors.cyan.withOpacity(0.07), 1450),
          _createGlassContainer(screenWidth * 0.55, screenHeight * 0.25, 54, Colors.orange.withOpacity(0.07), 1600),
          _createGlassContainer(screenWidth * 0.25, screenHeight * 0.75, 79, Colors.green.withOpacity(0.07), 1750),
        ]);
        
        return Stack(children: containers);
      },
    );
  }

  Widget _createGlassContainer(double left, double top, double size, Color color, int delay) {
    return Positioned(
      left: left,
      top: top,
      child: TweenAnimationBuilder<double>(
        duration: Duration(milliseconds: delay),
        tween: Tween(begin: 0.0, end: 1.0),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          return Transform.scale(
            scale: 0.65 + (value * 0.35),
            child: Opacity(
              opacity: value,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(size / 4.8),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [color, color.withOpacity(0.4)],
                      ),
                      borderRadius: BorderRadius.circular(size / 4.8),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.1),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withOpacity(0.06),
                          blurRadius: 8,
                          offset: const Offset(-2, -2),
                        ),
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 12,
                          offset: const Offset(2, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
