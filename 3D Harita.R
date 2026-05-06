if (!requireNamespace("plotly", quietly = TRUE)) install.packages("plotly")
if (!requireNamespace("dplyr", quietly = TRUE)) install.packages("dplyr")

library(plotly)
library(dplyr)

end_date   <- Sys.Date()
start_date <- end_date - 30

url <- paste0(
  "https://earthquake.usgs.gov/fdsnws/event/1/query.csv?",
  "starttime=", start_date,
  "&endtime=", end_date,
  "&minmagnitude=4.5",
  "&orderby=magnitude",
  "&limit=5000"
)

eq <- read.csv(url, stringsAsFactors = FALSE)

eq <- eq %>%
  filter(
    !is.na(longitude), !is.na(latitude), !is.na(mag),
    longitude >= -180, longitude <= 180,
    latitude >= -90, latitude <= 90
  )

eq <- eq %>% mutate(sz = pmin(pmax((mag - 4) * 5, 4), 22))

p <- plot_ly(
  data = eq,
  type = "scattergeo",
  mode = "markers",
  lon = ~longitude,
  lat = ~latitude,
  text = ~paste0("M ", round(mag, 1), "<br>Derinlik: ", round(depth, 1), " km"),
  hoverinfo = "text",
  marker = list(
    size = ~sz,
    sizemode = "diameter",
    opacity = 0.92,
    color = ~mag,
    colorscale = list(
      list(0.00, "#FFFFB2"),
      list(0.33, "#FECC5C"),
      list(0.66, "#FD8D3C"),
      list(1.00, "#E31A1C")
    ),
    colorbar = list(title = list(text = "Magnitude")),
    line = list(width = 0.4, color = "rgba(255,255,255,0.35)")
  )
) %>%
  layout(
    title = list(text = "World Earthquake Map (dark globe)", font = list(color = "white", size = 18)),
    paper_bgcolor = "black",
    plot_bgcolor = "black",
    width = 1200,
    height = 850,
    geo = list(
      projection = list(type = "orthographic", rotation = list(lon = 35, lat = 25)),
      bgcolor = "black",
      showland = FALSE,
      showocean = TRUE,
      oceancolor = "black",
      showcountries = TRUE,
      countrycolor = "#66ffff",
      countrywidth = 0.7,
      coastlinecolor = "#66ffff",
      showframe = FALSE,
      lonaxis = list(showgrid = FALSE),
      lataxis = list(showgrid = FALSE)
    )
  )

print(p)
if (!requireNamespace("htmlwidgets", quietly = TRUE)) install.packages("htmlwidgets")

htmlwidgets::saveWidget(
  plotly::partial_bundle(p),
  "index.html",
  selfcontained = TRUE
)
getwd()
file.exists("index.html")
getwd()
file.exists("index.html")
normalizePath("index.html")