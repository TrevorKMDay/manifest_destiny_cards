library(tidyverse)
library(googlesheets4)

setwd("C:/Users/Trevor/Documents/manifest_destiny_cards/tex/")

cards_ss <- "1BNvfEHTLQA4r0jgGuYM0QXLPYHTUrhWvmIG0giI4IoQ"

multiplex <- function(string) {

  if (is.na(string)) return(NA)

  x <- str_remove_all(string, "[\\[\\]]") %>%
    str_split_1(",") %>%
    map(trimws)

  return(x)

}

create_multiplex <- function(desc, options) {

  if (all(is.na(options))) return(tibble(description = desc, option = NA))

  descs <- tibble(
        description = str_replace(desc,
          "MPLEX", paste0("\\\\\\\\multiplexvalue{", as.character(options), "}")),
        option = unlist(options)
    )

  return(descs)

}

cards0 <- read_sheet(cards_ss, sheet = "All cards", range = "A2:M",
                        col_types = "c") %>%
  select_all(~str_remove_all(str_replace_all(tolower(.), " ", "_"), "#_")) %>%
  select(-status, -opts, -available_options)

cards <- cards0 %>%
  mutate(
    mplex = str_extract(description, "\\[.*\\]"),
    description = str_replace(description, "\\[.*\\]", "MPLEX"),
    mplex2 = map2(description, mplex, ~create_multiplex(.x, multiplex(.y)))
  ) %>%
  select(-description) %>%
  unnest(mplex2)%>%
  mutate(

    type = str_remove(type, "-"),

    wtpcode = recode_values(
      when_to_play,
      "Before attempt" ~ "\\\\before",
      "Before declaration" ~ "\\\\beforeDec",
    ),

    # Fix '%', the LaTeX comment character
    # Change any arrow character with at least one space after it to a no-break
    # space in LaTeX
    description = str_replace_all(description, "%", "\\\\\\\\%") %>%
      str_replace_all("↘  *", "↘~"),

    description = if_else(
      !is.na(rules),
      str_glue("{description}~\\\\moreRules"),
      description
    ),

    description = if_else(
      is.na(wtpcode),
      str_glue("{description}\\\\Play:{tolower(when_to_play)}."),
      description
    ),

    category = category %>%
      str_replace("Change Reqs[, ]*", "\\\\\\\\changereq~") %>%
      str_replace("Multiplex[, ]*", "\\\\\\\\multiplex~") %>%
      str_replace("Score[, ]*", "\\\\\\\\score~") %>%
      str_replace("Extra player[, ]*", "\\\\\\\\extraplayer~") %>%
      str_remove("~$"),

    option = replace_na(option, "none") %>%
      str_remove_all("[() ]") %>%
      str_replace("↘", "_"),

    code = str_glue("{code}:{option}"),

    rarity = str_glue("\\\\{tolower(rarity)}")

  )

cards %>%
  summarize(n = n(), .by = when_to_play) %>%
  arrange(desc(n))

power_ups <- cards %>%
  filter(
    type == "PowerUp"
  )

power_ups %>%
  summarize(n = n(), .by = when_to_play) %>%
  arrange(desc(n))

power_ups %>%
  select(code, name, rarity, reward, wtpcode, category, description) %>%
  write_csv("powerups.csv", quote = "none", na = "")

