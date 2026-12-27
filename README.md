# Omics data analysis in Python and R

**Carla Octaviano Azevedo**

Curated, sanitized adaptations of scientific plotting and tabular data-validation workflows, prepared with AI assistance. All examples are reproducible with independently generated fictional inputs. No original research counts, sample names, results, comparison parameters or research context are shared.

## 1. Principal component analysis (Python)

![PCA with covariance ellipses and dual group encoding](synthetic_pca.png)

This Python example adapts the visual and mathematical structure of an existing R PCA workflow: colour-coded groups, shapes for a second category, covariance-derived group ellipses and percentage of variance explained on each axis. It computes PCA from independently generated demo counts, using a centered log1p transform and SVD; this is not a reproduction of the original preprocessing or biological analysis. Ellipses describe the dispersion of fictional samples, rather than a statistical confidence region.

```sh
python -m pip install numpy matplotlib
python pca_example.py
```

The script produces `synthetic_pca_counts.csv` and `synthetic_pca.png` deterministically.

## 2. Volcano-style visualization (R)

![Volcano plot with fictional coordinates](synthetic_volcano.png)

A styled R figure adapted from an existing plotting workflow: colour-coded changes, dashed display boundaries, group counts, annotated feature callouts and a comparison header. The fold changes and p-value notation are invented display coordinates; no statistical tests or research data were used, and the boundaries are illustrative only.

```sh
Rscript -e 'install.packages(c("ggplot2", "ggrepel"))'
Rscript volcano_example.R
```

Requires ggplot2 3.5 or newer. The script generates `synthetic_volcano_data.csv` and `synthetic_volcano.png`.

## 3. Generic table validation (R)

```sh
Rscript example.R
```

The base-R example verifies numeric conversion, missing values and column matching using independently invented entries (`table_validation.R`).

## Data privacy

These are portfolio demonstrations based on sanitized plotting structures. No real feature identifiers, sample annotations, datasets, thresholds from research, raw files or unpublished results are included.
