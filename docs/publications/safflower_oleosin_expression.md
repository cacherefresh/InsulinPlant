# Safflower Oleosin-Fusion Expression of Human Insulin: The SemBioSys SBS-1000 Lineage, Genetic Construct, and Transformation

**Author:** Robert Coffman, Cache Refresh LLC, For Diabetics, By Diabetics division

**Date:** December 2026

**Document status:** Technical Review, Investigational

**Suggested citation:** Coffman R. Safflower oleosin-fusion expression of human insulin: the SemBioSys SBS-1000 lineage, genetic construct, and transformation. Technical Review, Investigational. Cache Refresh LLC, For Diabetics, By Diabetics division; December 2026. https://insulinplant.cacherefresh.io/publications/safflower-oleosin-expression.html

> **Regulatory Honesty Box.** The product described here is investigational. No FDA-approved plant-made insulin exists. Nothing in this document claims safety, efficacy, or a cure. Results attributed to SemBioSys Genetics Inc. are company-reported unless a peer-reviewed source is cited.

## Abstract

Human insulin can be produced in the seeds of transgenic safflower (*Carthamus tinctorius*) by fusing an insulin precursor to oleosin, the structural protein that coats seed oil bodies. The fusion protein accumulates on the oil bodies as the seed matures, and the oil bodies can later be recovered by flotation in water. This technical review summarizes the established, publicly documented science behind that route as presented on the Insulin Plant site and in the primary literature: the history of SemBioSys Genetics Inc. and its safflower insulin candidate SBS-1000, the biology of safflower as an oilseed host, the oleosin-fusion genetic construct and seed-specific promoter described in US 7,547,821 B2, *Agrobacterium*-mediated transformation, the land and yield arithmetic used by the project, and the technical and validation gaps that remain open. The peer-reviewed expression and recovery study of this system was performed in *Arabidopsis thaliana*, not safflower. The 2009 Phase I/II bioequivalence results for SBS-1000 were reported by the company in a press release and as a late-breaking abstract at the American Diabetes Association 69th Scientific Sessions, not as a peer-reviewed journal article.

## 1. Scope and sources

This review covers the upstream half of the safflower insulin route: how the insulin precursor is encoded, expressed, and accumulated in the seed. Downstream extraction, purification, and the regulatory pathway are covered in a companion review [1]. Every statement below is tied to a source listed in the References, to a file in the public Insulin Plant repository, or is explicitly labeled as an estimate or a company claim. No unpublished laboratory data are used.

## 2. SemBioSys SBS-1000 lineage and historical context

SemBioSys Genetics Inc., a spin-off from the University of Calgary, developed a platform for producing proteins in oilseeds [2]. In July 2006 the company said it could make more than one kilogram of human insulin per acre of safflower, an amount it said could treat 2,500 diabetic patients for one year, and projected 70 percent lower capital costs and 40 percent lower product costs than traditional insulin manufacturing [2]. These figures are company claims.

In January 2007, after a pre-IND meeting with the US Food and Drug Administration (FDA), SemBioSys reported that it would pursue approval under section 505(b)(2) of the Federal Food, Drug, and Cosmetic Act, and that the meeting established no issues precluding the use of safflower as a production vehicle [3]. That regulatory route no longer applies in the same form: since March 23, 2020, insulin is regulated as a biological product under section 351 of the Public Health Service Act, so a follow-on insulin today is filed as a 351(k) biosimilar [1, 4].

In March 2009 SemBioSys announced preliminary results from its first clinical study of SBS-1000, a recombinant human insulin made with its safflower platform [5]. The study was a single-dose, double-blind, three-way crossover euglycemic clamp study in 23 healthy volunteers, comparing SBS-1000 with Humulin R (recombinant human insulin marketed in the US by Eli Lilly) and Humulin S (recombinant human insulin marketed in the UK by Eli Lilly) [5]. The company reported that both SBS-1000 and Humulin R were bioequivalent to Humulin S for total insulin exposure, maximum insulin concentration, and total glucose infused, and that neither SBS-1000 nor Humulin R was bioequivalent to Humulin S for the maximum glucose infusion rate [5]. The same work was presented as late-breaking abstract 5-LB, "Analytical Characterization, Safety and Clinical Bioequivalence of Recombinant Human Insulin from Transgenic Plants" (Boothe J, et al.), at the American Diabetes Association 69th Scientific Sessions in June 2009 [6]. The abstract also describes a cGMP purification process, compendial testing, and 28-day repeat-dose toxicity studies in rats and monkeys comparing SBS-1000 with Humulin R [6]. These are conference and company reports. To the author's knowledge, and based on the sources in the repository, they were not followed by a peer-reviewed journal publication of the clinical results.

