# Initialisation de l'environnement

library(shiny)
library(bslib)
library(ggplot2)
library(bsicons)
library(dplyr)
library(skedastic)
library(car)
library(lmtest)
library(sandwich)




df = readRDS("donnees_propres.rds")
apps = c("Instagram / Reddit", 
         "YouTube", 
         "TikTok / Reels",
         "News / Reading", 
         "Streaming", 
         "Messaging / Chat")
variables = c(`Temps d'écran` = "bedtime_phone_minutes",
              `Score de fatigue` = "next_day_fatigue_score",
              `Temps de sommeil` = "total_sleep_hours")
variables_reg = c(`Temps d'écran` = "bedtime_phone_minutes",
                  `Score de fatigue` = "next_day_fatigue_score",
                  `Temps de sommeil` = "total_sleep_hours",
                  `Genre` = "gender",
                  `Age` = "age",
                  `Occupation` = "occupation_type",
                  `Chronotype` = "chronotype",
                  `Application` = "primary_bedtime_app",
                  `Luminosité` = "screen_brightness_pct",
                  `Lumière bleue` = "blue_light_filter_active",
                  `Cafféine` = "caffeine_post_5pm_mg",
                  `Activité physique` = "physical_activity_min")
df_clean = data.frame(df)


# Thème général pour tous les graphiques
theme_modern <- theme_minimal(base_size = 13) +
  theme(
    # Titres
    plot.title = element_text(
      face = "bold",
      size = 13,
      color = "#263238",
      hjust = 0.5,
      margin = margin(b = 15)
    ),
    
    # Axes
    axis.title = element_text(
      color = "#37474F",
      face = "bold",
      size = 11
    ),
    
    axis.text = element_text(
      color = "#546E7A",
      size = 10
    ),
    
    # Quadrillage
    panel.grid.major.x = element_blank(),
    panel.grid.major.y = element_line(
      color = "#E5E9EC",
      linewidth = 0.5
    ),
    panel.grid.minor = element_blank(),
    
    # Légende
    legend.position = "bottom",
    
    # Arrière-plan
    plot.background = element_rect(
      fill = "white",
      color = NA
    ),
    panel.background = element_rect(
      fill = "white",
      color = NA
    ),
    
    # Marges
    plot.margin = margin(15, 15, 15, 15)
  )


# Thème général de l'application
app_theme <- bs_theme(
  version = 5,
  
  # Couleurs principales
  bg = "#F4F7FA",
  fg = "#263238",
  primary = "#547FA5",
  secondary = "#65A69A",
  
  # Couleurs complémentaires
  success = "#65A69A",
  info = "#547FA5",
  warning = "#E5A65B",
  danger = "#D47777",
  
  # Typographie
  base_font = font_google("Inter"),
  heading_font = font_google("Inter")
)




