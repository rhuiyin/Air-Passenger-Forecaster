library(shiny)

shinyUI(fluidPage(
  titlePanel("Air Passenger Forecaster"),

  sidebarLayout(
    sidebarPanel(
      sliderInput("horizon", "Months to forecast:",
                  min = 6, max = 48, value = 24, step = 6),

      radioButtons("season", "Seasonal pattern:",
                   choices = c("Multiplicative (swings grow with the trend)" = "multiplicative",
                               "Additive (swings stay the same size)"        = "additive")),

      checkboxInput("showPI", "Show 95% prediction interval", value = TRUE),

      sliderInput("startYear", "Show history from:",
                  min = 1949, max = 1960, value = 1955, step = 1, sep = ""),

      helpText("New here? Open the 'How to use' tab.")
    ),

    mainPanel(
      tabsetPanel(
        tabPanel("Forecast",
                 plotOutput("fcPlot", height = "380px"),
                 h4("Summary"),
                 textOutput("summaryText"),
                 h4("Forecast by year (thousands of passengers)"),
                 tableOutput("yearTable")
        ),

        tabPanel("How to use",
                 h3("What this app does"),
                 p("It forecasts monthly international airline passengers using the classic",
                   code("AirPassengers"), "dataset that ships with R (monthly totals, 1949-1960,",
                   "in thousands). The forecast comes from a Holt-Winters model, which tracks",
                   "the level, the trend and the yearly seasonal pattern of the series."),

                 h3("How to use it"),
                 tags$ol(
                   tags$li(strong("Months to forecast:"), " drag the slider to choose how far",
                           " ahead to predict (6 to 48 months)."),
                   tags$li(strong("Seasonal pattern:"), " pick ", em("Multiplicative"),
                           " if the summer peaks get bigger as traffic grows (true for this data),",
                           " or ", em("Additive"), " to assume peaks of a fixed size. Compare the",
                           " two and watch the error figure in the summary."),
                   tags$li(strong("Prediction interval:"), " tick the box to shade the range where",
                           " 95% of future values are expected to fall."),
                   tags$li(strong("Show history from:"), " choose the first year of actual data",
                           " drawn on the chart, to zoom in or out.")
                 ),

                 h3("Reading the results"),
                 tags$ul(
                   tags$li("Black line: actual passengers. Red line: forecast. Pink band: 95% interval."),
                   tags$li("The summary gives total forecast passengers, growth versus the last",
                           " 12 months of data, and the model's in-sample error (RMSE). A lower",
                           " RMSE means the model fitted past data more closely."),
                   tags$li("The table adds up the forecast for each calendar year. A year that",
                           " is only partly forecast shows the months covered.")
                 ),
                 p(em("Everything updates as soon as you change an input; there is no submit button."))
        )
      )
    )
  )
))