The program ended for business reasons. The Insulin Plant site records that an option agreement lapsed in 2009, a joint venture in China ended, and SemBioSys delisted from the Toronto Stock Exchange and wound down in 2012 [7]. The core patent, US 7,547,821 B2, "Methods for the production of insulin in plants", is listed by Google Patents as "Expired - Fee Related", and its follow-on application US 2009/0282583 A1 is listed as abandoned [8, 9]. Google notes that its legal-status labels are an assumption, not a legal conclusion, and a freedom-to-operate opinion remains a required step [8].

## 3. Safflower as an oilseed host

Safflower (*Carthamus tinctorius* L.) is an oilseed crop. Oilseeds store lipids in small organelles called oil bodies (oleosomes), each surrounded by a phospholipid layer coated mainly with the protein oleosin [10, 11]. Because oil bodies are abundant in the seed and float in water, a protein attached to them can be separated from most other seed material by a simple aqueous extraction and centrifugation [10, 12].

Seeds also offer practical advantages as a production tissue. Boothe et al. review how seed dormancy and low water content allow long-term storage of harvested material, which decouples processing from the growing season, and how the relatively low bioburden of seeds helps in designing manufacturing processes for an active pharmaceutical ingredient [11]. Seed-preferred promoters restrict accumulation of the recombinant protein to the seed, away from leaves and pollen [10].

Safflower is, however, difficult to transform. Belide et al. describe it as susceptible to hyperhydration and poor in vitro root formation, and note that despite commercial activity there was previously no public-domain method that generated transformed T1 progeny [13].

## 4. The oleosin-fusion genetic construct

The construct is documented in US 7,547,821 B2 [8]. The patent describes a chimeric nucleic acid construct containing, in the direction of transcription, a nucleic acid sequence that controls expression in plant seed cells and a nucleic acid sequence encoding an insulin polypeptide, with a preferred seed-preferred promoter such as a phaseolin promoter [8]. In a preferred embodiment the insulin is linked to a polypeptide that retains it in an endoplasmic reticulum derived storage vesicle, namely an oil body, and the preferred oil body proteins are oleosins [8]. The patent also lists the Arabidopsis 18 kDa oleosin promoter among seed-preferred promoters that may be used, but the worked examples use the phaseolin promoter [8].

The worked oil-body fusion example is construct pSBS4405, which encodes the fusion protein OLEO-Klip8-Klip27-MI [8]:

1. **Oleosin targeting domain.** The 18 kDa oleosin from *Arabidopsis thaliana*, which directs the fusion protein to the oil bodies formed during embryo development [8].
2. **Cleavage linkers.** Klip8, described as a pro-peptide cleavable by chymosin, followed by Klip27, a trypsin-cleavable pro-peptide derived from the yeast TA57 pro-peptide [8].
3. **Insulin precursor.** Mini-insulin (MI), a single-chain insulin as described by Kjeldsen et al. (2001), rather than full native proinsulin [8].
4. **Promoter and terminator.** The beta-phaseolin promoter and terminator from *Phaseolus vulgaris*, which the patent describes as controlling the temporal and tissue-specific expression of the transgene during seed development [8].
5. **Selectable marker and vector.** A *pat* gene conferring phosphinothricin resistance, driven by the ubiquitin promoter and terminator from parsley (*Petroselinum crispum*), on a backbone derived from the binary vector pPZP200 [8].

The Klip27-MI sequence was synthesized from overlapping oligonucleotides using Arabidopsis codon usage [8]. Two related constructs, pSBS4404 and pSBS4414, instead use a single-chain antibody (D9scFv) with affinity for the 18 kDa oleosin, plus a KDEL endoplasmic reticulum retention signal, so the insulin associates with oil bodies by affinity rather than by covalent fusion to oleosin [8].

