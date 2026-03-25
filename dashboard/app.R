# ============================================================================
# GFV ACTIVATE: Interactive Surveillance Dashboard
# Arizona ILI Surveillance Dashboard
# ============================================================================

library(shiny)
library(shinydashboard)
library(tidyverse)
library(plotly)
library(leaflet)
library(sf)
library(DT)
library(here)
library(lubridate)
library(scales)

# Load configuration
# Load configuration
#config <- config::get(file = here("config.yml"))
#config <- config::get(file = here("config.yml"))


# ============================================================================
# DATA LOADING
# ============================================================================

# Load processed data
data <- readRDS(here("data", "processed", "weekly_county_data.rds"))

# Load county shapefile for map
az_counties <- tigris::counties(state = "AZ", cb = TRUE, year = 2020) %>%
  sf::st_transform(4326)  # WGS84 projection

# Calculate statewide aggregates
statewide <- data %>%
  group_by(epiweek) %>%
  summarise(
    total_cases = sum(cases),
    mean_incidence = weighted.mean(incidence_rate, population, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  arrange(epiweek)

# Get current week
current_week <- max(data$epiweek)

# Current week county summary
current_county <- data %>%
  filter(epiweek == current_week) %>%
  group_by(county) %>%
  summarise(
    cases = sum(cases),
    incidence_rate = weighted.mean(incidence_rate, population, na.rm = TRUE),
    population = first(population),
    .groups = "drop"
  )

# Join with map
map_data <- az_counties %>%
  left_join(current_county, by = c("NAME" = "county"))

# ============================================================================
# UI DEFINITION
# ============================================================================

ui <- dashboardPage(
  skin = "blue",
  
  # ---- HEADER ----
  dashboardHeader(
    title = config$dashboard$title,
    titleWidth = 400
  ),
  
  # ---- SIDEBAR ----
  dashboardSidebar(
    width = 250,
    sidebarMenu(
      id = "tabs",
      menuItem("Overview", tabName = "overview", icon = icon("dashboard")),
      menuItem("Trends", tabName = "trends", icon = icon("chart-line")),
      menuItem("Geographic", tabName = "geographic", icon = icon("map")),
      menuItem("Demographics", tabName = "demographics", icon = icon("users")),
      menuItem("Data Table", tabName = "data_table", icon = icon("table")),
      menuItem("About", tabName = "about", icon = icon("info-circle"))
    ),
    
    hr(),
    
    # Filters
    h4("Filters", style = "padding-left: 15px;"),
    
    selectInput(
      "week_filter",
      "Week:",
      choices = sort(unique(data$epiweek), decreasing = TRUE),
      selected = current_week
    ),
    
    selectInput(
      "county_filter",
      "County:",
      choices = c("All Counties", sort(unique(data$county))),
      selected = "All Counties"
    ),
    
    selectInput(
      "age_filter",
      "Age Group:",
      choices = c("All Ages", sort(unique(data$age_group))),
      selected = "All Ages"
    ),
    
    hr(),
    
    # Download button
    downloadButton("download_data", "Download Data", 
                   style = "width: 90%; margin-left: 15px;")
  ),
  
  # ---- BODY ----
  dashboardBody(
    
    # Custom CSS
    tags$head(
      tags$style(HTML("
        .info-box { min-height: 90px; }
        .info-box-icon { height: 90px; line-height: 90px; }
        .info-box-content { padding-top: 10px; padding-bottom: 10px; }
        .small-box { height: 120px; }
      "))
    ),
    
    tabItems(
      
      # ================================================================
      # TAB 1: OVERVIEW
      # ================================================================
      tabItem(
        tabName = "overview",
        
        h2("Current Week Snapshot"),
        
        fluidRow(
          # KPI Box 1: Total Cases
          valueBoxOutput("box_cases", width = 3),
          
          # KPI Box 2: Change from last week
          valueBoxOutput("box_change", width = 3),
          
          # KPI Box 3: Incidence Rate
          valueBoxOutput("box_incidence", width = 3),
          
          # KPI Box 4: Alert Status
          valueBoxOutput("box_alert", width = 3)
        ),
        
        fluidRow(
          # County Rankings
          box(
            title = "Top 5 Counties by Incidence Rate",
            status = "primary",
            solidHeader = TRUE,
            width = 6,
            plotlyOutput("top_counties_plot", height = 300)
          ),
          
          # Weekly Trend (last 8 weeks)
          box(
            title = "8-Week Trend",
            status = "primary",
            solidHeader = TRUE,
            width = 6,
            plotlyOutput("overview_trend", height = 300)
          )
        ),
        
        fluidRow(
          # Age Distribution
          box(
            title = "Current Week Age Distribution",
            status = "info",
            solidHeader = TRUE,
            width = 12,
            plotlyOutput("age_dist_overview", height = 300)
          )
        )
      ),
      
      # ================================================================
      # TAB 2: TRENDS
      # ================================================================
      tabItem(
        tabName = "trends",
        
        h2("Temporal Trends Analysis"),
        
        fluidRow(
          box(
            title = "Statewide ILI Cases Over Time",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            plotlyOutput("trend_plot", height = 400)
          )
        ),
        
        fluidRow(
          box(
            title = "County-Level Trends",
            status = "info",
            solidHeader = TRUE,
            width = 12,
            plotlyOutput("county_trends_plot", height = 500)
          )
        )
      ),
      
      # ================================================================
      # TAB 3: GEOGRAPHIC
      # ================================================================
      tabItem(
        tabName = "geographic",
        
        h2("Geographic Distribution"),
        
        fluidRow(
          box(
            title = "County-Level Incidence Rate Map",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            leafletOutput("county_map", height = 600)
          )
        ),
        
        fluidRow(
          box(
            title = "County Statistics Table",
            status = "info",
            solidHeader = TRUE,
            width = 12,
            DTOutput("county_table")
          )
        )
      ),
      
      # ================================================================
      # TAB 4: DEMOGRAPHICS
      # ================================================================
      tabItem(
        tabName = "demographics",
        
        h2("Demographic Analysis"),
        
        fluidRow(
          box(
            title = "Cases by Age Group Over Time",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            plotlyOutput("age_trend_plot", height = 400)
          )
        ),
        
        fluidRow(
          box(
            title = "Age Distribution by County",
            status = "info",
            solidHeader = TRUE,
            width = 12,
            plotlyOutput("age_county_heatmap", height = 500)
          )
        )
      ),
      
      # ================================================================
      # TAB 5: DATA TABLE
      # ================================================================
      tabItem(
        tabName = "data_table",
        
        h2("Detailed Data Explorer"),
        
        fluidRow(
          box(
            title = "Interactive Data Table",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            DTOutput("full_data_table")
          )
        )
      ),
      
      # ================================================================
      # TAB 6: ABOUT
      # ================================================================
      tabItem(
        tabName = "about",
        
        h2("About This Dashboard"),
        
        fluidRow(
          box(
            title = "GFV Activate Project",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            
            h3("Three-Tier Intelligence Framework"),
            
            p("This dashboard is part of the GFV Activate project, which transforms 
              participatory surveillance data into actionable epidemiological intelligence."),
            
            h4("Tier 1: Real-Time Descriptive Intelligence"),
            p("Automated weekly bulletins with geographic heat maps, demographic 
              stratification, and anomaly detection."),
            
            h4("Tier 2: Uncertainty Quantification"),
            p("Sensitivity analyses providing confidence intervals around trends 
              and addressing participatory surveillance biases."),
            
            h4("Tier 3: Predictive Modeling"),
            p("SIR compartmental models projecting outbreak trajectories 2-4 weeks 
              ahead with scenario analysis."),
            
            hr(),
            
            h4("Data Source"),
            p("Global Flu View (GFV) participatory surveillance platform - Arizona data"),
            
            h4("Coverage"),
            p(paste("Counties:", n_distinct(data$county), "| Age Groups:", 
                    n_distinct(data$age_group), "| Time Period:", 
                    min(data$epiweek), "to", max(data$epiweek))),
            
            hr(),
            
            h4("Developer"),
            p("Adu | MPH Epidemiology | University of Arizona College of Public Health"),
            
            p("Last Updated:", Sys.Date())
          )
        )
      )
    )
  )
)

# ============================================================================
# SERVER LOGIC
# ============================================================================

server <- function(input, output, session) {
  
  # ---- REACTIVE DATA FILTERING ----
  
  filtered_data <- reactive({
    df <- data
    
    # Filter by week
    if (!is.null(input$week_filter)) {
      df <- df %>% filter(epiweek == input$week_filter)
    }
    
    # Filter by county
    if (!is.null(input$county_filter) && input$county_filter != "All Counties") {
      df <- df %>% filter(county == input$county_filter)
    }
    
    # Filter by age
    if (!is.null(input$age_filter) && input$age_filter != "All Ages") {
      df <- df %>% filter(age_group == input$age_filter)
    }
    
    df
  })
  
  # ---- VALUE BOXES (Overview Tab) ----
  
  output$box_cases <- renderValueBox({
    current_total <- statewide %>%
      filter(epiweek == current_week) %>%
      pull(total_cases)
    
    valueBox(
      value = format(current_total, big.mark = ","),
      subtitle = paste("Total Cases -", current_week),
      icon = icon("viruses"),
      color = "blue"
    )
  })
  
  output$box_change <- renderValueBox({
    current_total <- statewide %>%
      filter(epiweek == current_week) %>%
      pull(total_cases)
    
    prev_total <- statewide %>%
      filter(epiweek == sort(unique(statewide$epiweek), decreasing = TRUE)[2]) %>%
      pull(total_cases)
    
    change_pct <- round(((current_total - prev_total) / prev_total) * 100, 1)
    
    color_choice <- if (change_pct > 10) "red" else if (change_pct > 0) "yellow" else "green"
    icon_choice <- if (change_pct > 0) "arrow-up" else "arrow-down"
    
    valueBox(
      value = paste0(ifelse(change_pct > 0, "+", ""), change_pct, "%"),
      subtitle = "Change from Last Week",
      icon = icon(icon_choice),
      color = color_choice
    )
  })
  
  output$box_incidence <- renderValueBox({
    current_incidence <- statewide %>%
      filter(epiweek == current_week) %>%
      pull(mean_incidence)
    
    valueBox(
      value = round(current_incidence, 1),
      subtitle = "Incidence per 100k",
      icon = icon("chart-line"),
      color = "aqua"
    )
  })
  
  output$box_alert <- renderValueBox({
    # Calculate if current week is anomaly (>2 SD above mean)
    baseline_mean <- mean(statewide$total_cases, na.rm = TRUE)
    baseline_sd <- sd(statewide$total_cases, na.rm = TRUE)
    current_total <- statewide %>% filter(epiweek == current_week) %>% pull(total_cases)
    
    threshold <- baseline_mean + 2 * baseline_sd
    
    if (current_total > threshold) {
      status <- "RED ALERT"
      color_choice <- "red"
      icon_choice <- "exclamation-triangle"
    } else if (current_total > baseline_mean + baseline_sd) {
      status <- "YELLOW"
      color_choice <- "yellow"
      icon_choice <- "exclamation"
    } else {
      status <- "GREEN"
      color_choice <- "green"
      icon_choice <- "check-circle"
    }
    
    valueBox(
      value = status,
      subtitle = "Alert Status",
      icon = icon(icon_choice),
      color = color_choice
    )
  })
  
  # ---- PLOTS ----
  
  # Top Counties Plot
  output$top_counties_plot <- renderPlotly({
    top_5 <- current_county %>%
      arrange(desc(incidence_rate)) %>%
      head(5)
    
    plot_ly(top_5, 
            x = ~incidence_rate, 
            y = ~reorder(county, incidence_rate),
            type = 'bar',
            orientation = 'h',
            marker = list(color = '#3498db')) %>%
      layout(
        xaxis = list(title = "Incidence Rate per 100k"),
        yaxis = list(title = ""),
        margin = list(l = 100)
      )
  })
  
  # Overview Trend (Last 8 weeks)
  # Overview Trend (Last 8 weeks)
  output$overview_trend <- renderPlotly({
    last_8_weeks <- statewide %>%
      arrange(desc(epiweek)) %>%
      head(8) %>%
      arrange(epiweek)
    
    baseline_mean <- mean(last_8_weeks$total_cases)
    
    plot_ly(last_8_weeks, 
            x = ~epiweek, 
            y = ~total_cases,
            type = 'scatter',
            mode = 'lines+markers',
            line = list(color = '#2ecc71', width = 3),
            marker = list(size = 8),
            name = 'Cases') %>%
      add_trace(
        y = baseline_mean,
        type = 'scatter',
        mode = 'lines',
        line = list(color = 'gray', dash = 'dash'),
        name = 'Baseline'
      ) %>%
      layout(
        xaxis = list(title = "Week"),
        yaxis = list(title = "Total Cases"),
        hovermode = 'x unified',
        showlegend = TRUE
      )
  })
  
  # Age Distribution Overview
  output$age_dist_overview <- renderPlotly({
    age_data <- data %>%
      filter(epiweek == current_week) %>%
      group_by(age_group) %>%
      summarise(cases = sum(cases), .groups = "drop") %>%
      mutate(percentage = cases / sum(cases) * 100)
    
    plot_ly(age_data, 
            x = ~age_group, 
            y = ~cases,
            type = 'bar',
            text = ~paste0(round(percentage, 1), "%"),
            textposition = 'outside',
            marker = list(color = '#e74c3c')) %>%
      layout(
        xaxis = list(title = "Age Group"),
        yaxis = list(title = "Cases")
      )
  })
  
  # Statewide Trend Plot
  output$trend_plot <- renderPlotly({
    plot_ly(statewide, 
            x = ~epiweek, 
            y = ~total_cases,
            type = 'scatter',
            mode = 'lines+markers',
            line = list(color = '#3498db', width = 2),
            marker = list(size = 6),
            hovertemplate = paste(
              '<b>Week:</b> %{x}<br>',
              '<b>Cases:</b> %{y:,}<br>',
              '<extra></extra>'
            )) %>%
      layout(
        xaxis = list(title = "Epi Week"),
        yaxis = list(title = "Total Cases"),
        hovermode = 'x unified'
      )
  })
  
  # County Trends Plot
  output$county_trends_plot <- renderPlotly({
    county_weekly <- data %>%
      group_by(epiweek, county) %>%
      summarise(cases = sum(cases), .groups = "drop")
    
    plot_ly(county_weekly, 
            x = ~epiweek, 
            y = ~cases,
            color = ~county,
            type = 'scatter',
            mode = 'lines',
            hovertemplate = paste(
              '<b>%{fullData.name}</b><br>',
              'Week: %{x}<br>',
              'Cases: %{y:,}<br>',
              '<extra></extra>'
            )) %>%
      layout(
        xaxis = list(title = "Epi Week"),
        yaxis = list(title = "Cases"),
        hovermode = 'x unified',
        legend = list(orientation = "v", x = 1.05, y = 1)
      )
  })
  
  # County Map
  output$county_map <- renderLeaflet({
    
    pal <- colorNumeric(
      palette = "YlOrRd",
      domain = map_data$incidence_rate,
      na.color = "#808080"
    )
    
    leaflet(map_data) %>%
      addTiles() %>%
      addPolygons(
        fillColor = ~pal(incidence_rate),
        fillOpacity = 0.7,
        color = "white",
        weight = 2,
        label = ~paste0(
          NAME, ": ", 
          round(incidence_rate, 1), 
          " per 100k (", 
          format(cases, big.mark = ","), 
          " cases)"
        ),
        highlightOptions = highlightOptions(
          weight = 4,
          color = "#666",
          fillOpacity = 0.9,
          bringToFront = TRUE
        )
      ) %>%
      addLegend(
        pal = pal,
        values = ~incidence_rate,
        title = "Incidence Rate<br>(per 100,000)",
        position = "bottomright",
        opacity = 0.7
      )
  })
  
  # County Table
  output$county_table <- renderDT({
    current_county %>%
      arrange(desc(incidence_rate)) %>%
      mutate(
        cases = format(cases, big.mark = ","),
        population = format(population, big.mark = ","),
        incidence_rate = round(incidence_rate, 1)
      ) %>%
      datatable(
        options = list(pageLength = 15),
        colnames = c("County", "Cases", "Incidence Rate (per 100k)", "Population"),
        rownames = FALSE
      )
  })
  
  # Age Trend Plot
  output$age_trend_plot <- renderPlotly({
    age_weekly <- data %>%
      group_by(epiweek, age_group) %>%
      summarise(cases = sum(cases), .groups = "drop")
    
    plot_ly(age_weekly, 
            x = ~epiweek, 
            y = ~cases,
            color = ~age_group,
            type = 'scatter',
            mode = 'lines+markers') %>%
      layout(
        xaxis = list(title = "Epi Week"),
        yaxis = list(title = "Cases"),
        hovermode = 'x unified'
      )
  })
  
  # Age-County Heatmap
  output$age_county_heatmap <- renderPlotly({
    age_county_data <- data %>%
      filter(epiweek == current_week) %>%
      group_by(county, age_group) %>%
      summarise(cases = sum(cases), .groups = "drop") %>%
      pivot_wider(names_from = age_group, values_from = cases, values_fill = 0)
    
    # Convert to matrix for heatmap
    mat <- as.matrix(age_county_data[, -1])
    rownames(mat) <- age_county_data$county
    
    plot_ly(
      x = colnames(mat),
      y = rownames(mat),
      z = mat,
      type = "heatmap",
      colors = colorRamp(c("white", "#3498db", "#e74c3c"))
    ) %>%
      layout(
        xaxis = list(title = "Age Group"),
        yaxis = list(title = "County")
      )
  })
  
  # Full Data Table
  output$full_data_table <- renderDT({
    filtered_data() %>%
      mutate(
        cases = format(cases, big.mark = ","),
        population = format(population, big.mark = ","),
        incidence_rate = round(incidence_rate, 1)
      ) %>%
      datatable(
        options = list(pageLength = 25),
        filter = 'top',
        rownames = FALSE
      )
  })
  
  # ---- DOWNLOAD HANDLER ----
  
  output$download_data <- downloadHandler(
    filename = function() {
      paste0("gfv_data_", Sys.Date(), ".csv")
    },
    content = function(file) {
      write_csv(filtered_data(), file)
    }
  )
}

# ============================================================================
# RUN APP
# ============================================================================

shinyApp(ui, server)