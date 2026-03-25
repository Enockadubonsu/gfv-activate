# Three-Tier Intelligence Framework for Participatory Surveillance

[![Shiny Dashboard](https://img.shields.io/badge/Shiny-Dashboard-blue)](https://mpai9p-adu0bonsu-enock.shinyapps.io/gfv-activate/)
[![R](https://img.shields.io/badge/R-4.0+-blue.svg)](https://www.r-project.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

## 🎯 Overview

An automated framework that transforms participatory surveillance data into actionable epidemiological intelligence through real-time analysis, uncertainty quantification, and predictive modeling.

**🔗 Live Dashboard:** [Arizona ILI Surveillance Dashboard](https://mpai9p-adu0bonsu-enock.shinyapps.io/gfv-activate/)

## ✨ Key Features

### Tier 1: Real-Time Descriptive Intelligence
- Automated weekly bulletins with geographic heat maps
- Demographic stratification and temporal trend analysis
- Statistical anomaly detection (>2 SD above baseline)
- County-level incidence rate calculations

### Tier 2: Uncertainty Quantification
- Sensitivity analyses addressing participatory surveillance biases
- Confidence intervals around trend estimates
- Multiple scenario modeling (participation rates, case definitions)
- Transparent communication of data quality limitations

### Tier 3: Predictive Modeling _(In Development)_
- SIR compartmental models for outbreak trajectory projection
- 2-4 week ahead forecasting
- Scenario analysis for intervention impact assessment

## 📊 Interactive Dashboard

The dashboard provides real-time surveillance intelligence through 6 interactive tabs:

- **Overview:** Current week KPIs, top counties, 8-week trend
- **Trends:** Statewide and county-level temporal analysis
- **Geographic:** Interactive choropleth maps with Leaflet
- **Demographics:** Age-stratified distribution and trends
- **Data Table:** Filterable, downloadable data explorer
- **About:** Project documentation and methodology

**Features:**
- Dynamic filtering by week, county, and age group
- Green/Yellow/Red alert system based on statistical thresholds
- CSV data export for stakeholders
- Real-time visualization updates

## 🛠️ Technical Stack

- **Language:** R 4.0+
- **Data Processing:** tidyverse, lubridate, sf (spatial analysis)
- **Visualization:** ggplot2, plotly, leaflet
- **Dashboard:** RShiny, shinydashboard
- **Deployment:** shinyapps.io

## 📁 Project Structure

```
gfv-activate/
├── data/
│   ├── raw/                  # Raw surveillance data
│   ├── processed/            # Cleaned, analysis-ready data
│   ├── simulated/            # Synthetic data for testing
│   └── external/             # Reference data (populations, ZIP crosswalks)
├── scripts/
│   ├── 00_setup.R           # Package installation & configuration
│   ├── 01_data_pipeline.R   # ETL workflow (Extract, Transform, Load)
│   ├── 02_descriptive.R     # Tier 1 descriptive analysis
│   ├── simulate_data.R      # Synthetic data generation
│   └── utils.R              # Helper functions
├── dashboard/
│   └── app.R                # RShiny interactive dashboard
├── outputs/
│   ├── bulletins/           # Generated PDF reports
│   ├── figures/             # Plots and visualizations
│   └── tables/              # Summary statistics
├── docs/
│   └── PAPER_OUTLINE.md     # Publication roadmap
└── README.md
```

## 🚀 Quick Start

### Prerequisites

```r
# Install required R packages
install.packages(c(
  "tidyverse", "shiny", "shinydashboard", "plotly",
  "leaflet", "sf", "DT", "here", "lubridate", "scales",
  "tigris", "janitor"
))
```

### Installation

```bash
# Clone the repository
git clone https://github.com/Enockadubonsu/gfv-activate.git
cd gfv-activate
```

Open the project in RStudio by double-clicking `gfv-activate.Rproj`

### Generate Simulated Data

```r
# Run data simulation (creates 2 years of ILI data)
source(here::here("scripts", "simulate_data.R"))
```

### Run Data Pipeline

```r
# Process data through ETL pipeline
source(here::here("scripts", "01_data_pipeline.R"))
```

### Launch Dashboard

```r
# Run dashboard locally
shiny::runApp(here::here("dashboard"))
```

The dashboard will open in your browser at `http://127.0.0.1:3838`

## 📊 Data Coverage

The framework has been validated on simulated Arizona ILI surveillance data:

- **Geographic Coverage:** All 15 Arizona counties
- **Time Period:** 2 years (2023-2024)
- **Age Stratification:** 4 groups (0-17, 18-44, 45-64, 65+)
- **Individual Reports:** 219,000+
- **Aggregated Records:** 257 county-week-age combinations

## 🔬 Methodology

### Anomaly Detection

Statistical outliers identified using a rolling baseline approach:
- **Baseline:** 4-week moving average
- **Threshold:** Mean + 2 standard deviations
- **Alert Levels:** Yellow (>1 SD), Red (>2 SD above baseline)

### Data Quality Assurance

Automated pipeline includes:
- Missing data detection and logging
- Outlier flagging (>99th percentile)
- Temporal consistency validation
- Quality metrics tracking

## 📝 Future Development

### Near-Term Enhancements
- [ ] Machine learning anomaly detection (Isolation Forest, LSTM autoencoders)
- [ ] LLM-generated narrative summaries for bulletins
- [ ] Automated PDF bulletin generation via RMarkdown
- [ ] NLP analysis of free-text symptom reports

### Medium-Term Goals
- [ ] SEIR compartmental model implementation
- [ ] Bayesian nowcasting for real-time estimates
- [ ] Multi-pathogen surveillance expansion (COVID-19, RSV)
- [ ] Mobile-responsive dashboard design

### Long-Term Vision
- [ ] Integration with state health department surveillance systems
- [ ] API for programmatic data access
- [ ] Real-time social media signal integration
- [ ] International deployment framework

## 📄 Publications & Presentations

**Planned Manuscripts:**
1. "A Three-Tier Framework for Transforming Participatory Surveillance into Actionable Intelligence" _(In preparation)_
2. "Quantifying and Communicating Uncertainty in Participatory Disease Surveillance Systems" _(Planned)_

**Target Journals:**
- *PLOS Computational Biology*
- *American Journal of Public Health*
- *International Journal of Epidemiology*

See [docs/PAPER_OUTLINE.md](docs/PAPER_OUTLINE.md) for detailed publication roadmap.

## 👤 Author

**Adu Bonsu Enock**
- PhD Biostatistics Student
- University of Arizona, Mel and Enid Zuckerman College of Public Health
- 📧 Email: enocka@arizona.edu
- 💼 LinkedIn: [Enock Adu Bonsu](https://linkedin.com/in/enockadubonsu)

## 🙏 Acknowledgments

This framework was developed as a personal research at the University of Arizona College of Public Health. The project was inspired by the Global Flu View (GFV) participatory surveillance platform.

Special thanks to the R and RShiny communities for excellent open-source tools that made this work possible.

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📚 Citation

If you use this framework in your research, please cite:

```bibtex
@software{bonsu_enock_2026_gfv,
  author = {Adu Bonsu, Enock},
  title = {Three-Tier Intelligence Framework for Participatory Surveillance},
  year = {2026},
  publisher = {GitHub},
  url = {https://github.com/Enockadubonsu/gfv-activate}
}
```

## 💬 Contact & Collaboration

Interested in collaborating or have questions?
- **Email:** enocka@arizona.edu
- **Issues:** [GitHub Issues](https://github.com/Enockadubonsu/gfv-activate/issues)
- **Dashboard Problems:** Check logs at [shinyapps.io](https://www.shinyapps.io/)

---

**⭐ If you find this project useful, please consider giving it a star!**

**🔗 Live Demo:** https://mpai9p-adu0bonsu-enock.shinyapps.io/gfv-activate/