In transgenic Arabidopsis seed, the patent reports average fusion protein expression of 0.12 percent of total seed protein for pSBS4405, 0.21 percent for pSBS4404, and 0.79 percent for pSBS4414 [8]. The peer-reviewed study reports that plant-derived precursor insulin accumulated to 0.13 percent of total seed protein, and that the product obtained after enzymatic treatment in vitro had a mass identical to the predicted desB30-insulin [12]. Both figures are from Arabidopsis. The repository does not contain a peer-reviewed expression level for insulin in safflower.

## 5. Agrobacterium-mediated transformation and seed accumulation

The patent states that the binary vector is introduced into a suitable *Agrobacterium* strain, for example EHA101, and transferred into the plant [8]. The Arabidopsis examples used the flower dipping method [8]. For safflower, the patent gives a tissue-culture protocol (Example 9) using cotyledons from two-day-old seedlings of the S-317 variety dipped in *Agrobacterium*, followed by selection on phosphinothricin and regeneration of shoots [8].

A later peer-reviewed protocol reports *Agrobacterium*-mediated transformation of safflower with efficiencies of 4.8 percent for S-317 and 3.1 percent for a high-linoleic genotype, control of hyperhydration with iota-carrageenan, L-cysteine and ascorbic acid, and grafting of transgenic shoots onto rootstocks to overcome poor rooting, with about 50 percent of transgenic shoots developing into mature plants bearing viable transgenic T1 seed [13].

Once expressed under a seed-specific promoter, the oleosin fusion is laid down on the oil bodies as the seed matures, which is the basis for the later oil-body separation step [8, 12]. Growing engineered safflower in the United States requires USDA APHIS authorization with confinement [7, 14].

## 6. Land and yield arithmetic

The Insulin Plant site computes land requirements in `lib/data/capacity.dart`, and pitch slide 7 presents the results [15, 16]. The inputs are:

| Input | Value | Label |
|---|---|---|
| SemBioSys yield claim | more than 1 kg insulin per acre, enough for 2,500 patients for a year | Company claim [2] |
| Downstream recovery | 50 percent of harvested insulin survives purification | Engineering estimate, no published source [15] |
| US Type 1 population | about 2.07 million people | Claims-based 2025 study [16] |
| World Type 1 population | about 9.5 million people | IDF Atlas / T1D Index 2025 [16] |
| US corn planted, 2026 | 95.3 million acres | USDA NASS [16] |

The calculation is acres = patients / 2,500 / downstream recovery [15]. With the 50 percent recovery estimate, one patient needs about 35 square feet, 100 patients need about 3,500 square feet, and 10,000 patients need about 8 acres [15]. Every Type 1 diabetic in the US needs about 1,660 acres, about 2.6 square miles, which is about 0.0017 percent of US corn acreage, and every Type 1 diabetic on Earth needs about 7,600 acres [15, 16]. Without the recovery adjustment the US Type 1 figure would be about 828 acres.

The 50 percent downstream recovery is an engineering estimate with no published source, and measuring real purification recovery is identified on the site as a first task for seed funding [16, 17]. The yield input is a company claim from 2006 [2]. The figures are for open-field safflower at one crop per year [18].

## 7. Open technical and validation gaps

- **Expression level in safflower.** The peer-reviewed insulin expression data are from Arabidopsis [12]. No peer-reviewed safflower insulin expression level is cited in the repository.
- **Seed lines.** The status of SemBioSys transgenic safflower lines after 2012 is unknown, according to the site's Patent tab [7].
- **Downstream recovery.** The 50 percent figure is an engineering estimate [15].
- **Clinical record.** The human bioequivalence results are company and conference reports, not a peer-reviewed paper [5, 6].
- **Freedom to operate.** Google Patents status labels are not a legal opinion, and a freedom-to-operate review of the whole process is still required [8].
- **Regulatory package.** A modern 351(k) application must establish biosimilarity to a US-licensed reference insulin, which is addressed in the companion review [1].

> **Regulatory Honesty Box.** The product described here is investigational. No FDA-approved plant-made insulin exists. Nothing in this document claims safety, efficacy, or a cure.

## References

