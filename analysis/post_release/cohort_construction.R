library(tidyverse)
library(lubridate)

#--------------------------------------------------
# Timeline components
#--------------------------------------------------

timeline <- tribble(
  ~cohort,
  ~component,
  ~start,
  ~end,

  # PRE-VACCINATION

  "Pre-vaccination",
  "Exclusions",
  ymd("2018-01-01"),
  ymd("2020-01-01"),

  "Pre-vaccination",
  "Comorbidities",
  ymd("2018-01-01"),
  ymd("2020-01-01"),

  "Pre-vaccination",
  "Consultation rate",
  ymd("2019-01-01"),
  ymd("2020-01-01"),

  "Pre-vaccination",
  "Exposure",
  ymd("2020-01-01"),
  ymd("2021-06-18"),

  "Pre-vaccination",
  "Outcome",
  ymd("2020-01-01"),
  ymd("2025-05-31"),

  # VACCINATED

  "Vaccinated",
  "Exclusions",
  ymd("2018-01-01"),
  ymd("2021-07-01"),

  "Vaccinated",
  "Comorbidities",
  ymd("2018-01-01"),
  ymd("2021-07-01"),

  "Vaccinated",
  "Consultation rate",
  ymd("2020-07-01"),
  ymd("2021-07-01"),

  "Vaccinated",
  "Exposure",
  ymd("2021-07-01"),
  ymd("2021-12-14"),

  "Vaccinated",
  "Outcome",
  ymd("2021-07-01"),
  ymd("2025-05-31"),

  # UNVACCINATED

  "Unvaccinated",
  "Exclusions",
  ymd("2018-01-01"),
  ymd("2021-08-24"),

  "Unvaccinated",
  "Comorbidities",
  ymd("2018-01-01"),
  ymd("2021-08-24"),

  "Unvaccinated",
  "Consultation rate",
  ymd("2020-08-24"),
  ymd("2021-08-24"),

  "Unvaccinated",
  "Exposure",
  ymd("2021-08-24"),
  ymd("2021-12-14"),

  "Unvaccinated",
  "Outcome",
  ymd("2021-08-24"),
  ymd("2025-05-31")
)

#--------------------------------------------------
# Cohort order
#--------------------------------------------------

cohort_levels <- c(
  "Pre-vaccination",
  "Vaccinated",
  "Unvaccinated"
)

timeline <- timeline %>%
  mutate(
    cohort = factor(
      cohort,
      levels = cohort_levels
    )
  )

#--------------------------------------------------
# Row positions
#--------------------------------------------------

row_positions <- tribble(
  ~component,
  ~y,
  "Exclusions",
  5,
  "Comorbidities",
  4,
  "Consultation rate",
  3,
  "Exposure",
  2,
  "Outcome",
  1
)

timeline <- left_join(
  timeline,
  row_positions,
  by = "component"
)

timeline <- timeline %>%
  mutate(
    label = case_when(
      component == "Exclusions" ~ "Exclusions (anytime up to index)",

      component == "Comorbidities" ~ "Comorbidities (anytime up to index)",

      component == "Consultation rate" ~
        "Consultation rate (year before index)",

      component == "Exposure" ~ "Exposures",

      component == "Outcome" ~ "Outcomes",

      TRUE ~ component
    )
  )

#--------------------------------------------------
# Study period shading
#--------------------------------------------------

study_periods <- tribble(
  ~cohort,
  ~start,
  ~end,

  "Pre-vaccination",
  ymd("2020-01-01"),
  ymd("2025-05-31"),

  "Vaccinated",
  ymd("2021-06-01"),
  ymd("2025-05-31"),

  "Unvaccinated",
  ymd("2021-06-01"),
  ymd("2025-05-31")
)

#--------------------------------------------------
# Eligibility / index annotations
#--------------------------------------------------

eligibility <- tribble(
  ~cohort,
  ~date,
  ~label,

  "Pre-vaccination",
  ymd("2020-01-01"),
  "Assess eligibility on 01/01/2020",

  "Vaccinated",
  ymd("2021-07-01"),
  "Assess eligibility 2 weeks after second vaccination",

  "Unvaccinated",
  ymd("2021-08-24"),
  "Assess eligibility 12 weeks after eligibility"
)

