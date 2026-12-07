import 'body_art.dart';
import 'body_svg.dart';
import 'body_svg_female.dart';
import 'body_variant_b_back.dart';
import 'body_variant_b_front.dart';

const bodyVariantA = BodyArt(
  'a',
  femaleBaseMain,
  femaleBaseLite,
  femaleFills,
  femaleHits,
  head: femaleHead,
  headInner: femaleHeadInner,
  headCut: femaleHeadCut,
);

final Map<String, List<String>> _bodyVariantBFills = {
  'biceps': bFrontFills['biceps']!,
  'forearm': [...bFrontFills['forearm']!, ...bBackFills['forearm']!],
  'chest': bFrontFills['chest']!,
  'triceps': bBackFills['triceps']!,
  'abdomen': bFrontFills['abdomen']!,
  'obliques': bFrontFills['obliques']!,
  'quads': bFrontFills['quads']!,
  'shoulders': [...bFrontFills['shoulders']!, ...bBackFills['shoulders']!],
  'calves': [...bFrontFills['calves']!, ...bBackFills['calves']!],
  'trapezius': [...bFrontFills['trapezius']!, ...bBackFills['trapezius']!],
  'back': bBackFills['back']!,
  'lowerback': bBackFills['lowerback']!,
  'hamstrings': bBackFills['hamstrings']!,
  'glutes': bBackFills['glutes']!,
};

final bodyVariantB = BodyArt(
  'b',
  [...bFrontBase, ...bBackBase],
  [...bFrontLite, ...bBackLite],
  _bodyVariantBFills,
  _bodyVariantBFills,
);

const bodyVariantC = BodyArt('c', bodyBaseMain, bodyBaseLite, muscleFills, muscleHits);

BodyArt bodyArtForVariant(String variant) => switch (variant) {
  'a' => bodyVariantA,
  'b' => bodyVariantB,
  _ => bodyVariantC,
};
