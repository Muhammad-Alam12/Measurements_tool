import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A unit expressed as a linear conversion to its category's base unit,
/// or with custom functions (temperature).
class UnitDef {
  const UnitDef(this.name, this.symbol, this.factor)
    : _toBase = null,
      _fromBase = null;

  const UnitDef.custom(
    this.name,
    this.symbol,
    double Function(double) toBase,
    double Function(double) fromBase,
  ) : factor = 1,
      _toBase = toBase,
      _fromBase = fromBase;

  final String name;
  final String symbol;
  final double factor; // value * factor = base
  final double Function(double)? _toBase;
  final double Function(double)? _fromBase;

  double toBase(double v) => _toBase != null ? _toBase(v) : v * factor;
  double fromBase(double v) => _fromBase != null ? _fromBase(v) : v / factor;
}

class UnitCategory {
  const UnitCategory(this.name, this.icon, this.units);
  final String name;
  final IconData icon;
  final List<UnitDef> units;
}

double _cToBase(double c) => c;
double _cFromBase(double c) => c;
double _fToBase(double f) => (f - 32) * 5 / 9;
double _fFromBase(double c) => c * 9 / 5 + 32;
double _kToBase(double k) => k - 273.15;
double _kFromBase(double c) => c + 273.15;
double _rToBase(double r) => (r - 491.67) * 5 / 9;
double _rFromBase(double c) => (c + 273.15) * 9 / 5;

class UnitData {
  UnitData._();

  static const categories = <UnitCategory>[
    UnitCategory('Length', Icons.straighten_rounded, [
      UnitDef('Millimetre', 'mm', 0.001),
      UnitDef('Centimetre', 'cm', 0.01),
      UnitDef('Metre', 'm', 1),
      UnitDef('Kilometre', 'km', 1000),
      UnitDef('Inch', 'in', 0.0254),
      UnitDef('Foot', 'ft', 0.3048),
      UnitDef('Yard', 'yd', 0.9144),
      UnitDef('Mile', 'mi', 1609.344),
      UnitDef('Nautical mile', 'nmi', 1852),
      UnitDef('Micrometre', 'µm', 1e-6),
    ]),
    UnitCategory('Area', Icons.crop_square_rounded, [
      UnitDef('Square millimetre', 'mm²', 1e-6),
      UnitDef('Square centimetre', 'cm²', 1e-4),
      UnitDef('Square metre', 'm²', 1),
      UnitDef('Hectare', 'ha', 1e4),
      UnitDef('Square kilometre', 'km²', 1e6),
      UnitDef('Square inch', 'in²', 0.00064516),
      UnitDef('Square foot', 'ft²', 0.09290304),
      UnitDef('Square yard', 'yd²', 0.83612736),
      UnitDef('Acre', 'ac', 4046.8564224),
      UnitDef('Marla', 'marla', 25.2928526), // Pakistan: 272.25 ft²
      UnitDef('Kanal', 'kanal', 505.857052), // 20 marla
    ]),
    UnitCategory('Volume', Icons.local_drink_rounded, [
      UnitDef('Millilitre', 'mL', 1e-6),
      UnitDef('Litre', 'L', 1e-3),
      UnitDef('Cubic metre', 'm³', 1),
      UnitDef('Cubic centimetre', 'cm³', 1e-6),
      UnitDef('Cubic inch', 'in³', 1.6387064e-5),
      UnitDef('Cubic foot', 'ft³', 0.028316846592),
      UnitDef('US gallon', 'gal', 0.003785411784),
      UnitDef('UK gallon', 'imp gal', 0.00454609),
      UnitDef('US fluid ounce', 'fl oz', 2.95735295625e-5),
      UnitDef('US cup', 'cup', 2.365882365e-4),
      UnitDef('Teaspoon', 'tsp', 4.92892159375e-6),
      UnitDef('Tablespoon', 'tbsp', 1.478676478125e-5),
    ]),
    UnitCategory('Weight', Icons.scale_rounded, [
      UnitDef('Milligram', 'mg', 1e-6),
      UnitDef('Gram', 'g', 1e-3),
      UnitDef('Kilogram', 'kg', 1),
      UnitDef('Tonne', 't', 1000),
      UnitDef('Ounce', 'oz', 0.028349523125),
      UnitDef('Pound', 'lb', 0.45359237),
      UnitDef('Stone', 'st', 6.35029318),
      UnitDef('Carat', 'ct', 0.0002),
      UnitDef('Tola', 'tola', 0.0116638038),
    ]),
    UnitCategory('Temperature', Icons.thermostat_rounded, [
      UnitDef.custom('Celsius', '°C', _cToBase, _cFromBase),
      UnitDef.custom('Fahrenheit', '°F', _fToBase, _fFromBase),
      UnitDef.custom('Kelvin', 'K', _kToBase, _kFromBase),
      UnitDef.custom('Rankine', '°R', _rToBase, _rFromBase),
    ]),
    UnitCategory('Speed', Icons.speed_rounded, [
      UnitDef('Metre/second', 'm/s', 1),
      UnitDef('Kilometre/hour', 'km/h', 1 / 3.6),
      UnitDef('Mile/hour', 'mph', 0.44704),
      UnitDef('Knot', 'kn', 0.514444444),
      UnitDef('Foot/second', 'ft/s', 0.3048),
      UnitDef('Mach (sea level)', 'Ma', 340.29),
    ]),
    UnitCategory('Angle', Icons.architecture_rounded, [
      UnitDef('Degree', '°', 1),
      UnitDef('Radian', 'rad', 180 / math.pi),
      UnitDef('Gradian', 'gon', 0.9),
      UnitDef('Arcminute', '′', 1 / 60),
      UnitDef('Arcsecond', '″', 1 / 3600),
      UnitDef('Turn', 'tr', 360),
      UnitDef('Milliradian (NATO)', 'mil', 360 / 6400),
    ]),
  ];
}