index_events <- tribble(
  ~cohort,
  ~date,

  "Pre-vaccination",
  ymd("2020-01-01"),

  "Vaccinated",
  ymd("2021-07-01"),

  "Unvaccinated",
  ymd("2021-08-24")
)

study_periods <- study_periods %>%
  mutate(
    cohort = factor(
      cohort,
      levels = cohort_levels
    )
  )

eligibility <- eligibility %>%
  mutate(
    cohort = factor(
      cohort,
      levels = cohort_levels
    )
  )

index_events <- index_events %>%
  mutate(
    cohort = factor(
      cohort,
      levels = cohort_levels
    )
  )

#--------------------------------------------------
# X-axis dates
#--------------------------------------------------

critical_dates <- sort(unique(c(
  ymd("2020-01-01"),
  ymd("2021-06-01"),
  ymd("2021-06-18"),
  ymd("2021-12-14"),
  ymd("2025-05-31")
)))

#--------------------------------------------------
# Facet labels
#--------------------------------------------------

cohort_labeller <- c(
  "Pre-vaccination" = "Pre-vaccination cohort",
  "Vaccinated" = "Vaccinated cohort",
  "Unvaccinated" = "Unvaccinated cohort"
)

#--------------------------------------------------
# Colours
#--------------------------------------------------

fills <- c(
  "Exclusions" = "#e41a1c",
  "Comorbidities" = "#377eb8",
  "Consultation rate" = "#4daf4a",
  "Exposure" = "#ff7f00",
  "Outcome" = "#984ea3"
)

#--------------------------------------------------
# Plot
#--------------------------------------------------

ggplot() +

  # Study period shading

  geom_rect(
    data = study_periods,
    aes(
      xmin = start,
      xmax = end,
      ymin = 0.5,
      ymax = 7.2
    ),
    fill = "grey80",
    alpha = 0.6,
    inherit.aes = FALSE
  ) +

  # Main timeline bars

  geom_rect(
    data = timeline,
    aes(
      xmin = start,
      xmax = end,
      ymin = y - 0.35,
      ymax = y + 0.35,
      fill = component
    )
  ) +

  # Labels within bars

  geom_text(
    data = timeline,
    aes(
      x = start + (end - start) / 2,
      y = y,
      label = label
    ),
    colour = "white",
    fontface = "bold",
    size = 3.3,
    lineheight = 0.9
  ) +

  # Eligibility marker

  geom_point(
    data = eligibility,
    aes(
      x = date,
      y = 6.25
    ),
    shape = 21,
    size = 2,
    stroke = 1,
    fill = "black",
    colour = "black"
  ) +

  # Index label

  geom_text(
    data = index_events,
    aes(
      x = date,
      y = 6.85
    ),
    label = "Index",
    fontface = "bold",
    size = 3.2
  ) +

  # Eligibility explanation

  geom_text(
    data = eligibility,
    aes(
      x = date,
      y = 6.5,
      label = label
    ),
    size = 3,
    lineheight = 0.9
  ) +

  facet_wrap(
    ~cohort,
    ncol = 1,
    labeller = labeller(cohort = cohort_labeller)
  ) +

  scale_fill_manual(
    values = fills,
    guide = "none"
  ) +

  scale_y_continuous(
    breaks = NULL,
    labels = NULL
  ) +

  scale_x_date(
    breaks = critical_dates,
    date_labels = "%d/%m/%Y",
    expand = expansion(mult = c(0.03, 0.03))
  ) +

  coord_cartesian(
    ylim = c(0.5, 7.3)
  ) +

  labs(
    x = NULL,
    y = NULL
  ) +

  theme_bw(base_size = 12) +

  theme(
    legend.position = "none",

    strip.background = element_blank(),

    strip.text = element_text(
      face = "bold",
      size = 14
    ),

    panel.grid.major.y = element_blank(),
    panel.grid.minor = element_blank(),

    axis.text.y = element_blank(),
    axis.ticks.y = element_blank(),

    axis.text.x = element_text(
      angle = 90,
      vjust = 0.5,
      hjust = 1,
      face = "bold",
      size = 9
    ),

    axis.title.x = element_blank(),

    panel.spacing = unit(1.2, "lines")
  )


ggplot2::ggsave(
  "output/post_release/cohort_construction.png",
  height = 1131,
  width = 2134,
  unit = "px",
  scale = 3
)
