load_observations <- function(file,
                              type = c("gbif", "inat"),
                              rare_cutoff = 0,
                              lump_phyla = 7,
                              box) {
  type <- match.arg(type)
  if(type == "inat") {
    phyla.ungrouped <- c(amphibian="Amphibia", `other animal`="Animalia",
                         spider="Arachnida", bird="Aves", chromista="Chromista",
                         fungus="Fungi", insect="Insecta", mammal="Mammalia",
                         plant="Plantae", mollusc="Mollusca", protozoa="Protozoa",
                         reptile="Reptilia")

    dat <- read_csv(file, guess_max=1e6) %>%
      rename(species=scientific_name, #does not include subspecies
             phylum=iconic_taxon_name, #not always a phylum!
             decimalLongitude=longitude, decimalLatitude=latitude) %>% #use GBIF names
      mutate(phylum = phylum %>% fct_infreq() %>% fct_recode(!!!phyla.ungrouped) %>%
               fct_lump_n(lump_phyla, other_level="other"))

  } else if(type =="gbif") {
    dat <- dat %>%
      filter(coordinateUncertaintyInMeters < 1000)
  }

  dat %>%
    drop_na(decimalLongitude, decimalLatitude, phylum, species) %>%
    st_as_sf(coords = c("decimalLongitude", "decimalLatitude"), crs = "WGS84")

  if(!is.null(box)) {
    dat <- dat %>% st_intersection(box)
  }

  dat <- dat %>%
    filter(n() > rare_cutoff, .by = species) %>%
    mutate(phyla = factor(phyla), species = factor(species),
           species_int = as.integer(species))
}
