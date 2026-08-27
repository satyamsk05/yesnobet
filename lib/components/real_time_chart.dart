import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class RealTimeChart extends StatefulWidget {
  final ValueChanged<double> onPriceUpdate;
  final String selectedAsset;
  final Map<String, dynamic>? activeTrade; // {'type': 'UP'/'DOWN', 'strikePrice': double}

  const RealTimeChart({
    super.key,
    required this.onPriceUpdate,
    required this.selectedAsset,
    this.activeTrade,
  });

  @override
  State<RealTimeChart> createState() => _RealTimeChartState();
}

class _RealTimeChartState extends State<RealTimeChart> with SingleTickerProviderStateMixin {
  final List<double> _prices = [];
  double _currentPrice = 0.0;
  bool _isInitialized = false;

  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  Timer? _fallbackTimer;
  bool _isUsingFallback = false;

  // 120Hz Animation controller to glide between prices smoothly
  AnimationController? _animController;
  double _prevPrice = 0.0;
  double _targetPrice = 0.0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    )..addListener(() {
        if (_prices.isNotEmpty && _isInitialized) {
          setState(() {
            _prices[_prices.length - 1] = _prevPrice + (_targetPrice - _prevPrice) * _animController!.value;
            _currentPrice = _prices.last;
          });
        }
      });

    _connectWebSocket();
  }

  String _getBinanceSymbol(String asset) {
    if (asset.contains('BTC') || asset.contains('Bitcoin')) {
      return 'btcusdt';
    } else if (asset.contains('ETH') || asset.contains('Ethereum')) {
      return 'ethusdt';
    } else if (asset.contains('LTC') || asset.contains('Litecoin')) {
      return 'ltcusdt';
    } else {
      return 'dogeusdt';
    }
  }

  void _connectWebSocket() {
    _subscription?.cancel();
    _channel?.sink.close();
    _fallbackTimer?.cancel();
    _isUsingFallback = false;
    _isInitialized = false;

    final symbol = _getBinanceSymbol(widget.selectedAsset);
    final url = 'wss://stream.binance.com:9443/ws/$symbol@aggTrade';

    try {
      _channel = WebSocketChannel.connect(Uri.parse(url));
      _subscription = _channel!.stream.listen(
        (message) {
          final data = json.decode(message);
          final priceStr = data['p'] as String?;
          if (priceStr != null) {
            final nextPrice = double.parse(priceStr);
            _handleNewPrice(nextPrice);
          }
        },
        onError: (err) {
          _startFallbackTimer();
        },
        onDone: () {
          _startFallbackTimer();
        },
      );
    } catch (e) {
      _startFallbackTimer();
    }
  }

  void _startFallbackTimer() {
    if (_isUsingFallback) return;
    _isUsingFallback = true;

    if (!_isInitialized) {
      _currentPrice = _getDefaultInitialPrice(widget.selectedAsset);
      _prices.clear();
      double temp = _currentPrice;
      for (int i = 0; i < 40; i++) {
        temp += (math.Random().nextDouble() - 0.5) * (temp * 0.0003);
        _prices.add(double.parse(temp.toStringAsFixed(2)));
      }
      _isInitialized = true;
    }

    _fallbackTimer?.cancel();
    _fallbackTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (!mounted) return;
      final change = (math.Random().nextDouble() - 0.5) * (_currentPrice * 0.0001);
      final nextPrice = double.parse((_currentPrice + change).toStringAsFixed(2));
      _handleNewPrice(nextPrice);
    });
  }

  double _getDefaultInitialPrice(String asset) {
    if (asset.contains('BTC') || asset.contains('Bitcoin')) {
      return 64000.0;
    } else if (asset.contains('ETH') || asset.contains('Ethereum')) {
      return 2500.0;
    } else if (asset.contains('LTC') || asset.contains('Litecoin')) {
      return 80.0;
    } else {
      return 0.15;
    }
  }

  void _handleNewPrice(double price) {
    if (!mounted) return;

    if (!_isInitialized) {
      _prices.clear();
      double tempPrice = price;
      for (int i = 0; i < 40; i++) {
        final variance = (math.Random().nextDouble() - 0.5) * (price * 0.0008);
        _prices.add(double.parse((tempPrice + variance).toStringAsFixed(2)));
      }
      _prices[_prices.length - 1] = price;
      _currentPrice = price;
      _prevPrice = price;
      _targetPrice = price;
      _isInitialized = true;
      setState(() {});
    } else {
      _prevPrice = _prices.last;
      _targetPrice = price;

      if (_prices.length >= 40) {
        _prices.removeAt(0);
      }
      _prices.add(_prevPrice);

      _animController?.stop();
      _animController?.forward(from: 0.0);
    }

    widget.onPriceUpdate(price);
  }

  @override
  void didUpdateWidget(covariant RealTimeChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedAsset != widget.selectedAsset) {
      _connectWebSocket();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _channel?.sink.close();
    _fallbackTimer?.cancel();
    _animController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_prices.isEmpty) {
      return const Center(
        child: SizedBox(
          width: 30,
          height: 30,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    final minPrice = _prices.reduce(math.min) * 0.9998;
    final maxPrice = _prices.reduce(math.max) * 1.0002;

    return Container(
      height: 280,
      width: double.infinity,
      padding: const EdgeInsets.only(right: 70),
      child: CustomPaint(
        painter: ChartPainter(
          prices: _prices,
          minPrice: minPrice,
          maxPrice: maxPrice,
          activeTrade: widget.activeTrade,
        ),
      ),
    );
  }
}

class ChartPainter extends CustomPainter {
  final List<double> prices;
  final double minPrice;
  final double maxPrice;
  final Map<String, dynamic>? activeTrade;

  ChartPainter({
    required this.prices,
    required this.minPrice,
    required this.maxPrice,
    this.activeTrade,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final priceRange = maxPrice - minPrice;

    final textStyle = const TextStyle(
      color: Color(0xFF64748B),
      fontSize: 9,
      fontFamily: 'monospace',
    );

    final gridLevels = 5;
    for (int i = 0; i < gridLevels; i++) {
      final ratio = i / (gridLevels - 1);
      final y = height - (ratio * (height - 40)) - 20;
      final priceVal = minPrice + (priceRange * ratio);

      final linePaint = Paint()
        ..color = const Color(0xFFE2E8F0)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;

      double curX = 0;
      const dashWidth = 4.0;
      const dashSpace = 4.0;
      while (curX < width) {
        canvas.drawLine(Offset(curX, y), Offset(curX + dashWidth, y), linePaint);
        curX += dashWidth + dashSpace;
      }

      final textPainter = TextPainter(
        text: TextSpan(
          text: priceVal.toStringAsFixed(2),
          style: textStyle,
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();

      canvas.drawLine(
        Offset(width, 0),
        Offset(width, height),
        Paint()..color = const Color(0xFFE2E8F0)..strokeWidth = 1.0,
      );

      textPainter.paint(canvas, Offset(width + 6, y - textPainter.height / 2));
    }

    final points = <Offset>[];
    for (int i = 0; i < prices.length; i++) {
      final x = (i / (prices.length - 1)) * width;
      final y = height - ((prices[i] - minPrice) / priceRange) * (height - 40) - 20;
      points.add(Offset(x, y));
    }

    if (activeTrade != null) {
      final strikePrice = activeTrade!['strikePrice'] as double;
      final isUp = activeTrade!['type'] == 'UP';
      final strikeY = height - ((strikePrice - minPrice) / priceRange) * (height - 40) - 20;

      final strikeColor = isUp ? const Color(0xFF10B981) : const Color(0xFFEF4444);

      final highlightPaint = Paint()
        ..style = PaintingStyle.fill
        ..shader = ui.Gradient.linear(
          Offset(0, strikeY),
          Offset(0, isUp ? 0 : height),
          [strikeColor.withAlpha(40), strikeColor.withAlpha(0)],
        );

      final rectPath = Path()
        ..moveTo(0, strikeY)
        ..lineTo(width, strikeY)
        ..lineTo(width, isUp ? 0 : height)
        ..lineTo(0, isUp ? 0 : height)
        ..close();

      canvas.drawPath(rectPath, highlightPaint);

      final strikePaint = Paint()
        ..color = strikeColor
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;

      double curX = 0;
      while (curX < width) {
        canvas.drawLine(Offset(curX, strikeY), Offset(curX + 5, strikeY), strikePaint);
        curX += 8;
      }
    }

    final fillPath = Path();
    fillPath.moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      fillPath.lineTo(points[i].dx, points[i].dy);
    }
    fillPath.lineTo(width, height);
    fillPath.lineTo(0, height);
    fillPath.close();

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = ui.Gradient.linear(
        Offset(0, 0),
        Offset(0, height),
        [const Color(0xFF2563EB).withAlpha(60), const Color(0xFF2563EB).withAlpha(0)],
      );
    canvas.drawPath(fillPath, fillPaint);

    final linePath = Path();
    linePath.moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }

    final trendPaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, trendPaint);

    final lastPoint = points.last;
    final dotPaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(lastPoint, 9.0, Paint()..color = const Color(0xFF2563EB).withAlpha(50));
    canvas.drawCircle(lastPoint, 4.5, dotPaint);

    final bubbleRect = Rect.fromCenter(
      center: Offset(width + 40, lastPoint.dy),
      width: 60,
      height: 18,
    );
    final bubbleRRect = RRect.fromRectAndRadius(bubbleRect, const Radius.circular(3));
    
    canvas.drawRRect(
      bubbleRRect,
      Paint()
        ..color = const Color(0xFF1E293B)
        ..style = PaintingStyle.fill,
    );

    final bubbleTextPainter = TextPainter(
      text: TextSpan(
        text: prices.last.toStringAsFixed(2),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();

    bubbleTextPainter.paint(
      canvas,
      Offset(
        width + 40 - bubbleTextPainter.width / 2,
        lastPoint.dy - bubbleTextPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
