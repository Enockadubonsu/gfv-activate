# Publication Roadmap

## Target Publications

### Paper 1: Methods Paper (Primary)

**Working Title:** "A Three-Tier Framework for Transforming Participatory Surveillance into Actionable Epidemiological Intelligence"

**Target Journal:** *PLOS Computational Biology* or *BMC Public Health*

**Why these journals:**
- Open access (important for reproducibility)
- Focus on computational methods and public health applications
- Good fit for methodological innovation papers

**Abstract (Draft - 250 words)**

*Background:* Participatory surveillance systems enable rapid disease detection through crowdsourced reporting, but face persistent challenges in data quality, stakeholder trust, and translation to actionable public health decisions.

*Methods:* We developed a three-tier analytical framework that systematically transforms participatory surveillance data into epidemiological intelligence: (1) Real-time descriptive analytics with automated anomaly detection, (2) Uncertainty quantification through sensitivity analysis, and (3) Predictive modeling using compartmental approaches. We implemented the framework as an automated pipeline with an interactive dashboard and validated it using simulated Arizona influenza-like illness data (2023-2024, 15 counties, 219,000 individual reports).

*Results:* The framework successfully detected 3 statistical anomalies (>2 SD above baseline), generated 257 county-week summary records, and provided real-time geographic and demographic stratification. Sensitivity analyses demonstrated how varying participation rates (60-90%) and case definitions affected trend estimates, with confidence intervals ranging from ±15-30% depending on assumptions. The interactive dashboard enabled dynamic filtering and data export for stakeholders.

*Conclusions:* This framework addresses critical gaps in participatory surveillance by providing transparent uncertainty communication, automated intelligence generation, and scalable infrastructure. The open-source implementation facilitates adoption by resource-constrained health departments and can be extended to multiple pathogens and geographic regions.

**Structure (Target: 6,000 words)**

1. **Introduction** (1,000 words)
   - Growth of participatory surveillance globally
   - Current challenges: selection bias, participation fatigue, trust deficit
   - Gap: lack of systematic frameworks for data → intelligence translation
   - Study objective and contribution

2. **Methods** (2,000 words)
   - Framework design and architecture
   - Tier 1: Anomaly detection algorithms (rolling baseline, threshold selection)
   - Tier 2: Sensitivity analysis methodology (scenarios, parameter ranges)
   - Tier 3: Predictive modeling approach (planned, not yet implemented)
   - Dashboard implementation (RShiny, deployment)
   - Data simulation methodology (seasonal patterns, county heterogeneity)
   - Evaluation metrics

3. **Results** (1,500 words)
   - Descriptive statistics of simulated dataset
   - Anomaly detection performance
   - Sensitivity analysis findings (impact of assumptions)
   - Dashboard usability and functionality
   - Computational efficiency (processing times, scalability)

4. **Discussion** (1,200 words)
   - Implications for public health practice
   - Comparison to existing surveillance frameworks
   - Addressing the trust deficit through transparency
   - Scalability to other diseases (COVID-19, RSV, etc.)
   - Limitations (simulated data, single geographic region)
   - Future directions (ML, real-time forecasting, multi-pathogen)

5. **Conclusion** (300 words)
   - Summary of contributions
   - Call for adoption and collaboration

**Supplementary Materials:**
- Code repository link (GitHub)
- Interactive dashboard link
- Data simulation detailed methodology
- Additional sensitivity analysis scenarios
- User guide for dashboard

---

### Paper 2: Application Paper (Secondary)

**Working Title:** "Communicating Uncertainty in Participatory Disease Surveillance: A Practical Framework"

**Target Journal:** *American Journal of Public Health* or *Epidemiology*

**Focus:**
- Deep dive into Tier 2 (sensitivity analysis)
- Practical guidance for health departments
- Communication strategies for decision-makers
- Case studies showing how uncertainty affects action

---

## Conference Presentations (Build Momentum)

### Priority Conferences

1. **CSTE Annual Conference** (Council of State and Territorial Epidemiologists)
   - Audience: Applied epidemiologists, health department staff
   - Format: Poster or oral abstract
   - Timing: Submit 6 months before conference (typically June)
   - Why: Direct audience for applied surveillance methods

2. **APHA Annual Meeting** (American Public Health Association)
   - Audience: Broad public health community
   - Format: Poster, possibly student competition
   - Timing: Abstract deadline ~April for October meeting
   - Why: Large audience, networking opportunities

3. **ENAR Spring Meeting** (Eastern North American Region, IBS)
   - Audience: Biostatisticians, methodologists
   - Format: Student paper competition
   - Timing: Abstract deadline ~September for March meeting
   - Why: Methods-focused audience, prestigious student awards

---

## Timeline (12-Month Plan)

### Months 1-3: Enhancement & Validation
- [ ] Complete Tier 3 implementation (SEIR models)
- [ ] Add machine learning anomaly detection
- [ ] Implement automated bulletin generation
- [ ] Run comprehensive validation studies
- [ ] Explore access to real ADHS data (if possible)

### Months 4-6: Writing & Internal Review
- [ ] Write Paper 1 first draft
- [ ] Generate all figures and tables
- [ ] Internal review (advisor, committee members)
- [ ] Revise based on feedback
- [ ] Submit preprint to medRxiv

### Months 7-9: Submission & Conferences
- [ ] Format manuscript for target journal
- [ ] Submit to PLOS Computational Biology
- [ ] Submit conference abstracts (CSTE, APHA)
- [ ] Prepare conference posters/presentations

### Months 10-12: Revision & Dissemination
- [ ] Respond to peer review comments
- [ ] Revise and resubmit manuscript
- [ ] Present at conferences
- [ ] Write blog post / Twitter thread
- [ ] Start Paper 2

---

## Potential Collaborators

**Key Stakeholders:**
- Global Flu View (GFV) team - data access, validation
- Arizona Department of Health Services (ADHS) - real-world testing
- University of Arizona biostatistics faculty - methods review
- Digital epidemiology researchers - citations, visibility

**Collaboration Opportunities:**
- Multi-site validation (other states with participatory surveillance)
- Integration with traditional surveillance systems
- Extension to other pathogens (COVID-19 community networks)

---

## Funding Opportunities

1. **CDC Foundation - Digital Disease Surveillance**
   - Amount: $50,000-$150,000
   - Focus: Innovative surveillance methods
   - Fit: Strong - directly aligned with mission

2. **NIH R03 Small Grant**
   - Amount: $50,000/year for 2 years
   - Focus: Methodological development
   - Fit: Good - secondary data analysis, methods innovation

3. **NSF RAPID**
   - Amount: $200,000
   - Focus: Urgent research needs (if outbreak occurs)
   - Fit: Conditional - only if relevant outbreak

4. **University Fellowships**
   - University of Arizona Graduate College
   - College of Public Health awards
   - Professional society student awards (CSTE, APHA)

---

## Success Metrics

**Short-term (6 months):**
- [ ] Preprint posted with DOI
- [ ] 1+ conference presentations
- [ ] 50+ GitHub stars
- [ ] 100+ dashboard visits

**Medium-term (12 months):**
- [ ] Paper 1 accepted for publication
- [ ] 3+ citations (excluding self-citations)
- [ ] 2-3 collaborators using framework
- [ ] Featured in public health blog/newsletter

**Long-term (24 months):**
- [ ] Paper 2 published
- [ ] 10+ citations
- [ ] Framework adopted by 1+ health department
- [ ] Grant funding secured