# UI pour la page web
ui <- page_sidebar(
  
  # Permet d'avoir des valeurs centrées dans les value_box
  tags$head(
    tags$style(HTML("
    /* Center the value box content */
    .bslib-value-box .value-box-area {
      display: flex !important;
      flex-direction: column !important;
      align-items: center !important;
      text-align: center !important;
    }

    /* Center the title */
    .bslib-value-box .value-box-title {
      text-align: center !important;
      width: 100%;
    }

    /* Center the numerical value */
    .bslib-value-box .value-box-value {
      text-align: center !important;
      width: 100%;
    }

    /* Center the showcase icon */
    .bslib-value-box .value-box-showcase {
      display: flex !important;
      justify-content: center !important;
      width: 100%;
    }
    
    /* General application background */
    body {
      background-color: #F4F7FA;
    }

    /* Sidebar */
    .bslib-sidebar-layout > .sidebar {
      background-color: #FFFFFF;
      border-right: 1px solid #E5E9EC;
    }

    /* Cards */
    .card {
      border: 1px solid #E5E9EC;
      border-radius: 12px;
      box-shadow: 0 2px 8px rgba(38, 50, 56, 0.04);
      margin-bottom: 15px;
    }

    /* Card headers */
    .card-header {
      background-color: #FFFFFF;
      color: #263238;
      font-weight: 600;
      border-bottom: 1px solid #E5E9EC;
    }

    /* Buttons */
    .btn-primary {
      background-color: #547FA5;
      border-color: #547FA5;
    }

    .btn-primary:hover {
      background-color: #416987;
      border-color: #416987;
    }

    /* Input labels */
    .control-label {
      color: #37474F;
      font-weight: 600;
    }

    /* Select inputs */
    .form-control,
    .form-select {
      border-radius: 7px;
      border-color: #DCE3E8;
    }

    /* Tables */
    .table {
      background-color: #FFFFFF;
    }
    
    /* Make both output containers equally tall */
    #shiny-output-container-moyenne_score,
    #shiny-output-container-moyenne_heures {
      height: 180px !important;
      min-height: 180px !important;
      display: flex !important;
    }

    /* Make the actual value boxes fill their containers */
    #shiny-output-container-moyenne_score > *,
    #shiny-output-container-moyenne_heures > * {
      flex: 1 1 auto !important;
      height: 100% !important;
      min-height: 180px !important;
    }

    /* Ensure the value boxes themselves fill the available space */
    .bslib-value-box {
      height: 100% !important;
      min-height: 180px !important;
      box-sizing: border-box !important;
    }
  "))
  ),
  
  # Titre de l'application
  title = "Score de fatigue au lendemain par rapport au temps d'écran avant le coucher",
  
  # Thème de l'application
  theme = app_theme,
  
  # Sidebar panel pour les entrées
  sidebar = sidebar(
    
    # Menu de type de graphique
    selectInput(
      inputId = "selectedabs",
      label = "Axe des abscisses",
      choices = variables
    ),
    
    
    uiOutput("dynamic_graph_input"),
    
    uiOutput("dynamic_ord_input"),
    
    
    # Checkbox pour ajouter ou non une droite de régression
    uiOutput("Droite"),
    
    
    uiOutput("dynamic_variable_input"),
    
    
    # Slider pour le minimum et le maximum de temps passé sur le téléphone avant le coucher
    sliderInput(
      inputId = "phone",
      label = "Intervalle du temps passé sur le téléphone :",
      min = 1,
      max = 180,
      step = 5,
      value = c(1,180)
    ),
    
    # Slider pour le minimum et le maximum de la luminosité du téléphone
    sliderInput(
      inputId = "brightness",
      label = "Intervalle de luminosité du téléphone :",
      min = 10,
      max = 100,
      step = 1,
      value = c(10, 100)
    ),
    
    # Slider pour le minimum et le maximum de la quantité de cafféine consommée après 5pm
    sliderInput(
      inputId = "caffeine",
      label = "Intervalle de quantité de cafféine consommé après 5pm",
      min = min(df$caffeine_post_5pm_mg),
      max = max(df$caffeine_post_5pm_mg),
      step = 1,
      value = c(min(df$caffeine_post_5pm_mg), max(df$caffeine_post_5pm_mg))
    ),
    
    # Checkbox des applications utilisées
    checkboxGroupInput(
      inputId = "application",
      label = "Application utilisée :",
      choices = c("Instagram / Reddit", 
                  "YouTube", 
                  "TikTok / Reels",
                  "News / Reading", 
                  "Streaming", 
                  "Messaging / Chat"),
      selected = c("Instagram / Reddit", 
                   "YouTube", 
                   "TikTok / Reels",
                   "News / Reading", 
                   "Streaming", 
                   "Messaging / Chat")
    )
  ),
  
  
  # Output
  card(
    card_header("Visualisation des données"),
    card_body(
      plotOutput(
        outputId = "distPlot",
        height = "450px"
      )
    )
  ),
  card(
    card_header("Variables significatives et intervalles de confiance"),
    
    
    card_body(
      layout_columns(
        
        uiOutput("moyenne_score")
      )
    )
  ),
  tableOutput(outputId = "df_filtered"),
  uiOutput(outputId = "test")
  
)




