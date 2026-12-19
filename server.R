library(shiny)

data(AirPassengers)

shinyServer(function(input, output, session) {

  # Fit the Holt-Winters model for the chosen seasonal type
  fit <- reactive({
    HoltWinters(AirPassengers, seasonal = input$season)
  })

  # Forecast with a 95% prediction interval
  fc <- reactive({
    predict(fit(), n.ahead = input$horizon,
            prediction.interval = TRUE, level = 0.95)
  })

  output$fcPlot <- renderPlot({
    f    <- fc()
    hist <- window(AirPassengers, start = c(input$startYear, 1))
    ylim <- range(hist, if (input$showPI) f else f[, "fit"])

    plot(hist, xlim = c(input$startYear, tsp(f)[2]), ylim = ylim,
         lwd = 2, xlab = "Year", ylab = "Passengers (thousands)",
         main = paste0(input$horizon, "-month ", input$season, " Holt-Winters forecast"))

    if (input$showPI) {
      x <- as.numeric(time(f))
      polygon(c(x, rev(x)), c(f[, "lwr"], rev(f[, "upr"])),
              col = adjustcolor("firebrick", alpha.f = 0.2), border = NA)
    }
    lines(f[, "fit"], col = "firebrick", lwd = 2)
    legend("topleft", bty = "n",
           legend = c("Actual", "Forecast", if (input$showPI) "95% interval"),
           col = c("black", "firebrick", adjustcolor("firebrick", 0.3)),
           lwd = c(2, 2, if (input$showPI) 10))
  })

  output$summaryText <- renderText({
    f      <- fc()[, "fit"]
    last12 <- sum(tail(AirPassengers, 12))
    next12 <- sum(head(f, 12))
    rmse   <- sqrt(fit()$SSE / nrow(fit()$fitted))
    sprintf(paste("Total forecast over %d months: %s thousand passengers.",
                  "The first 12 forecast months are %+.1f%% versus the last 12 months of data.",
                  "In-sample RMSE: %.1f."),
            input$horizon, format(round(sum(f)), big.mark = ","),
            100 * (next12 / last12 - 1), rmse)
  })

  output$yearTable <- renderTable({
    f    <- fc()[, "fit"]
    year <- floor(as.numeric(time(f)) + 1e-6)
    data.frame(Year       = as.integer(unique(year)),
               Months     = as.integer(tapply(f, year, length)),
               Forecast   = round(as.numeric(tapply(f, year, sum))))
  }, digits = 0)
})
