import 'body_art.dart';
import 'body_svg.dart';
import 'body_svg_female.dart';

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

const bodyVariantC = BodyArt('c', bodyBaseMain, bodyBaseLite, muscleFills, muscleHits);

const bodyVariantB = BodyArt('b', bodyBaseMain, bodyBaseLite, muscleFills, muscleHits,
    upper: bodyVariantC, lower: bodyVariantA);
const bodyVariantD = BodyArt('d', femaleBaseMain, femaleBaseLite, femaleFills, femaleHits,
    upper: bodyVariantA, lower: bodyVariantC);

BodyArt bodyArtForVariant(String variant) => switch (variant) {
  'a' => bodyVariantA,
  'b' => bodyVariantB,
  'd' => bodyVariantD,
  _ => bodyVariantC,
};