server <- function(input, output) {
  
  
  # Modifie les sélections pour le type de graphique par rapport à la variable utilisée
  
  output$dynamic_graph_input = renderUI({
    
    
    
    if (input$selectedabs == "bedtime_phone_minutes") {
      
      selectInput(
        inputId = "typegraph",
        label = "Type de graphique",
        choices = c("Points",
                    "Densité",
                    "Histogramme")
        
        
      )} else if (input$selectedabs == "next_day_fatigue_score") {
        
        
        selectInput(
          inputId = "typegraph",
          label = "Type de graphique",
          choices = c("Points",
                      "Densité",
                      "Histogramme")
        )
        
        
      } else if (input$selectedabs == "total_sleep_hours") {
        
        
        selectInput(
          inputId = "typegraph",
          label = "Type de graphique",
          choices = c("Points",
                      "Densité",
                      "Histogramme")
        )
      }
  })
  
  # Menu déroulant de la variable en ordonnée qui apparait si le type de graphique est parmis 
  # une sélection
  output$dynamic_ord_input <- renderUI({
    
    req(input$typegraph)
    req(input$selectedabs)
    
    if (input$typegraph %in% c("Points")) {
      selectInput(
        inputId = "selectedord",
        label = "Axe des ordonnées & variable réponse",
        choices = variables[!variables == input$selectedabs],
        selected = variables[!variables == input$selectedabs][1])
    } else {
      return(NULL)
    }
  })
  
  
  output$Droite <- renderUI({
    
    req(input$typegraph)
    
    if (input$typegraph == "Points") {
      checkboxInput(
        inputId = "dregr",
        label = "Droite de régression",
        value = FALSE
      )
    }
  })
  
  
  output$dynamic_variable_input <- renderUI({
    
    
    checkboxGroupInput(
      inputId = "selectedvars",
      label = "Variables explicatives",
      choices = variables_reg[!variables_reg %in% c(input$selectedabs, input$selectedord)]
    )
  })
  
  
  
  
  # Reactive data frame modifié avec les options
  
  rdf = reactive({
    
    d = df_clean |> filter(
      between(
        x = bedtime_phone_minutes,
        left = input$phone[1], #min
        right = input$phone[2] #max
      ) & between(
        x = screen_brightness_pct,
        left = input$brightness[1], #min
        right = input$brightness[2] #max
      ) &
        primary_bedtime_app %in% input$application &
        between(
          x = caffeine_post_5pm_mg,
          left = input$caffeine[1], #min
          right = input$caffeine[2] #max
        )
    )
    validate(need(nrow(d) > 0, "Aucune observation ne correspond aux filtres."))
    d
  })
  
  
  
  
  # Modèle réactif pour la droite de régression
  rmodel = reactive({
    
    req(input$selectedord)
    req(input$selectedabs)
    
    lm(get(input$selectedord) ~ get(input$selectedabs), data = rdf())
  })
  
  
  # Modèle choisi par l'utilisateur
  
  first_model = reactive({
    
    req(input$selectedord)
    req(input$selectedabs)
    
    
    formula = reformulate(
      termlabels = c(input$selectedvars, input$selectedabs),
      response = input$selectedord
    )
    
    lm(formula, data = rdf())
    
  })
  
  # Vérification des hypothèses pour la régression de l'utilisateur
  # Les hypothèses me semble toujours non vérifiées dans tous les cas,
  # autant simplement enlever cette partie
  # hypotheses = reactive({
  #   
  #   
  #   formula = reformulate(
  #     termlabels = c(input$selectedabs, input$selectedvars),
  #     response = input$selectedord
  #   )
  #   
  #   
  #   # Normalité des résidus
  #   
  #   
  #   norm1 = shapiro.test(sample(residuals(first_model()), size = min(nrow(rdf()), 5000)))
  #   
  #   
  #   # Homoscédasticité
  #   
  #   
  #   Homo = bptest(first_model())
  #   
  #   
  #   # Indépendance
  #   
  #   # On considère les erreurs comme indépendantes.
  #   
  #   # P-values
  #   
  #   valeurs_p = c(
  #     Normalite = norm1$p.value,
  #     Homoscedasticite = Homo$p.value
  #   )
  #   
  #   return(all(valeurs_p > 0.05))
  # })
  
  
  # Modèle final étant donné les hypothèses
  
  main_model = reactive({
    
    
    # Formule à utiliser pour la régression
    formula = reformulate(
      termlabels = c(input$selectedabs, input$selectedvars),
      response = input$selectedord
    )
    
    
    coeftest(first_model(), vcov = vcovHC(first_model(), type = "HC3"))
    
    
    
    
  })
  
  confidence_intervals = reactive({
    
    
    x = round(coefci(first_model(), vcov. = vcovHC(first_model(), type = "HC3")), digits = 3)
    df <- data.frame(names = as.character(rownames(x)), x, row.names = NULL)
    
  })
  
  
  # Un nuage de points ou un diagramme de densité, dépendemment de l'option 
  # sélectionnée dans l'input "typegraph"
  output$distPlot <- renderPlot({
    
    
    # Requests permettent d'éviter des flashs d'erreur lorsque les inputs changent
    req(input$typegraph)
    req(input$selectedabs)
    req(input$selectedord)
    
    
    if (input$typegraph == "Points") {
      
      # Nuage de points
      ggplot() +
        geom_point(mapping = aes(x = get(input$selectedabs),
                                 y = get(input$selectedord)),
                   data = rdf(),
                   color = "#547FA5",
                   alpha = 0.65,
                   size = 1.5) +
        geom_abline(slope = rmodel()$coefficients[[2]],
                    intercept = rmodel()$coefficient[[1]],
                    color = "black",
                    linewidth = ifelse(input$dregr, 1, 0)) +
        geom_abline(slope = rmodel()$coefficients[[2]],
                    intercept = rmodel()$coefficient[[1]],
                    color = "#EFCFB3",
                    linewidth = ifelse(input$dregr, 0.7, 0)) +
        labs(title = paste("Nuage de point du", 
                           tolower(names(variables[variables == input$selectedabs])),
                           "par rapport au score de fatigue au lendemain",
                           sep = " "),
             x = names(variables[variables == input$selectedabs]),
             y = names(variables[variables == input$selectedord])) + 
        theme_modern
      
      
      
    } else if (input$typegraph == "Densité") {
      
      # Graphique de densité
      ggplot() +
        geom_density(mapping = aes(x = get(input$selectedabs)),
                     data = rdf(),
                     fill = "#65A69A",
                     color = "#438C7E",
                     alpha = 0.35,
                     linewidth = 1.1) +
        labs(title = paste("Graphique de densité du",
                           tolower(names(variables[variables == input$selectedabs])),
                           sep = " "),
             x = names(variables[variables == input$selectedabs]),
             y = "Densité") + 
        theme_modern
      
      
    } else if (input$typegraph == "Histogramme") {
      
      # Graphique en barres
      ggplot() +
        geom_histogram(mapping = aes(x = get(input$selectedabs)),
                       data = rdf(),
                       fill = "#547FA5",
                       color = "white",
                       alpha = 0.9,
                       bins = 20,
                       linewidth = 0.4) +
        labs(title = paste("Histogramme du",
                           tolower(names(variables[variables == input$selectedabs])),
                           sep = " "),
             x = names(variables[variables == input$selectedabs]),
             y = "Quantité")
    }
  })
  
  
  # Boîte de la moyenne du score de fatigue au lendemain (réactive)
  output$moyenne_score <- renderUI({
    
    v_used = data.frame(NiceNames = names(variables_reg),
                        names = unname(variables_reg))
    
    
    significant <- rownames(main_model())[
      which(main_model()[, 4] < 0.05)
    ]
    
    
    mm <- model.matrix(first_model())
    
    mapping <- setNames(
      c("(Intercept)", attr(terms(first_model()), "term.labels"))[
        attr(mm, "assign") + 1
      ],
      colnames(mm)
    )
    
    result <- unique(unname(mapping[significant]))
    
    
    result = (result[!is.na(result) & result != "(Intercept)"])
    
    
    significant_vars <- v_used[
      v_used[[2]] %in% result,
      , drop = FALSE
    ]
    
    
    
    result <- sapply(seq_len(nrow(significant_vars)), function(i) {
      
      nice_name <- significant_vars[i, 1]
      var <- significant_vars[i, 2]
      
      
      
      if (var %in% confidence_intervals()[[1]]) {
        
        row <- match(var, confidence_intervals()[[1]])
        
        lower <- round(confidence_intervals()[row, 2], digits = 4)
        upper <- round(confidence_intervals()[row, 3], digits = 4)
        
        paste0(nice_name, " [", lower, " ; ", upper, "]")
        
      } else {
        
        nice_name
        
      }
    })
    
    theme_soft_blue <- value_box_theme(
      bg = "#EDF3F8",
      fg = "#365B78"
    )
    
    theme_steel_blue <- value_box_theme(
      bg = "#527FA3",
      fg = "#FFFFFF"
    )
    
    
    box_value = paste(result, collapse = " - ")
    
    
    
    # Valeur de la boîte
    value_box(
      title = "",
      value = paste(box_value, collapse = " "),
      theme = theme_steel_blue,
      fill = TRUE
    )
  })
  
  
  
}



# Afin d'ouvrir l'application
shinyApp(ui = ui, server = server)