1. Coffman R. Extraction, purification, and the FDA 351(k) biosimilar pathway for safflower-made human insulin. Technical Review, Investigational. Cache Refresh LLC; December 2026. https://insulinplant.cacherefresh.io/publications/extraction-purification-fda-351k.html
2. The Globe and Mail. Calgary firm turns safflower into insulin. July 19, 2006. https://www.theglobeandmail.com/life/calgary-firm-turns-safflower-into-insulin/article1106775/
3. SemBioSys Genetics Inc. SemBioSys Genetics Inc. to proceed with abbreviated regulatory path for plant-produced insulin after meeting with the FDA. Press release, January 3, 2007. https://www.biospace.com/sembiosys-genetics-inc-to-proceed-with-abbreviated-regulatory-path-for-plant-produced-insulin-after-meeting-with-the-fda
4. US Food and Drug Administration. Definition of the Term "Biological Product". Final rule, 85 FR 10057, February 21, 2020, effective March 23, 2020. https://www.federalregister.gov/documents/2020/02/21/2020-03505/definition-of-the-term-biological-product
5. SemBioSys Genetics Inc. SemBioSys Genetics Inc. announces clinical results with plant-produced insulin. Press release, March 19, 2009. https://www.biospace.com/sembiosys-genetics-inc-announces-clinical-results-with-plant-produced-insulin
6. Boothe J, Pollock B, Yuan S, Kumar R, Nykiforuk C, Kuhlman P, Whelan H, Murray E, Martens K, Visser F, Wu J, Pollock E, Given B, Moloney M. Analytical characterization, safety and clinical bioequivalence of recombinant human insulin from transgenic plants. Late-breaking abstract 5-LB, American Diabetes Association 69th Scientific Sessions, June 2009. https://professional.diabetes.org/sites/default/files/media/09_ada_-_late_breaking_handout_-_fnl.pdf
7. Insulin Plant repository, `sanctuary` branch: `lib/pages/patent_page.dart`, `lib/pages/home_page.dart`, `lib/data/sources.dart`. https://github.com/cacherefresh/InsulinPlant
8. Moloney MM, Boothe J, Keon R, Nykiforuk C, van Rooijen G. Methods for the production of insulin in plants. US Patent 7,547,821 B2, SemBioSys Genetics Inc., granted June 16, 2009. https://patents.google.com/patent/US7547821B2/en
9. US Patent Application Publication US 2009/0282583 A1. https://patents.google.com/patent/US20090282583A1/en
10. Moloney MM, Boothe J, Keon R, Nykiforuk C, van Rooijen G. US 7,547,821 B2, background and detailed description of oil body targeting and seed-preferred promoters. https://patents.google.com/patent/US7547821B2/en
11. Boothe J, Nykiforuk C, Shen Y, Zaplachinski S, Szarka S, Kuhlman P, Murray E, Morck D, Moloney MM. Seed-based expression systems for plant molecular farming. Plant Biotechnology Journal. 2010;8(5):588-606. doi:10.1111/j.1467-7652.2010.00511.x
12. Nykiforuk CL, Boothe JG, Murray EW, Keon RG, Goren HJ, Markley NA, Moloney MM. Transgenic expression and recovery of biologically active recombinant human insulin from Arabidopsis thaliana seeds. Plant Biotechnology Journal. 2006;4(1):77-85. doi:10.1111/j.1467-7652.2005.00159.x
13. Belide S, Hac L, Singh SP, Green AG, Wood CC. Agrobacterium-mediated transformation of safflower and the efficient recovery of transgenic plants via grafting. Plant Methods. 2011;7:12. doi:10.1186/1746-4811-7-12
14. USDA APHIS. Release permits for pharmaceuticals, industrials, and value-added proteins for human consumption. https://www.aphis.usda.gov/biotechnology/release-permits-pharmaceuticals-industrials-value-added-proteins-human-consumption-or
15. Insulin Plant repository, `lib/data/capacity.dart`. https://github.com/cacherefresh/InsulinPlant/blob/sanctuary/lib/data/capacity.dart
16. Insulin Plant repository, `pitch_deck/slide_07_land.md`. https://github.com/cacherefresh/InsulinPlant/blob/sanctuary/pitch_deck/slide_07_land.md
17. Insulin Plant repository, `pitch_deck/slide_09_money_time.md`. https://github.com/cacherefresh/InsulinPlant/blob/sanctuary/pitch_deck/slide_09_money_time.md
18. Insulin Plant repository, `lib/pages/farm_size_page.dart`. https://github.com/cacherefresh/InsulinPlant/blob/sanctuary/lib/pages/farm_size_page.dart
