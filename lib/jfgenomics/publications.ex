defmodule Jfgenomics.Publications do
  @moduledoc """
  The peer-reviewed publications shown on the Publications page.

  Each entry is a map with atom keys: `:title`, `:authors`, `:journal`,
  `:volume`, `:number`, `:pages` (`nil` when the journal uses article
  numbers instead of page ranges), `:year`, `:link`, and `:abstract`.
  """

  @behaviour Jfgenomics.Content

  @impl true
  def list do
    [
      %{
        abstract:
          "Insect social behaviors are closely linked to olfaction; yet the genomic mechanisms shaping chemoreceptor expansion and behavior remain poorly understood. The subsocial ectoparasitoid wasp Sclerodermus guani relies on olfaction to coordinate host-seeking, reproduction, and maternal care, providing a tractable system to investigate these relationships. Here, we present a chromosome-level genome assembly for S. guani and integrate chromatin conformation, transcriptomics, electrophysiology, and functional genetics to examine the organization and behavioral significance of odorant receptors (ORs). We identify 148 ORs marked by tandem expansion and sex-biased antennal expression. These ORs preferentially occupy interaction-rich topologically associating domains characterized by elevated interaction frequency, identifying a distinctive higher-order genomic context for this expanded sensory receptor family. To functionally characterize this structurally organized receptor family, we generated a heritable null mutation in the OR co-receptor (Orco). Orco mutants displayed severe impairments in host-seeking, mating, oviposition, and maternal care. Strikingly, mutants frequently laid eggs on conspecific larvae, indicating a loss of kin recognition and raising the possibility that OR-mediated olfaction contributes to parasitism and maternal care in this lineage. Together, these findings suggest that genome architecture may bias chemosensory gene diversification and that OR signaling is necessary for coordinated subsocial behavior in S. guani.",
        authors:
          "Ye, Zi, Ferguson, Stephen T., Fan, Guanzhen, Wang, Xin, Ortiz, J. F., Yan, Zhijie, Guan, Tao, Zhang, Xingyue",
        journal: "Advanced Science",
        link: "https://advanced.onlinelibrary.wiley.com/doi/10.1002/advs.78976",
        number: "",
        pages: "",
        title:
          "Interaction-Rich Odorant Receptor Neighborhoods and Olfaction-Dependent Subsocial Behavior in a Parasitoid Wasp",
        volume: "e78976",
        year: 2026,
        for_cv: true
      },
      %{
        abstract:
          "Closely spaced clusters of tandemly duplicated genes (CTDGs) contribute to the diversity of many phenotypes, including chemosensation, snake venom, and animal body plans. CTDGs have traditionally been identified subjectively as genomic neighborhoods containing several gene duplicates in close proximity; however, CTDGs are often highly variable with respect to gene number, intergenic distance, and synteny. This lack of formal definition hampers the study of CTDG evolutionary dynamics and the discovery of novel CTDGs in the exponentially growing body of genomic data. To address this gap, we developed a novel homology-based algorithm, CTDGFinder, which formalizes and automates the identification of CTDGs by examining the physical distribution of individual members of families of duplicated genes across chromosomes. Application of CTDGFinder accurately identified CTDGs for many well-known gene clusters (e.g., Hox and beta-globin gene clusters) in the human, mouse and 20 other mammalian genomes. Differences between previously annotated gene clusters and our inferred CTDGs were due to the exclusion of nonhomologs that have historically been considered parts of specific gene clusters, the inclusion or absence of genes between the CTDGs and their corresponding gene clusters, and the splitting of certain gene clusters into distinct CTDGs. Examination of human genes showing tissue-specific enhancement of their expression by CTDGFinder identified members of several well-known gene clusters (e.g., cytochrome P450s and olfactory receptors) and revealed that they were unequally distributed across tissues. By formalizing and automating CTDG identification, CTDGFinder will facilitate understanding of CTDG evolutionary dynamics, their functional implications, and how they are associated with phenotypic diversity.",
        authors: "Ortiz, J. F., Rokas, A.",
        journal: "Molecular Biology and Evolution",
        link: "https://academic.oup.com/mbe/article/34/1/215/2655122",
        number: "1",
        pages: "215-229",
        title:
          "CTDGFinder: A Novel Homology-Based Algorithm for Identifying Closely Spaced Clusters of Tandemly Duplicated Genes",
        volume: "34",
        year: 2016,
        for_cv: true
      },
      %{
        abstract:
          "A high dense genetic map of cassava containing 2,141 SNPs has been constructed. Eighteen linkage groups were resolved with an overall size of 2,571 cM and an average distance of 1.26 cM between markers. More than half of mapped SNPs (57.4%) are located in coding sequences. Physical mapping of scaffolds of cassava whole genome sequence draft using the mapped markers as anchors resulted in the orientation of 687 scaffolds covering 45.6% of the genome. One hundred eighty nine new scaffolds are anchored to the genetic cassava map leading to an extension of the present cassava physical map with 30.7 Mb. Comparative analysis using anchor markers showed strong co-linearity to previously reported cassava genetic and physical maps. In silico based searching for conserved domains allowed the annotation of a repertory of 1,061 cassava genes coding for immunity-related proteins (IRPs). Based on physical map of the corresponding sequencing scaffolds, unambiguous genetic localization was possible for 569 IRPs.",
        authors:
          "Soto, J. C., Ortiz, J. F., Perlaza-Jimenez, L., Vásquez, A. X., Becerram L. A., Mathew, B., Leon, J., Bernal, A, J., Ballvora, A. J., Lopez, C, E.",
        journal: "BMC Genomics",
        link: "https://doi.org/10.1186/s12864-015-1397-4",
        number: "190",
        pages: "",
        title:
          "A genetic map of cassava (Manihot esculenta Crantz) with integrated physical mapping of immunity-related genes",
        volume: "16",
        year: 2015,
        for_cv: false
      },
      %{
        abstract:
          "Recent advances in genomic and post-genomic technologies have provided the opportunity to generate a previously unimaginable amount of information. However, biological knowledge is still needed to improve the understanding of complex mechanisms such as plant immune responses. Better knowledge of this process could improve crop production and management. Here, we used holistic analysis to combine our own microarray and RNA-seq data with public genomic data from Arabidopsis and cassava in order to acquire biological knowledge about the relationships between proteins encoded by immunity-related genes (IRGs) and other genes. This approach was based on a kernel method adapted for the construction of gene networks. The obtained results allowed us to propose a list of new IRGs. A putative function in the immunity pathway was predicted for the new IRGs. The analysis of networks revealed that our predicted IRGs are either well documented or recognized in previous co-expression studies. In addition to robust relationships between IRGs, there is evidence suggesting that other cellular processes may be also strongly related to immunity.",
        authors:
          "Leal, L. G., Perez, A., Quintero, A., Bayona, A., Ortiz, J. F., Gangadharan, A., MacKey, D., Lopez, C. E., Lopez-Kleine, L.",
        journal: "Genomics, Proteomics and Bioinformatics",
        link: "https://academic.oup.com/gpb/article/11/6/345/7221936",
        number: "6",
        pages: "345-353",
        title:
          "Identification of Immunity-related Genes in Arabidopsis and Cassava Using Genomic Data",
        volume: "11",
        year: 2013,
        for_cv: false
      },
      %{
        abstract:
          "Xanthomonas axonopodis pv. manihotis (Xam) is the causal agent of bacterial blight of cassava, which is among the main components of human diet in Africa and South America. Current information about the molecular pathogenicity factors involved in the infection process of this organism is limited. Previous studies in other bacteria in this genus suggest that advanced draft genome sequences are valuable resources for molecular studies on their interaction with plants and could provide valuable tools for diagnostics and detection. Here we have generated the first manually annotated high-quality draft genome sequence of Xam strain CIO151. Its genomic structure is similar to that of other xanthomonads, especially Xanthomonas euvesicatoria and Xanthomonas citri pv. citri species. Several putative pathogenicity factors were identified, including type III effectors, cell wall-degrading enzymes and clusters encoding protein secretion systems. Specific characteristics in this genome include changes in the xanthomonadin cluster that could explain the lack of typical yellow color in all strains of this pathovar and the presence of 50 regions in the genome with atypical nucleotide composition. The genome sequence was used to predict and evaluate 22 variable number of tandem repeat (VNTR) loci that were subsequently demonstrated as polymorphic in representative Xam strains. Our results demonstrate that Xanthomonas axonopodis pv. manihotis strain CIO151 possesses ten clusters of pathogenicity factors conserved within the genus Xanthomonas. We report 126 genes that are potentially unique to Xam, as well as potential horizontal transfer events in the history of the genome. The relation of these regions with virulence and pathogenicity could explain several aspects of the biology of this pathogen, including its ability to colonize both vascular and non-vascular tissues of cassava plants. A set of 16 robust, polymorphic VNTR loci will be useful to develop a multi-locus VNTR analysis scheme for epidemiological surveillance of this disease.",
        authors: "Arrieta-Ortiz, M., [other 42 more authors including Ortiz, J., F.], Bernal, A.",
        journal: "PLOS One",
        link: "https://doi.org/10.1371/journal.pone.0079704",
        number: "11",
        pages: "e79704",
        title:
          "Genomic Survey of Pathogenicity Determinants and VNTR Markers in the Cassava Bacterial Pathogen Xanthomonas axonopodis pv. Manihotis Strain CIO151",
        volume: "8",
        year: 2013,
        for_cv: false
      },
      %{
        abstract:
          "Despite high sequence identity among mammalian prion proteins (PrPs), mammals have varying rates of susceptibility to prion disease resulting in a so-called species barrier. The species barrier follows no clear pattern, with closely related species or similar sequences being no more likely to infect each other, and remains an unresolved enigma. Variation of the conformationally flexible regions may alter the thermodynamics of the conformational change, commonly referred to as the conformational conversion, which occurs in the pathogenic process of the mammalian prion protein. A conformational ensemble scenario is supported by the species barrier in prion disease and evidence that there are strains of pathogenic prion with different conformations within species. To study how conformational flexibility has evolved in the prion protein, an investigation was undertaken on the evolutionary dynamics of structurally disordered regions in the mammalian prion protein, non-mammalian prion protein that is not vulnerable to prion disease, and remote homologs Doppel and Shadoo. Structural disorder prediction analyzed in an evolutionary context revealed that the occurrence of increased or altered conformational flexibility in mammalian PrPs coincides with key events among PrP, Doppel, and Shadoo. Comparatively rapid evolutionary dynamics of conformational flexibility in the prion protein suggest that the species barrier is not a static phenomenon. A small number of amino acid substitutions can repopulate the conformational ensemble and have a disproportionately large effect on pathogenesis.",
        authors: "Richmond, K., Masterton, P., Ortiz, J. F., Siltberg-Liberles, J.",
        journal: "Journal of Biomolecular Structure and Dynamics",
        link: "https://dx.doi.org/10.1080/07391102.2013.809022",
        number: "7",
        pages: "1074-1084",
        title:
          "Did the prion protein become vulnerable to misfolding after an evolutionary divide and conquer event?",
        volume: "32",
        year: 2013,
        for_cv: false
      },
      %{
        abstract:
          "Protein structure is commonly regarded to be conserved and to dictate function. Most proteins rely on conformational flexibility to some degree. Are regions that convey conformational flexibility conserved over evolutionary time? Can changes in conformational flexibility alter protein function? Here, the evolutionary dynamics of structurally ordered and disordered (flexible) regions are investigated genome-wide in flaviviruses, revealing that the amount and location of structural disorder fluctuates highly among related proteins. Some regions are prone to shift between structured and flexible states. Increased evolutionary dynamics of structural disorder is observed for some lineages but not in others. Lineage-specific transitions of this kind could alter the conformational ensemble accessible to the same protein in different species, causing a functional change, even if the predominant function remains conserved. Thus, rapid evolutionary dynamics of structural disorder is a potential driving force for phenotypic divergence among flaviviruses.",
        authors:
          "Ortiz, J. F., MacDonald, M. L., Masterson, P., Uversky, V. N., Siltberg-Liberles, J.",
        journal: "Genome Biology and Evolution",
        link: "https://doi.org/10.1093/gbe/evt026",
        number: "3",
        pages: "504-513",
        title:
          "Rapid Evolutionary Dynamics of Structural Disorder as a Potential Driving Force for Biological Divergence in Flaviviruses",
        volume: "5",
        year: 2013,
        for_cv: true
      },
      %{
        abstract:
          "Drifting and wrack seaweeds were collected from four beaches off San Andres island, Caribbean Colombia, between February and November 2009 for a taxonomic survey of the floating flora in the area. We found 1 species of Cyanophyta, 28 species of Rhodophyta, 26 species of Phaeophyceae, and 26 species of Chlorophyta, for a total of 80 taxa. Of these, 24 species (30% of the species encountered) were new records, 18 for the archipelago and 6 for Colombia. These new records increase by 11.9% the number of species in the region recorded to date. The Phaeophyceae constituted the largest biomass, and most Rhodophyta species found were small epiphytes on Padina, Dictyota and Dictyopteris.",
        authors: "Ortiz, J. F., Gavio, B.",
        journal: "Caribbean Journal of Science",
        link: "https://doi.org/10.18475/cjos.v46i2.a19",
        number: "2-3",
        pages: "313-321",
        title:
          "Notes on the marine algae of the International Biosphere Reserve Seaflower, Caribbean Colombia II: diversity of drift algae in San Andres island, Caribbean Colombia",
        volume: "46",
        year: 2010,
        for_cv: true
      }
    ]
  end

  @doc """
  Finds a publication by its `:link`, e.g. a DOI URL.
  Returns `nil` when no publication matches.
  """
  def get_by_link(link) do
    Enum.find(list(), &(&1.link == link))
  end

  @doc """
  Formats a publication map as a one-line citation:

      "Ortiz, J. F., Rokas, A. (2016). CTDGFinder: ... Molecular Biology and Evolution 34 (1): 215-229"
  """
  def citation(pub) do
    reference = "#{pub.journal} #{pub.volume} (#{pub.number})"
    reference = if pub.pages not in [nil, ""], do: "#{reference}: #{pub.pages}", else: reference
    "#{pub.authors} (#{pub.year}). #{pub.title}. #{reference}"
  end
end
