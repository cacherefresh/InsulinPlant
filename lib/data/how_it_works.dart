import 'package:flutter/material.dart';

/// One step of the route from plant to pharmacy, for the "In short" panel on
/// the home page. The steps restate what is already on the Home tab and in
/// docs/publications/how_it_works_protocol.md, split a little finer. No new
/// technical claim or number is introduced here.
class ProcessStep {
  const ProcessStep(this.icon, this.text);
  final IconData icon;
  final String text;
}

/// Our side of the division of labor: grow, extract, purify to drug substance.
const ourSteps = [
  ProcessStep(Icons.biotech_outlined, 'Put the insulin gene into safflower'),
  ProcessStep(
      Icons.spa_outlined, 'Grow the plant under APHIS-permitted confinement'),
  ProcessStep(
      Icons.grass_outlined, 'It sets seed, and the seed carries the protein'),
  ProcessStep(Icons.agriculture_outlined, 'Grow those seeds out to field scale'),
  ProcessStep(Icons.water_drop_outlined,
      'Crush the seed in water; the oil bodies float, carrying the protein'),
  ProcessStep(Icons.science_outlined, 'Cleave and purify it to drug substance'),
];

/// The other side: sterile fill-finish, release, and distribution. No company
/// is named here.
const partnerSteps = [
  ProcessStep(Icons.vaccines_outlined,
      'Sterile fill into vials or cartridges on aseptic lines'),
  ProcessStep(Icons.label_outline, 'Label and release under FDA rules'),
  ProcessStep(Icons.local_pharmacy_outlined, 'Distribute through a pharmacy'),
];

/// Rob's own assessment of the fill-finish stage. Carries an Estimate badge in
/// the panel, because it is a judgment rather than a sourced fact.
const partnerNote =
    'A partner for this stage has already been identified. Fill-finish is '
    'established contract work, so it is a low-risk part of the plan.';
