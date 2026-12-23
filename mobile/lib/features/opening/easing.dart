import 'dart:math' as math;

/// How far [time] is between [start] and [end], from 0 to 1.
double part(double time, double start, double end) =>
    ((time - start) / (end - start)).clamp(0.0, 1.0);

double mix(double from, double to, double share) => from + (to - from) * share;

double easeOut(double x) => 1 - math.pow(1 - x, 3).toDouble();

double easeInOut(double x) =>
    x < 0.5 ? 4 * x * x * x : 1 - math.pow(2 - 2 * x, 3).toDouble() / 2;

/// Goes a little past the end and comes back, for things that pop up.
double popOut(double x) {
  final rest = x - 1;
  return 1 + 2 * rest * rest * rest + rest * rest;
}
