# How It Works: Protocol Outline for the Insulin-Producing Safflower Plant

**Author:** Robert Coffman, Cache Refresh LLC, For Diabetics, By Diabetics division

**Date:** December 2026

**Document status:** Protocol Outline, Investigational

**Suggested citation:** Coffman R. How it works: protocol outline for the insulin-producing safflower plant. Protocol Outline, Investigational. Cache Refresh LLC, For Diabetics, By Diabetics division; December 2026. https://insulinplant.cacherefresh.io/publications/how-it-works.html

> **Regulatory Honesty Box.** The product described here is investigational. No FDA-approved plant-made insulin exists. Nothing in this document claims safety, efficacy, or a cure.

## Abstract

This page lists the process for recreating an insulin-producing safflower plant as it is documented in the public Insulin Plant repository on the `sanctuary` branch, and nowhere else. The repository describes the route at a high level: the insulin gene is placed in safflower so the seed makes the protein, the seed is grown under USDA APHIS confinement, and the oil bodies are later separated and processed. It does not contain bench-level protocol details such as the promoter and plasmid sequences, a transformation protocol, germination and growth parameters, or stage-by-stage equipment and materials lists. Every such item is marked below as a **Documented Gap** instead of being filled in. This page is an outline of what is known and what is missing. It is not a laboratory protocol.

## 1. Scope and rule used

Only steps written in the `sanctuary` branch of the repository are listed as documented. Where the repository is silent, the item is marked **Documented Gap**. No step has been inferred or supplied from outside sources. Published scientific detail on the construct and transformation is reviewed separately in the companion technical reviews [1, 2], which are not protocol instructions.

## 2. Process overview as documented in the repository

The Home tab, "From seed to vial", lists these steps [3]:

1. The insulin gene is placed in safflower so the seed makes the protein.
2. The seeds are grown under APHIS-permitted confinement.
3. Oil bodies (oleosomes) carrying the protein are separated out of the crushed seed in water.
4. The protein is purified and converted to active human insulin.
5. It is formulated, filled, and released under FDA rules.

Pitch slide 5 assigns growing, extraction, and purification to drug substance to the project side, and sterile fill-finish and distribution to a fill-finish partner [4].

## 3. Stage A: Genetic construct design

| Item | Status in the repository |
|---|---|
| Insulin gene placed in safflower so the seed makes the protein | Documented at this level only [3] |
| Core patent describing the method: US 7,547,821 B2, "Methods for the production of insulin in plants" | Documented as a patent record, title, inventors, and status [5] |
| Promoter identity and sequence | **Documented Gap** |
| Oleosin or other fusion partner sequence | **Documented Gap** |
| Linker and cleavage site sequences | **Documented Gap** |
| Plasmid or vector map and full construct sequence | **Documented Gap** |
| Selectable marker | **Documented Gap** |
| Codon optimization | **Documented Gap** |
| Equipment and materials for construct assembly | **Documented Gap** |

## 4. Stage B: Transformation method

| Item | Status in the repository |
|---|---|
| Transformation method (for example *Agrobacterium*-mediated or other) | **Documented Gap** |
| Explant type and preparation | **Documented Gap** |
| Selection conditions | **Documented Gap** |
| Regeneration and rooting or grafting steps | **Documented Gap** |
| Confirmation of transgenic plants | **Documented Gap** |
| Equipment and materials for transformation | **Documented Gap** |
| Status of original SemBioSys seed lines after 2012 | Documented as unknown [5] |

## 5. Stage C: Seed germination and growth conditions

| Item | Status in the repository |
|---|---|
| Growing under USDA APHIS confinement | Documented [3, 4] |
| Open-field safflower, one crop a year, as the basis of the land math | Documented [6] |
| Indoor growing could add crop cycles, stacked tiers, and no aisles, estimated at 8 to 20 times an open-field acre | Documented as an estimate [6] |
| Seed germination conditions (medium, temperature, light) | **Documented Gap** |
| Growth conditions (soil or substrate, photoperiod, temperature, watering, nutrition) | **Documented Gap** |
| Confinement design details | **Documented Gap** (the permit requirement is documented; the design is not) |
| Harvest timing and seed storage | **Documented Gap** |
| Equipment and materials for growth | **Documented Gap** |

## 6. Stage D: Extraction and downstream steps, as context

The repository documents extraction only as separating oil bodies carrying the protein from the crushed seed in water [3], and notes that one extraction license remains for oleosome separation [5]. Purification and conversion to active human insulin are named but not described [3, 4]. Bench conditions, buffers, enzymes, chromatography, and equipment for these stages are **Documented Gaps** in the repository. The companion review summarizes published downstream science [2].

## 7. Stage E: Equipment and materials summary

No stage-by-stage equipment or materials list exists in the repository. All equipment and materials entries are **Documented Gaps**.

## 8. Summary of documented gaps

- Construct: promoter, fusion partner, linkers, vector, marker, codon optimization, assembly materials.
- Transformation: method, explants, selection, regeneration, confirmation, materials.
- Growth: germination, growth conditions, confinement design, harvest, storage, materials.
- Downstream: extraction and purification conditions and materials.
- Equipment and materials for every stage.

> **Regulatory Honesty Box.** The product described here is investigational. No FDA-approved plant-made insulin exists. Nothing in this document claims safety, efficacy, or a cure.

## References

1. Coffman R. Safflower oleosin-fusion expression of human insulin. Technical Review, Investigational. December 2026. https://insulinplant.cacherefresh.io/publications/safflower-oleosin-expression.html
2. Coffman R. Extraction, purification, and the FDA 351(k) biosimilar pathway for safflower-made human insulin. Technical Review, Investigational. December 2026. https://insulinplant.cacherefresh.io/publications/extraction-purification-fda-351k.html
3. Insulin Plant repository, `lib/pages/home_page.dart`, `sanctuary` branch. https://github.com/cacherefresh/InsulinPlant/blob/sanctuary/lib/pages/home_page.dart
4. Insulin Plant repository, `pitch_deck/slide_05_division_of_labor.md`. https://github.com/cacherefresh/InsulinPlant/blob/sanctuary/pitch_deck/slide_05_division_of_labor.md
5. Insulin Plant repository, `lib/pages/patent_page.dart`. https://github.com/cacherefresh/InsulinPlant/blob/sanctuary/lib/pages/patent_page.dart
6. Insulin Plant repository, `lib/pages/farm_size_page.dart`. https://github.com/cacherefresh/InsulinPlant/blob/sanctuary/lib/pages/farm_size_page.dart
